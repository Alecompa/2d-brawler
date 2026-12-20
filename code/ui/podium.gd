extends RefCounted

const CROWN = ["....w....", "g..ggg..g", "gg.gwg.gg", "ggggggggg", ".ooogooo.", ".ggggggg."]
const BODY = [
	"...#####...",
	"..#ccwcc#..",
	".#ccwwwcc#.",
	".#sswwwss#.",
	"..#######..",
	".#www#www#.",
	"..###.###.."
]


func dancer(g, id, x, y, first):
	var phase = g.clock_time * 6 + id * 1.7
	var jump = roundi(maxf(0, sin(phase)) * (6 if first else 2))
	var c = g.COLORS[id]
	g.box(x - 13, y - 2, 26, 2, Color(g.INK, 0.75))
	g.draw_set_transform(Vector2(x, y - jump), 0, Vector2(2, 2))
	var ink = g.palette(c)
	for i in 6:
		var h = roundi(sin(phase + i * 0.4) * i * 0.4)
		g.box(2 + i, -4 - i / 2 + h, 3, 3, g.INK)
		g.box(3 + i, -3 - i / 2 + h, 1, 1, c)
	g.stamp(BODY, -5, -7, ink)
	for side in [-1, 1]:
		var paw = roundi(side * sin(phase) * 2) - (7 if first else 5)
		g.box(side * 6 - 1, paw, 3, 3, g.INK)
		g.box(side * 6, paw + 1, 1, 1, g.MILK)
	g.cat_icon(Vector2(0, -11), g.sim.party.skins[id], c)
	g.draw_set_transform(Vector2.ZERO)
	if first:
		g.stamp(CROWN, x - 8, y - jump - 48, {"g": g.GOLD, "w": g.MILK, "o": g.PALETTE[5]}, 2)


func draw(g, ui, rows):
	var s = g.sim
	var series = g.series
	var order = range(s.scores.size())
	order.sort_custom(
		func(a, b): return s.scores[a] > s.scores[b] if s.scores[a] != s.scores[b] else a < b
	)
	if order.is_empty():
		return
	var winner = order[0]
	var count = order.size()
	var layout = [[0], [1, 0], [1, 0, 2], [1, 0, 2, 3]][count - 1]
	var width = 74 if count == 4 else 88
	g.box(0, 0, 320, 180, Color(g.INK, 0.87))
	for i in 70:
		var x = posmod(i * 113 + roundi(sin(i + g.clock_time * 2) * 6), 320)
		var y = posmod(31 * i + floori(g.clock_time * (12 + i % 13)), 133)
		var c = g.PALETTE[i % 7]
		g.box(x, y, 1 if i % 2 else 2, 1 + i % 3, c)
	g.box(0, 0, 320, 25, g.INK)
	var name = s.party.CATS[s.party.skins[winner]]
	var tags = []
	for seat in count:
		tags.append(("B%d" if g.devices[seat] == g.BOT else "P%d") % (seat + 1))
	g.label("%s  %s WINS" % [tags[winner], name], 160, 5, g.GOLD, 2, true)
	g.label("MATCH %d" % maxi(1, series.games), 34, 8, g.MINT, 1, true)
	g.label("STREAK %d" % maxi(1, series.streak), 284, 8, g.PINK, 1, true)
	g.box(0, 21, 320, 1, g.VIOLET)
	for i in count:
		var id = order[i]
		var place = order.find_custom(func(seat): return s.scores[seat] == s.scores[id])
		var accent = [g.GOLD, g.MILK, g.PALETTE[5], g.DIM][place]
		var x = 160 + layout[i] * width - (count - 1) * width / 2
		var left = x - width / 2 + 1
		var y = [82, 87, 91, 95][place]
		var c = g.COLORS[id]
		g.plate(left, y, width - 2, 142 - y, accent, g.NAVY)
		g.box(left + 2, y + 2, width - 6, 9, accent)
		g.label(
			"%d  %s %s" % [place + 1, tags[id], s.party.CATS[s.party.skins[id]]],
			x,
			y + 4,
			g.INK,
			1,
			true
		)
		g.label("%d PTS" % s.scores[id], x, y + 14, c, 2, true)
		var wins = series.wins[id]
		var total = series.points[id]
		var line = ("%d WIN  %d TOTAL" if wins == 1 else "%d WINS  %d TOTAL") % [wins, total]
		if line.length() > 17:
			line = "%d W  %d PTS" % [wins, total]
		g.label(line, x, 132, g.MILK, 1, true)
		dancer(g, id, x, y, i == 0)
		var award = s.party.award(id).replace("Return to sender", "Return").replace(
			"Parkour master", "Parkour"
		)
		g.label(award, x, 123, g.DIM, 1, true)
	g.box(0, 144, 320, 36, g.INK)
	for i in rows.size():
		var rect = Rect2(160 - 38 * rows.size() + i * 76, 147, 74, 15)
		ui.pointer.append(rect)
		var hot = ui.index == i
		g.plate(
			rect.position.x, 147, 74, 15, g.GOLD if hot else g.VIOLET, g.GOLD if hot else g.NAVY
		)
		g.label(rows[i], rect.get_center().x, 152, g.INK if hot else g.MILK, 1, true)
	g.prompts(
		(
			[["LB/RB", "MOVE"], ["A", "SELECT"]]
			if ui.pad_active(g)
			else [["<>", "MOVE"], ["ENTER", "SELECT"]]
		),
		166
	)
