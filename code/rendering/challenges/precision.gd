extends RefCounted

const P = preload("res://code/gameplay/challenges/precision.gd")
const Arrow = P.Arrow
const Ballet = P.Ballet
const Sender = P.Sender
const NOTE = ["...xxxx","...x..x","...x...","...x...",".xxx...","xxxx...",".xx...."]
const BLOOM = ["..xx.xx..","..xxxxx..","xx.xxx.xx","xxxxyxxxx",".xxyyyxx.","xxxxyxxxx","xx.xxx.xx","..xxxxx..","..xx.xx.."]
const RETURN = ["...xx.......","..xx........",".xxxxxxxxxx.","xxxxxxxxxxxx",".xx.......xx","..xx......xx","...xx.....xx"]


func badge(g, x, y, text, c):
	var w = 10 + 4 * text.length()
	g.plate(x - w / 2, y, w, 11, c, g.INK)
	g.label(text, x, y + 3, c, 1, true)


func hoop(g, x, y, c):
	# Paint the outline first so the next row cannot cover its neighbours.
	for outline in [true, false]:
		for j in range(-10, 11):
			var dx = roundi(6 * sqrt(1 - j * j / 100.0))
			for sign_x in [-1, 1]:
				var px = x + sign_x * dx
				if outline:
					g.box(px - 2, y + j - 1, 5, 3, g.INK)
				else:
					g.box(px - 1, y + j, 3, 1, c)
					if j in [-7, -6, -5] or j in [5, 6, 7]:
						g.box(px, y + j, 1, 1, g.MILK)
	for sign_y in [-1, 1]:
		g.box(x - 3, y + sign_y * 10 - 1, 7, 2, c)
		g.box(x - 2, y + sign_y * 10 - 1, 4, 1, g.MILK)
	g.box(x - 1, y + 11, 3, 4, c)
	g.box(x - 2, y + 14, 5, 2, c)


func thumbnail(g, x, y, room):
	g.draw_set_transform(Vector2(x, y))
	g.box(-1, -1, 106, 56, g.VIOLET)
	var archery = room == Arrow
	var concert = room == Ballet
	var shade = Color("fa8f90") if archery else Color("8c2f86") if concert else Color("467bab")
	for i in 18:
		g.box(0, i * 3, 104, 3, Color("231744").lerp(shade, (i + 1) / 18.0))
	for i in 13:
		var h = 9 + posmod(i * 19, 22)
		g.box(8 * i, 54 - h, 8, h, Color("322047"))
		for j in range(h - 5, 0, -6):
			g.box(8 * i + 2, 54 - j, 4, 2, g.VIOLET)
	if archery:
		g.box(0, 29, 23, 3, g.GOLD)
		for j in 3:
			hoop(g, 33 + 26 * j, 15 + j * 8, g.GOLD)
		g.cat_icon(Vector2(11, 22), 0, g.PINK)
	elif concert:
		for i in 11:
			if i in [3,4,5]:
				continue
			g.stamp(NOTE, i * 9 + 2, 9 + i % 2 * 4, {"x":g.PINK})
			g.label("↓", i * 9 + 3, 21, g.GOLD)
		g.box(0, 45, 104, 3, g.MINT)
		g.cat_icon(Vector2(42, 38), 0, g.PINK)
	else:
		g.box(0, 41, 28, 4, g.VIOLET)
		g.box(35, 29, 18, 4, g.MINT)
		g.box(78, 29, 26, 4, g.PINK)
		g.cat_icon(Vector2(43, 22), 0, g.PINK)
		g.cat_icon(Vector2(90, 22), 1, g.MINT)
		g.stamp(RETURN, 60, 16, {"x":g.GOLD})
		g.box(58, 25, 10, 2, g.MILK)
	g.draw_set_transform(Vector2.ZERO)


func archery(g, run):
	var ready = run.precision.lined_up
	for i in 3:
		var center = Arrow.center(i, run.ticks).round()
		var x = center.x
		var y = center.y
		var c = g.MINT if ready or i < run.passed else g.GOLD
		for j in range(-30, 31, 5):
			g.box(x, [72, 89, 117][i] + j, 1, 2, Color(g.MILK, 0.42))
		hoop(g, x, y, c)
		if i < run.passed:
			g.stamp(BLOOM, x - 4, y - 5, {"x":g.MILK,"y":g.MINT})
		else:
			badge(g, x, y - 24, str(i + 1), c)
	if not run.passed and not run.precision.missile:
		badge(g, 40, 100, "FIRE!" if ready else "LINE UP", g.MINT if ready else g.GOLD)
		for j in 5:
			g.box(28 + 5 * j, 86, 4, 2, g.MINT if ready else g.GOLD)
	if run.precision.missile:
		var a = run.precision.missile
		var pos = g.game.screen_pos(a)
		for i in range(3, 15, 2):
			var tail = (pos - a.v.normalized() * i * 2).round()
			g.box(tail.x, tail.y, 2, 1, g.GOLD)


func barrage(g, run):
	var t = run.ticks
	var idx = Ballet.wave(t)
	for i in 32:
		var tint = g.MINT if t >= (i + 1) * 60 else g.VIOLET
		g.box(10 * i, 17, 9, 3 if i % 8 == 7 else 2, tint)
	if idx < 0:
		if not t:
			badge(g, 160, 58, "DODGE THE BEAT", g.GOLD)
		return
	var x = Ballet.WAVES[idx][1]
	var age = t - Ballet.WAVES[idx][0]
	var c = g.GOLD if age < -30 else g.PINK
	var rects = Ballet.lanes(idx, age)
	if x:
		for rect in rects:
			g.box(rect.position.x, 23, rect.size.x, 117, Color(g.PINK, 0.20))
			for j in range(int(rect.position.x) + 7, int(rect.end.x) - 5, 14):
				g.label("↓", j, 26 + posmod(age, 16), c)
				g.label("↓", j, 122, c)
		for edge in [rects[0].end.x, rects[1].position.x]:
			for y in range(23, 140, 7):
				g.box(edge - 1, y, 2, 5, g.MINT)
		g.box(rects[0].end.x, 140, Ballet.gap(idx) * 2, 3, g.MINT)
		badge(g, x, 60, "SAFE", g.MINT)
	else:
		g.box(0, 124, 320, 16, Color(g.PINK, 0.38))
		for i in 20:
			g.label("→" if idx % 2 == 0 else "←", i * 16 + 5, 130, c)
		badge(g, 160, 60, "JUMP ↑", c)
	if age < 0:
		var width = roundi(-age * 48.0 / Ballet.WARNING)
		g.box((x if x else 160) - width / 2, 73, width, 2, c)
		return
	for rect in rects:
		var start = rect.position
		g.box(start.x, start.y, rect.size.x, rect.size.y, g.INK)
		g.box(start.x, start.y + 1, rect.size.x, rect.size.y - 2, g.PINK)
		for xx in range(int(start.x) + 4, int(rect.end.x) - 6, 12):
			g.stamp(NOTE, xx, start.y + 3, {"x":g.MILK})


func summit(g, run):
	var t = run.ticks
	var returned = run.passed >= 2
	var c = g.MINT if returned else g.GOLD if t < Sender.LAUNCH - 30 else g.PINK
	var y = Sender.GUNNER.y - 6
	for i in range(12, 277, 10):
		g.box(i, y, 4, 1, Color(c, 0.72))
	for x in [126, 192]:
		g.box(x - 11, y + 6, 23, 2, g.GOLD)
		g.stamp(RETURN, x - 6, y + 17, {"x":g.GOLD})
	if t < Sender.LAUNCH:
		badge(g, 281, 49, "READY" if not t else "INCOMING", c)
		for j in 6:
			g.box(264 + j * 6, 63, 5, 3, c if t * 6 >= (j + 1) * Sender.LAUNCH else g.VIOLET)
		for x in [74, 160, 235]:
			g.label("←", x - posmod(t, 12), y - 7, c)
	else:
		badge(g, 281, 49, "RETURN!" if returned else "LIVE", c)
		var a = run.precision.missile
		if a:
			var pos = g.game.screen_pos(a)
			for j in 6:
				g.box(pos.x + (-1 if returned else 1) * j * 4, pos.y - 2, 3, 5 - j / 2, c)


func goal(run):
	if not run.ticks:
		return "MOVE TO START"
	if run.room == Arrow:
		return "FIRE!" if run.precision.lined_up else "RINGS %d / 3" % run.passed
	if run.room == Sender:
		return ["GET IN LINE", "SWING!", "RETURN!"][mini(run.passed, 2)]
	for i in [2, 1, 0]:
		if run.ticks < Ballet.TARGETS[i]:
			return "%s %d S" % [Ballet.MEDALS[i], Ballet.TARGETS[i] / Ballet.HZ]
	return "GOLD"


func paint(g, run):
	if run.room == Arrow:
		archery(g, run)
	elif run.room == Ballet:
		barrage(g, run)
	else:
		summit(g, run)
