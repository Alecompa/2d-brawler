extends RefCounted

const Art = preload("res://code/rendering/arcade/ticket_art.gd")
const Courier = preload("res://code/rendering/arcade/courier.gd")
const PAUSE = Rect2(270, 2, 47, 14)


static func seat(g, r, p, duel):
	var s = g.sim
	var name = "You" if not p.id else "Zip" if duel or r.stop == "rematch" else "B%d" % p.id
	var width = 87 if duel else 65
	var x = 2 + p.id * width
	var c = g.COLORS[p.id]
	g.box(x, 1, width - 2, 14, g.NAVY)
	g.box(x, 15, width - 2, 1, c)
	g.box(x, 1, 2, 14, c)
	g.cat_icon(Vector2(x + 11, 8), s.party.skins[p.id], c, g.collection.looks[p.id])
	g.label(name, x + 20, 6, c)
	if duel:
		g.label(str(r.points[p.id]), x + 37, 3, c, 2)
		x += 19
	if not p.alive:
		g.label("Out", x + 40, 6, g.PINK)
		return
	if p.gun >= 0:
		g.weapon(Vector2(x + 43, 8), p.gun)
		if not s.Combat.endless(s, p.gun):
			g.label(str(p.ammo), x + 54, 3, g.GOLD if p.ammo else g.PINK, 2)
	else:
		g.label("--", x + 42, 6, g.DIM)
	if duel and p.id == 1 and g.mode == "ready":
		return
	if s.boss:
		return
	var pos = g.camera.offset + g.camera.zoom * g.screen_pos(p)
	var y = roundi(pos.y - g.tag_height(p, g.collection.looks[p.id]) * g.camera.zoom) - 9
	if y >= 18 and y < 163:
		var cx = clampi(roundi(pos.x), 9, 311)
		g.plate(cx - 8, y, 17, 8, c)
		g.label(name, cx, y + 2, c, 1, true)
		g.box(cx - 1, y + 8, 3, 1, c)


static func draw(g, r):
	var s = g.sim
	var duel = r.stop == "train"
	g.box(0, 0, 320, 18, g.INK)
	for p in s.players:
		seat(g, r, p, duel)
	if s.boss:
		var count = 3 if s.roof else 2
		var broken = s.roof.hits if s.roof else s.crane.broken
		g.label("Postmaster" if s.roof else "Clamp", 77, 4, g.GOLD, 2)
		for i in count:
			var c = g.MINT if i < broken else g.GOLD
			var x = 164+i*19
			g.plate(x,2,16,14,c,g.NAVY)
			if i < broken:
				g.stamp(["......m",".....mm","m...mm.","mm.mm..",".mmm...","..m...."],x+4,6,{"m":c})
			else:
				g.stamp(["..ggg..",".g...g.",".g...g.","ggggggg","ggg.ggg","ggg.ggg","ggggggg"],x+4,5,{"g":c})
	elif duel:
		g.label("First to 2", 180, 6, g.MILK)
	else:
		g.label("%d/8" % (r.stamps + 1), 200, 4, g.MILK, 2)
	Art.punches(g, r, 247, 2)
	g.roster.home.art.button(g, PAUSE, "Pause", false, g.VIOLET)
	if s.boss:
		var p = s.players[0]
		if g.mode == "ready":
			g.box(106,169,108,3,g.INK)
			g.box(107,170,roundi(106*g.timer/r.READY),1,g.GOLD)
			Art.wipe(g,r.age)
		elif g.mode == "play" and (p.gun < 0 or p.ammo <= 0):
			var layout = 2 if r.human >= 0 else r.human + 2
			g.prompts([[g.bindings.title(layout,5),"Grab"]],165)
		return
	if g.mode == "ready":
		var data = r.stops[r.stop]
		var goal = data.goal
		if duel:
			goal = "Zip / First to 2"
			Courier.glance(g, r.high_path)
		# Keep the upper crate and the rival's landing marker in view.
		g.plate(87, 19, 146, 17, g.GOLD)
		g.label(goal, 160, 22, g.GOLD, 2, true)
		g.box(89, 35, roundi(142 * g.timer / r.READY), 1, g.MINT)
		var width = data.tip.length() * 8 + 14
		g.plate(160 - width / 2, 160, width, 18, g.MINT)
		g.label(data.tip, 160, 164, g.MILK, 2, true)
		Art.wipe(g, r.age)
	elif g.mode == "result" and s.slow <= 0:
		if r.outcome < 0:
			verdict(g, "Double KO", "Free replay", g.GOLD)
		elif duel and r.points.max() < 2:
			verdict(g, "Your point" if not r.outcome else "Zip scores",
				"Next exchange" if not r.outcome else s.cause, g.MINT if not r.outcome else g.PINK)
		elif not r.outcome:
			verdict(g, "Zip beaten!" if duel else "Stop cleared", s.NAMES[s.map], g.MINT)
		else:
			verdict(g, "Off the clock", s.cause, g.PINK)


static func verdict(g, title, reason, c):
	var width = maxi(148, reason.length() * 8 + 18)
	g.plate(160 - width / 2, 71, width, 39, c)
	g.label(title, 160, 77, c, 2, true)
	g.label(reason, 160, 94, g.MILK, 2, true)
