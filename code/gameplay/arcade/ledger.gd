extends RefCounted

const Delivery = preload("res://assets/arcade/delivery.gd")
const VERSION = 1
const LEVEL = "standard"
const NIGHT = "night/"
# A Guest may return from Solo until this process closes.
static var guest = {}
static var prefix = "user://arcade"
var profile
var path
var stale = false
var checkpoint = {}
var best = {}
var new_best = false
var uniform = false


func _init(slot):
	profile = slot
	path = "%s-%d.cfg" % [prefix, profile]
	var data = read(path)
	if data.is_empty():
		return
	if data.get("version") != VERSION or data.get("revision") != Delivery.REVISION or (
		data.get("level") != LEVEL or data.get("profile") != profile
		or not valid_checkpoint(data.get("checkpoint")) or not valid_records(data.get("best"))
	):
		stale = true
		return
	checkpoint = data.checkpoint
	best = data.best
	if checkpoint.get("hard", false) and not unlocked():
		stale = true
		checkpoint = {}
	uniform = unlocked() and data.get("uniform", false) == true


static func integer(n, low, high):
	return n is int and n >= low and n <= high


static func valid_checkpoint(c):
	if not c is Dictionary or c.is_empty():
		return c is Dictionary
	if not c.get("hard", false) is bool or not c.get("mixed", false) is bool:
		return false
	var budget = 1 if c.get("hard", false) else 2
	if not integer(c.get("stamps"), 1, Delivery.LENGTH - 1) or not integer(c.get("punches"), 0, budget):
		return false
	if not integer(c.get("first"), maxi(0, c.stamps + c.punches - budget), c.stamps):
		return false
	if c.punches < budget and c.first == c.stamps:
		return false
	if not integer(c.get("seed"), 0, 65535) or not integer(c.get("ticks"), 1, 2147483647):
		return false
	var offers = Delivery.generate(c.seed, c.get("mixed", false))
	var branch = c.get("route")
	var power = c.get("power", "")
	if branch not in Delivery.STOPS.yard.exits and not (branch == "" and c.stamps == 1):
		return false
	if power not in offers.train.exits and not (power == "" and c.stamps < 4):
		return false
	var upper = c.get("upper", "")
	if upper not in offers.crane.exits and not (upper == "" and c.stamps < 6):
		return false
	if not c.get("zip_loss", false) is bool or (c.stamps < 3 and c.get("zip_loss", false)):
		return false
	return c.stamps < 3 or c.has("zip_loss")


static func valid_records(records):
	if not records is Dictionary:
		return false
	for key in records:
		# Each run length has its own record keys.
		if not key is String:
			return false
		var parts = key.trim_prefix(NIGHT).split("/")
		if key.begins_with(NIGHT) and parts.size() != 3:
			return false
		if parts.size() > 3 or parts[0] not in Delivery.STOPS.yard.exits:
			return false
		if parts.size() >= 2 and parts[1] not in Delivery.LINES[1]:
			return false
		if parts.size() == 3 and parts[2] not in Delivery.LINES[2]:
			return false
		var b = records[key]
		if not b is Dictionary or not integer(b.get("score"), 3000, [0, 4750, 7250, 11000][parts.size()]) or (
			not integer(b.get("ticks"), 1, 2147483647) or not integer(b.get("seed"), 0, 65535)
			or b.get("rank") not in ["S", "A", "B", "C"]
		):
			return false
	return true


func unlocked():
	for key in best:
		if not key.begins_with(NIGHT) and key.count("/") == 2:
			return true
	return false


static func better(a, b):
	if a.score != b.score:
		return a.score > b.score
	if a.rank != b.rank:
		return "SABC".find(a.rank) < "SABC".find(b.rank)
	if a.ticks != b.ticks:
		return a.ticks < b.ticks
	return false


func leaders(hard):
	var rows = []
	for key in best:
		var route = key.trim_prefix(NIGHT)
		if route.count("/") == 2 and hard == key.begins_with(NIGHT):
			rows.append(best[key].merged({route = route}, true))
	rows.sort_custom(better)
	return rows


func toggle_uniform():
	if not unlocked():
		return false
	uniform = not uniform
	if write(checkpoint, best):
		return true
	uniform = not uniform
	return false


func read(file):
	if profile < 0:
		return guest.duplicate(true)
	if not FileAccess.file_exists(file):
		return {}
	var cfg = ConfigFile.new()
	if cfg.load(file) == OK:
		var data = cfg.get_value("arcade", "data", null)
		if data is Dictionary and not data.is_empty():
			return data
	return {"invalid": true}


# Replace the last good file only after reading back a complete write. Keep
# unknown revisions intact even if the player later saves a fresh ticket.
func write(next, records):
	var data = {version = VERSION, revision = Delivery.REVISION, level = LEVEL,
		profile = profile, checkpoint = next, best = records, uniform = uniform}
	if profile < 0:
		guest = data.duplicate(true)
		return true
	var tmp = path + ".tmp"
	var cfg = ConfigFile.new()
	cfg.set_value("arcade", "data", data)
	if cfg.save(tmp) != OK or read(tmp) != data:
		return false
	if stale:
		var backup = path + ".old"
		var n = 0
		while FileAccess.file_exists(backup):
			n += 1
			backup = path + ".old%d" % n
		if DirAccess.copy_absolute(path, backup) != OK:
			return false
	if DirAccess.rename_absolute(tmp, path) != OK:
		return false
	stale = false
	return true


func save(next):
	if not valid_checkpoint(next) or (next.get("hard", false) and not unlocked()):
		return false
	if not write(next, best):
		return false
	checkpoint = next
	return true


func record(route, score, ticks, seed, rank):
	var previous = best.get(route)
	new_best = false
	var entry = {score = score, ticks = ticks, seed = seed, rank = rank}
	if previous and not better(entry, previous):
		return true
	var records = best.duplicate()
	records[route] = entry
	if not write({}, records):
		return false
	new_best = true
	best = records
	return true
