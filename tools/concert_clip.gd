extends RefCounted

const Score = preload("res://assets/maps/concert.gd")


static func setup(s):
	s.practice = true
	for p in s.players:
		var jet = Score.JETS[p.id]
		p.pos = Vector2(jet.get_center().x, jet.end.y)
		p.last_pos = p.pos


static func controls(s, tick):
	# A held jump through the fourth warning beat clears the entire burst.
	return [0, s.JUMP if tick >= Score.FIRE - 30 else 0]


static func passed(s):
	return (
		s.players[0].pos == s.players[0].home
		and s.players[1].alive
		and s.players[1].pos.y == Score.MAP[1][1]
		and s.players[1].pos.x == Score.JETS[1].get_center().x
	)
