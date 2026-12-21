extends RefCounted

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Lava = Attempt.Routes.Lava
const Delivery = Attempt.Routes.Delivery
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
	var hot = room == Lava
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
		g.box(left, top, width, 1, g.GOLD if hot and i in Lava.LIFTS else g.MINT)
	if hot:
		g.plate(4, 6, 11, 14, g.MINT)
		g.stamp(PAW, 6, 10, {"x":g.MINT})
		g.plate(89, 21, 10, 11, g.GOLD)
		g.label("!", 94, 24, g.GOLD, 1, true)
	else:
		package(g, 9, 28, true)
		g.plate(88, 8, 15, 15, g.MINT)
		g.label("↓", 95, 10, g.MINT, 2, true)
	g.cat_icon(Vector2(10 if hot else 19, 35), 0, g.PINK)
	g.draw_set_transform(Vector2.ZERO)


func marker(g, x, y, title, tint):
	var w = title.length() * 4 + 8
	g.plate(x - w / 2, y, w, 11, tint)
	g.label(title, x, y + 3, tint, 1, true)


func molten(g, run):
	var y = Lava.LAVA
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
	for i in Lava.LIFTS:
		var f = g.game.sim.machines.drawn_floor(g.game.sim, i, g.game.render_fraction())
		var x = roundi(f[0] / 4)
		var top = roundi(f[1] / 4)
		for xx in [x + 4, x + 26]:
			g.box(xx, top + 6, 4, y - top - 6, g.INK)
			g.box(xx + 1, top + 6, 1, y - top - 6, g.DIM)
		g.box(x, top, 33, 8, g.INK)
		g.box(x, top, 33, 2, g.MINT)
		for j in 5:
			for k in 4:
				g.box(x + 1 + j * 6 + k, top + 3 + k, 3, 1, g.GOLD)
		g.plate(x + 11, top + 2, 12, 9, g.MINT)
		g.label("↑" if Lava.height(i, run.ticks + 1) < f[1] / 4 else "↓", x + 17, top + 4, g.MINT, 1, true)
	var opened = run.passed >= 2
	var c = g.MINT if opened else g.DIM
	g.plate(14, 33, 27, 27, c, g.NAVY)
	g.plate(18, 37, 19, 24, g.INK)
	g.stamp(PAW, 24, 44, {"x":c})
	if not opened:
		for i in 4:
			g.box(18 + i * 5, 38, 2, 21, STEEL)
	marker(g, 27, 20, "EXIT", c)
	g.box(280, 93, 23, 5, g.INK)
	g.box(282, 94, 19, 2, g.MINT if opened else g.GOLD)
	for i in 10:
		var x = 290 + (1 if opened else -1) * floori(i * 0.6)
		g.box(x - 2, 91 - i, 5, 3, g.INK)
		g.box(x - 1, 91 - i, 3, 2, g.MILK)
	g.plate(286 + (6 if opened else -6), 77, 11, 9, g.INK, g.MINT if opened else g.GOLD)
	marker(g, 291, 62, "ON" if opened else "SWITCH", g.MINT if opened else g.GOLD)
	if not run.ticks:
		g.stamp(["..xx....xx..","...xx....xx.","....xx....xx","...xx....xx.","..xx....xx.."], 40, 116, {"x":g.GOLD})


func freight(g, run):
	var t = run.ticks
	var state = run.route
	g.box(0, 144, 320, 13, g.INK)
	g.box(0, 144, 320, 2, g.MINT)
	for i in 32:
		var x = posmod(i * 10 + roundi(t * Delivery.BELT_SPEED / Delivery.HZ), 320)
		g.box(x, 147, 7, 7, STEEL)
		g.label("→", x + 2, 148, g.MILK)
	var ready = state.carrying
	var color = g.MINT if ready else g.DIM
	g.plate(281, 42, 29, 28, color, g.NAVY)
	g.plate(284, 54, 23, 12, g.INK)
	for j in 3:
		g.label("↓", 287 + 7 * j, 46, color)
	g.box(285, 64, 21, 2, color)
	marker(g, 295, 29, "CHUTE", color)
	if ready:
		var p = g.game.sim.players[0]
		var foot = g.game.screen_pos(p)
		package(g, foot.x - p.face * 9, foot.y - 5, true)
	elif run.verdict != "Clear":
		var pos = (state.last_parcel.lerp(state.parcel, g.game.render_fraction()) / 4).round()
		var hot = t >= state.recover_at
		package(g, pos.x, pos.y, hot)
		marker(g, clampi(pos.x, 23, 297), maxi(20, pos.y - 32), "PICK UP" if hot else "DROPPED", g.GOLD if hot else g.PINK)


func paint(g, run):
	if run.room == Lava:
		molten(g, run)
	else:
		freight(g, run)


func fuse(g, run, left):
	var c = g.PINK if left <= 240 else g.GOLD
	g.box(0, 16, 320, 4, g.INK)
	g.box(0, 16, roundi(320.0 * left / Delivery.LIMIT), 2, c)
	g.plate(169, 2, 48, 12, c)
	g.label("FUSE " + Attempt.time_text(left), 193, 6, c, 1, true)
