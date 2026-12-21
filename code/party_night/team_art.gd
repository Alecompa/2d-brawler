extends RefCounted

const NAMES = ["SUN", "MOON"]
const SUN = ["....a....", ".a.....a.", "...aaa...", "..awwaa..", "a.awaaa.a",
	"..aaaaa..", "...aaa...", ".a.....a.", "....a...."]
const MOON = ["...aaa...", "..awa....", ".awa...w.", "awaa.....", "aaaa.....",
	"aaaaa...a", ".aaaaaaa.", "..aaaaa..", "...aaa..."]


static func tint(g, side):
	return g.GOLD if side == 0 else g.MINT


static func emblem(g, side, x, y, size = 1):
	g.stamp(SUN if side == 0 else MOON, x - 4 * size, y - 4 * size,
		{"a":tint(g, side), "w":g.MILK}, size)


static func card(g, lineup, seat):
	var side = lineup.sides[seat]
	var x = 46 + seat * 76
	var c = tint(g, side)
	var y = 44
	g.plate(x + 19, y, 15, 15, c, g.INK)
	emblem(g, side, x + 26, y + 7)
	if seat >= g.devices.size():
		g.label("BOT ON PLAY", x, 82, c, 1, true)


static func markers(g, source):
	var teams = source.sim.teams
	if not teams.active:
		return
	var occupied = []
	for p in source.sim.players:
		if not p.alive:
			continue
		var point = g.camera.offset + source.screen_pos(p) * g.camera.zoom
		var top = point.y - g.tag_height(p, source.collection.looks[p.id]) * g.camera.zoom
		var x = clampi(roundi(point.x), 12, 307)
		var y = roundi(top) - 13
		if y < 17:
			x = clampi(x + (21 if x < 160 else -21), 12, 307)
			y = roundi(point.y) - 13
		y = clampi(y, 17, 153)
		# Stack labels during a crossing. Keep each label at its cat's X.
		for step in [0, -13, -26, -39, 13, 26, 39]:
			var r = Rect2i(x - 11, y + step, 23, 12)
			if r.position.y < 17 or r.end.y > 165:
				continue
			if not occupied.any(func(other): return r.intersects(other)):
				occupied.append(r)
				y += step
				break
		var c = g.COLORS[p.id]
		g.box(x - 11, y, 23, 11, g.INK)
		emblem(g, teams.sides[p.id], x - 5, y + 5)
		g.label(("B" if g.devices[p.id] == g.BOT else "P") + str(p.id + 1), x + 2, y + 3, c)
		g.box(x - 1, y + 11, 3, 1, c)


static func hud(g):
	var s = g.sim
	var t = s.teams
	var points = t.totals(s)
	var goal = s.goal_label()
	if s.party.fixed_rounds:
		goal = "OT" if s.round_no > s.tune.Wins else "RD %d/%d" % [s.round_no, s.tune.Wins]
	g.plate(91, 166, 138, 14, g.VIOLET, g.INK)
	g.label(goal, 160, 171, g.MILK, 1, true)
	for side in 2:
		var x = 101 + side * 118
		emblem(g, side, x, 172)
		g.label("%02d" % points[side], 120 + side * 80, 168, tint(g, side), 2, true)
	if g.mode == "ready":
		g.plate(79, 69, 162, 40, g.VIOLET, g.INK)
		for side in 2:
			var x = 119 + side * 82
			emblem(g, side, x - 19, 80)
			g.label(NAMES[side], x + 5, 76, tint(g, side), 2, true)
			var pair = t.members(side)
			var names = []
			for i in pair:
				names.append(("B" if g.devices[i] == g.BOT else "P") + str(i + 1))
			g.label(" + ".join(names), x, 92, g.MILK, 1, true)
		g.label("VS", 160, 79, g.DIM, 1, true)
		g.label("FRIENDLY FIRE " + ("ON" if t.friendly else "OFF"), 160, 101,
			g.PINK if t.friendly else g.DIM, 1, true)
	elif g.mode == "result" and s.slow <= 0:
		var w = s.winner
		var next = "MATCH COMPLETE" if s.champion() >= 0 else "NEXT ARENA"
		if s.party.fixed_rounds and s.round_no >= s.tune.Wins and s.champion() < 0:
			next = "TIED / OVERTIME"
		if w < 0:
			g.banner("DRAW", "BOTH TEAMS OUT", g.MILK)
		else:
			var side = t.sides[w]
			g.banner(NAMES[side] + " WINS", next, tint(g, side))


static func podium(g, stage, tags):
	var s = g.sim
	var t = s.teams
	var win = t.sides[s.champion()]
	var points = t.totals(s)
	var bob = roundi(2 * sin(stage.elapsed * TAU / 0.8))
	var c = tint(g, win)
	g.label(NAMES[win] + " WINS!", 160, 5, c, 2, true)
	for sign in [-1, 1]:
		emblem(g, win, 160 + sign * 50, 9 + bob)
	for place in 2:
		var side = win if place == 0 else 1 - win
		var x = 83 + 154 * place
		var y = 88 + 9 * place
		var color = tint(g, side)
		var pair = t.members(side)
		g.plate(x - 74, y, 148, 142 - y, color, g.NAVY)
		g.box(x - 72, y + 2, 144, 9, color)
		for i in 2:
			var id = pair[i]
			var center = x - 36 + i * 72
			stage.dancer(g, id, center, y, place)
			g.label(tags[id] + " " + s.party.CATS[s.party.skins[id]], center, y + 4, g.INK, 1, true)
		emblem(g, side, x - 54, y + 21)
		var score = "%s  %d PT" if points[side] == 1 else "%s  %d PTS"
		g.label(score % [NAMES[side], points[side]], x + 6, y + 16, color, 2, true)
		var wins = "%d WIN" if g.series.wins[side] == 1 else "%d WINS"
		var line = (wins + "   %d TOTAL") % [g.series.wins[side], g.series.points[side]]
		g.label(line, x, 132, g.MILK, 1, true)
		if place == 0:
			g.label("CHAMPIONS", x, 121, g.GOLD, 1, true)
