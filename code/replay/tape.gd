extends RefCounted

# Records what every cat did, not a video: positions 60 times a second, the ten
# buttons of every seat on every tick, and the moments that make a sound. A file
# holds one match. Each round is written as soon as it ends, so a crash loses
# only the round in progress. Files are numbered to make them easy to name:
# "recording 12, round 3, 0:14".
const Codec = preload("res://code/replay/codec.gd")
const Wire = preload("res://code/network/snapshot.gd")
const MAGIC = 0x45535546  # "FUSE"
const FORMAT = 1
enum { HEAD, ROUND, NOTE }
const STRIDE = 2  # Simulation ticks between two stored positions.
const LONGEST = 120 * 120  # A round longer than two minutes continues in a new part.
const KEEP = 60
const AIMS = ["aim", "swing_dir"]
const VIEWS = ["play", "result"]
# What the viewer needs from a round. A file without it comes from an old build.
const NEEDED = [
	"round", "map", "seats", "keys", "events", "fields", "frames", "count", "ticks", "stride", "tune",
	"movement", "combat", "colors", "duel"
]

var folder = "user://replays"
var file = ""
var number = 0
var part = null
var codec
var ticks = 0
var held = []
var pending = []
var elapsed = 0.0
var rounds = 0


func enabled():
	return folder != ""


# A new match or lab session gets its own file. It appears on disk with the
# first finished round.
func begin():
	cut()
	file = ""
	number = 0
	rounds = 0


func hear(event):
	if enabled():
		pending.append(event.duplicate())


func step(g):
	if not enabled():
		return
	var s = g.sim
	if g.mode not in VIEWS or g.arcade or g.paused:
		pending.clear()
		if g.mode not in VIEWS or g.arcade:
			cut()
		return
	if (
		part == null or part.round != s.round_no or part.map != s.map
		or s.elapsed < elapsed - 0.05 or ticks >= LONGEST or part.seats.size() != s.players.size()
	):
		cut()
		open(g)
	elapsed = s.elapsed
	for i in part.seats.size():
		var bits = g.bits[i]
		if held[i] != bits:
			held[i] = bits
			part.keys[i].append(ticks)
			part.keys[i].append(bits)
	for event in pending:
		part.events.append([ticks, event])
	pending.clear()
	if ticks % STRIDE == 0:
		codec.add(frame(g))
	ticks += 1


static func rows(list, fields):
	var out = []
	for item in list:
		var line = []
		for key in fields:
			var v = item[key]
			line.append(v * 100 if key in AIMS else v)
		out.append(line)
	return out


static func frame(g):
	var s = g.sim
	var items = []
	for item in s.loot:
		items.append([
			item.pos, item.gun, item.wait, item.get("ledge", -2 if item.fixed else -1),
			item.get("gold", false), item.ammo
		])
	var shots = []
	for shot in s.shots:
		shots.append([
			shot.uid, shot.pos, shot.v, shot.gun, shot.owner, shot.thrown, shot.life,
			shot.banks, shot.get("target", shot.pos), shot.get("field", -1)
		])
	return [
		g.camera.offset * 16, roundi(g.camera.zoom * 1000), g.clock_time, s.elapsed,
		VIEWS.find(g.mode), s.winner, s.slow, s.party.toy_ready, s.party.glitch,
		s.scenery.broken, s.scores, s.potato.snapshot(), s.dojo.snapshot(),
		s.machines.snapshot(), rows(s.players, Wire.PLAYER_FIELDS), items, shots, s.fuse
	]


func open(g):
	var s = g.sim
	codec = Codec.new()
	ticks = 0
	pending.clear()
	held.clear()
	var seats = []
	var keys = []
	for i in s.players.size():
		seats.append("B" if i >= g.devices.size() or g.devices[i] == g.BOT else "P")
		held.append(-1)
		keys.append(PackedInt32Array())
	part = {
		round = s.round_no,
		map = s.map,
		game = g.series.games + 1,
		seats = seats,
		levels = s.party.bot_levels.map(func(n): return g.bindings.bot_level if n < 0 else n),
		keys = keys,
		events = [],
		fields = Wire.PLAYER_FIELDS,
		tune = s.tune.duplicate(),
		movement = s.movement.values.duplicate(),
		movement_off = s.movement.disabled.duplicate(),
		combat = s.combat.values.duplicate(),
		combat_off = s.combat.disabled.duplicate(),
		expanded = s.combat.preview,
		duel = [s.duel.active, s.duel.values.duplicate(), s.duel.disabled.duplicate()],
		rules = s.party.rules.duplicate(),
		teams = s.teams.snapshot() if s.teams.active else [],
		lab = s.dojo.active,
		practice = s.practice,
		skins = s.party.skins.duplicate(),
		colors = s.party.colors.duplicate(),
		looks = g.collection.looks.map(func(parts): return Array(parts)),
		role = g.net.role
	}


static func clock(tick):
	return "%d:%04.1f" % [tick / 7200, fmod(tick / Codec.RATE, 60.0)]


func cut():
	if part == null:
		return
	var done = part
	part = null
	elapsed = 0.0
	if ticks < 30:
		return
	done.ticks = ticks
	done.stride = STRIDE
	done.count = codec.count
	done.frames = codec.data
	codec = null
	write(done)


func write(done):
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var out
	if file == "":
		if not number:
			number = latest(folder) + 1
		var now = Time.get_datetime_string_from_system().replace("T", "_").replace(":", "-")
		file = "%s/%04d_%s.fuse" % [folder, number, now]
		out = FileAccess.open(file, FileAccess.WRITE)
		if out == null:
			push_warning("Could not save the recording")
			return
		out.store_32(MAGIC)
		out.store_16(FORMAT)
		chunk(out, HEAD, {
			time = Time.get_datetime_dict_from_system(),
			unix = int(Time.get_unix_time_from_system()),
			engine = Engine.get_version_info().string,
			protocol = Wire.VERSION
		}, 0, 0)
	else:
		out = FileAccess.open(file, FileAccess.READ_WRITE)
		if out == null:
			push_warning("Could not save the recording")
			return
		out.seek_end()
	chunk(out, ROUND, done, done.ticks, 0)
	out.close()
	rounds += 1
	prune()


# The plain numbers in front of each part let the list show a file's length and
# marks without unpacking it.
static func chunk(out, kind, value, length, marks):
	var raw = var_to_bytes(value)
	var packed = raw.compress(FileAccess.COMPRESSION_ZSTD)
	out.store_8(kind)
	out.store_32(length)
	out.store_16(marks)
	out.store_32(raw.size())
	out.store_32(packed.size())
	out.store_buffer(packed)


# Keep the newest recordings. One with a mark was pointed out by a player, so it
# stays until the player removes it.
func prune():
	var names = list(folder)
	for i in range(KEEP, names.size()):
		var info = scan(names[i])
		if info != null and info.marks == 0:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(names[i]))


static func list(place):
	var names = []
	if place == "" or not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(place)):
		return names
	for name in DirAccess.get_files_at(place):
		if name.get_extension() == "fuse":
			names.append(place + "/" + name)
	names.sort()
	names.reverse()
	return names


static func number_of(path):
	return path.get_file().get_slice("_", 0).to_int()


# A path, "latest" or the number of a recording.
static func find(word, place):
	if word.get_extension() == "fuse":
		return word
	for name in list(place):
		if word == "latest" or (word.is_valid_int() and number_of(name) == word.to_int()):
			return name
	return ""


static func latest(place):
	var top = 0
	for name in list(place):
		top = maxi(top, number_of(name))
	return top


# A viewer points at a moment. The mark goes to the end of the file, so the
# recorded rounds are never written again. Returns its number, or 0.
static func note(path, index, tick):
	var info = scan(path)
	var out = FileAccess.open(path, FileAccess.READ_WRITE) if info != null else null
	if out == null:
		return 0
	if info.end < out.get_length():
		out.resize(info.end)  # Half a round, from a game that closed too soon.
	out.seek(info.end)
	chunk(out, NOTE, {part = index, tick = tick}, tick, 1)
	out.close()
	return info.marks + 1


# Walk over the parts. With "unpack" the rounds are read too, and "spots" lists
# the marks in the order in which they were made.
static func scan(path, unpack = false):
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() < 6 or f.get_32() != MAGIC or f.get_16() != FORMAT:
		return null
	var info = {path = path, number = number_of(path), rounds = 0, ticks = 0, marks = 0, head = {}, parts = [], spots = [], end = 6}
	while f.get_position() + 15 <= f.get_length():
		var kind = f.get_8()
		var length = f.get_32()
		var marks = f.get_16()
		var raw = f.get_32()
		var size = f.get_32()
		if size > f.get_length() - f.get_position() or raw > 1 << 27:
			break  # The game closed while it was writing this part.
		if kind == ROUND:
			info.rounds += 1
			info.ticks += length
		info.marks += marks
		if kind == HEAD or unpack:
			var value = bytes_to_var(f.get_buffer(size).decompress(raw, FileAccess.COMPRESSION_ZSTD))
			if not value is Dictionary:
				break
			if kind == HEAD:
				info.head = value
			elif kind == ROUND:
				if not value.has_all(NEEDED):
					break
				for at in value.get("marks", []):
					info.spots.append({part = info.parts.size(), tick = at})
				info.parts.append(value)
			elif kind == NOTE and value.has_all(["part", "tick"]):
				info.spots.append(value)
		else:
			f.seek(f.get_position() + size)
		info.end = f.get_position()
	return info


# The buttons a seat holds at one tick.
static func bits_at(done, seat, tick):
	var keys = done.keys[seat]
	var low = 0
	var high = keys.size() / 2
	while low < high:
		var middle = (low + high) / 2
		if keys[middle * 2] <= tick:
			low = middle + 1
		else:
			high = middle
	return keys[low * 2 - 1] if low else 0
