extends RefCounted

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Lava = Attempt.Routes.Lava
const LavaAlt = Attempt.Routes.LavaAlt
const LavaFinal = Attempt.Routes.LavaFinal
const DeliveryAlt = Attempt.Routes.DeliveryAlt
const DeliveryFinal = Attempt.Routes.DeliveryFinal
const BOX = [
	"..#########..", ".#yyywwwyyy#.", "#yooowwwoooy#",
	"#yyyywwyyyyy#", "#yo#######oo#", "#yo#wwwww#oo#",
	"#yo#wpppw#oo#", "#yo#wwwww#oo#", "#yo#######oo#",
	"#ooooooooooo#", ".###########."
]
const FIRE = ["....y..", "...wy..", ".y.wyy.", ".yywyyy", "yywwwyy", ".yywyy.", "..yyy.."]
const PAW = [".x.x.x.", ".......", "x.xxx.x", "..xxx..", ".xxxxx.", ".xx.xx."]
const SLAG = Color("7d1e40")
const RED = Color("ed3838")
const ORANGE = Color("ff8426")
const STEEL = Color("564071")


func package(g, x, y, ready):
	g.stamp(BOX, x - 6, y - 11, {
		"#":g.INK, "w":g.MILK, "y":g.GOLD if ready else g.DIM,
		"o":ORANGE if ready else STEEL, "p":g.PINK
	})
	g.box(x + 2, y - 13, 3, 3, g.INK)
	if ready:
		g.stamp(FIRE, x + 1, y - 18, {"w":g.MILK, "y":g.GOLD if int(g.clock_time * 8) % 2 else ORANGE})


func thumbnail(g, x, y, room):
	var hot = Attempt.Routes.kind(room) == Lava
	g.draw_set_transform(Vector2(x, y))
	g.box(-1, -1, 106, 56, g.VIOLET)
	for j in 18:
		g.box(0, j * 3, 104, 3, Color("241542").lerp(Color("fc5542") if hot else Color("4477ae"), j / 17.0))
	for i in 12:
		var h = posmod(i * 19, 28) + 10
		g.box(i * 9, 54 - h, 8, h, Color("422040") if hot else Color("212052"))
		for j in range(0, h - 4, 6):
			g.box(i * 9 + 1, 56 - h + j, 4, 2, Color("b34647") if hot else STEEL)
	if hot:
		g.box(0, 47, 104, 7, RED)
		g.box(0, 47, 104, 2, g.GOLD)
		for j in 11:
			g.box(j * 9, 49 + j % 3, 6, 2, ORANGE)
	else:
		for i in 14:
			g.box(i * 7, 42, 4, 4, ORANGE if i % 2 else STEEL)
	for i in room.DECKS.size():
		var f = room.DECKS[i]
		var left = roundi(f[0] * 0.325)
		var top = roundi(f[1] * 0.325)
		var width = roundi((f[2] - f[0]) * 0.325)
		g.box(left, top, width, 4, g.INK)
		g.box(left, top, width, 1, g.GOLD if hot and i in room.LIFTS else g.MINT)
	if room in [LavaAlt, LavaFinal]:
		if room == LavaFinal:
			g.plate(0, 27, 11, 14, g.MINT)
			g.stamp(PAW, 2, 31, {"x":g.MINT})
			g.plate(89, 8, 10, 11, g.GOLD)
			g.label("3", 94, 11, g.GOLD, 1, true)
		else:
			g.plate(89, 6, 11, 14, g.MINT)
			g.stamp(PAW, 91, 10, {"x":g.MINT})
		g.plate(89, 26, 10, 11, g.GOLD)
		g.label("1", 94, 29, g.GOLD, 1, true)
		g.plate(5, 11, 10, 11, g.GOLD)
		g.label("2", 10, 14, g.GOLD, 1, true)
	elif room in [DeliveryAlt, DeliveryFinal]:
		package(g, 9, roundi(room.PACKAGE.y * 0.325), true)
		var x_post = 81 if room == DeliveryFinal else 20
		var y_post = 6 if room == DeliveryFinal else 3
		g.plate(x_post - 7, y_post, 15, 15, g.MINT)
		g.label("↓", x_post, y_post + 2, g.MINT, 2, true)
		barcode(g, 89, 24)
		if room == DeliveryFinal:
			barcode(g, 14, 5)
	elif hot:
		g.plate(4, 6, 11, 14, g.MINT)
		g.stamp(PAW, 6, 10, {"x":g.MINT})
		g.plate(89, 21, 10, 11, g.GOLD)
		g.label("!", 94, 24, g.GOLD, 1, true)
	else:
		package(g, 9, 28, true)
		g.plate(88, 8, 15, 15, g.MINT)
		g.label("↓", 95, 10, g.MINT, 2, true)
	var cat_x = 20 if room == LavaFinal else 10 if hot else 19
	g.cat_icon(Vector2(cat_x, 35), 0, g.PINK)
	g.draw_set_transform(Vector2.ZERO)


func barcode(g, x, y):
	g.plate(x, y, 12, 12, g.GOLD)
	for j in 4:
		g.box(x + 2 + j * 2, y + 3, 1, 6, g.GOLD)


func marker(g, x, y, title, tint):
	var w = title.length() * 4 + 8
	g.plate(x - w / 2, y, w, 11, tint)
	g.label(title, x, y + 3, tint, 1, true)


func molten(g, run):
	var room = run.room
	var y = room.LAVA
	g.box(0, y, 320, 18, SLAG)
	g.box(0, y, 320, 11, RED)
	g.box(0, y, 320, 6, ORANGE)
	g.box(0, y, 320, 2, g.GOLD)
	for i in 40:
		var h = roundi(2 * sin(i * 2 + g.clock_time * 6))
		g.box(i * 8, y + 2, 8, h + 3, g.GOLD)
		g.box(i * 8, y, 5, 1, g.MILK)
		g.box(i * 8 + 1, y + 6 + h, 6, 2, ORANGE)
		g.box(i * 8 + 2, y + 11 + h, 5, 2, RED)
		var age = posmod(int(g.clock_time * 28) + i * 19, 53)
		if age < 15:
			g.box(i * 8 + h, y - age, 2, 2, g.GOLD if age < 7 else ORANGE)
	for i in room.LIFTS:
		var f = g.game.sim.machines.drawn_floor(g.game.sim, i, g.game.render_fraction())
		var x = roundi(f[0] / 4)
		var top = roundi(f[1] / 4)
		var base = room.DECKS[2][1] if i == 8 else y
		for xx in [x + 4, x + 26]:
			g.box(xx, top + 6, 4, base - top - 6, g.INK)
			g.box(xx + 1, top + 6, 1, base - top - 6, g.DIM)
		g.box(x, top, 33, 8, g.INK)
		g.box(x, top, 33, 2, g.MINT)
		for j in 5:
			for k in 4:
				g.box(x + 1 + j * 6 + k, top + 3 + k, 3, 1, g.GOLD)
		g.plate(x + 11, top + 2, 12, 9, g.MINT)
		g.label("↑" if room.height(i, run.ticks + 1) < f[1] / 4 else "↓", x + 17, top + 4, g.MINT, 1, true)
	var opened = run.passed >= room.SPLITS.size() - 2
	var c = g.MINT if opened else g.DIM
	var x = room.EXIT.x
	var top = room.EXIT.y - 27
	g.plate(x - 13, top, 27, 27, c, g.NAVY)
	g.plate(x - 9, top + 4, 19, 24, g.INK)
	g.stamp(PAW, x - 3, top + 11, {"x":c})
	if not opened:
		for i in 4:
			g.box(x - 9 + i * 5, top + 5, 2, 21, STEEL)
	marker(g, x, top - 13, "EXIT", c)
	lever(g, room.SWITCH, "SWITCH" if room == Lava else "1", run.passed >= 2, true)
	if room != Lava:
		lever(g, room.SECOND, "2", run.passed >= 4, run.passed >= 2)
	if room == LavaFinal:
		lever(g, room.THIRD, "3", opened, run.passed >= 4)
	if not run.ticks:
		g.stamp(["..xx....xx..","...xx....xx.","....xx....xx","...xx....xx.","..xx....xx.."], room.SPAWN.x + 14, 116, {"x":g.GOLD})


func lever(g, pos, number, flipped, powered):
	var c = g.MINT if flipped else g.GOLD if powered else g.DIM
	var x = pos.x
	var y = pos.y
	g.box(x - 11, y - 5, 23, 5, g.INK)
	g.box(x - 9, y - 4, 19, 2, c)
	for i in 10:
		var arm = x - 1 + (1 if flipped else -1) * floori(i * 0.6)
		g.box(arm - 2, y - 7 - i, 5, 3, g.INK)
		g.box(arm - 1, y - 7 - i, 3, 2, g.MILK)
	g.plate(x - 5 + (6 if flipped else -6), y - 21, 11, 9, g.INK, c)
	marker(g, x, y - 36, "ON" if flipped else number, c)


func scanner(g, run, pos, split, title):
	var done = run.passed > split
	var active = run.passed == split and run.route.carrying
	var c = g.MINT if done else g.GOLD if active else g.DIM
	g.plate(pos.x - 12, pos.y - 22, 25, 22, c, g.NAVY)
	for i in 7:
		g.box(pos.x - 9 + i * 3, pos.y - 17, 1 + i % 2, 12, c)
	var scan_y = pos.y - 16 + roundi(5 * sin(run.ticks * 0.06))
	g.box(pos.x - 13, scan_y - 1, 27, 3, g.INK)
	g.box(pos.x - 13, scan_y, 27, 1, g.MILK)
	marker(g, pos.x, pos.y - 34, "OK" if done else title, c)


func freight(g, run):
	var t = run.ticks
	var state = run.route
	g.box(0, 144, 320, 13, g.INK)
	g.box(0, 144, 320, 2, g.MINT)
	for i in 32:
		var x = posmod(i * 10 + roundi(t * run.room.BELT_SPEED / run.room.HZ), 320)
		g.box(x, 147, 7, 7, STEEL)
		g.label("→", x + 2, 148, g.MILK)
	var ready = state.carrying
	var scan = run.room in [DeliveryAlt, DeliveryFinal]
	if scan:
		scanner(g, run, run.room.SCAN, 1, "SCAN 1" if run.room == DeliveryFinal else "SCAN")
	if run.room == DeliveryFinal:
		scanner(g, run, run.room.SECOND, 2, "SCAN 2")
	var color = g.MINT if ready and (not scan or run.passed >= run.room.SPLITS.size() - 1) else g.DIM
	var chute = run.room.CHUTE
	g.plate(chute.x - 14, chute.y - 28, 29, 28, color, g.NAVY)
	g.plate(chute.x - 11, chute.y - 16, 23, 12, g.INK)
	for j in 3:
		g.label("↓", chute.x - 8 + 7 * j, chute.y - 24, color)
	g.box(chute.x - 10, chute.y - 6, 21, 2, color)
	marker(g, chute.x, maxi(20, chute.y - 41), "CHUTE", color)
	if ready:
		var p = g.game.sim.players[0]
		var foot = g.game.screen_pos(p)
		package(g, foot.x - p.face * 9, foot.y - 5, true)
	elif run.verdict != "Clear":
		var pos = (state.last_parcel.lerp(state.parcel, g.game.render_fraction()) / 4).round()
		var hot = t >= state.recover_at
		package(g, pos.x, pos.y, hot)
		if scan and not run.passed:
			marker(g, 17, run.room.PACKAGE.y - 32, "BOX", g.GOLD)
		else:
			marker(g, clampi(pos.x, 23, 297), maxi(20, pos.y - 32), "PICK UP" if hot else "DROPPED", g.GOLD if hot else g.PINK)


func paint(g, run):
	if run.kind == Lava:
		molten(g, run)
	else:
		freight(g, run)


func fuse(g, run, left):
	var c = g.PINK if left <= 240 else g.GOLD
	g.box(0, 16, 320, 4, g.INK)
	g.box(0, 16, roundi(320.0 * left / run.room.LIMIT), 2, c)
	g.plate(169, 2, 48, 12, c)
	g.label("FUSE " + Attempt.time_text(left), 193, 6, c, 1, true)


func goal(run):
	if run.room in [LavaAlt, LavaFinal]:
		if run.passed < 4:
			return "SWITCH 1 →" if run.passed < 2 else "← SWITCH 2"
		if run.room == LavaFinal:
			return "SWITCH 3 →" if run.passed < 6 else "← EXIT"
		return "EXIT →"
	if run.kind == Lava:
		return "SWITCH →" if run.passed < 2 else "← EXIT"
	if not run.passed:
		return "← GET BOX"
	if not run.route.carrying:
		return "GET BOX!"
	if run.room == DeliveryFinal and run.passed < 3:
		return "SCAN 1 →" if run.passed < 2 else "← SCAN 2"
	if run.room == DeliveryAlt:
		return "SCAN →" if run.passed < 2 else "← CHUTE"
	return "CHUTE →"
