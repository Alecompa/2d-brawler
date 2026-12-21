extends RefCounted


static func setup(s):
	s.practice = true
	for p in s.players:
		p.pos = Vector2(450 if p.id == 0 else 830, 524)
		p.last_pos = p.pos


static func controls(s, tick):
	# The first rider stays. The second runs out to a fixed pad before impact.
	return [0, s.RIGHT if tick >= 393 and tick < 452 else 0]


static func passed(s):
	var a = s.players[0]
	var b = s.players[1]
	return (
		a.alive and a.pos == a.home and b.alive and b.pos != b.home
		and b.ground and b.pos.x > 1020 and s.machines.timers.is_empty()
	)
