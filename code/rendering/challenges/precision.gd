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


func thumbnail(g, start_x, start_y, room):
	g.draw_set_transform(Vector2(start_x, start_y))
	g.box(-1, -1, 106, 56, g.VIOLET)
	var archery = room in [Arrow, P.ArrowAlt]
	var concert = room in [Ballet, P.BalletAlt]
	var advanced = room in P.ALTS
	var shade = Color("fa8f90") if archery else Color("8c2f86") if concert else Color("467bab")
	if advanced:
		shade = Color("d54885") if archery else Color("4a5de2") if concert else Color("4e3996")
	for i in 18:
		g.box(0, i * 3, 104, 3, Color("231744").lerp(shade, (i + 1) / 18.0))
	for i in 13:
		var h = 9 + posmod(i * 19, 22)
		g.box(8 * i, 54 - h, 8, h, Color("322047"))
		for j in range(h - 5, 0, -6):
			g.box(8 * i + 2, 54 - j, 4, 2, g.VIOLET)
	if room == P.ArrowAlt:
		g.box(0, 47, 15, 3, g.VIOLET)
		g.box(16, 29, 13, 3, g.GOLD)
		for j in 5:
			hoop(g, 33 + 15 * j, 14 + j * 4, g.GOLD)
		g.cat_icon(Vector2(8, 40), 0, g.PINK)
	elif room == P.BalletAlt:
		for i in 10:
			g.label("→" if i < 5 else "←", 3 + i * 10, 36, g.GOLD)
		for x in [17, 74]:
			g.box(x, 32, 13, 12, g.INK)
			g.stamp(NOTE, x + 3, 34, {"x":g.PINK})
		g.box(0, 45, 104, 3, g.MINT)
		g.cat_icon(Vector2(52, 18), 0, g.PINK)
	elif room == P.SenderAlt:
		for y in [21, 40]:
			g.box(24, y, 23, 3, g.GOLD)
			g.box(79, y, 25, 3, g.PINK)
			g.stamp(RETURN, 55, y - 10, {"x":g.MINT})
		g.cat_icon(Vector2(37, 14), 0, g.PINK)
		g.cat_icon(Vector2(89, 33), 1, g.MINT)
		shield(g, 75, 32, 7)
	elif archery:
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
	var room = run.room
	var ready = run.precision.lined_up
	var advanced = room == P.ArrowAlt
	for i in room.X.size():
		var center = room.center(i, run.ticks).round()
		var x = center.x
		var y = center.y
		var c = g.MINT if ready or i < run.passed else g.GOLD
		var mid = room.MID[i] if advanced else [72, 89, 117][i]
		var reach = 25 if advanced else 30
		for j in range(-reach, reach + 1, 5):
			g.box(x, mid + j, 1, 2, Color(g.MILK, 0.42))
		hoop(g, x, y, c)
		if i < run.passed:
			g.stamp(BLOOM, x - 4, y - 5, {"x":g.MILK,"y":g.MINT})
		else:
			badge(g, x, y - 24, str(i + 1), c)
	if not run.passed and not run.precision.missile:
		var perch = 74 if advanced else 40
		var floor_y = 96 if advanced else 85
		var climb = advanced and g.game.sim.players[0].pos.y > floor_y * 4
		var c = g.MINT if ready else g.GOLD
		badge(g, perch, floor_y + 12, "FIRE!" if ready else "↑ HERE" if climb else "LINE UP", c)
		for j in 5:
			g.box(perch - 12 + 5 * j, floor_y + 1, 4, 2, c)
		if climb:
			for j in 3:
				g.label("↑", 37 + 5 * j, 123 - 7 * j, g.GOLD)
	if run.precision.missile:
		var a = run.precision.missile
		var pos = g.game.screen_pos(a)
		for i in range(3, 15, 2):
			var tail = (pos - a.v.normalized() * i * 2).round()
			g.box(tail.x, tail.y, 2, 1, g.GOLD)


func barrage(g, run):
	var t = run.ticks
	var room = run.room
	var idx = room.wave(t)
	var twin = room == P.BalletAlt
	var stride = 8 if twin else 10
	for i in range(0, 320, stride):
		var beat = floori(float(i) / stride) + 1
		var tint = g.MINT if t >= beat * 60 else g.VIOLET
		g.box(i, 17, stride - 1, 3 if beat % 8 == 0 else 2, tint)
	if idx < 0:
		if not t:
			badge(g, 160, 58, "TWIN SWEEPS" if twin else "DODGE THE BEAT", g.GOLD)
		return
	var x = room.WAVES[idx][1]
	var age = t - room.WAVES[idx][0]
	var c = g.GOLD if age < -30 else g.PINK
	var rects = room.lanes(idx, age)
	if x:
		for rect in rects:
			g.box(rect.position.x, 23, rect.size.x, 117, Color(g.PINK, 0.20))
			for j in range(int(rect.position.x) + 7, int(rect.end.x) - 5, 14):
				g.label("↓", j, 26 + posmod(age, 16), c)
				g.label("↓", j, 122, c)
		for edge in [rects[0].end.x, rects[1].position.x]:
			for y in range(23, 140, 7):
				g.box(edge - 1, y, 2, 5, g.MINT)
		g.box(rects[0].end.x, 140, room.gap(idx) * 2, 3, g.MINT)
		badge(g, x, 60, "SAFE", g.MINT)
	else:
		g.box(0, 124, 320, 16, Color(g.PINK, 0.38))
		for i in 20:
			var right = i < 10 if twin else idx % 2 == 0
			g.label("→" if right else "←", i * 16 + 5, 130, c)
		badge(g, 160, 60, "→ JUMP ←" if twin else "JUMP ↑", c)
	if age < 0:
		var width = roundi(-age * 48.0 / room.WARNING)
		g.box((x if x else 160) - width / 2, 73, width, 2, c)
		return
	for rect in rects:
		var start = rect.position
		g.box(start.x, start.y, rect.size.x, rect.size.y, g.INK)
		g.box(start.x, start.y + 1, rect.size.x, rect.size.y - 2, g.PINK)
		for xx in range(int(start.x) + 4, int(rect.end.x) - 6, 12):
			g.stamp(NOTE, xx, start.y + 3, {"x":g.MILK})


func shield(g, x, y, radius):
	for j in range(-radius, radius + 1):
		var dx = roundi(5.0 * j * j / (radius * radius))
		g.box(x + dx - 2, y + j - 1, 6, 3, g.INK)
		g.box(x + dx - 1, y + j - 1, 4, 1, g.MINT)
		g.box(x + dx, y + j - 1, 1, 1, g.MILK)
	for side in [-1, 1]:
		g.plate(x + 2, y + radius * side - 3, 7, 5, g.GOLD, g.INK)


func summit(g, run):
	var t = run.ticks
	var room = run.room
	var advanced = room == P.SenderAlt
	var broken = run.precision.shield_break
	var returned = run.passed in [2, 4]
	var launch = run.precision.launch_tick(room)
	var c = g.MINT if returned else g.GOLD if t < launch - 30 else g.PINK
	var y = (room.DECKS[5][1] if broken else room.GUNNER.y) - 6
	if advanced:
		if not broken:
			shield(g, room.SHIELD_X, y, 15)
		elif t - broken < 36:
			for i in 8:
				var spread = Vector2.RIGHT.rotated(TAU * i / 8) * (t - broken)
				g.box(room.SHIELD_X + spread.x, room.GUNNER.y - 6 + spread.y, 3, 3, g.MINT if i % 2 else g.GOLD)
		g.label("↑", 154, 94, g.GOLD if broken else g.DIM, 2, true)
	for i in range(12, 277, 10):
		g.box(i, y, 4, 1, Color(c, 0.72))
	for x in ([157] if broken else [126, 192]):
		g.box(x - 11, y + 6, 23, 2, g.GOLD)
		g.stamp(RETURN, x - 6, y + 17, {"x":g.GOLD})
	var top = 27 if broken else 49
	if t < launch:
		var label = "READY" if not t else "INCOMING"
		if advanced:
			label = "JUMP!" if broken else "SHIELD"
		badge(g, 281, top, label, c)
		for j in 6:
			g.box(264 + j * 6, top + 14, 5, 3, c if (t - broken) * 6 >= (j + 1) * (launch - broken) else g.VIOLET)
		for x in [74, 160, 235]:
			g.label("←", x - posmod(t, 12), y - 7, c)
	else:
		badge(g, 281, top, "RETURN!" if returned else "LIVE", c)
		var a = run.precision.missile
		if a:
			var pos = g.game.screen_pos(a)
			for j in 6:
				g.box(pos.x + (-1 if returned else 1) * j * 4, pos.y - 2, 3, 5 - j / 2, c)


func goal(run):
	if not run.ticks:
		return "MOVE TO START"
	if run.room in [Arrow, P.ArrowAlt]:
		return "FIRE!" if run.precision.lined_up else "RINGS %d / %d" % [run.passed, run.room.X.size()]
	if run.room == P.SenderAlt:
		if run.precision.shield_break:
			return "CLIMB ↑" if run.ticks < run.precision.launch_tick(run.room) else "SWING!" if run.passed == 3 else "RETURN!"
		return ["BREAK SHIELD", "SWING!", "RETURN!"][mini(run.passed, 2)]
	if run.room == Sender:
		return ["GET IN LINE", "SWING!", "RETURN!"][mini(run.passed, 2)]
	for i in [2, 1, 0]:
		if run.ticks < run.room.TARGETS[i]:
			return "%s %d S" % [run.room.MEDALS[i], run.room.TARGETS[i] / run.room.HZ]
	return "GOLD"


func paint(g, run):
	if run.room in [Arrow, P.ArrowAlt]:
		archery(g, run)
	elif run.room in [Ballet, P.BalletAlt]:
		barrage(g, run)
	else:
		summit(g, run)
