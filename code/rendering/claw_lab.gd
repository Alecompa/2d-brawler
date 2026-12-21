extends "res://code/rendering/pixels.gd"

# Cache the masonry and steelwork in this canvas item. Only moving machinery,
# indicators and targets need to be submitted again during play.
const Plans = preload("res://assets/maps/claw_lab.gd")
const STEEL = Color("373653")
const RUST = Color("ff9550")
const RECESS = Color("0d0d22")
const LAMP = Color("fff3bc")
const CAT = [
	"#.......#", "##.....##", "#########", "#########", "#.......#",
	"#.##.##.#", "#.......#", ".#######.", "...###..."
]
const PLATE = [
	"....#####....", "..##wwwww##..", ".#wwrrrrrww#.", ".#wrrwwwrrw#.",
	"#wrrwwwwwrrw#", "#wrwwrrrwwrw#", "#wrwwrrrwwrw#", "#wrwwrrrwwrw#",
	"#wrrwwwwwrrw#", ".#wrrwwwrrw#.", ".#wwrrrrrww#.", "..##wwwww##..",
	"....#####...."
]
const RANGE_LIGHT = Color("35e2d4")
const ACCENT = Color("ff9046")
var active = false


func select(enabled):
	if active != enabled:
		active = enabled
		queue_redraw()


func lamp(x, y, width, tint):
	for i in 5:
		box(x - i * 2, y + i * 6, width + i * 4, 6, Color(tint, 0.075 - i * 0.014))
	box(x - 3, y - 3, width + 6, 5, INK)
	box(x, y - 1, width, 3, tint.darkened(0.35))
	box(x + 2, y, width - 4, 1, LAMP)


func fan(x, y):
	for i in 4:
		draw_circle(Vector2(x, y), [33, 30, 28, 26][i], [INK, STEEL, NAVY, RECESS][i])
	for i in 6:
		var v = Vector2.RIGHT.rotated(i * TAU / 6)
		for j in range(5, 25, 2):
			var p = (v.rotated(j * 0.028) * j).round()
			box(x + p.x - 3, y + p.y - 3, 7, 7, Color("262342"))
	for i in range(-20, 21, 5):
		box(x - 24, y + i, 48, 1, INK)
	plate(x - 5, y - 5, 11, 11, STEEL, INK)
	box(x - 1, y - 1, 3, 3, ACCENT.darkened(0.5))


func conduit(x, width):
	box(x, 0, width, 438, INK)
	box(x + 2, 0, width - 4, 438, Color("252342"))
	box(x + 3, 0, 2, 438, STEEL)
	for y in range(34, 436, 76):
		box(x - 2, y, width + 4, 8, INK)
		box(x - 1, y + 1, width + 2, 4, STEEL)
		for edge in [x, x + width - 2]:
			box(edge, y + 2, 2, 2, VIOLET)


func signboard(x, y, title, tint):
	plate(x - 42, y - 13, 84, 26, STEEL, INK)
	stamp(CAT, x - 38, y - 9, {"#":tint}, 2)
	label(title, x + 10, y - 5, tint, 2, true)
	box(x - 15, y + 8, 52, 1, tint.darkened(0.5))


func _draw():
	if not active:
		return
	box(-32, -40, 1024, 620, RECESS)
	var pipe = Color("342038")
	var back = Color("20152c")
	for row in 14:
		for col in 16:
			var x = col * 68 - (34 if row % 2 else 0)
			var y = row * 34
			box(x, y, 67, 33, back)
			box(x + 1, y, 65, 1, Color(STEEL, 0.4))
			for j in [3, 62]:
				box(x + j, y + 3, 2, 2, RECESS)
	for y in [27, 127, 235, 343]:
		box(0, y, 960, 14, INK)
		box(0, y + 2, 960, 9, pipe)
		box(0, y + 3, 960, 1, ACCENT.darkened(0.7))
		for x in range(20, 960, 47):
			box(x, y - 1, 6, 16, INK)
			box(x + 1, y, 3, 13, STEEL)
	for x in [283, 480, 677]:
		box(x - 35, 0, 70, 438, INK)
		for dx in [-26, -19, 17, 24]:
			box(x + dx, 0, 3, 438, STEEL)
			box(x + dx, 0, 1, 438, pipe)
		for y in range(8, 440, 27):
			box(x - 32, y, 64, 3, NAVY)
			box(x - 12, y + 5, 24, 11, pipe)
			box(x - 9, y + 8, 18, 3, ACCENT.darkened(0.6))
	for x in [16, 112, 232, 353, 595, 716, 836, 932]:
		conduit(x, 12)
	for x in [172, 788]:
		fan(x, 157)
		fan(x, 342)
		signboard(x, 91, "LIFT", ACCENT)
	signboard(480, 83, "SHAFT", ACCENT)
	for i in 3:
		signboard(480, 230 + i * 72, ["POWER", "TOOLS", "BASICS"][i], GOLD)
	for x in range(8, 960, 96):
		lamp(x, 17, 35, ACCENT)
		for i in 96:
			var sag = roundi(15 * sin(PI * i / 96.0))
			box(x + i, 3 + sag, 1, 2, INK)
			box(x + i, 2 + sag / 2, 1, 1, STEEL)
	for lift in Plans.CARRIERS:
		for dx in [6, lift[2] - 6]:
			if lift[4]:
				box(lift[0] + dx, lift[1] - lift[4], 2, lift[4] * 2, VIOLET)
		if lift[3]:
			box(lift[0] - lift[3], lift[1] + 3, 2 * lift[3] + lift[2], 2, VIOLET)
	for x in [65, 895]:
		fan(x, 161)
		fan(x, 285)
		for y in [90, 207, 362]:
			lamp(x - 15, y, 30, ACCENT)
	shooting_range()
	for ledge in Plans.DECKS:
		deck(self, ledge[0], ledge[1], ledge[2] - ledge[0], false)


func shooting_range():
	var floor_y = Plans.RANGE_FLOOR
	box(0, 445, 960, 70, Color("10192e"))
	for x in range(0, 960, 60):
		box(x, 448, 59, 64, Color("15263a"))
		box(x + 2, 448, 55, 62, Color("10192e"))
		for j in 6:
			box(x + 4, 480 + j * 5, 51, 2, Color("182238"))
		if x % 120 == 0:
			lamp(x + 46, 451, 28, RANGE_LIGHT)
	for x in range(0, 960, 32):
		box(x, floor_y + 8, 31, 23, STEEL)
		box(x + 2, floor_y + 10, 27, 20, INK)
		for j in 5:
			box(x + 4, floor_y + 12 + j * 3, 23, 1, Color("19314a"))
		if x % 96 == 0:
			box(x + 4, floor_y + 12, 23, 2, RANGE_LIGHT)
	for x in range(0, 960, 8):
		box(x, floor_y + 2, 1, 4 if x % 32 == 0 else 2, LAMP)
	signboard(480, 470, "RANGE", RANGE_LIGHT)
	for side in [-1, 1]:
		for i in 3:
			var x = 480 + side * 16
			for j in 4:
				box(x + j - 1, 418 + i * 5 - j, 2, 1, RANGE_LIGHT)
				box(x - j, 418 + i * 5 - j, 2, 1, RANGE_LIGHT)
		for dist in [100, 200, 300, 400]:
			var x = 480 + side * dist
			label(str(dist), x, floor_y - 23, Color("367783"), 1, true)
			box(x, floor_y - 14, 1, 14, Color("285366"))
		for i in 3:
			var x = 480 + side * (48 + i * 7)
			for j in 9:
				box(x - side * abs(j - 4), 465 + j, 2, 1, RANGE_LIGHT.darkened(i * 0.23))


func deck(g, x, y, w, moving):
	var trim = GOLD if moving else (RANGE_LIGHT if y > 438 else ACCENT)
	g.box(x - 1, y, w + 2, 9, INK)
	g.box(x, y + 2, w, 5, STEEL)
	g.box(x, y, w, 2, trim.darkened(0.32))
	g.box(x, y, w, 1, trim.lightened(0.32))
	for dx in range(5, w - 5, 11):
		g.box(x + dx, y + 4, 5, 2, INK)
	for edge in [x, x + w - 11]:
		g.box(edge, y + 2, 11, 5, INK)
		for j in 4:
			g.box(edge + 4 - j, y + 2 + j, 2, 1, trim)
			g.box(edge + 9 - j, y + 2 + j, 2, 1, trim)
		g.box(edge + 2, y + 8, 7, 3, NAVY)
		g.box(edge + 3, y + 8, 4, 1, trim.darkened(0.4))


func paint(g, s, alpha, debug):
	for slot in s.machines.movers:
		var f = s.machines.drawn_floor(s, slot, alpha)
		deck(g, roundi(f[0] / 4.0), roundi(f[1] / 4.0), roundi((f[2] - f[0]) / 4.0), true)
	for t in s.dojo.targets:
		var p = (t.last.lerp(t.pos, alpha) / 4).round()
		var tint = Color("ff354d")
		if t.travel != Vector2.ZERO:
			tint = Color("ff45b1")
			var start = (t.origin - t.travel) / 4
			for i in range(0, int(t.travel.length() / 2) + 1, 5):
				var dot = start + t.travel.normalized() * i
				g.box(dot.x, dot.y, 2, 2, Color(tint, 0.48))
			g.box(p.x - 3, p.y - 11, 7, 3, INK)
			g.box(p.x - 2, p.y - 10, 5, 1, tint)
		else:
			g.box(p.x - 5, p.y + 5, 11, 2, INK)
		if t.cooldown > 0:
			g.box(p.x - 6, p.y + 4, 13, 3, INK)
			g.box(p.x - 5, p.y + 5, roundi(11 * (1 - t.cooldown / s.dojo.RESET)), 1, MINT)
			if t.cooldown > 0.68:
				g.label("+1", p.x, p.y - 5 - roundi(16 * (s.dojo.RESET - t.cooldown)), g.COLORS[t.owner], 1, true)
		else:
			g.stamp(PLATE, p.x - 6, p.y - 6, {"#":INK, "w":MILK, "r":tint})
			if debug:
				g.draw_rect(Rect2(p - Vector2(7, 7), Vector2(14, 14)), MINT, false)
