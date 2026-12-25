extends RefCounted

# Plays a recording back: pause, single steps, slow motion, rounds and marks.
# The clock on screen is the one to quote, for example "replay 12, round 3,
# 0:14". A mark numbers that moment and stays in the file. The seat strip shows
# the buttons each cat held.
const Tape = preload("res://code/replay/tape.gd")
const Stage = preload("res://code/replay/stage.gd")
const Effects = preload("res://code/rendering/effects.gd")
const SPEEDS = [0.125, 0.25, 0.5, 1.0, 2.0, 4.0]
const NAMES = ["1/8", "1/4", "1/2", "1", "2", "4"]
const BUTTONS = ["<", ">", "^", "V", "A", "Y", "X", "L", "R", "B"]
const LINE = Rect2(8, 172, 304, 8)
const HOLD = 0.35
var showing = false
var info = null
var index = 0
var tick = 0.0
var speed = 3
var playing = true
var keys = true
var view = Stage.new()
var hint = 0.0
var held = 0
var held_time = 0.0
var heard = 0
var dragging = false
var notice = ""
var notice_time = 0.0


func open(g, path):
	var next = Tape.scan(path, true)
	if next == null or next.parts.is_empty():
		return false
	info = next
	showing = true
	speed = 3
	playing = true
	hint = 5.0
	held = 0
	dragging = false
	notice_time = 0.0
	return select(g, 0)


# A file of this computer goes by its number, one from a friend by its name.
func title(g):
	if info.path.get_base_dir() == g.tape.folder:
		return "REPLAY %d" % info.number
	var name = info.path.get_file().get_basename().replace("_", " ")
	return name if name.length() < 16 else name.left(14) + ".."


func close(g):
	showing = false
	info = null
	view = Stage.new()
	g.world.COLORS = g.COLORS


func select(g, i, at = 0):
	index = posmod(i, info.parts.size())
	if not view.open(g, info.parts[index]):
		close(g)
		return false
	g.world.COLORS = view.COLORS
	g.world.poses = g.Poses.new()
	seek(g, at)
	return true


func part():
	return info.parts[index]


func last():
	return part().ticks - 1


func seek(g, at):
	tick = clampf(at, 0, last())
	view.sparks = []
	view.rings = []
	heard = 0
	var events = part().events
	while heard < events.size() and events[heard][0] <= tick:
		heard += 1
	view.show_frame(g, int(tick) / part().stride)


func advance(g, amount, dt):
	var target = minf(tick + amount, last())
	var events = part().events
	while heard < events.size() and events[heard][0] <= target:
		var e = events[heard][1]
		if speed <= 3:
			g.sound(e, view)
		Effects.spawn(view, e)
		heard += 1
	tick = target
	view.show_frame(g, int(tick) / part().stride)
	Effects.update(view, dt)


func update(g, dt):
	if not showing:
		return
	# A match that starts, for example as a guest, takes the screen back.
	if g.mode in ["ready", "play", "pick"] and not g.paused:
		close(g)
		return
	hint = maxf(0, hint - dt)
	notice_time = maxf(0, notice_time - dt)
	if held:
		held_time += dt
		if held_time > HOLD:
			if playing:
				step(g, held)
				held_time = HOLD - 0.12
			else:
				seek(g, tick + held)
	if playing and not dragging:
		if tick >= last():
			if index + 1 < info.parts.size():
				select(g, index + 1)
			else:
				playing = false
		else:
			advance(g, dt * 120 * SPEEDS[speed], dt * SPEEDS[speed])


# While it plays, a step jumps two seconds. While paused it moves one tick.
func step(g, direction):
	if playing:
		seek(g, tick + direction * 240)
	else:
		seek(g, floorf(tick) + direction)


# Point at the moment on screen. Playback stops, so the numbers can be read.
func mark(g):
	playing = false
	var at = int(tick)
	var n = info.spots.find_custom(func(spot): return spot.part == index and absi(spot.tick - at) < 6)
	var saved = true
	if n < 0:
		saved = Tape.note(info.path, index, at) > 0
		info.spots.append({part = index, tick = at})
		n = info.spots.size() - 1
	notice = "MARK %d   ROUND %d   %s" % [n + 1, part().round, Tape.clock(info.spots[n].tick)]
	if not saved:
		notice += "   NOT SAVED"
	notice_time = 4.0
	g.play("ui_pick")


# Go to the next marked moment in the match and stop there.
func next_mark(g):
	var order = info.spots.filter(func(spot): return spot.part < info.parts.size())
	if order.is_empty():
		return
	order.sort_custom(func(a, b): return a.tick < b.tick if a.part == b.part else a.part < b.part)
	var target = order[0]
	for spot in order:
		if spot.part > index or (spot.part == index and spot.tick > int(tick)):
			target = spot
			break
	if target.part != index:
		select(g, target.part)
	seek(g, target.tick)
	playing = false


func handle(g, e):
	var key = e.keycode if e is InputEventKey else 0
	var btn = e.button_index if e is InputEventJoypadButton else -1
	var side = 0
	if key in [KEY_LEFT, KEY_A] or btn == JOY_BUTTON_DPAD_LEFT:
		side = -1
	elif key in [KEY_RIGHT, KEY_D] or btn == JOY_BUTTON_DPAD_RIGHT:
		side = 1
	if side:
		if not e.pressed:
			held = 0
		elif not e.is_echo():
			held = side
			held_time = 0.0
			step(g, side)
		return
	if e is InputEventMouseMotion:
		if dragging:
			point(g, e)
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		dragging = e.pressed and LINE.grow(3).has_point(g.source_point(e.position))
		if dragging:
			point(g, e)
		elif e.pressed:
			playing = not playing
		return
	if not e.is_pressed() or e.is_echo():
		return
	hint = 3.0
	if key in [KEY_SPACE, KEY_ENTER] or btn == JOY_BUTTON_A:
		if not playing and tick >= last():
			select(g, 0 if index + 1 >= info.parts.size() else index)
		playing = not playing
	elif key == KEY_ESCAPE or btn == JOY_BUTTON_B or (
		e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT
	):
		g.play("ui_back")
		close(g)
	elif key in [KEY_UP, KEY_W] or btn == JOY_BUTTON_DPAD_UP:
		speed = mini(speed + 1, SPEEDS.size() - 1)
	elif key in [KEY_DOWN, KEY_S] or btn == JOY_BUTTON_DPAD_DOWN:
		speed = maxi(speed - 1, 0)
	elif key in [KEY_BRACKETLEFT, KEY_PAGEUP, KEY_Q] or btn == JOY_BUTTON_LEFT_SHOULDER:
		# The first press goes back to the start of this round.
		select(g, index if tick > 120 else index - 1)
	elif key in [KEY_BRACKETRIGHT, KEY_PAGEDOWN, KEY_E] or btn == JOY_BUTTON_RIGHT_SHOULDER:
		select(g, index + 1)
	elif key == KEY_X or btn == JOY_BUTTON_X:
		next_mark(g)
	elif key == KEY_M or btn == JOY_BUTTON_Y:
		mark(g)
	elif key == KEY_K or btn == JOY_BUTTON_BACK:
		keys = not keys
	else:
		g.display_shortcuts(key)


func point(g, e):
	var x = clampf((g.source_point(e.position).x - LINE.position.x) / LINE.size.x, 0, 1)
	seek(g, x * last())


func draw(g):
	var done = part()
	var now = int(tick)
	if keys:
		for i in done.seats.size():
			var x = i * 80
			var c = view.COLORS[i]
			var bits = Tape.bits_at(done, i, now)
			g.box(x, 0, 80, 11, g.INK)
			g.box(x + 1, 10, 78, 1, c)
			g.label(done.seats[i] + str(i + 1), x + 3, 3, c)
			for k in BUTTONS.size():
				var on = bits > 0 and bits & (1 << k)
				if on:
					g.box(x + 16 + k * 6, 1, 6, 9, c)
				g.label(BUTTONS[k], x + 18 + k * 6, 3, g.INK if on else g.VIOLET)
	if view.sim.fuse > 0:
		g.burning_word(view.sim)
	var text = notice if notice_time > 0 else ""
	for n in info.spots.size():
		if not text and info.spots[n].part == index and absi(info.spots[n].tick - now) < 60:
			text = "MARK %d" % (n + 1)
	if text:
		g.plate(160 - text.length() * 2 - 5, 14, text.length() * 4 + 9, 10, g.PINK)
		g.label(text, 160, 17, g.PINK, 1, true)
	g.box(0, 160, 320, 20, g.INK)
	g.label(title(g), 8, 163, g.PINK)
	g.label("ROUND %d" % done.round, 72, 163, g.MILK)
	g.label("%d / %d" % [index + 1, info.parts.size()], 116, 163, g.DIM)
	g.label(Tape.clock(now), 160, 163, g.GOLD, 1, true)
	g.label("OF " + Tape.clock(last()), 180, 163, g.DIM)
	g.label("SPEED " + NAMES[speed] if playing else "PAUSED", 312 - 4 * (6 + (NAMES[speed].length() if playing else 0)), 163, g.MINT)
	g.box(LINE.position.x, 174, LINE.size.x, 2, g.VIOLET)
	var scale = LINE.size.x / maxf(1, last())
	g.box(LINE.position.x, 174, roundi(tick * scale), 2, g.GOLD)
	for row in done.events:
		if row[1][0] == "ko":
			g.box(LINE.position.x + roundi(row[0] * scale), 172, 1, 6, view.COLORS[row[1][2]])
	for spot in info.spots:
		if spot.part == index:
			g.box(LINE.position.x + roundi(spot.tick * scale) - 1, 171, 3, 3, g.PINK)
	g.box(LINE.position.x + roundi(tick * scale) - 1, 172, 3, 6, g.MILK)
	if hint > 0 or not playing:
		var pad = g.ui.pad_active(g)
		g.box(0, 147, 320, 12, Color(g.INK, 0.8))
		if pad:
			g.prompts([
				["A", "PAUSE"], ["<>", "STEP"], ["UP/DN", "SPEED"], ["LB/RB", "ROUND"], ["Y", "MARK"], ["X", "NEXT"], ["B", "BACK"]
			], 148)
		else:
			g.prompts([
				["SPACE", "PAUSE"], ["<>", "STEP"], ["UP/DN", "SPEED"], ["[ ]", "ROUND"], ["M", "MARK"], ["X", "NEXT"], ["ESC", "BACK"]
			], 148)
