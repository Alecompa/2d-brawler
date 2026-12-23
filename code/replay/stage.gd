extends "res://code/ui/replay_view.gd"

# The recorded match as the world renderer sees it. Sparks and sounds start
# again from the recorded moments, so they do not have to be stored.
const Pixels = preload("res://code/rendering/pixels.gd")
const Tape = preload("res://code/replay/tape.gd")
const PINK = Pixels.PINK
const GOLD = Pixels.GOLD
const MILK = Pixels.MILK
const MINT = Pixels.MINT
var COLORS = Pixels.PALETTE.slice(0, 4)
var part = null
var reader = null
var bindings = {impacts = false, rumble = false}


func open(g, next):
	part = next
	reader = Tape.Codec.Reader.new(part.frames, part.count)
	COLORS = part.colors.slice(0, 4).map(func(i): return Pixels.PALETTE[i])
	sim.dojo.active = false
	sim.map = -1
	if part.lab:
		sim.dojo.active = true
		sim.map = part.map
		sim.dojo.reset(true)
		sim.machines.reset(sim)
		sim.scenery.reset(sim)
	sparks = []
	rings = []
	return not reader.failed and not reader.frames.is_empty()


static func dictionaries(rows, fields):
	var out = []
	for line in rows:
		var p = {last_pos = Vector2.ZERO, struck = 0}
		for i in fields.size():
			p[fields[i]] = line[i] * 0.01 if fields[i] in Tape.AIMS else line[i]
		p.last_pos = p.pos
		out.append(p)
	return out


# Rebuild one stored moment in the shape the highlight view already draws.
func show_frame(g, n):
	var row = reader.value(clampi(n, 0, reader.frames.size() - 1))
	var loot = []
	for item in row[15]:
		loot.append({
			pos = item[0], gun = item[1], wait = item[2], ledge = item[3], gold = item[4] != 0,
			ammo = item[5], fixed = item[3] != -1
		})
	var shots = []
	for line in row[16]:
		var shot = {
			uid = line[0], pos = line[1], last_pos = line[1], v = line[2], gun = line[3],
			owner = line[4], thrown = line[5] != 0, life = line[6], banks = line[7], target = line[8]
		}
		if line[9] >= 0:
			shot.field = line[9]
		shots.append(shot)
	var players = dictionaries(row[14], part.fields)
	for p in players:
		for key in ["alive", "ground", "spent", "clinging", "diving", "pulling", "perfect", "crouch", "strafe", "limp"]:
			p[key] = p[key] != 0
	mode = Tape.VIEWS[row[4]]
	sim.winner = row[5]
	sim.slow = row[6]
	sim.scores = row[10]
	sim.tune = part.tune
	sim.duel.active = part.duel[0]
	sim.duel.values = part.duel[1]
	sim.duel.disabled = part.duel[2]
	sim.fuse = row[17]
	load_frame(g, {
		map = part.map,
		bots = bot_mask(),
		potato = row[11],
		teams = part.teams,
		glitch = row[8],
		looks = part.looks,
		skins = part.skins,
		clock = row[2],
		elapsed = row[3],
		combat_values = part.combat,
		preview = part.expanded,
		movement_values = part.movement,
		movement_disabled = part.movement_off,
		players = players,
		shots = shots,
		loot = loot,
		lifts = [],
		machines = row[13],
		broken = row[9],
		toy = row[7] != 0,
		sparks = sparks,
		rings = rings,
		zoom = row[1] * 0.001,
		origin = row[0] / 16.0
	}, Vector2.ZERO, 0)
	sim.tune = part.tune
	if part.lab:
		sim.dojo.restore(row[12], sim.machines.time)


func bot_mask():
	var mask = 0
	for i in part.seats.size():
		if part.seats[i] == "B":
			mask |= 1 << i
	return mask
