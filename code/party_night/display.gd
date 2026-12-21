extends RefCounted

const Cues = preload("res://code/party_night/cues.gd")
const BOMB = [
	"....#####....",
	"....#ggg#....",
	"..##ggggg##..",
	".#gwwvvvppg#.",
	"#gwvvvvvvppg#",
	"#gwvv####ppg#",
	"#gvv######pg#",
	"#gv#######pg#",
	".#p######pg#.",
	"..#ppppppg#..",
	"...######...."
]
const SPARK = ["..g..", ".gwg.", "gwwwg", ".gwg.", "..g.."]


static func seat(g, id):
	return ("B" if g.devices[id] == g.BOT else "P") + str(id + 1)


static func heat(g, h):
	return g.PINK if h.ticks <= 240 else g.GOLD


static func card(g, h, p, x):
	if p.id != h.carrier:
		g.label("RUN", x + 57, 5, g.MINT)
		return
	var c = heat(g, h)
	g.box(x + 51, 2, 26, 11, c)
	g.label("TAG", x + 54, 5, g.INK)
	g.label(str(ceili(h.ticks / 120.0)), x + 70, 5, g.INK)
	g.box(x + 3, 13, ceili(74.0 * h.ticks / h.FUSE), 2, c)


static func marker(g, source):
	var h = source.sim.potato
	if not h.active:
		return
	var age = source.sim.elapsed - h.passed_at
	var origin = g.camera.offset
	var zoom = g.camera.zoom
	if h.receiver == h.carrier and age >= 0.0 and age < 0.26 and h.carrier >= 0:
		var pos = origin + h.contact * (zoom * 0.25)
		var radius = 4 + 19 * sqrt(age / 0.26)
		for j in 8:
			var spot = (pos + Vector2.RIGHT.rotated(j * PI / 4) * radius).round()
			var size = 2 if age < 0.13 else 1
			g.box(spot.x - size, spot.y - size, 2 * size, 2 * size, g.GOLD if j % 2 else g.MILK)
	if h.carrier < 0:
		return
	var p = source.sim.players[h.carrier]
	var point = origin + source.screen_pos(p) * zoom
	var top = point.y - g.tag_height(p, source.collection.looks[p.id]) * zoom
	var c = heat(g, h)
	var flash = h.ticks % Cues.beat(h.ticks) < 5
	var ink = {"#":g.INK, "v":g.VIOLET, "w":g.MILK, "g":c, "p":g.MILK if flash else g.PINK}
	var x = clampi(roundi(point.x), 8, 301)
	var y = clampi(roundi(top) - 16 - int(flash), 22, 145)
	var beside = top < 36
	var left = point.x >= 160
	if beside:
		x = clampi(roundi(point.x) + (-20 if left else 20), 8, 301)
		y = clampi(roundi(point.y) - 12, 22, 145)
	g.box(x - 8, y + 2, 17, 8, Color(c, 0.32 if flash else 0.14))
	g.box(x - 5, y, 11, 12, Color(c, 0.22))
	g.stamp(BOMB, x - 6, y, ink)
	var wick = ceili(14.0 * h.ticks / h.FUSE)
	g.box(x, y - 3, wick + 2, 3, g.INK)
	g.box(x + 1, y - 2, wick, 1, c)
	g.stamp(SPARK, x + wick - 1, y - 4, ink)
	if flash:
		g.box(x + wick + 4, y - 5, 1, 1, g.MILK)
	var tag_x = x - 17 if beside and left else x + 7
	g.box(tag_x, y + 2, 10, 7, g.INK)
	g.label(seat(g, p.id), tag_x + 1, y + 3, g.COLORS[p.id])
	if beside:
		var arrow = ["g..", "gg.", "ggg", "gg.", "g.."] if left else ["..g", ".gg", "ggg", ".gg", "..g"]
		g.stamp(arrow, x + (8 if left else -10), y + 4, ink)
	else:
		g.stamp(["ggggg", ".ggg.", "..g.."], x - 2, y + 11, ink)


static func strip(g, h):
	if g.mode == "ready":
		g.plate(94, 161, 132, 16, g.INK, g.GOLD)
		g.label(seat(g, h.carrier) + "  TAG A CAT!", 160, 164, g.INK, 2, true)
		return
	var c = heat(g, h)
	var time = ceili(h.ticks / 12.0)
	var title = seat(g, h.carrier) + " TAG"
	if h.receiver == h.carrier and g.sim.elapsed - h.passed_at < 0.7:
		title = seat(g, h.sender) + " > " + seat(g, h.receiver)
	g.plate(114, 161, 92, 17, c, g.INK)
	g.label(title, 120, 165, g.MILK)
	g.label("%d.%d" % [time / 10, time % 10], 178, 163, c, 2)
	g.box(118, 174, 84, 2, g.NAVY)
	g.box(118, 174, ceili(84.0 * h.ticks / h.FUSE), 2, c)


static func result(g, h):
	var last = h.out.back()
	if last != h.victim:
		return seat(g, last) + " OUT"
	if last == h.receiver:
		return seat(g, h.sender) + " TAGGED " + seat(g, last)
	return seat(g, last) + " BURST"
