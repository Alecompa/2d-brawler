extends RefCounted

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
# Each setup specifies an opening position and the actual held weapon.
const SEATS = {
	"single-deck": [[510, C.TUNA], [875, 0]],
	"passive-steal": [[442, C.MAGNET], [748, 0]],
	"passive-bomb": [[532, C.MAGNET], [630, C.BAT], [280, 2]],
	"fish-return": [[410, C.TUNA], [705, C.BAT]],
	"bubble-return": [[390, C.BUBBLE], [780, C.BAT]],
	"shell-scatter": [[350, C.BUBBLE], [640, 0], [900, 3]],
	"field-theft": [[475, C.GRAVITY], [898, 0], [276, C.MAGNET]],
	"guard-return": [[380, C.BOOMERANG], [805, C.LID]]
}
const TICKS = {
	"single-deck": 307,
	"passive-steal": 244,
	"passive-bomb": 307,
	"fish-return": 307,
	"bubble-return": 230,
	"shell-scatter": 230,
	"field-theft": 232,
	"guard-return": 239
}


static func view(name):
	if name == "single-deck":
		return Rect2i(74, 17, 177, 85)
	if name == "guard-return":
		return Rect2i(74, 17, 174, 74)
	return Rect2i(50, 84, 220, 82)


static func stage(s, name):
	s.combat.preview = true
	s.party.rules["Arena toys"] = false
	s.party.rules["Ghost cats"] = false
	s.party.skins = [0, 2, 1, 3]
	var map = 3 if name == "single-deck" else Sim.Arenas.SHRINE if name == "guard-return" else 4
	var seats = SEATS[name]
	s.start(seats.size(), 73, map)
	s.shot_serial = 0
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	s.scenery.broken = 65535
	for p in s.players:
		p.gun = seats[p.id][1]
		p.ammo = Sim.LOAD[p.gun]
		p.pos = Vector2(
			seats[p.id][0], 310 if map == 3 else 224 if map == Sim.Arenas.SHRINE else 620
		)
		p.last_pos = p.pos
		p.face = (
			-1
			if (
				p.id == 1
				or (p.id == 0 and name == "passive-steal")
				or (p.id == 2 and name == "shell-scatter")
			)
			else 1
		)
		p.aim = Vector2(p.face, 0)
	seed(72)


static func controls(name, t):
	var a = 0
	var b = 0
	var c = 0
	match name:
		"single-deck":
			if t == 32:
				a = Sim.FIRE
		"passive-steal":
			if t >= 20 and t < 80:
				b = Sim.LEFT
			if t == 159:
				a = Sim.RIGHT | Sim.FIRE
		"passive-bomb":
			if t >= 48 and t < 94:
				b = Sim.RIGHT
			if t == 86:
				c = Sim.FIRE
		"fish-return":
			if t == 24:
				a = Sim.FIRE
			if t == 95:
				b = Sim.FIRE
			if t >= 206 and t < 241:
				b = Sim.JUMP
		"bubble-return":
			if t == 22:
				a = Sim.FIRE
			if t == 68:
				b = Sim.FIRE
		"shell-scatter":
			if t == 32:
				a = Sim.FIRE
			if t == 76:
				c = Sim.FIRE
		"field-theft":
			if t >= 18 and t < 119:
				a = Sim.FIRE
			if t == 24:
				b = Sim.FIRE
			if t >= 70 and t < 101:
				c = Sim.RIGHT
		"guard-return":
			if t == 36:
				a = Sim.FIRE
			if t == 137:
				b = Sim.GRAB
			if t == 159:
				b = Sim.FIRE
	return [a, b, c] if SEATS[name].size() == 3 else [a, b]


static func expected(s, name, seen):
	match name:
		"single-deck":
			return s.winner == 0 and "shock0" in seen and "jump0" not in seen
		"passive-steal":
			return s.winner == 0 and seen.count("snatch0") == 1 and "fire0" in seen
		"passive-bomb":
			return (
				"snatch0" not in seen
				and seen.count("magnet0") == 1
				and not s.players[0].alive
				and s.players[1].gun == C.BAT
			)
		"fish-return":
			return "sizzle0" in seen and "sizzle1" in seen and "shock1" in seen and s.winner == 1
		"bubble-return":
			return "bonk1" in seen and "trap0" in seen
		"shell-scatter":
			return "trap1" in seen and "blop1" in seen and "fire2" in seen and s.players[1].alive
		"field-theft":
			return (
				"snatch2" in seen
				and "well0" in seen
				and "burst0" not in seen
				and not s.players[0].alive
			)
		"guard-return":
			return "block1" in seen and "blade1" in seen and s.winner == 1
	return false
