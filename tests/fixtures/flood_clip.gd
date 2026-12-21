extends RefCounted


static func setup(s):
	s.practice = true
	for p in s.players:
		p.pos = Vector2(380 if p.id == 0 else 900, 568)
		p.last_pos = p.pos


static func controls(s, tick):
	# Both fall as the grates retract. Only the second player takes
	# the buoyant jump back to the dry landing before running out of air.
	var keys = 0
	if tick >= 414 and tick < 530:
		keys = s.JUMP
		if tick < 466:
			keys |= s.RIGHT
	return [0, keys]


static func passed(s):
	var a = s.players[0]
	var b = s.players[1]
	return (
		a.alive and a.pos == a.home and a.submerged == 0
		and b.alive and b.ground and b.pos.y == 428 and b.pos.x > 1020
		and b.pos != b.home and b.submerged == 0
	)
