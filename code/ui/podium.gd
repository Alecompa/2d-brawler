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

const LOOP = 3.2
var elapsed = 0.0
var active = false


func update(g, dt):
	if g.mode != "over":
		if active:
			g.mixer.stop_victory()
		active = false
		return
	if not active:
		elapsed = 0.0
		active = true
		g.play("victory")
	else:
		elapsed = fmod(elapsed + dt, LOOP)
	# Wait until the replay clears and the crown lifts. Several local unlocks
	# share one chime. Reliable guest credit may arrive after the podium.
	if g.collection.unlock_pending and elapsed >= 0.4:
		g.collection.unlock_pending = false
		g.play("ui_unlock")


func dancer(g, id, x, y, place, preview = null, cat = -1):
	var first = place == 0
	var beat = elapsed / 0.4
	var phase = beat * PI + id * 1.7
	var arc = clampf((elapsed - 0.32) / 0.48, 0, 1)
	var toss = 4 * arc * (1 - arc)
	var hop = maxf(0, sin((beat - 0.9) * PI)) if first else maxf(0, sin(phase))
	var look = g.collection.looks[id] if preview == null else preview
	var pose = look[6] if first else 0
	var jump = roundi(hop * (4 if first else 2))
	var c = g.COLORS[id]
	g.box(x - 13, y - 2, 26, 2, Color(g.INK, 0.75))
	if pose == 3:
		jump = -3
		g.label("Zzz",x+17,y-30-roundi(beat),c)
	if preview != null:
		# Keep the entire dancer inside the card's 43-pixel portrait.
		jump = 0 if look[1] else clampi(jump, 0, 3)
	var turn = int(beat*4)%8 if pose == 8 else 0
	var angle = [0,0,1,2,2,2,3,0][turn] * PI/2
	var pivot = Vector2(0,20)
	var feet = Vector2(x,y-jump) - pivot + pivot.rotated(angle).round()
	g.draw_set_transform(feet,angle,Vector2(2,2))
	var ink = g.palette(c)
	g.layer(look[4],"tail",0,0,c)
	for i in (0 if look[4] else 6):
		var h = roundi(sin(phase + i * 0.4) * i * 0.4)
		g.box(2 + i, -4 - i / 2 + h, 3, 3, g.INK)
		g.box(3 + i, -3 - i / 2 + h, 1, 1, c)
	g.stamp(BODY, -5, -7, ink)
	var head = g.Sprites.HEAD.duplicate()
	if first and toss > 0.1:
		head[5] = "#Sc#www##www#"
		head[6] = "#Sc#w#w##w#w#"
		head[7] = "#Sc#www##www#"
	elif first or place == 1:
		head[6] = "#Sc##w####w##"
		head[7] = "#Sc#w#w##w#w#"
	elif place == 2:
		head[6] = "#Sc#www##www#"
		head[7] = head[8]
	if pose == 3:
		head[6] = head[8]
		head[7] = "#Sc##ww###ww#"
	g.stamp(head, -6, -17, ink)
	if g.Closet.original(look):
		g.accessory(Vector2(0, -11), g.sim.party.skins[id] if cat < 0 else cat, c)
	else:
		g.outfit(look,0,-1,c)
	for side in [-1, 1]:
		var paw = -5
		var reach = 6
		if first:
			reach = 8
			paw = -7 - roundi(5 * toss + 2 * hop) + roundi(side * sin(beat * PI))
		elif place == 1:
			reach = 1 + roundi(4 * absf(sin(beat * PI)))
			if reach == 1:
				g.box(6 * side, -6, 2, 1, g.GOLD)
				g.box(5 * side, -8, 1, 1, g.MILK)
		elif place == 2:
			var tear = fmod(beat + (0.5 if side > 0 else 0.0), 2)
			if tear < 1:
				g.box(2 * side + 1, -10 + roundi(4 * tear), 1, 2, g.MINT)
			paw -= roundi(4 * maxf(0, sin(beat * PI + side * PI * 0.5)))
			reach = 4
		else:
			# Hide both eyes, then sneak a look with just one.
			var peek = maxf(0, sin((beat - 4.0) * PI / 1.5)) if beat > 4 and side > 0 else 0
			var cover = smoothstep(0.2, 1.0, beat) * (1 - smoothstep(6.7, 7.7, beat))
			paw = -5 - roundi(6 * cover) + roundi(4 * peek)
			reach = 5 - roundi(3 * cover)
		match pose:
			3:
				reach = 3
				paw = -2
			4:
				reach = 4
				paw = -7 - roundi(4 * absf(sin(beat*PI))) if side > 0 else -3
			6:
				reach = 8
				paw = -9 - roundi(2*hop)
				g.box(side*8-1,paw,3,-paw-3,c)
			8:
				paw = -6 + side*roundi(5*sin(beat*TAU))
		g.stamp([".##.", "#ww#", "#cc#", ".##."], side * reach - 2, paw - 1, ink)
	g.draw_set_transform(Vector2.ZERO)
	if first and preview == null:
		var top = y - jump - (53 if look[1] or pose == 8 else 46) - roundi(4 * toss)
		g.stamp(CROWN, x - 8, top, {"g": g.GOLD, "w": g.MILK, "o": g.PALETTE[5]}, 2)
		for side in [-1, 1]:
			var flash = fmod(beat + 0.5 * side, 2)
			if flash < 0.6:
				var px = x + side * (11 + roundi(6 * flash))
				g.box(px, top + 3, 5, 1, g.GOLD)
				g.box(px + 2, top + 1, 1, 5, g.MILK)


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
	g.label("MATCH %d" % maxi(1, series.games), 34, 8, g.MINT, 1, true)
	g.label("STREAK %d" % maxi(1, series.streak), 284, 8, g.PINK, 1, true)
	g.box(0, 21, 320, 1, g.VIOLET)
	if s.teams.active:
		g.TeamArt.podium(g, self, tags, s.teams.sides[winner])
		footer(g, ui, rows)
		return
	g.label("%s  %s WINS" % [tags[winner], name], 160, 5, g.GOLD, 2, true)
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
		dancer(g, id, x, y, place)
		var award = s.party.award(id).replace("Return to sender", "Return").replace(
			"Parkour master", "Parkour"
		)
		if s.potato.active:
			award = "%d TAGS" % s.party.stats[id][8]
		g.label(award, x, 123, g.DIM, 1, true)
	footer(g, ui, rows)


func footer(g, ui, rows):
	g.box(0, 144, 320, 36, g.INK)
	for i in rows.size():
		var rect = Rect2(160 - 38 * rows.size() + i * 76, 147, 74, 15)
		ui.pointer.append(rect)
		var hot = ui.index == i
		g.plate(
			rect.position.x, 147, 74, 15, g.GOLD if hot else g.VIOLET, g.GOLD if hot else g.NAVY
		)
		g.label(rows[i], rect.get_center().x, 152, g.INK if hot else g.MILK, 1, true)
	if g.collection.notice:
		g.label(g.collection.notice.left(76),160,168,g.GOLD,1,true)
		return
	g.prompts(
		(
			[["LB/RB", "MOVE"], ["A", "SELECT"]]
			if ui.pad_active(g)
			else [["<>", "MOVE"], ["ENTER", "SELECT"]]
		),
		166
	)
