extends RefCounted

const Recording = preload("res://code/gameplay/challenges/recording.gd")
const Room = Recording.Room
const FORMAT = 1
# Bump when rules or physics change the meaning of recorded inputs.
const SIM_REVISION = 1
var folder = "user://solo"
var cache = {}
var unsaved = {}


# Each generation has a separate name. Old courses stay archived in place.
func identity(profile):
	return "v%d-%s-r%d-s%d-%d-p%d" % [
		FORMAT, Room.ID, Room.REVISION, SIM_REVISION, Room.SEED, profile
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
	if not src or src.get_length() > Room.LIMIT * Recording.STRIDE + 512:
		return {}
	var header = (identity(profile) + ":Clear").to_ascii_buffer()
	if src.get_buffer(header.size()) != header:
		return {}
	var size = (Room.GATES.size() + 1) * 2
	if src.get_length() - src.get_position() < size + 4:
		return {}
	var times = src.get_buffer(size)
	if src.get_32() != hash(times):
		return {}
	var splits = []
	var last = 0
	for i in range(0, size, 2):
		var tick = times.decode_u16(i)
		if tick <= last or tick > Room.LIMIT:
			return {}
		splits.append(tick)
		last = tick
	var result = {ticks = last, splits = splits, track = PackedByteArray()}
	var bytes = last * Recording.STRIDE
	if src.get_length() - src.get_position() == bytes + 4:
		var checksum = src.get_32()
		var track = src.get_buffer(bytes)
		if hash(track) == checksum and Recording.valid(track, last):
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
	times.resize(record.splits.size() * 2)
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


func submit(profile, run):
	if run.verdict != "Clear" or run.practice:
		return
	var prior = best(profile)
	if prior and run.ticks >= prior:
		return
	if run.crossings.size() != Room.GATES.size() + 1 or run.crossings.back() != run.ticks:
		return
	if not Recording.valid(run.recording.data, run.ticks):
		return
	var record = {
		ticks = run.ticks, splits = run.crossings.duplicate(), track = run.recording.data
	}
	cache[profile] = record
	if profile >= 0:
		if write_run(profile, record):
			unsaved.erase(profile)
		else:
			unsaved[profile] = true
