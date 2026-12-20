extends RefCounted

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const TICKS = {
	"tuna-action": 307,
	"tuna-counter": 225,
	"tuna-risk": 215,
	"bubble-action": 307,
	"bubble-counter": 242,
	"bubble-risk": 219,
	"magnet-radius": 307,
	"magnet-wood": 258,
	"gravity-crown": 307
}


static func view(name):
	if name == "tuna-action":
		return Rect2i(74, 17, 177, 85)
	if name == "gravity-crown":
		return Rect2i(68, 17, 185, 69)
	return Rect2i(50, 84, 220, 82)


static func stage(s, name):
	s.combat.preview = true
	s.party.rules["Arena toys"] = false
	s.party.rules["Ghost cats"] = false
	s.party.skins = [0, 2, 1, 3]
	var linked = name == "tuna-action"
	var crown = name == "gravity-crown"
	s.start(3 if name == "bubble-risk" else 2, 73, 3 if linked else 4)
	if crown:
		s.next(Sim.Arenas.SHRINE)
	else:
		s.loot.clear()
		s.stations.clear()
		s.fixed_count = 0
	s.scenery.broken = 65535
	var xs = {
		"tuna-action": [510, 875],
		"tuna-counter": [417, 810],
		"tuna-risk": [417, 810],
		"bubble-action": [355, 695],
		"bubble-counter": [355, 695],
		"bubble-risk": [355, 680, 944],
		"magnet-radius": [510, 688],
		"magnet-wood": [480, 650],
		"gravity-crown": [452, 880]
	}
	for p in s.players:
		p.pos = Vector2(xs[name][p.id], 310 if linked else 224 if crown else 620)
		p.last_pos = p.pos
		p.face = 1 if p.id == 0 and name != "magnet-radius" else -1
		p.aim = Vector2(p.face, 0)
		p.gun = 0
		if p.id == 0:
			p.gun = (
				C.TUNA
				if name.begins_with("tuna")
				else C.BUBBLE if name.begins_with("bubble") else -1 if crown else C.MAGNET
			)
		elif name == "magnet-wood":
			p.gun = C.BAT
		p.ammo = Sim.LOAD[p.gun] if p.gun >= 0 else 0
	if name == "magnet-wood":
		var thrower = {pos = Vector2(100, 612), id = 1, gun = 2, slide = 0}
		s.combat.projectile(s, thrower, Vector2(248, -560), 1.65)
	seed(72)


static func controls(name, t):
	var a = 0
	var b = 0
	match name:
		"tuna-action", "tuna-counter", "tuna-risk":
			if t == 31:
				a = Sim.FIRE
			if t == 147:
				if name != "tuna-risk":
					a = Sim.JUMP
				if name != "tuna-action":
					b = Sim.JUMP
		"bubble-action", "bubble-counter", "bubble-risk":
			if t == 22:
				a = Sim.FIRE
			if name == "bubble-counter" and t in [96, 119, 145]:
				b = Sim.JUMP
			if name == "bubble-risk":
				return [a, b, Sim.FIRE if t == 68 else 0]
		"magnet-radius":
			if t == 66:
				a = Sim.FIRE
			if t == 162:
				a = Sim.RIGHT | Sim.FIRE
		"magnet-wood":
			if t in [30, 143]:
				a = Sim.FIRE
		"gravity-crown":
			if t >= 12 and t < 48:
				a = Sim.RIGHT
			if t == 49:
				a = Sim.GRAB
			if t >= 95 and t < 185:
				a = Sim.FIRE
			if t == 112:
				b = Sim.FIRE
	return [a, b]


static func expected(s, name, seen):
	match name:
		"tuna-action":
			return "shock0" in seen and s.winner == 0
		"tuna-counter":
			return "shock0" in seen and "jump1" in seen and not s.done
		"tuna-risk":
			return "shock0" in seen and s.winner == 1
		"bubble-action", "bubble-counter":
			return "trap1" in seen and "plink1" in seen and not s.done
		"bubble-risk":
			return (
				"trap1" in seen
				and "fire2" in seen
				and "plink1" in seen
				and s.players[1].alive
				and s.elapsed < 2
			)
		"magnet-radius":
			return "snatch0" in seen and s.winner == 0
		"magnet-wood":
			return "snatch0" not in seen and seen.count("magnet0") == 2 and s.winner == 1
		"gravity-crown":
			return "grab0" in seen and "burst0" in seen and s.players[0].ammo == 0
	return false
