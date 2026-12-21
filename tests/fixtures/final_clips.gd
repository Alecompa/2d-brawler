extends RefCounted

const Sim = preload("res://code/gameplay/match.gd")
const Tricks = preload("res://tests/fixtures/trick_clips.gd")
const TICKS = {
	"opening-bell": 246, "crown-race": 215, "bank-shot": 185, "short-swing": 158, "live-wire": 250
}


static func view(name):
	match name:
		"opening-bell":
			return Rect2i(0, 0, 320, 180)
		"crown-race":
			return Rect2i(73, 0, 176, 138)
	return Rect2i(68, 76, 182, 93)


static func stage(s, name):
	s.combat.preview = true
	s.party.rules["Ghost cats"] = false
	s.party.skins = [0, 2, 1, 3]
	if name == "opening-bell":
		s.party.rules["Arena toys"] = true
		s.start(4, 73, 0)
	elif name == "crown-race":
		s.start(2, 73, 4)
		s.next(4)
		s.next(4)
		for p in s.players:
			p.pos = Vector2(563 + 154 * p.id, 444)
			p.face = 1 - 2 * p.id
			p.aim = Vector2(p.face, 0)
			p.last_pos = p.pos
			p.home = p.pos
	else:
		Tricks.stage(s, "fake-out")
		var kits = {
			"short-swing": [Sim.Combat.BLADE, 0],
			"bank-shot": [Sim.Combat.GRAVITY, 3],
			"live-wire": [Sim.Combat.TUNA, -1]
		}
		for p in s.players:
			p.gun = kits[name][p.id]
			p.ammo = Sim.LOAD[p.gun] if p.gun >= 0 else 0
			if name == "short-swing":
				p.pos.x = 515 + 235 * p.id
			if name == "bank-shot":
				p.pos.x = 464 + 335 * p.id
			if name == "live-wire":
				p.pos.x = 455 + 195 * p.id
			p.last_pos = p.pos
			p.home = p.pos
	seed(72)


static func controls(name, t):
	var a = 0
	var b = 0
	match name:
		"opening-bell":
			var grab = Sim.GRAB if t == 46 else 0
			var run = t >= 50 and t < 115
			var jump = Sim.JUMP if t >= 52 and t < 80 else 0
			var shoot = Sim.FIRE if t == 112 else 0
			var top = Sim.FIRE if t == 94 else 0
			return [
				grab | jump | shoot | (Sim.RIGHT if run else 0),
				grab | jump | shoot | (Sim.LEFT if run else 0),
				grab | top,
				grab | top
			]
		"crown-race":
			if t >= 20 and t < 38:
				a = Sim.RIGHT
			if t == 33:
				a |= Sim.GRAB
			if t >= 62 and t < 70:
				a = Sim.JUMP
			if t == 76:
				a |= Sim.DOWN | Sim.FIRE
		"short-swing":
			if t == 30:
				a = Sim.FIRE
			if t == 67:
				b = Sim.FIRE
		"bank-shot":
			if t >= 16 and t < 108:
				a = Sim.FIRE
			if t == 41:
				b = Sim.FIRE
		"live-wire":
			if t == 20:
				a = Sim.FIRE
			if t >= 128 and t < 166:
				a = Sim.JUMP
	return [a, b]


static func expected(s, name, seen):
	match name:
		"opening-bell":
			return "grab0" in seen and "grab1" in seen and "grab2" in seen and "grab3" in seen
		"crown-race":
			return "grab0" in seen and "rocket0" in seen
		"short-swing":
			return "slash0" in seen and s.winner == 1
		"bank-shot":
			return "burst0" in seen and s.winner == 0
		"live-wire":
			return "bonk1" in seen and "shock0" in seen and s.winner == 0
	return false
