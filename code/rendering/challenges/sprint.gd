extends RefCounted

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Recording = Attempt.Recording
const Pose = Recording.Pose
const Room = Attempt.Room
const METALS = [Color("ffdd51"), Color("c6eaff"), Color("ff9755")]
const BELL = [
	".....###.....", "....#ggg#....", "...##www##...", "..#wwggggg#..",
	".#gwggggggo#.", ".#gwggggggo#.", ".#gggggggoo#.", ".#gggggggoo#.",
	"#gooooooooog#", "#wwggggggggg#", "#####ooo#####", "....#ggg#....",
	".....###....."
]
# The two ears continue the neon outline above the gate.
const CROWN = [
	".###...............###.",
	".#gg##...........##gg#.",
	".#gwgg##.......##ggwg#.",
	".#gppwgg#######ggwppg#.",
	".#gpppgwwgggggwwgpppg#.",
	"##gpppgggwwwwwgggpppg##",
	"#ggggg###########ggggg#"
]
const CHECK = ["......xx",".....xxx","x...xxx.","xx.xxx..",".xxxx...","..xx...."]
const ARROW = ["xx..", "xxx.", ".xxx", "xxx.", "xx.."]
const STAR = ["..x..", "..x..", "xxxxx", "..x..", "..x.."]


func bell(g, x, y, open):
	g.stamp(BELL, x - 6, y - 6, {
		"#":g.INK, "w":g.MILK, "g":g.GOLD if open else g.DIM,
		"o":Color("f17537") if open else g.VIOLET
	})
	if not open:
		g.stamp([".###.", "#...#", "#####", "##.##", "##.##"], x - 2, y - 3, {"#":g.INK})


func medal(g, x, y, color):
	g.stamp(["ppp.mmm",".pppmm.","..ppm..",".ooooo.","owcccco","owcccco",
		"occccco",".ooooo."], x - 3, y - 2,
		{"p":g.PINK, "m":g.MINT, "o":color.darkened(0.35), "w":g.MILK, "c":color})


func thumbnail(g, x, y):
	g.draw_set_transform(Vector2(x, y))
	g.box(-1, -1, 106, 56, g.VIOLET)
	for j in 18:
		g.box(0, j * 3, 104, 3, Color("35216a").lerp(Color("ff7364"), j / 17.0))
	for j in 19:
		var w = roundi(sqrt(90 - pow(j - 9, 2)))
		g.box(71 - w, 5 + j, 2 * w, 1, g.GOLD if j < 11 else Color("ffb454"))
	for i in 13:
		var h = 8 + posmod(i * 17, 21)
		g.box(i * 8, 54 - h, 8, h, Color("351e54"))
		for j in range(0, h - 4, 5):
			g.box(i * 8 + 1, 56 - h + j, 4, 1, g.VIOLET)
	for f in preload("res://assets/maps/arenas.gd").MAPS[Room.ARENA]:
		var left = roundi(f[0] * 0.081)
		var top = roundi(f[1] * 0.081)
		var width = roundi((f[2] - f[0]) * 0.081)
		g.box(left, top, width, 4, g.INK)
		g.box(left, top, width, 1, g.MINT)
	for gate in Room.GATES:
		var foot = (gate * 0.324).round()
		g.box(foot.x - 4, foot.y - 9, 9, 9, g.INK)
		g.stamp(["gg...gg", "gpgggpg", "gg...gg", "g.....g", "g.....g",
			"g.....g", "g.....g", "p.....p"], foot.x - 3, foot.y - 8,
			{"g":g.GOLD, "p":g.PINK})
	bell(g, 84, 11, true)
	g.cat_icon(Vector2(11, 35), 0, g.PINK)
	g.draw_set_transform(Vector2.ZERO)


func gate_art(g, x, y, i, run):
	if i < run.passed:
		g.plate(x - 7, y - 13, 14, 11, g.MINT)
		g.stamp(CHECK, x - 4, y - 11, {"x":g.MINT})
		var age = run.ticks - run.crossings[i]
		if age < 36:
			for side in [-1, 1]:
				g.stamp(STAR, x - 2 + side * (8 + age / 3), y - 11 - age / 2, {"x":g.MILK})
		return
	var hot = i == run.passed
	var w = int(Room.GATE_SIZE.x / 2)
	var h = int(Room.GATE_SIZE.y)
	var rim = g.GOLD if hot else g.DIM
	var core = g.MILK if hot else g.DIM
	var liner = g.PINK if hot else g.VIOLET
	g.box(x - w, y - h, w * 2 + 1, h, Color(g.INK, 0.94 if hot else 0.72))
	g.stamp(CROWN, x - 11, y - h - 5, {"#":g.INK, "g":rim, "w":core, "p":liner})
	for side in [-1, 1]:
		var edge = x + w * side
		if hot:
			g.box(edge - 2, y - h + 2, 5, h - 2, g.INK)
			g.box(edge - 1, y - h + 2, 3, h - 4, rim)
			g.box(edge + side, y - h + 2, 1, h - 4, liner)
			var pulse = posmod(int(g.clock_time * 32), h - 6)
			g.box(edge, y - 5 - pulse, 1, 4, core)
			# Three whiskers flare from each cheek.
			for j in 3:
				var tip = x + side * (13 + j % 2)
				g.box(tip - 2, y - 16 + j * 3, 5, 3, g.INK)
				g.box(tip - 1, y - 15 + j * 3, 3, 1, core if j == 1 else rim)
			g.box(edge - 3, y - 4, 7, 4, g.INK)
			g.box(edge - 2, y - 3, 5, 2, liner)
			g.box(edge - 1, y - 3, 3, 1, core)
		else:
			for j in range(2, h, 4):
				g.box(edge - 1, y - h + j, 3, 4, g.INK)
				g.box(edge, y - h + j, 1, 2, rim)
	if hot:
		# Point toward the next station, including the two reversals.
		var next = Room.GATES[i + 1] if i + 1 < Room.GATES.size() else Room.BELL
		var direction = signi(next.x - x)
		var bounce = roundi(sin(g.clock_time * 9))
		g.draw_set_transform(Vector2(x, y), 0, Vector2(direction, 1))
		for k in 2:
			g.stamp(ARROW, -4 + k * 5 + bounce, -9, {"x":rim})
		g.draw_set_transform(Vector2.ZERO)
	else:
		g.box(x - 5, y - 19, 11, 14, g.INK)
	g.label(str(i + 1), x, y - (21 if hot else 17), rim, 2, true)


func course(g, run):
	# Cover the centre neon sign with the race gantry.
	g.plate(146, 40, 28, 14, g.INK, g.NAVY)
	for x in [147, 171]:
		g.box(x, 43, 2, 8, g.VIOLET)
	for i in Room.GATES.size():
		var gate = Room.GATES[i].round()
		gate_art(g, gate.x, gate.y, i, run)
	var unlocked = run.passed >= Room.GATES.size()
	var x = Room.BELL.x
	var y = Room.BELL.y
	if unlocked:
		g.plate(x - 10, y - 10, 21, 21, g.GOLD)
		for side in [-1, 1]:
			var shift = roundi(sin(g.clock_time * 10) * 2)
			g.stamp(STAR, x - 2 + (14 + shift) * side, y - 3, {"x":g.GOLD})
	bell(g, x, y, unlocked)
	if not g.game.sprint.rival.is_empty() and not run.verdict:
		ghost(g, g.game.sprint.rival.track, run.ticks)
	if run.ticks == 0:
		g.box(15, 126, 28, 4, g.INK)
		for i in 9:
			g.box(16 + i * 3, 126 + i % 2 * 2, 3, 2, g.MILK)
		for i in 3:
			g.stamp(ARROW, 40 + 6 * i, 116, {"x":g.MILK if i == int(g.clock_time * 6) % 3 else g.GOLD})


func ghost(g, track, tick):
	var frame = Recording.sample(track, tick, g.game.render_fraction())
	if frame.is_empty():
		return
	var near = frame.pos - g.game.screen_pos(g.game.sim.players[0])
	var mint = Color(g.MINT, 0.8)
	var shade = Color(g.NAVY, 0.58)
	var light = Color(g.MILK, 0.94)
	var low = frame.pose in [Pose.SLIDE, Pose.FLOP]
	var top = -12 if low else -17
	g.draw_set_transform(frame.pos, 0, Vector2(frame.face, 1))
	# Keep the pennant when the routes coincide, leaving the live cat unobscured.
	g.stamp(["#######", "#wwmmw#", "#mmwwm#", "#######", "m......", "m......"],
		-4, top - 7, {"#":g.INK, "w":light, "m":mint})
	if absf(near.x) >= 12 or absf(near.y) >= 16:
		var step = 2 if frame.pose in [Pose.RUN_A, Pose.JUMP, Pose.DASH] else 0
		if frame.pose == Pose.DASH:
			for i in 3:
				g.box(-16 + i * 2, -11 + i * 3, 8, 1, mint)
		elif not low:
			g.stamp(["mm....", ".m....", ".mm..m", "..mmmm"], -10, -7 - step, {"m":mint})
		g.box(-5, top + 8, 10, -top - 9, shade)
		g.box(-5 - step, -3, 4, 3, mint)
		g.box(1 + step, -3 if frame.pose != Pose.CLING else -6, 4, 3, mint)
		g.stamp(g.Sprites.HEAD, -6, top, {
			"#":mint, "S":shade, "s":shade, "c":Color(g.MINT, 0.32), "w":light
		})
	g.draw_set_transform(Vector2.ZERO)


func split(run, rival):
	if rival.is_empty() or not run.passed or run.ticks - run.crossings.back() >= 72:
		return ""
	var delta = run.crossings.back() - rival.splits[run.passed - 1]
	if not delta:
		return "EVEN"
	return ("+" if delta > 0 else "-") + Attempt.time_text(absi(delta))


func hud(g, run, best, shortcut):
	g.box(0, 0, 320, 17, g.INK)
	g.label(Attempt.time_text(run.ticks), 6, 4, g.MILK, 2)
	var left = Room.LIMIT - run.ticks
	var diff = split(run, g.sprint.rival)
	if run.practice:
		g.label("PRACTICE", 62, 6, g.PINK)
	elif left <= Room.HZ * 10:
		g.label(Attempt.time_text(left) + " LEFT", 62, 6, g.PINK)
	elif diff:
		var color = g.PINK if diff.begins_with("+") else g.GOLD if diff == "EVEN" else g.MINT
		g.label("PB " + diff, 62, 6, color)
	else:
		g.label("BEST " + (Attempt.time_text(best) if best else "--.--"), 62, 6, g.MINT)
	var total = Room.GATES.size()
	var goal = "GATE %d / %d" % [run.passed + 1, total] if run.passed < total else "RING BELL!"
	if not run.ticks:
		goal = "MOVE TO START"
	g.label(goal, 160, 6, g.GOLD, 1, true)
	var ready = not g.sim.players[0].spent
	g.label("DASH", 226, 6, g.MINT if ready else g.DIM)
	for i in 3:
		g.stamp(ARROW, 248 + 5 * i, 6, {"x":g.MINT if ready else g.VIOLET})
	g.box(0, 162, 320, 18, g.INK)
	g.prompts([[shortcut, "Restart"]], 166)


func result(g, run, previous, age):
	var won = run.verdict == "Clear" and not run.practice
	var title = Attempt.medal(run.ticks) if won else run.verdict
	if run.practice:
		title = "Practice"
	var rank = Room.MEDALS.find(title)
	var c = METALS[rank] if rank >= 0 else g.MINT if won else g.PINK
	if won:
		# The result leaves the rooftop visible. Ring immediately even if the
		# player chooses Restart before the second swing.
		var swing = roundi(3 * sin(age * 24) * exp(-4 * age))
		bell(g, Room.BELL.x + swing, Room.BELL.y, true)
		if age < 0.6:
			for i in 8:
				var ray = Vector2.RIGHT.rotated(TAU * i / 8)
				var tip = Room.BELL + (ray * (9 + age * 32)).round()
				g.stamp(STAR, tip.x - 2, tip.y - 2, {"x":c if i % 2 else g.MILK})
		for i in 28:
			var x = (1 if i % 2 else -1) * (92 + posmod(17 * i, 64))
			var y = posmod(roundi(age * (32 + i)) + i * 37, 160)
			g.box(160 + x, y, 2, 3, [g.PINK, g.MINT, c][i % 3])
	g.label(title, 160, 35, c, 2, true)
	if rank >= 0:
		for x in [118, 202]:
			medal(g, x, 38, c)
	g.label(Attempt.time_text(run.ticks), 160, 53, g.MILK, 3, true)
	var delta = run.ticks - previous
	var line = "Gates %d / %d" % [run.passed, Room.GATES.size()]
	if won:
		if not previous:
			line = "First clear!"
		elif not delta:
			line = "Best matched"
		else:
			line = ("New best  -" if delta < 0 else "Behind  +") + Attempt.time_text(absi(delta))
	g.label(line, 160, 77, c, 1, true)
	var records = g.sprint.records
	var best = records.best(g.sprint.profile)
	g.label(records.label_for(g.sprint.profile) + "  " + (Attempt.time_text(best) if best else "--.--"), 160, 89, g.MINT, 1, true)
