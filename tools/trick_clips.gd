extends RefCounted

const Sim = preload("res://code/gameplay/match.gd")
const TICKS = {
	"coil-lock": 182,
	"coil-break": 182,
	"late-catch": 165,
	"early-catch": 165,
	"head-stomp": 188,
	"step-aside": 188,
	"fake-out": 240,
	"early-rise": 222,
	"lift-press": 282,
	"lift-escape": 282
}


static func view(name):
	if name.begins_with("lift"):
		return Rect2i(1, 26, 142, 107)
	if name in ["head-stomp", "step-aside"]:
		return Rect2i(114, 79, 158, 92)
	if name.begins_with("coil"):
		return Rect2i(87, 16, 146, 69)
	if name.ends_with("catch"):
		return Rect2i(74, 17, 172, 78)
	return Rect2i(67, 89, 181, 80)


static func stage(s, name):
	var lift = name.begins_with("lift")
	var coil = name.begins_with("coil")
	var grab = name.ends_with("catch")
	var stomp = name in ["head-stomp", "step-aside"]
	s.combat.preview = true
	s.party.rules["Arena toys"] = lift
	s.party.rules["Ghost cats"] = false
	s.party.skins = [0, 2, 1, 3]
	s.start(2, 73, 0 if lift else Sim.Arenas.SHRINE if coil or grab else 4)
	s.shot_serial = 0
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	s.scenery.broken = 65535
	for p in s.players:
		p.face = 1 - 2 * p.id
		p.aim = Vector2(p.face, 0)
		p.gun = 0
		p.pos = Vector2(448 + 368 * p.id, 620)
		if lift:
			p.pos = Vector2(120, 366) if p.id == 0 else Vector2(316, 222)
			p.gun = -1
		elif coil:
			p.pos = Vector2(542 + 215 * p.id, 224)
			if p.id == 0:
				p.gun = Sim.Combat.MAGNET
		elif grab:
			p.pos = Vector2(460 + 340 * p.id, 224)
			p.gun = -1 if p.id == 0 else 0
		elif stomp:
			p.gun = -1
			p.pos = Vector2(682 + 156 * p.id, 620)
		p.ammo = Sim.LOAD[p.gun] if p.gun >= 0 else 0
		p.last_pos = p.pos
		p.home = p.pos
	if lift:
		s.machines.restore(s, [3.4, [3.4, 0.0], 0.0, {}])
		s.machines.operators[0] = 1
	seed(72)


static func controls(name, t):
	var a = 0
	var b = 0
	match name:
		"coil-lock", "coil-break":
			if t >= 12 and t < 46:
				b = Sim.LEFT
			if name == "coil-break" and t >= 46 and t < 86:
				b = Sim.RIGHT
			if name == "coil-lock" and t == 115:
				a = Sim.FIRE
		"early-catch", "late-catch":
			if t == 20:
				b = Sim.THROW
			if t == (50 if name == "late-catch" else 41):
				a = Sim.GRAB
			if t == 100:
				a = Sim.THROW
		"head-stomp", "step-aside":
			if t >= 14 and t < 56:
				a = Sim.JUMP | Sim.RIGHT
			if t >= 56 and t < 88:
				a = Sim.DOWN
			if name == "step-aside" and t >= 47 and t < 76:
				b = Sim.RIGHT
		"fake-out", "early-rise":
			if t >= 10 and t < 25:
				a = Sim.RIGHT
			if t >= 25 and t < (106 if name == "fake-out" else 47):
				a = Sim.DOWN | Sim.MEOW
			if t == 52:
				b = Sim.FIRE
			if t == 162:
				a = Sim.FIRE
		"lift-escape":
			if t >= 121 and t < 159:
				a = Sim.RIGHT
	return [a, b]


static func expected(s, name, seen):
	match name:
		"coil-lock":
			return "snatch0" in seen and s.winner == 0
		"coil-break":
			return s.players[0].ammo == 3 and s.players[0].wind == 0 and not "snatch0" in seen
		"late-catch":
			return "perfect0" in seen and "riposte0" in seen and s.winner == 0
		"early-catch":
			return "catch0" in seen and not "perfect0" in seen and s.winner == 0
		"head-stomp":
			return "stomp0" in seen and not s.done
		"step-aside":
			return not "stomp0" in seen and not s.done
		"fake-out":
			return "flop0" in seen and "spring0" in seen and s.winner == 0
		"early-rise":
			return "spring0" in seen and s.winner == 1
		"lift-press":
			return "alarm-1" in seen and "crush1" in seen and s.winner == 1
		"lift-escape":
			return "alarm-1" in seen and not s.done
	return false
