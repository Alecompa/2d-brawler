extends RefCounted


static func setup(s):
	s.practice = true
	for p in s.players:
		p.pos = Vector2(640, 544) if p.id == 0 else Vector2(1072, 440)
		p.last_pos = p.pos


static func controls(_s, _tick):
	return [0, 0]


static func passed(s):
	var rider = s.players[0]
	var hit = s.players[1]
	return rider.alive and rider.pos == Vector2(640, 544) and hit.pos == hit.home
