extends RefCounted

const Spec = preload("res://assets/maps/train.gd")


static func setup(s):
	# Keep both cats on their actual starting ledges.
	s.machines.time = 0.0


static func controls(s, tick):
	# Chase to the tail, then race to the cab. The second player doubles
	# back under the low sign as the first gets swept onto the rails.
	var lead = s.LEFT if tick < 75 else s.RIGHT if tick < 394 else 0
	var chase = s.LEFT if tick < 170 else s.RIGHT if tick < 360 else 0
	if tick >= 360 and tick < 574:
		chase = s.LEFT
		if tick >= 468:
			chase |= s.DOWN
	return [lead, chase]


static func passed(s):
	var a = s.players[0]
	var b = s.players[1]
	return not a.alive and b.alive and b.ground and b.pos.y == Spec.ROOF and b.pos.x < 650
