extends "res://pixels.gd"

var clock_time = 0.0
const HEAD = [
	".##.......##.",
	".#w#.....#w#.",
	".#cc#####cc#.",
	"#sccwwwwcccS#",
	"#scccccccccS#",
	"#Sc##########",
	"#Sc##ww###ww#",
	"#Sc##ww###ww#",
	"#SS##########",
	".##ssccccss#.",
	"...########.."
]
const HERO = [
	"...##...........##...",
	"...#w#.........#w#...",
	"...#cw#.......#wc#...",
	"...#cSc#######cSc#...",
	"..#wcSccwwwwwccScw#..",
	"..#cccccwccccccccc#..",
	".#scScccccccccScccS#.",
	".#scSScccccccSScccS#.",
	".#sc###############..",
	"##S##SSSSSSSSSSSSS##.",
	"#cS#S####w######w###.",
	"#cS#S###ww#####ww###.",
	"#SS#S###ww#####ww###.",
	".#S##SSSSSSSSSSSSS##.",
	".#scc##############..",
	"..##sscccwwwwccss#...",
	"..#w##############...",
	"..#ccwwwwwwwwwwcc#...",
	"...#sscccccccsss#....",
	"...##SSSSSwwSSS##....",
	"...#sc#SSSwwSS#c#....",
	"..#ccc#########cc#...",
	"..#sss#......#sss#...",
	"..#####......#####..."
]
const ARMS = [
	[
		"..######....",
		"###########.",
		"#wwwwwwwwS##",
		"#ccSSSSccSc#",
		"##SS########",
		".#cS#.......",
		".###........"
	],
	[
		"..##.......",
		"..#c##.....",
		"..#w#c#....",
		"..#w.#c#...",
		"..#w.#c#.c.",
		"#wwwwwwwwww",
		"..#w.#c#.c.",
		"..#w.#c#...",
		"..#w#c#....",
		"..#c##.....",
		"..##......."
	],
	[
		".....w.c.",
		"....ccw..",
		"...###...",
		"..#SSS#..",
		".#cwSSS#.",
		"#cwSSSSS#",
		"#cSSccSS#",
		"#SSSSSSS#",
		".#SSSSS#.",
		"..#####.."
	],
	[
		"..####.........",
		"###############",
		"#ccccwwwwwwwSc#",
		"#ssSSSSSSSSSSc#",
		"###S#cccc######",
		"..##.####......"
	]
]


func palette(c):
	return {"#": INK, "S": Color("392557"), "s": c.darkened(0.37), "w": MILK, "c": c}


func hero(x, y, id, d):
	var c = COLORS[id]
	var pal = palette(c)
	var bob = round(sin(clock_time * 3 + id) * 0.65)
	draw_set_transform(Vector2(x, y), 0, Vector2(d, 1))
	for i in 17:
		var top = -16 + round(2 * sin(i * 0.32 - clock_time * 6)) + bob
		box(-15 - i, top, 1, 6, INK)
		box(-15 - i, top + 1, 1, 3, c)
	stamp(HERO, -20, -48 + bob, pal, 2)
	if fmod(clock_time + id * 1.7, 4.3) < 0.12:
		box(-6, -28 + bob, 20, 4, INK)
	# Visor reflection sweeps across the glass in discrete steps.
	var shine = int(fmod(clock_time * 18 + id * 31, 86))
	if shine < 22:
		for i in 3:
			box(-10 + shine - i, -28 + bob + i * 2, 2, 2, Color(c, 0.38))
	box(-20, -25 + bob, 2, 3, c)
	box(-17, -25 + bob, 1, 3, c)
	box(-16, -2, 10, 2, INK)
	box(6, -2, 10, 2, INK)
	stamp(ARMS[3 if id % 2 == 0 else 0], 10, -18 + bob, palette(GOLD if id % 2 == 0 else MINT), 2)
	stamp([".###.", "#wcS#", "#ccS#", ".###."], 9, -12 + bob, pal, 2)
	draw_set_transform(Vector2.ZERO)


func weapon(pos, g, aim = Vector2.RIGHT):
	var d = -1 if aim.x < 0 else 1
	var rows = ARMS[g]
	var angle = atan2(aim.y, abs(aim.x))
	draw_set_transform(pos.round(), angle * d, Vector2(d, 1))
	stamp(
		rows,
		-floor(rows[0].length() * 0.5),
		-floor(rows.size() * 0.5),
		palette([MINT, GOLD, PINK, Color("ff8640")][g])
	)
	draw_set_transform(Vector2.ZERO)


func fighter(p, pos, debug_boxes, is_bot = false):
	var c = COLORS[p.id]
	var pal = palette(c)
	var run = abs(p.v.x) > 45
	var step = int(p.stride) % 6
	var bob = ([0, 1, 0, 0, 1, 0][step] if run else 0) if p.ground else -1
	if p.land > 0:
		bob = 2
	var d = p.face
	draw_set_transform(pos, 0, Vector2(d, 1))
	var wave = round(sin(clock_time * 9 + p.id))
	box(-9, -5, 6, 2, INK)
	box(-10, -8 + wave, 2, 5 - wave, INK)
	box(-9, -7 + wave, 1, 4 - wave, c)
	box(-8, -4, 5, 1, c)
	if run:
		box(-12, -8 + bob + wave, 7, 2, c)
		box(-10, -6 + bob + wave, 3, 1, pal.s)
	for side in [-1, 1]:
		var reach = [4, 2, 1, 4, 2, 1][step] if run else 3
		var lift = 0
		if not p.ground:
			lift = 2 if side == -1 else 1
			reach = 4
		elif run and side * (step - 2.5) > 0:
			lift = 1
		box(side * reach - 2, -3 - lift, 4, 3, INK)
		box(side * reach - 1, -2 - lift, 2, 1, c)
	box(-4, -8 + bob, 8, 6, INK)
	box(-2, -5 + bob, 5, 2, pal.S)
	box(0, -5 + bob, 2, 2, MILK)
	box(-5, -7 + bob, 10, 2, c)
	var rows = HEAD
	if fmod(clock_time + p.id, 3.8) < 0.09:
		rows = HEAD.duplicate()
		rows[6] = rows[8]
	stamp(rows, -6, -16 + bob, pal)
	draw_set_transform(Vector2.ZERO)
	if p.gun >= 0:
		weapon(pos + Vector2(0, -5) + p.aim * (7 - round(p.kick * 18)), p.gun, p.aim)
		if p.kick > 0.045:
			var flash = pos + Vector2(0, -5) + p.aim * 14
			stamp(
				["..c..", ".cwc.", "cwwwc", ".cwc.", "..c.."],
				flash.x - 2,
				flash.y - 2,
				palette(GOLD)
			)
	if pos.y > 39:
		var tx = clampi(pos.x, 6, 314)
		box(tx - 5, pos.y - 25, 11, 7, INK)
		label(("B" if is_bot else "P") + str(p.id + 1), tx - 3, pos.y - 24, c)
		box(tx - 1, pos.y - 18, 3, 1, c)
	if debug_boxes:
		draw_rect(Rect2(pos - Vector2(4, 11), Vector2(9, 11)), Color.RED, false, -1)


func ledge(x, y, w, accent):
	box(x, y, w, 7, INK)
	box(x + 2, y + 7, w - 4, 2, INK)
	box(x + 5, y + 9, w - 10, 1, INK)
	box(x, y, w, 1, MILK)
	box(x, y + 1, w, 1, accent)
	box(x + 1, y + 2, w - 2, 1, accent.darkened(0.5))
	box(x + 2, y + 3, w - 4, 4, Color("302950"))
	for i in range(x + 9, x + w - 9, 6):
		box(i, y + 4, 4, 2, INK)
		box(i + 1, y + 4, 2, 1, VIOLET)
	for i in [x + 1, x + w - 7]:
		box(i, y + 3, 6, 4, INK)
		box(i + 1, y + 4, 4, 1, accent)
		box(i + 1, y + 5, 2, 1, accent)
	box(x + 6, y + 8, w - 12, 1, Color(accent, 0.34))
	box(x + w * 0.5 - 4, y + 8, 8, 1, accent)
	if y >= 154:
		box(x, y + 7, w, 16, INK)


const LOGO = {
	"F": ["111111", "111111", "110000", "111110", "110000", "110000", "110000"],
	"U": ["110011", "110011", "110011", "110011", "110011", "111111", "011110"],
	"S": ["011111", "111111", "110000", "011110", "000011", "111111", "111110"],
	"E": ["111111", "111111", "110000", "111110", "110000", "111111", "111111"],
	"C": ["011111", "111111", "110000", "110000", "110000", "111111", "011111"],
	"A": ["011110", "111111", "110011", "111111", "111111", "110011", "110011"],
	"T": ["111111", "111111", "001100", "001100", "001100", "001100", "001100"]
}


func logo():
	for layer in 3:
		for i in 8:
			var x = 74 + i * 21 + (7 if i > 3 else 0)
			var col = MINT if i < 4 else PINK
			var letter = LOGO["FUSECATS"[i]]
			for y in 21:
				var tone = [
					INK,
					col.darkened(0.54),
					MILK if y < 9 else col.lightened(0.32) if y < 12 else col
				][layer]
				var b = 2 if layer == 0 else 0
				for k in 6:
					if letter[int(y / 3.0)][k] == "1":
						box(
							x + k * 3 + floor((20 - y) / 4.0) - b,
							29 + y + [2, 3, 0][layer] - b,
							3 + b * 2,
							1 + b * 2,
							tone
						)
	for side in 2:
		draw_set_transform(Vector2(side * 320, 0), 0, Vector2(1 - 2 * side, 1))
		for j in 3:
			box(49 + j * 5, 34 + j * 5, 21 - j * 4, 2, [PINK, MILK, MINT][j])
		draw_set_transform(Vector2.ZERO)
