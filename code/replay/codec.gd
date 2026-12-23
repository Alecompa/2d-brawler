extends RefCounted

# Packs a sequence of similar frames. A frame is any nested list of numbers,
# points, switches and text. Each one is flattened to whole numbers and only
# the numbers that changed since the frame before are written, so a cat that
# stands still costs nothing. Times are kept in simulation ticks and points in
# simulation units, a quarter of an art pixel.
enum { NIL, OFF, ON, WHOLE, TIME, POINT, LIST, TEXT, NUMBERS, TABLE }
const RATE = 120.0
const LIMIT = 1 << 30

var shape = PackedByteArray()
var row = PackedInt32Array()
var data = PackedByteArray()
var count = 0
var _tags = PackedByteArray()
var _next = PackedInt32Array()


func add(frame):
	_tags = PackedByteArray()
	_next = PackedInt32Array()
	flatten(frame)
	if _tags == shape:
		data.append(0)
	else:
		data.append(1)
		number(_tags.size())
		data.append_array(_tags)
		shape = _tags
		row.resize(_next.size())
	var changed = 0
	var body = PackedInt64Array()
	var last = -1
	for i in _next.size():
		var delta = _next[i] - row[i]
		if delta:
			body.append(i - last)
			body.append(zigzag(delta))
			last = i
			changed += 1
	number(changed)
	for n in body:
		number(n)
	row = _next
	count += 1


static func zigzag(n):
	return n * 2 if n >= 0 else -n * 2 - 1


func number(n):
	while n > 127:
		data.append(n & 127 | 128)
		n >>= 7
	data.append(n)


func flatten(value):
	match typeof(value):
		TYPE_NIL:
			_tags.append(NIL)
		TYPE_BOOL:
			_tags.append(WHOLE)
			_next.append(int(value))
		TYPE_INT:
			_tags.append(WHOLE)
			_next.append(clampi(value, -LIMIT, LIMIT))
		TYPE_FLOAT:
			_tags.append(TIME)
			_next.append(clampi(roundi(value * RATE), -LIMIT, LIMIT) if is_finite(value) else 0)
		TYPE_VECTOR2:
			_tags.append(POINT)
			_next.append(clampi(roundi(value.x), -LIMIT, LIMIT))
			_next.append(clampi(roundi(value.y), -LIMIT, LIMIT))
		TYPE_STRING, TYPE_STRING_NAME:
			var text = String(value).left(255).to_utf8_buffer()
			_tags.append(TEXT)
			size(text.size())
			_tags.append_array(text)
		TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_BYTE_ARRAY:
			_tags.append(NUMBERS)
			size(value.size())
			for n in value:
				_next.append(n)
		TYPE_ARRAY:
			_tags.append(LIST)
			size(value.size())
			for item in value:
				flatten(item)
		TYPE_DICTIONARY:
			_tags.append(TABLE)
			size(value.size())
			for key in value:
				flatten(key)
				flatten(value[key])
		_:
			push_error("A recording cannot hold " + type_string(typeof(value)))
			_tags.append(NIL)


func size(n):
	_tags.append(n & 255)
	_tags.append(n >> 8 & 255)


# Read every frame of a packed sequence as [shape, numbers] pairs. Building the
# nested value waits until a frame is shown, so opening a round stays quick.
class Reader:
	var data
	var at = 0
	var frames = []
	var failed = false
	var _tags
	var _row
	var _tag = 0
	var _cell = 0


	func _init(packed, count):
		data = packed
		var tags = PackedByteArray()
		var row = PackedInt32Array()
		for n in count:
			if at >= data.size():
				failed = true
				return
			at += 1
			if data[at - 1]:
				var length = number()
				if failed or length > data.size() - at:
					failed = true
					return
				tags = data.slice(at, at + length)
				at += length
				var cells = measure(tags)
				if cells < 0:
					failed = true
					return
				row = row.duplicate()
				row.resize(cells)
			else:
				row = row.duplicate()
			var cell = -1
			for i in number():
				cell += number()
				var n2 = number()
				if failed or cell >= row.size():
					failed = true
					return
				row[cell] += n2 >> 1 if n2 & 1 == 0 else -(n2 + 1 >> 1)
			frames.append([tags, row])


	func number():
		var n = 0
		var shift = 0
		while true:
			if at >= data.size() or shift > 56:
				failed = true
				return 0
			var byte = data[at]
			at += 1
			n |= (byte & 127) << shift
			if byte < 128:
				return n
			shift += 7


	# Count the numbers a shape needs. A damaged shape gives -1.
	static func measure(tags):
		var cells = 0
		var i = 0
		while i < tags.size():
			var tag = tags[i]
			i += 1
			if tag in [WHOLE, TIME]:
				cells += 1
			elif tag == POINT:
				cells += 2
			elif tag in [LIST, TEXT, NUMBERS, TABLE]:
				if i + 1 >= tags.size():
					return -1
				var length = tags[i] | tags[i + 1] << 8
				i += 2
				if tag == TEXT:
					i += length
				elif tag == NUMBERS:
					cells += length
			elif tag != NIL:
				return -1
		return cells if i == tags.size() else -1


	func value(n):
		_tags = frames[n][0]
		_row = frames[n][1]
		_tag = 0
		_cell = 0
		return build()


	func length():
		_tag += 2
		return _tags[_tag - 2] | _tags[_tag - 1] << 8


	func build():
		if _tag >= _tags.size():
			return null
		_tag += 1
		match _tags[_tag - 1]:
			WHOLE:
				_cell += 1
				return _row[_cell - 1]
			TIME:
				_cell += 1
				return _row[_cell - 1] / RATE
			POINT:
				_cell += 2
				return Vector2(_row[_cell - 2], _row[_cell - 1])
			LIST:
				var list = []
				for i in length():
					list.append(build())
				return list
			TABLE:
				var table = {}
				for i in length():
					var key = build()
					table[key] = build()
				return table
			TEXT:
				var bytes = length()
				_tag += bytes
				return _tags.slice(_tag - bytes, _tag).get_string_from_utf8()
			NUMBERS:
				var amount = length()
				_cell += amount
				return _row.slice(_cell - amount, _cell)
		return null
