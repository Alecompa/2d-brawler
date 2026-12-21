extends RefCounted

# Short silhouettes complement the loose sparks. Keep everything on the
# world grid so a point of contact stays attached during a camera pan.
const LIFE = 0.18


static func draw(g, ring):
	if ring.kind == "knockout":
		preload("res://code/rendering/impact.gd").draw(g, ring)
		return
	var p = (ring.p * 0.25).round()
	var t = 1.0 - ring.life / LIFE
	if ring.kind in ["magnet", "burst"]:
		preload("res://code/rendering/gear_art.gd").contact(g, ring, t)
		return
	if ring.kind == "swap":
		preload("res://code/rendering/escape_art.gd").portal(g, p, t)
		return
	if ring.kind in ["return", "block"]:
		preload("res://code/rendering/return_art.gd").contact(g, p, ring, t)
		return
	var reach = roundi(3 + 11 * (1 - pow(1 - t, 3)))
	var tail = roundi(14 * t)
	var tint = g.MINT if ring.kind == "catch" else g.GOLD
	if ring.kind == "bonk":
		tint = g.PINK
	if t < 0.32:
		g.box(p.x - 3, p.y - 1, 7, 3, g.MILK)
		g.box(p.x - 1, p.y - 3, 3, 7, g.MILK)
	for i in 8:
		var ray = Vector2.RIGHT.rotated(i * PI / 4)
		if ring.kind == "bank":
			# Fan outward in the direction of the reflected projectile.
			ray = ring.outgoing.rotated((i - 3.5) * 0.31)
		var length = 1.0 if i % 2 == 0 else 0.65
		if ring.kind == "catch":
			# Diamond closes in on the caught weapon.
			if i % 2 == 1:
				continue
			var corner = p + ray * roundi(12 - 9 * t)
			for side in [-1, 1]:
				var end = corner + (ray.rotated(side * PI * 0.75) * (5 - t * 4)).round()
				g.draw_line(corner, end, tint)
			g.box(corner.x, corner.y, 1, 1, g.MILK)
		else:
			var end = p + (ray * reach * length).round()
			g.draw_line(p + (ray * tail * length).round(), end, tint)
			g.box(end.x, end.y, 1, 1, g.MILK)
