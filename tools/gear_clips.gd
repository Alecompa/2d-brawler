extends RefCounted

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const TICKS = {
	"magnet-action": 307,
	"magnet-counter": 204,
	"magnet-risk": 219,
	"gravity-action": 307,
	"gravity-counter": 223,
	"gravity-risk": 226,
	"ball-charge": 307,
}


static func view(name):
	if name == "ball-charge":
		return Rect2i(40, 100, 235, 65)
	if name.begins_with("gravity"):
		return Rect2i(55, 17, 198, 75)
	return Rect2i(74, 17, 174, 74)


static func stage(s, name):
	var magnet = name.begins_with("magnet")
	s.combat.preview = true
	s.party.rules["Arena toys"] = false
	s.party.rules["Ghost cats"] = false
	s.party.skins = [0, 2, 1, 3]
	s.start(2, 73, 4 if name == "ball-charge" else Sim.Arenas.SHRINE)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	s.scenery.broken = 65535
	var xs = {
		"magnet-action": [522, 684],
		"magnet-counter": [490, 689],
		"magnet-risk": [410, 840],
		"gravity-action": [368, 850],
		"gravity-counter": [520, 766],
		"gravity-risk": [386, 912],
		"ball-charge": [275, 625]
	}
	for p in s.players:
		p.pos = Vector2(xs[name][p.id], 620 if name == "ball-charge" else 224)
		p.last_pos = p.pos
		p.face = 1 if p.id == 0 else -1
		p.aim = Vector2(p.face, 0)
		if p.id == 0:
			p.gun = C.MAGNET if magnet else C.GRAVITY
			if name == "ball-charge":
				p.gun = C.BALL
		else:
			p.gun = 2 if name.ends_with("risk") else 0
		p.ammo = Sim.LOAD[p.gun]
	if name == "gravity-action":
		s.combat.loose(s, Vector2(606, 208), 3, 3)
	seed(72)


static func controls(name, t):
	var a = 0
	var b = 0
	match name:
		"magnet-action":
			if t in [64, 176]:
				a = Sim.FIRE
		"magnet-counter":
			if t == 69:
				a = Sim.FIRE
			if t >= 33 and t < 75:
				b = Sim.JUMP
			if t == 138:
				b = Sim.FIRE
		"magnet-risk":
			if t == 24:
				b = Sim.FIRE
			if t == 74:
				a = Sim.FIRE
		"gravity-action":
			if t >= 50 and t < 142:
				a = Sim.FIRE
			if t in [47, 81]:
				b = Sim.FIRE
		"gravity-counter":
			if t >= 41 and t < 140:
				a = Sim.FIRE
			if t >= 5 and t < 88:
				b = Sim.LEFT | Sim.JUMP
			if t == 32:
				b |= Sim.DASH
			if t == 124:
				b = Sim.RIGHT | Sim.FIRE
		"gravity-risk":
			if t == 28:
				b = Sim.FIRE
			if t >= 66 and t < 165:
				a = Sim.FIRE
		"ball-charge":
			if t >= 15 and t < 105:
				a = Sim.THROW
			if t == 270:
				b = Sim.FIRE
	return [a, b]


static func expected(s, name, seen):
	match name:
		"magnet-action":
			return s.winner == 0 and "snatch0" in seen and "fire0" in seen
		"magnet-counter":
			return s.winner == 1 and "magnet0" in seen and "snatch0" not in seen
		"magnet-risk":
			return (
				s.winner == 1 and "magnet0" in seen and "snatch0" not in seen and "boom-1" in seen
			)
		"gravity-action":
			return s.winner == 0 and "burst0" in seen and seen.count("fire1") == 2
		"gravity-counter":
			return s.winner == 1 and "well0" in seen and s.players[1].pos.x < s.players[0].pos.x
		"gravity-risk":
			return s.winner == 1 and "well0" in seen and "boom-1" in seen
		"ball-charge":
			return "swap0" in seen and s.players[0].alive and s.players[0].pos.x == 995
	return false
