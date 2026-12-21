extends RefCounted

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Room = Attempt.Room
const PAUSE = Rect2(283, 2, 34, 13)
const ACTIONS = [Rect2(93, 103, 134, 16), Rect2(93, 123, 134, 16)]
const RESUME = Rect2(93, 83, 134, 16)
var art = preload("res://code/rendering/challenges/sprint.gd").new()
var run = Attempt.new()
var bests = {}
var profile = -1
var previous = 0
var couch
var dynamic
var focus = 0
var finished_at = 0.0


func human(g):
	return g.devices.find_custom(func(id): return id != g.BOT)


func enter(g):
	if g.net.role != "local" or not Room.valid() or couch != null:
		return
	var seat = human(g)
	if seat < 0:
		g.roster.home.pending = 2
		g.roster.home.go(g, "input")
		return
	profile = g.collection.seats[seat]
	g.roster.home.borrow_seat(g)
	couch = g.sim
	dynamic = g.camera.dynamic
	g.sim = g.Sim.new()
	g.sim.party.skins = couch.party.skins.duplicate()
	g.sim.party.colors = couch.party.colors.duplicate()
	g.camera.dynamic = false
	g.mode = "sprint"
	g.set_debug(false)
	retry(g)


func silence(g):
	for cue in Room.CUES + ["sprint_miss"]:
		g.mixer.sounds[cue].stop()


func retry(g):
	silence(g)
	focus = 0
	g.paused = g.missing()
	run.reset(g.sim, g.bindings.mask(g.devices[0]))
	g.reset_view(true)


func rooms(g):
	silence(g)
	g.sim = couch
	couch = null
	g.camera.dynamic = dynamic
	g.roster.home.restore(g)
	g.sync_colors()
	g.mode = "lobby"
	g.paused = false
	g.roster.home.go(g, "challenges")
	if g.missing():
		g.lobby()
	else:
		g.reset_view(true)


func pause(g):
	focus = 0
	if run.verdict == "":
		g.paused = true


func step(g, mask):
	if g.paused or run.verdict != "":
		return
	var before = run.passed
	run.step(g.sim, mask)
	if not run.ticks:
		return
	if run.verdict != "":
		finished_at = g.clock_time
		focus = 0
		previous = bests.get(profile, 0)
		if run.verdict == "Clear":
			if not previous or run.ticks < previous:
				bests[profile] = run.ticks
		else:
			g.play("sprint_miss")
	for event in g.sim.events:
		g.effect(event)
	for i in range(before, run.passed):
		g.play(Room.CUES[i])


func options(g):
	if g.missing():
		return ["Rooms"]
	return ["Resume", "Retry", "Rooms"] if g.paused else ["Retry", "Rooms"]


func shortcut(g):
	var id = g.devices[0]
	if id >= 0:
		return "Back"
	return "" if KEY_R in g.bindings.maps[id + 2] else "R"


func bounds(action):
	match action:
		"Resume":
			return RESUME
		"Retry":
			return ACTIONS[0]
	return ACTIONS[1]


func choose(g, action):
	if action == "Rooms":
		g.play("ui_back")
		rooms(g)
	elif not g.missing():
		g.play("ui_pick")
		if action == "Retry":
			retry(g)
		else:
			var directions = g.Sim.LEFT | g.Sim.RIGHT | g.Sim.UP | g.Sim.DOWN
			run.blocked = g.bindings.mask(g.devices[0]) & ~directions
			g.paused = false


func handle(g, e):
	if e is InputEventKey and e.echo:
		return
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:
		if e.device != g.devices[0] and not g.missing():
			return
	var key = e.keycode if e is InputEventKey and e.pressed else 0
	match key:
		KEY_M:
			g.mixer.toggle_mute()
		KEY_C:
			g.toggle_crt()
		KEY_F11:
			g.fullscreen()
	var n = g.ui.nav(e)
	var click = e is InputEventMouseButton and e.pressed
	var back = n == g.ui.CANCEL or (click and e.button_index == MOUSE_BUTTON_RIGHT)
	click = click and e.button_index == MOUSE_BUTTON_LEFT
	if not g.paused and not run.verdict:
		# B remains a gameplay binding during an attempt.
		if n == JOY_BUTTON_BACK or (key == KEY_R and shortcut(g) == "R"):
			choose(g, "Retry")
			return
		var pause_click = click and PAUSE.has_point(g.source_point(e.position))
		if key == KEY_ESCAPE or n == JOY_BUTTON_START or pause_click:
			pause(g)
			g.play("ui_back")
		return
	var rows = options(g)
	if back or (g.paused and n == JOY_BUTTON_START):
		choose(g, "Resume" if g.paused and not g.missing() else "Rooms")
		return
	if e is InputEventMouse:
		for i in rows.size():
			if bounds(rows[i]).has_point(g.source_point(e.position)):
				focus = i
				if click:
					choose(g, rows[i])
				return
	if key in g.roster.WASD:
		n = g.roster.WASD[key]
	if n in [g.ui.OKAY, JOY_BUTTON_START] or key == KEY_SPACE:
		choose(g, rows[focus])
	elif n in [g.ui.UP, g.ui.DOWN, g.ui.LEFT, g.ui.RIGHT]:
		focus = posmod(focus + (-1 if n in [g.ui.UP, g.ui.LEFT] else 1), rows.size())
		g.play("ui_move")


func card(g):
	var seat = human(g)
	var best = bests.get(g.collection.seats[seat], 0) if seat >= 0 else 0
	var home = g.roster.home
	g.box(0, 0, 320, 180, Color(g.INK, 0.77))
	g.label("CHALLENGES", 160, 7, g.GOLD, 2, true)
	g.plate(31, 25, 258, 107, g.VIOLET)
	g.label(Room.TITLE, 160, 33, g.MILK, 2, true)
	art.thumbnail(g, 50, 52)
	for i in 3:
		var y = 55 + i * 13
		var c = art.METALS[i]
		art.medal(g, 179, y, c)
		g.label(Room.MEDALS[i], 191, y, c)
		g.label(Attempt.time_text(Room.TARGETS[i]), 239, y, g.MILK)
	g.box(172, 92, 96, 1, g.VIOLET)
	g.label("Session best", 173, 99, g.MINT)
	g.label(Attempt.time_text(best) if best else "--.--", 239, 99, g.MINT)
	g.label(Room.OBJECTIVE, 160, 116, g.MILK, 1, true)
	home.art.button(g, home.art.rects("challenges")[0], "Play", true, g.GOLD, 2)
	var pad = g.ui.pad_active(g)
	home.art.foot(g, [["A" if pad else "Enter","Play"], ["B" if pad else "Esc","Back"]])


func draw(g):
	var home = g.roster.home
	if not g.paused and not run.verdict:
		art.hud(g, run, bests.get(profile, 0), shortcut(g))
		home.art.button(g, PAUSE, "Pause", false, g.DIM)
		return
	g.box(0, 0, 320, 180, Color(g.INK, 0.64))
	g.plate(72, 26, 176, 121, g.MINT if g.paused else g.GOLD)
	if g.paused:
		g.label("Paused", 160, 39, g.MILK, 2, true)
		g.label(Attempt.time_text(run.ticks), 160, 56, g.GOLD, 2, true)
		if g.missing():
			g.label("Reconnect controller", 160, 93, g.PINK, 1, true)
	else:
		art.result(g, run, previous, g.clock_time - finished_at)
	var rows = options(g)
	for i in rows.size():
		home.art.button(g, bounds(rows[i]), rows[i], focus == i, g.VIOLET, 2)
	var pad = g.ui.pad_active(g)
	var cancel = "Resume" if g.paused and not g.missing() else "Rooms"
	home.art.foot(g, [["A" if pad else "Enter", rows[focus]], ["B" if pad else "Esc", cancel]])
