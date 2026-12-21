extends RefCounted

# Version 1 uses the game's stable competitive map, weapon and glitch IDs.
# The lobby and profile objects never go to disk.
const MODES = ["hot-potato", "losers-pick", "teams"]
const NAMES = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -"
const LIMIT = 12
const COUNT = 3
const VERSION = 1
var prefix = "user://party-"


static func allowed(g):
	return g.mode == "lobby" and not g.roster.title and g.net.role != "client" and g.roster.home.playable()


static func rules_for(mode):
	var keys = ["Arena toys", "Ghost cats"]
	if mode != MODES[0]:
		keys += ["Overcharge", "Ghost nudges"]
	return keys


static func capture_rules(s, mode):
	var data = {"mode": mode, "target": s.tune.Wins, "fixed": s.party.fixed_rounds, "rules": {}}
	for key in rules_for(mode):
		data.rules[key] = s.party.rules[key]
	if mode != MODES[0]:
		data.expanded = s.combat.preview
		data.starter = s.starter
		var count = s.GUNS.size() if mode == "versus" else s.combat.gun_count()
		data.weapons = range(count).filter(func(i): return s.combat.enabled(s.GUNS[i]))
	if mode in [MODES[1], "versus"]:
		data.cards = s.party.pool.duplicate()
		data.classic_only = data.cards.is_empty()
	return data


static func capture(g, title):
	var mode = MODES[g.roster.home.game_type]
	var data = capture_rules(g.sim, mode)
	data.version = VERSION
	data.name = title
	data.arenas = g.roster.rotation.duplicate()
	if mode == MODES[2]:
		data.sides = g.roster.lineup.sides.duplicate()
		data.friendly = g.roster.lineup.friendly
	return data


static func valid_name(title):
	if not title is String or title.length() > LIMIT or title.strip_edges().is_empty():
		return false
	for ch in title:
		if ch not in NAMES:
			return false
	return true


static func integer(n, low, high):
	return (n is int or n is float) and n >= low and n <= high and int(n) == n


static func ids(items, low, end):
	var resolved = []
	for n in items:
		if integer(n, low, end - 1) and int(n) not in resolved:
			resolved.append(int(n))
	return resolved


# Resolve once for both the preview and Apply. Unknown IDs can disappear
# independently, but a malformed rule or an unsupported version blocks Apply.
static func resolve(g, data):
	if not data is Dictionary or not integer(data.get("version"), VERSION, VERSION):
		return {}
	if not valid_name(data.get("name")) or data.get("mode") not in MODES:
		return {}
	if not integer(data.get("target"), 1, 15) or not data.get("fixed") is bool:
		return {}
	if not data.get("arenas") is Array or not data.get("rules") is Dictionary:
		return {}
	for key in rules_for(data.mode):
		if not data.rules.get(key) is bool:
			return {}
	var s = g.sim
	data.target = int(data.target)
	data.arenas = ids(data.arenas, 0, s.TRAINING)
	if data.mode != MODES[0]:
		if not data.get("expanded") is bool or not data.get("weapons") is Array:
			return {}
		var count = s.GUNS.size() if data.expanded else s.Combat.BOOMERANG
		var weapons = ids(data.weapons, 0, count)
		# Four core weapons are always available, even with every switch off.
		data.weapons = range(count).filter(func(i): return weapons.is_empty() or i < s.Combat.DOUBLE or i in weapons)
		var kit = data.get("starter")
		data.starter = int(kit) if integer(kit, 0, count - 1) and int(kit) in data.weapons else -1
	if data.mode == MODES[1]:
		if not data.get("cards") is Array or not data.get("classic_only") is bool:
			return {}
		data.cards = [] if data.classic_only else ids(data.cards, 1, s.party.MODES.size())
		if data.cards.is_empty() and not data.classic_only:
			data.cards = range(1, s.party.MODES.size())
	if data.mode == MODES[2]:
		if not data.get("friendly") is bool or not data.get("sides") is Array:
			return {}
		if data.sides.size() != 4 or not data.sides.all(func(n): return integer(n, 0, 1)):
			return {}
		data.sides = data.sides.map(func(n): return int(n))
		if data.sides not in g.roster.lineup.PAIRS:
			return {}
	return data


func path(slot):
	return prefix + str(slot + 1) + ".json"


# null is vacant. An unreadable slot still needs explicit overwrite.
func read_slot(g, slot):
	if not allowed(g) or slot < 0 or slot >= COUNT or not FileAccess.file_exists(path(slot)):
		return null
	var file = FileAccess.open(path(slot), FileAccess.READ)
	if not file or file.get_length() > 16384:
		return {}
	var json = JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return {}
	return resolve(g, json.data)


func save_slot(g, slot, title, overwrite):
	if not allowed(g) or slot < 0 or slot >= COUNT or not valid_name(title):
		return false
	var dest = ProjectSettings.globalize_path(path(slot))
	if FileAccess.file_exists(dest) and not overwrite:
		return false
	var tmp = dest + ".tmp"
	var file = FileAccess.open(tmp, FileAccess.WRITE)
	if not file:
		return false
	var ok = file.store_string(JSON.stringify(capture(g, title.strip_edges())))
	file.flush()
	ok = ok and file.get_error() == OK
	file.close()
	if ok and DirAccess.rename_absolute(tmp, dest) == OK:
		return true
	DirAccess.remove_absolute(tmp)
	return false


static func apply(g, data):
	if not allowed(g) or not data:
		return false
	var s = g.sim
	g.roster.home.game_type = MODES.find(data.mode)
	g.roster.rotation = data.arenas.duplicate()
	apply_rules(s, data)
	if data.mode == MODES[2]:
		g.roster.lineup.sides = data.sides.duplicate()
		g.roster.lineup.friendly = data.friendly
	g.roster.focus = false
	g.roster.action = 0
	g.roster.hover = -1
	return true


static func apply_rules(s, data):
	for key in rules_for(data.mode):
		s.party.rules[key] = data.rules[key]
	s.tune.Wins = data.target
	s.party.fixed_rounds = data.fixed
	if data.mode != MODES[0]:
		s.combat.preview = data.expanded
		var count = s.GUNS.size() if data.mode == "versus" else s.combat.gun_count()
		for i in range(s.Combat.DOUBLE, count):
			if s.combat.enabled(s.GUNS[i]) != (i in data.weapons):
				s.toggle_combat(s.GUNS[i])
		s.starter = data.starter
		if not s.combat.available(s.lab_weapon):
			s.lab_weapon = 0
	if data.mode in [MODES[1], "versus"]:
		s.party.pool = data.cards.duplicate()
