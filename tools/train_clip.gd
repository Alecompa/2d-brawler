extends RefCounted

const Spec = preload("res://assets/maps/train.gd")


static func setup(s):
	s.players[0].pos = Vector2(1550, Spec.ROOF)
	s.players[1].pos = Vector2(1060, Spec.ROOF)
	for p in s.players:
		p.ground = true
		p.last_pos = p.pos


static func controls(s, tick):
	# Cat two runs into the sweep and slides under it. The stationary rider
	# gets swept off the locomotive, clearing the running board.
	var slide = 0
	if tick >= 365 and tick < 466:
		slide = s.LEFT
		if tick >= 431:
			slide |= s.DOWN
	return [0, slide]


static func passed(s):
	var a = s.players[0]
	var b = s.players[1]
	return not a.alive and b.alive and b.ground and b.pos.y == Spec.ROOF and b.pos.x < 650
