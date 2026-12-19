extends "res://code/rendering/art.gd"

var game


func _draw():
	var sim = game.sim
	var lifts = game.lifts
	var hitboxes = game.hitboxes
	clock_time = game.clock_time
	for f in sim.floors:
		var x = roundi(f[0] * 0.25)
		ledge(
			x,
			roundi(f[1] * 0.25),
			roundi(f[2] * 0.25) - x,
			[MINT, PINK, GOLD, MINT, COLORS[1], GOLD, MINT][sim.map],
			f[1] >= sim.bounds.y * 0.85
		)
	for i in sim.loot.size():
		var item = sim.loot[i]
		if item.wait > 0:
			continue
		var pos = (item.pos * 0.25).round()
		var lift = round(lifts[i]) if i < lifts.size() else 3
		var center = pos + Vector2(0, -lift + round(sin(clock_time * 4 + item.pos.x)))
		box(pos.x - 5, pos.y + 3, 11, 1, GOLD)
		box(pos.x - 3, pos.y + 2, 7, 1, Color(GOLD, 0.5))
		if lift > 3:
			box(pos.x - 2, center.y + 4, 5, 9, Color(GOLD, 0.15))
		box(center.x - 6, center.y - 4, 13, 8, Color(GOLD, 0.15))
		weapon(center, item.gun)
		if hitboxes:
			draw_circle(pos, 20, MINT, false, -1)
	for p in sim.players:
		if p.alive:
			fighter(p, game.screen_pos(p), hitboxes)
	for s in sim.shots:
		var pos = game.screen_pos(s)
		if s.gun == 2:
			weapon(pos - Vector2(0, 4), 2)
			if hitboxes:
				draw_circle(pos, round(sim.tune["Blast radius"] * 0.25), GOLD, false, -1)
		else:
			var tail = pos - (s.v.normalized() * (9 if s.gun == 1 else 6)).round()
			draw_line(tail, pos, COLORS[s.owner], 3)
			draw_line(tail, pos, MILK, 1)
			box(pos.x - 1, pos.y - 1, 3, 3, MILK)
	for s in game.rings:
		var radius = round(sim.tune["Blast radius"] * 0.25)
		draw_circle((s.p * 0.25).round(), radius, Color(1, 0.35, 0.16, s.life * 2))
		draw_circle((s.p * 0.25).round(), round(radius * (1 - s.life * 3)), MILK, false, 2)
	for s in game.sparks:
		box(s.p.x * 0.25, s.p.y * 0.25, 2, 2, s.c)
