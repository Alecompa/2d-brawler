extends RefCounted

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
var survival = false
const Recording = preload("res://code/gameplay/challenges/recording.gd")
var room = Recording.Room
const FORMAT = 1
# Bump when rules or physics change the meaning of recorded inputs.
const SIM_REVISION = 1
const TOP = 5
var boards = {}
var board_unsaved = {}
var folder = "user://solo"
var cache = {}
var unsaved = {}


# Each generation has a separate name. Old courses stay archived in place.
func _init(definition = Recording.Room):
	room = definition
	survival = Attempt.Routes.kind(room) == Attempt.Precision.Ballet


func identity(profile):
	return "v%d-%s-r%d-s%d-%d-p%d" % [
		FORMAT, room.ID, room.REVISION, SIM_REVISION, room.SEED, profile
	]


func path(profile):
	return ProjectSettings.globalize_path(folder.path_join(identity(profile) + ".run"))


func lookup(profile):
	if not cache.has(profile):
		var record = {}
		if profile >= 0:
			record = read_run(path(profile), profile)
			if record.is_empty():
				record = read_run(path(profile) + ".bak", profile)
		cache[profile] = record
	return cache[profile]


func playable(profile):
	var record = lookup(profile)
	return not record.is_empty() and not record.track.is_empty()


func best(profile):
	return lookup(profile).get("ticks", 0)


func label_for(profile):
	if unsaved.has(profile):
		return "Not saved"
	return "Session best" if profile < 0 else "Personal best"


# The result and splits have their own checksum so losing the visual track
# never erases a good time. No object deserialization or unbounded reads.
func read_run(file, profile):
	if not FileAccess.file_exists(file):
		return {}
	var src = FileAccess.open(file, FileAccess.READ)
	if not src or src.get_length() > room.LIMIT * Recording.STRIDE + 512:
		return {}
	var header = (identity(profile) + ":Clear").to_ascii_buffer()
	if src.get_buffer(header.size()) != header:
		return {}
	var size = (room.SPLITS.size()) * 2
	if src.get_length() - src.get_position() < size + 4:
		return {}
	var times = src.get_buffer(size)
	if src.get_32() != hash(times):
		return {}
	var splits = []
	var last = 0
	for i in range(0, size, 2):
		var tick = times.decode_u16(i)
		if survival:
			# Shorter clears pad unused bars with zero. Only the last
			# recorded bar can be partial.
			if not tick and last >= room.TARGETS.back():
				continue
			if i != splits.size() * 2 or last != splits.size() * room.BAR or tick > last + room.BAR:
				return {}
		# Two blaster shots can eliminate different rivals on the same tick.
		var tied = tick == last and last > 0 and Attempt.Routes.kind(room) == Attempt.Rivals.Nine
		if tick < last or (tick == last and not tied) or tick > room.LIMIT:
			return {}
		splits.append(tick)
		last = tick
	if survival and last < room.TARGETS.back():
		return {}
	var result = {ticks = last, splits = splits, track = PackedByteArray()}
	var bytes = last * Recording.STRIDE
	if src.get_length() - src.get_position() == bytes + 4:
		var checksum = src.get_32()
		var track = src.get_buffer(bytes)
		if hash(track) == checksum and Recording.valid(track, last, room):
			result.track = track
	return result


func write_run(profile, record):
	var file = path(profile)
	if DirAccess.make_dir_recursive_absolute(file.get_base_dir()) != OK:
		return false
	var tmp = file + ".tmp"
	var dst = FileAccess.open(tmp, FileAccess.WRITE)
	if not dst:
		return false
	var times = PackedByteArray()
	times.resize(room.SPLITS.size() * 2)
	for i in record.splits.size():
		times.encode_u16(i * 2, record.splits[i])
	dst.store_buffer((identity(profile) + ":Clear").to_ascii_buffer())
	dst.store_buffer(times)
	dst.store_32(hash(times))
	dst.store_32(hash(record.track))
	dst.store_buffer(record.track)
	dst.close()
	if read_run(tmp, profile) != record:
		return false
	if not read_run(file, profile).is_empty():
		if DirAccess.copy_absolute(file, file + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(tmp, file) == OK


# Store only ranked ticks in a sidecar. A slower clear never rewrites the
# best's recording, and a legacy .run is sufficient to seed the board.
func times(profile):
	if not boards.has(profile):
		var first = best(profile)
		var ranks = [first] if first else []
		if first and profile >= 0:
			for tick in read_times(profile, path(profile) + ".times"):
				if Attempt.better(first, tick, room) and ranks.size() < TOP:
					ranks.append(tick)
		boards[profile] = ranks
	return boards[profile]


func read_times(profile, file):
	if not FileAccess.file_exists(file):
		return []
	var src = FileAccess.open(file, FileAccess.READ)
	var header = (identity(profile) + ":Times").to_ascii_buffer()
	if not src or src.get_buffer(header.size()) != header:
		return []
	var size = src.get_length() - src.get_position() - 4
	if size < 2 or size > TOP * 2 or size % 2:
		return []
	var data = src.get_buffer(size)
	if src.get_32() != hash(data):
		return []
	var ranks = []
	for at in range(0, size, 2):
		var tick = data.decode_u16(at)
		var minimum = room.TARGETS.back() if survival else room.SPLITS.size()
		if tick < minimum or tick > room.LIMIT or (ranks and not Attempt.better(ranks.back(), tick, room)):
			return []
		ranks.append(tick)
	return ranks


func write_times(profile, ranks):
	var file = path(profile) + ".times"
	var tmp = file + ".tmp"
	var dst = FileAccess.open(tmp, FileAccess.WRITE)
	if not dst:
		return false
	var data = PackedByteArray()
	data.resize(2 * ranks.size())
	for i in ranks.size():
		data.encode_u16(i * 2, ranks[i])
	dst.store_buffer((identity(profile) + ":Times").to_ascii_buffer())
	dst.store_buffer(data)
	dst.store_32(hash(data))
	dst.close()
	return read_times(profile, tmp) == ranks and DirAccess.rename_absolute(tmp, file) == OK


func submit(profile, run):
	if run.room != room or run.verdict != "Clear" or run.practice:
		return
	var ranks = times(profile)
	if run.ticks in ranks or (ranks.size() == TOP and Attempt.better(ranks.back(), run.ticks, room)):
		return
	var count = ceili(float(run.ticks) / room.BAR) if survival else room.SPLITS.size()
	if survival and run.ticks < room.TARGETS.back():
		return
	if run.crossings.size() != count or run.crossings.back() != run.ticks:
		return
	if not Recording.valid(run.recording.data, run.ticks, room):
		return
	ranks.insert(ranks.bsearch_custom(run.ticks, func(a, b): return Attempt.better(a, b, room)), run.ticks)
	if ranks.size() > TOP:
		ranks.pop_back()
	if ranks[0] == run.ticks:
		save_best(profile, run)
	if profile >= 0 and ranks.size() > 1:
		if not unsaved.has(profile) and write_times(profile, ranks):
			board_unsaved.erase(profile)
		else:
			board_unsaved[profile] = true


func save_best(profile, run):
	var record = {
		ticks = run.ticks, splits = run.crossings.duplicate(), track = run.recording.data
	}
	cache[profile] = record
	if profile >= 0:
		if write_run(profile, record):
			unsaved.erase(profile)
		else:
			unsaved[profile] = true
