extends RefCounted

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Routes = Attempt.Routes
const Records = preload("res://code/ui/challenges/records.gd")
const PREV = Rect2(13, 30, 21, 21)
const NEXT = Rect2(286, 30, 21, 21)
var room_index = 0
var room = Routes.Sprint
const Sheets = preload("res://code/ui/sheets.gd")
const TABS = ["Splits", "My times"]
const RESULT_ACTIONS = [Rect2(34, 103, 106, 16), Rect2(34, 123, 106, 16)]
const PAUSE = Rect2(283, 2, 34, 13)
const ACTIONS = [Rect2(93, 103, 134, 16), Rect2(93, 123, 134, 16)]
const RESUME = Rect2(93, 83, 134, 16)
var art = preload("res://code/rendering/challenges/sprint.gd").new()
var run = Attempt.new()
var records = Records.new()
var stores = [records]
var hidden = {}
var rival = {}
var profile = -1
var previous = 0
var prior_splits = []
var tab = 0
var couch
var dynamic
var focus = 0
var finished_at = 0.0


func _init():
	for entry in Routes.ROOMS.slice(1):
		stores.append(Records.new(entry))


func human(g):
	return g.devices.find_custom(func(id): return id != g.BOT)


func card_profile(g):
	var seat = human(g)
	return g.collection.seats[seat] if seat >= 0 else -1


func switch_room(g, delta):
	if couch != null:
		return
	room_index = posmod(room_index + delta, Routes.ROOMS.size())
	room = Routes.ROOMS[room_index]
	stores[room_index].folder = records.folder
	records = stores[room_index]
	run = Attempt.new(room)
	g.roster.home.cursor_index = 0
	g.play("ui_move")


func room_input(g, e, n, key):
	if n in [g.ui.UP, JOY_BUTTON_LEFT_SHOULDER] or key in [KEY_W, KEY_BRACKETLEFT]:
		switch_room(g, -1)
	elif n in [g.ui.DOWN, JOY_BUTTON_RIGHT_SHOULDER] or key in [KEY_S, KEY_BRACKETRIGHT]:
		switch_room(g, 1)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var pt = g.source_point(e.position)
		if PREV.has_point(pt) or NEXT.has_point(pt):
			switch_room(g, -1 if PREV.has_point(pt) else 1)
		else:
			return false
	else:
		return false
	return true


func card_buttons(g):
	var buttons = g.roster.home.art.rects("challenges")
	if records.playable(card_profile(g)):
		buttons.append(Rect2(222, 140, 60, 13))
	return buttons


func select_card(g):
	if g.roster.home.cursor_index == 1 and card_buttons(g).size() == 2:
		var id = card_profile(g)
		hidden[id] = not hidden.get(id, false)
	else:
		enter(g)


func enter(g):
	if g.net.role != "local" or not Routes.valid(room) or couch != null:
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
	for cue in room.CUES + Routes.EXTRA_CUES + Routes.Precision.EXTRA + ["sprint_miss"]:
		g.mixer.sounds[cue].stop()


func retry(g):
	silence(g)
	focus = 0
	tab = 0
	prior_splits = []
	g.paused = g.missing()
	rival = {}
	if not hidden.get(profile, false) and records.playable(profile):
		rival = records.lookup(profile)
	run.reset(g.sim, g.bindings.mask(g.devices[0]))
	g.reset_view(true)


func rooms(g):
	silence(g)
	rival = {}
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
	run.practice = run.practice or g.debug
	run.step(g.sim, mask)
	if not run.ticks:
		return
	if run.precision and run.precision.cue:
		g.play(run.precision.cue)
	if run.route.cue:
		g.play(run.route.cue)
	if run.verdict != "":
		finished_at = g.clock_time
		focus = 0
		# Compare with the pre-finish record even if the player hid the ghost.
		previous = records.best(profile)
		prior_splits = records.lookup(profile).get("splits", [])
		if run.verdict == "Clear":
			records.submit(profile, run)
		else:
			g.play({"Lava!":"lava_burn", "Fuse out":"courier_out"}.get(run.verdict, "sprint_miss"))
	for event in g.sim.events:
		g.effect(event)
	for i in range(before, run.passed):
		if room != Routes.Precision.Ballet or run.ticks % Routes.Precision.Ballet.BAR == 0:
			g.play(room.CUES[i])


func options(g):
	if g.missing():
		return ["Rooms"]
	return ["Resume", "Restart", "Rooms"] if g.paused else ["Restart", "Rooms"]


func shortcut(g):
	var id = g.devices[0]
	if id >= 0:
		return "Back"
	return "F8" if KEY_R in g.bindings.maps[id + 2] else "R"


func bounds(action):
	if run.verdict:
		return RESULT_ACTIONS[0 if action == "Restart" else 1]
	match action:
		"Resume":
			return RESUME
		"Restart":
			return ACTIONS[0]
	return ACTIONS[1]


func choose(g, action):
	if action == "Rooms":
		g.play("ui_back")
		rooms(g)
	elif not g.missing():
		g.play("ui_pick")
		if action == "Restart":
			retry(g)
		else:
			var directions = g.Sim.LEFT | g.Sim.RIGHT | g.Sim.UP | g.Sim.DOWN
			run.blocked = g.bindings.mask(g.devices[0]) & ~directions
			g.paused = false


func switch_tab(g, index):
	var next = posmod(index, TABS.size())
	if tab != next:
		tab = next
		g.play("ui_move")


func result_input(g, e, n, key, click):
	if n in [g.ui.LEFT, JOY_BUTTON_LEFT_SHOULDER] or key == KEY_BRACKETLEFT:
		switch_tab(g, tab - 1)
	elif n in [g.ui.RIGHT, JOY_BUTTON_RIGHT_SHOULDER] or key in [KEY_BRACKETRIGHT, KEY_TAB]:
		switch_tab(g, tab + 1)
	elif click:
		var pt = g.source_point(e.position)
		for i in TABS.size():
			if Sheets.rect(i, TABS.size()).has_point(pt):
				switch_tab(g, i)
				return true
		if pt.y < 22 and (absf(pt.x - 29) <= 7 or absf(pt.x - 294) <= 7):
			switch_tab(g, tab + (-1 if pt.x < 160 else 1))
		else:
			return false
	else:
		return false
	return true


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
	var physical = e.physical_keycode if key and e.physical_keycode else key
	var reset = KEY_F8 if shortcut(g) == "F8" else KEY_R
	if n == JOY_BUTTON_BACK or (g.devices[0] < 0 and physical == reset):
		choose(g, "Restart")
		return
	if not g.paused and not run.verdict:
		# B remains a gameplay binding during an attempt.
		var pause_click = click and PAUSE.has_point(g.source_point(e.position))
		if key == KEY_ESCAPE or n == JOY_BUTTON_START or pause_click:
			pause(g)
			g.play("ui_back")
		return
	var rows = options(g)
	if back or (g.paused and n == JOY_BUTTON_START):
		choose(g, "Resume" if g.paused and not g.missing() else "Rooms")
		return
	if key in g.roster.WASD:
		n = g.roster.WASD[key]
	if run.verdict and result_input(g, e, n, key, click):
		return
	if e is InputEventMouse:
		for i in rows.size():
			if bounds(rows[i]).has_point(g.source_point(e.position)):
				focus = i
				if click:
					choose(g, rows[i])
				return
	if n in [g.ui.OKAY, JOY_BUTTON_START] or key == KEY_SPACE:
		choose(g, rows[focus])
	elif n in [g.ui.UP, g.ui.DOWN, g.ui.LEFT, g.ui.RIGHT]:
		focus = posmod(focus + (-1 if n in [g.ui.UP, g.ui.LEFT] else 1), rows.size())
		g.play("ui_move")


func card(g):
	var id = card_profile(g)
	var best = records.best(id)
	var home = g.roster.home
	g.box(0, 0, 320, 180, Color(g.INK, 0.77))
	g.label("CHALLENGES", 160, 7, g.GOLD, 2, true)
	g.label("%d / %d" % [room_index + 1, Routes.ROOMS.size()], 220, 10, g.MINT)
	g.plate(31, 25, 258, 107, g.VIOLET)
	home.art.button(g, PREV, "<", false, g.MINT, 2)
	home.art.button(g, NEXT, ">", false, g.MINT, 2)
	g.label(room.TITLE, 160, 33, g.MILK, 2, true)
	art.thumbnail(g, 50, 52)
	for i in 3:
		var y = 55 + i * 13
		var c = art.METALS[i]
		art.medal(g, 179, y, c)
		g.label(room.MEDALS[i], 191, y, c)
		g.label(Attempt.time_text(room.TARGETS[i]) + ("+" if room == Routes.Precision.Ballet and i else ""), 239, y, g.MILK)
	g.box(172, 92, 96, 1, g.VIOLET)
	g.label(records.label_for(id), 173, 99, g.MINT)
	g.label(Attempt.time_text(best, room) if best else "--.--", 239, 99, g.MINT)
	g.label(room.OBJECTIVE, 160, 116, g.MILK, 1, true)
	var buttons = card_buttons(g)
	var actions = ["Play", "Ghost off" if hidden.get(id, false) else "Ghost on"]
	var focus_index = mini(home.cursor_index, buttons.size() - 1)
	for i in buttons.size():
		home.art.button(g, buttons[i], actions[i], focus_index == i, g.GOLD if not i else g.MINT, 2 if not i else 1)
	var pad = g.ui.pad_active(g)
	var action = "Toggle ghost" if focus_index else "Play"
	var prompts = [["A" if pad else "Enter", action], ["B" if pad else "Esc", "Back"]]
	if buttons.size() > 1:
		prompts.push_front(["←/→", "Select"])
	prompts.push_front(["LB/RB" if pad else "↑/↓", "Room"])
	home.art.foot(g, prompts)


func draw(g):
	var home = g.roster.home
	if not g.paused and not run.verdict:
		art.hud(g, run, records.best(profile), shortcut(g))
		home.art.button(g, PAUSE, "Pause", false, g.DIM)
		return
	g.box(0, 0, 320, 180, Color(g.INK, 0.64))
	var pad = g.ui.pad_active(g)
	if g.paused:
		g.plate(72, 26, 176, 121, g.MINT)
		g.label("Paused", 160, 39, g.MILK, 2, true)
		g.label(Attempt.time_text(run.ticks, room), 160, 56, g.GOLD, 2, true)
		if g.missing():
			g.label("Reconnect controller", 160, 93, g.PINK, 1, true)
	else:
		art.result(g, run, previous, g.clock_time - finished_at)
		Sheets.draw(g, TABS, tab, pad)
	var rows = options(g)
	for i in rows.size():
		home.art.button(g, bounds(rows[i]), rows[i], focus == i, g.VIOLET, 2)
	var cancel = "Resume" if g.paused and not g.missing() else "Rooms"
	var prompts = [["A" if pad else "Enter", rows[focus]], ["B" if pad else "Esc", cancel]]
	if run.verdict:
		prompts.push_front(["LB/RB" if pad else "←/→", "Tabs"])
	home.art.foot(g, prompts)
