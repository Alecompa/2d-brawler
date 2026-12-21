extends RefCounted

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const TICKS = {
	"rocket-action": 307,
	"rocket-counter": 188,
	"rocket-risk": 166,
	"ball-action": 307,
	"ball-counter": 230,
	"ball-risk": 196,
}
const VIEWS = {
	"rocket-action": Rect2i(0, 20, 200, 145),
	"rocket-counter": Rect2i(76, 15, 186, 78),
	"rocket-risk": Rect2i(0, 29, 140, 105),
	"ball-action": Rect2i(68, 15, 162, 76),
	"ball-counter": Rect2i(40, 15, 190, 96),
	"ball-risk": Rect2i(66, 15, 174, 76),
}


static func stage(s, name):
	var rocket = name.begins_with("rocket")
	var lane = name in ["rocket-action", "rocket-risk"]
	s.combat.preview = true
	s.party.rules["Arena toys"] = false
	s.party.rules["Ghost cats"] = false
	s.party.skins = [0, 2, 1, 3]
	s.start(2, 73, 0 if lane else Sim.Arenas.SHRINE)
	s.loot.clear()
	s.scenery.broken = 65535
	var xs = {
		"rocket-action": [415, 130],
		"rocket-counter": [610, 922],
		"rocket-risk": [213, 445],
		"ball-action": [374, 610],
		"ball-counter": [456, 700],
		"ball-risk": [374, 813],
	}
	for p in s.players:
		p.pos = Vector2(xs[name][p.id], 366 if lane else 224)
		p.last_pos = p.pos
		p.face = -1 if p.id == 1 or lane else 1
		p.aim = Vector2(p.face, 0)
		if p.id == 0:
			p.gun = C.ROCKET if rocket else C.BALL
			if name == "rocket-action":
				p.ground = false
				p.pos.y = 378
				p.last_pos = p.pos
				p.v.y = 180
		elif name.ends_with("counter"):
			p.gun = C.BAT
		elif name == "ball-action":
			p.gun = 0
		elif name == "ball-risk":
			p.gun = C.BLADE
		p.ammo = Sim.LOAD[p.gun] if p.gun >= 0 else 0
	seed(72)


static func controls(name, t):
	var a = 0
	var b = 0
	match name:
		"rocket-action":
			if t == 23:
				a = Sim.DOWN | Sim.FIRE
			if t == 176:
				a = Sim.FIRE
		"rocket-counter":
			if t == 28:
				a = Sim.FIRE
			if t == 63:
				b = Sim.FIRE
		"rocket-risk":
			if t == 45:
				a = Sim.DOWN | Sim.FIRE
		_:
			if t == 25:
				a = Sim.FIRE
			if name == "ball-counter" and t == 55:
				b = Sim.FIRE
			if name == "ball-action" and t in [134, 172, 212]:
				b = Sim.FIRE
			if name == "ball-risk" and t == 130:
				b = Sim.FIRE
	return [a, b]


static func expected(s, name, seen):
	match name:
		"rocket-action":
			return s.winner == 0 and seen.count("detonate0") == 2
		"rocket-counter":
			return s.winner == 1 and "bonk1" in seen and "detonate1" in seen
		"rocket-risk":
			return s.winner == 1 and "detonate0" in seen and s.party.stats[0][7] == 1
		"ball-action":
			return "swap0" in seen and s.players[0].pos.x > 700 and s.players[0].alive
		"ball-counter":
			return "swap0" in seen and seen.count("bonk1") == 1 and s.players[0].pos.x < 330
		"ball-risk":
			return "swap0" in seen and s.winner == 1 and "slash1" in seen
	return false
