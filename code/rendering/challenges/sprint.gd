extends RefCounted

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Recording = Attempt.Recording
const Pose = Recording.Pose
const Room = Attempt.Room
const Routes = Attempt.Routes
const Precision = Routes.Precision
const Ballet = Precision.Ballet
var rivals = preload("res://code/rendering/challenges/rivals.gd").new()
var precision = preload("res://code/rendering/challenges/precision.gd").new()
var routes = preload("res://code/rendering/challenges/routes.gd").new()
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
	var room = g.sprint.room
	var kind = Routes.kind(room)
	if kind in Routes.Rivals.ROOMS:
		rivals.thumbnail(g, x, y, room)
		return
	if kind in Precision.ROOMS:
		precision.thumbnail(g, x, y, g.sprint.room)
		return
	if kind != Room:
		routes.thumbnail(g, x, y, g.sprint.room)
		return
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
	for gate in room.GATES:
		var foot = (gate * 0.324).round()
		g.box(foot.x - 4, foot.y - 9, 9, 9, g.INK)
		g.stamp(["gg...gg", "gpgggpg", "gg...gg", "g.....g", "g.....g",
			"g.....g", "g.....g", "p.....p"], foot.x - 3, foot.y - 8,
			{"g":g.GOLD, "p":g.PINK})
	bell(g, roundi(room.BELL.x * 0.324), roundi(room.BELL.y * 0.324) - 2, true)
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
	var w = int(run.room.GATE_SIZE.x / 2)
	var h = int(run.room.GATE_SIZE.y)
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
		var next = run.room.GATES[i + 1] if i + 1 < run.room.GATES.size() else run.room.BELL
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
	if run.kind == Room:
		sunset(g, run)
	elif run.rivals:
		rivals.paint(g, run)
	elif run.precision:
		precision.paint(g, run)
	else:
		routes.paint(g, run)
	if not g.game.sprint.rival.is_empty() and not run.verdict:
		ghost(g, g.game.sprint.rival.track, run.ticks)


func sunset(g, run):
	# Cover the centre neon sign with the race gantry.
	g.plate(146, 40, 28, 14, g.INK, g.NAVY)
	for x in [147, 171]:
		g.box(x, 43, 2, 8, g.VIOLET)
	for i in run.room.GATES.size():
		var gate = run.room.GATES[i].round()
		gate_art(g, gate.x, gate.y, i, run)
	var unlocked = run.passed >= run.room.GATES.size()
	var x = run.room.BELL.x
	var y = run.room.BELL.y
	if unlocked:
		g.plate(x - 10, y - 10, 21, 21, g.GOLD)
		for side in [-1, 1]:
			var shift = roundi(sin(g.clock_time * 10) * 2)
			g.stamp(STAR, x - 2 + (14 + shift) * side, y - 3, {"x":g.GOLD})
	bell(g, x, y, unlocked)
	if run.ticks == 0:
		g.box(15, 126, 28, 4, g.INK)
		for i in 9:
			g.box(16 + i * 3, 126 + i % 2 * 2, 3, 2, g.MILK)
		var start_x = 65 if Routes.level(run.room) == 3 else 40
		for i in 3:
			g.stamp(ARROW, start_x + 6 * i, 116, {"x":g.MILK if i == int(g.clock_time * 6) % 3 else g.GOLD})


func ghost(g, track, tick):
	var frame = Recording.sample(track, tick, g.game.render_fraction(), g.game.sprint.room)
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
	if run.kind == Ballet or rival.is_empty() or not run.passed or run.ticks - run.crossings.back() >= 72:
		return ""
	var delta = run.crossings.back() - rival.splits[run.passed - 1]
	if not delta:
		return "EVEN"
	return ("+" if delta > 0 else "-") + Attempt.time_text(absi(delta))


func hud(g, run, best, shortcut):
	g.box(0, 0, 320, 17, g.INK)
	g.label(Attempt.time_text(run.ticks, run.room), 6, 4, g.MILK, 2)
	var left = run.room.LIMIT - run.ticks
	var diff = split(run, g.sprint.rival)
	if run.practice:
		g.label("PRACTICE", 62, 6, g.PINK)
	elif run.kind not in [Routes.Delivery, Ballet, Precision.Sender] and left <= Room.HZ * 10:
		g.label(Attempt.time_text(left) + " LEFT", 62, 6, g.PINK)
	elif diff:
		var color = g.PINK if diff.begins_with("+") else g.GOLD if diff == "EVEN" else g.MINT
		g.label("PB " + diff, 62, 6, color)
	else:
		g.label("BEST " + (Attempt.time_text(best, run.room) if best else "--.--"), 62, 6, g.MINT)
	var goal
	if run.kind == Room:
		var total = run.room.GATES.size()
		goal = "GATE %d / %d" % [run.passed + 1, total] if run.passed < total else "RING BELL!"
		if not run.ticks:
			goal = "MOVE TO START"
	elif run.precision:
		goal = precision.goal(run)
	elif run.rivals:
		goal = rivals.goal(run)
	else:
		goal = routes.goal(run)
		if run.kind == Routes.Delivery:
			routes.fuse(g, run, left)
	g.label(goal, 144 if run.kind == Routes.Delivery else 160, 6, g.GOLD, 1, true)
	var ready = not g.sim.players[0].spent
	g.label("DASH", 226, 6, g.MINT if ready else g.DIM)
	for i in 3:
		g.stamp(ARROW, 248 + 5 * i, 6, {"x":g.MINT if ready else g.VIOLET})
	g.box(0, 162, 320, 18, g.INK)
	g.prompts([[shortcut, "Restart"]], 166)


func split_table(g, run, prior):
	var survival = run.kind == Ballet
	g.label("Gate" if run.kind == Room else "Bar" if survival else "Step", 170, 35, g.MINT, 1, true)
	g.label("Leg", 195, 35, g.MINT, 1, true)
	g.label("Total", 220, 35, g.MINT, 1, true)
	g.label("Old PB", 247, 35, g.MINT, 1, true)
	g.label("+/-", 276, 35, g.MINT, 1, true)
	g.box(157, 44, 134, 1, g.VIOLET)
	var last = 0
	for i in run.room.SPLITS.size():
		var y = 50 + roundi(i * 70.0 / (run.room.SPLITS.size() - 1))
		var bell_row = i == run.room.SPLITS.size() - 1
		var tick = run.crossings[i] if i < run.crossings.size() else 0
		var best = prior[i] if i < prior.size() else 0
		if bell_row:
			g.plate(157, y - 2, 134, 9, g.VIOLET, g.NAVY)
		elif i % 2:
			g.box(157, y - 1, 134, 7, g.NAVY)
		g.label(run.room.SPLITS[i], 170, y, g.GOLD if bell_row else g.MILK, 1, true)
		g.label(Attempt.time_text(tick - last, run.room) if tick else "-", 195, y, g.DIM, 1, true)
		g.label(Attempt.time_text(tick, run.room) if tick else "-", 220, y, g.MILK, 1, true)
		g.label(Attempt.time_text(best, run.room) if best else "-", 247, y, g.DIM, 1, true)
		var diff = "-"
		var color = g.DIM
		if tick and best:
			var delta = best - tick if survival else tick - best
			diff = "Even" if not delta else ("+" if tick > best else "-") + Attempt.time_text(absi(delta))
			color = g.GOLD if not delta else g.PINK if delta > 0 else g.MINT
		g.label(diff, 276, y, color, 1, true)
		last = tick
	if run.crossings.is_empty():
		g.label("No gates reached" if run.kind == Room else "No splits yet", 224, 135, g.DIM, 1, true)
	elif survival:
		g.label("Longer is better", 224, 135, g.MINT, 1, true)
	elif prior.is_empty():
		g.label("No previous best", 224, 135, g.DIM, 1, true)
	else:
		g.label("- Ahead", 193, 135, g.MINT, 1, true)
		g.label("+ Behind", 255, 135, g.PINK, 1, true)


func leaderboard(g, run):
	var sprint = g.sprint
	var db = sprint.records
	var ranks = db.times(sprint.profile)
	var current = run.verdict == "Clear" and not run.practice
	g.label("Rank", 170, 35, g.MINT, 1, true)
	g.label("Medal", 203, 35, g.MINT, 1, true)
	g.label("Time", 241, 35, g.MINT, 1, true)
	g.label("Gap", 276, 35, g.MINT, 1, true)
	g.box(157, 44, 134, 1, g.VIOLET)
	for i in db.TOP:
		var y = 52 + i * 15
		var tick = ranks[i] if i < ranks.size() else 0
		var selected = current and run.ticks == tick
		if selected:
			g.plate(157, y - 4, 134, 13, g.MINT, g.NAVY)
			g.label(">", 161, y, g.MINT)
		elif i % 2:
			g.box(157, y - 3, 134, 11, g.NAVY)
		g.label(str(i + 1), 170, y, g.MILK if tick else g.DIM, 1, true)
		if not tick:
			g.label("--.--", 241, y, g.DIM, 1, true)
			continue
		var title = Attempt.medal(tick, run.room)
		var rank = Room.MEDALS.find(title)
		var metal = METALS[rank] if rank >= 0 else g.MINT
		if rank >= 0:
			medal(g, 183, y + 1, metal)
		g.label(title, 203, y, metal, 1, true)
		g.label(Attempt.time_text(tick, run.room), 241, y, g.MINT if selected else g.MILK, 1, true)
		var gap = ("-" if run.kind == Ballet else "+") + Attempt.time_text(absi(tick - ranks[0])) if i else "Best"
		g.label(gap, 276, y, g.DIM if i else g.GOLD, 1, true)
	var note = "Guest top 5" if sprint.profile < 0 else "Personal top 5"
	if db.board_unsaved.has(sprint.profile):
		note = "Times not saved"
	elif ranks.is_empty():
		note = "Finish to set a time"
	elif current:
		note = "> This run    " + note if run.ticks in ranks else "Outside top 5"
	g.label(note, 224, 135, g.MINT, 1, true)


func result(g, run, previous, age):
	var won = run.verdict == "Clear" and not run.practice
	var title = Attempt.medal(run.ticks, run.room) if won else run.verdict
	if run.practice:
		title = "Practice"
	var rank = Room.MEDALS.find(title)
	var c = METALS[rank] if rank >= 0 else g.MINT if won else g.PINK
	if won:
		# Keep the celebration outside the score sheet.
		var swing = roundi(3 * sin(age * 24) * exp(-4 * age))
		bell(g, 306 + swing, 42, true)
		if age < 0.6:
			for i in 8:
				var ray = Vector2.RIGHT.rotated(TAU * i / 8)
				var tip = Vector2(306, 42) + (ray * (9 + age * 32)).round()
				g.stamp(STAR, tip.x - 2, tip.y - 2, {"x":c if i % 2 else g.MILK})
		for i in 28:
			var x = (1 if i % 2 else -1) * (141 + posmod(17 * i, 18))
			var y = posmod(roundi(age * (32 + i)) + i * 37, 160)
			g.box(160 + x, y, 2, 3, [g.PINK, g.MINT, c][i % 3])
	g.plate(22, 22, 276, 129, g.MINT)
	g.box(151, 31, 1, 110, g.VIOLET)
	if g.sprint.tab == 0:
		split_table(g, run, g.sprint.prior_splits)
	else:
		leaderboard(g, run)
	g.label(title, 87, 35, c, 1 if title.length() > 14 else 2, true)
	if rank >= 0:
		for x in [48, 126]:
			medal(g, x, 38, c)
	g.label(Attempt.time_text(run.ticks, run.room), 87, 53, g.MILK, 3, true)
	var delta = previous - run.ticks if run.kind == Ballet else run.ticks - previous
	var line = "Steps %d / %d" % [run.passed, run.room.SPLITS.size()]
	if run.kind == Room:
		line = "Gates %d / %d" % [run.passed, run.room.GATES.size()]
	if run.kind == Ballet:
		line = "Survive %d s for bronze" % (run.room.TARGETS.back() / run.room.HZ)
	if won:
		if not previous:
			line = "First clear!"
		elif not delta:
			line = "Best matched"
		else:
			var label = "New best  -" if delta < 0 else "Behind  +"
			if run.kind == Ballet:
				label = "New best  +" if delta < 0 else "Behind  -"
			line = label + Attempt.time_text(absi(delta))
	g.label(line, 87, 75, c, 1, true)
	if g.sprint.unlocked_now:
		g.label("LEVEL %d UNLOCKED" % (g.sprint.level + 1), 87, 94, g.GOLD, 1, true)
	var records = g.sprint.records
	var best = records.best(g.sprint.profile)
	g.label(records.label_for(g.sprint.profile) + "  " + (Attempt.time_text(best, run.room) if best else "--.--"), 87, 85, g.MINT, 1, true)
