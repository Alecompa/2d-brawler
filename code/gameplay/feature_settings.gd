extends RefCounted

# Movement and combat share ordered slider definitions and feature switches.
var values = {}
var disabled = []
var row_names
var _rows


func _init(definitions):
	_rows = definitions
	row_names = definitions.keys()
	reset()


func reset():
	disabled.clear()
	for name in row_names:
		values[name] = _rows[name][0]


func enabled(feature):
	return not disabled.has(feature)


func toggle(feature):
	if enabled(feature):
		disabled.append(feature)
	else:
		disabled.erase(feature)
