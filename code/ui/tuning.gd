extends RefCounted

const LIMITS = [
	[200, 820, 10],
	[550, 1400, 10],
	[1200, 4000, 50],
	[900, 9000, 100],
	[0, 200, 5],
	[0, 250, 5],
	[500, 1900, 50],
	[50, 260, 2],
	[400, 2400, 50],
	[1, 15, 1]
]

const MENU_BUTTONS = [
	[4, 159, 31, "CLOSE"],
	[37, 159, 31, "PAUSE"],
	[70, 159, 31, "LOBBY"],
	[103, 159, 25, "<>"],
	[4, 107, 38, "DEFAULTS"],
	[44, 107, 41, "HITBOXES"],
	[87, 107, 41, "RESPAWN"],
	[4, 119, 35, "RESTART"],
	[41, 119, 32, "NEXT"],
	[75, 119, 53, "KIT"],
	[4, 131, 124, "DEBUG TEXT"]
]

const CAMERA_BUTTONS = [
	[4, 159, 31, "CLOSE"],
	[37, 159, 31, "TUNE"],
	[70, 159, 31, "RESET"],
	[103, 159, 25, "<>"],
	[4, 83, 60, "DYNAMIC"],
	[68, 83, 60, "FIXED"],
	[4, 116, 60, "MEDIUM"],
	[68, 116, 60, "LARGE"]
]
var index = 0
var drag = -1


func visible_buttons(g):
	var buttons = CAMERA_BUTTONS if g.camera_page else MENU_BUTTONS
	var out = []
	# The first four button IDs belong to the bottom toolbar.
	for slot in buttons.size():
		var i = (slot + 4) % buttons.size()
		if g.camera_page:
			if g.net.role == "client" and i >= 6:
				continue
		elif (
			(i in [1, 2] and g.mode == "lobby")
			or (i == 6 and g.roster.playable(g))
			or (i == 9 and g.roster.hot(g))
			or (i == 6 and (g.sim.map == g.Sim.TRAINING or g.sim.lab))
			or (i == 8 and not g.sim.lab and g.devices.size() < 2)
		):
			continue
		out.append(i)
	return out


func activate(g, i):
	if i == 0:
		g.set_debug(false)
	elif i == 3:
		g.flip_panel()
	elif g.camera_page:
		camera_button(g, i)
	else:
		tuning_button(g, i)


func camera_button(g, i):
	match i:
		1:
			if g.net.role == "client":
				g.set_debug(false)
			else:
				g.camera_page = false
				index = 0
		2:
			g.camera.tuning = g.camera.DEFAULTS.duplicate()
			g.camera.dynamic = true
			g.camera.fresh = true
		4, 5:
			g.camera.dynamic = i == 4
		6, 7:
			if g.net.role != "client":
				g.restart_round(g.Sim.MEDIUM if i == 6 else g.Sim.LARGE)


func tuning_button(g, i):
	match i:
		1:
			g.paused = not g.paused
		2:
			g.lobby()
		4:
			g.sim.tune = g.Sim.DEFAULT_TUNE.duplicate()
		5:
			g.hitboxes = not g.hitboxes
		6:
			g.sim.practice = not g.sim.practice
			g.restart_round(g.sim.map)
		7:
			g.restart_round(g.sim.map)
		8:
			g.restart_round((g.sim.map + 1) % g.Sim.TRAINING)
		9:
			g.cycle_kit()
		10:
			g.ui.show_diagnostics(g)


func navigate(g, n):
	if n == g.ui.CANCEL:
		g.set_debug(false)
		return true
	if not n in [g.ui.UP, g.ui.DOWN, g.ui.LEFT, g.ui.RIGHT, g.ui.OKAY]:
		return false
	var settings = g.camera.tuning if g.camera_page else g.sim.tune
	var ranges = g.camera.RANGES if g.camera_page else LIMITS
	var ids = visible_buttons(g)
	var count = settings.size() + ids.size()
	index = posmod(index, count)
	if n in [g.ui.UP, g.ui.DOWN]:
		index = posmod(index + (1 if n == g.ui.DOWN else -1), count)
	elif index < settings.size():
		adjust(settings, ranges, index, -1 if n == g.ui.LEFT else 1)
	elif n == g.ui.OKAY:
		activate(g, ids[index - settings.size()])
	else:
		index = (
			settings.size()
			+ posmod(index - settings.size() + (1 if n == g.ui.RIGHT else -1), ids.size())
		)
	return true


func adjust(settings, ranges, row, direction):
	var key = settings.keys()[row]
	var r = ranges[row]
	settings[key] = clampi(settings[key] + r[2] * direction, r[0], r[1])


func pointer(g, e):
	var settings = g.camera.tuning if g.camera_page else g.sim.tune
	var ranges = g.camera.RANGES if g.camera_page else LIMITS
	var buttons = CAMERA_BUTTONS if g.camera_page else MENU_BUTTONS
	var pt = g.source_point(e.position) - Vector2(g.menu_x, 3)
	if (
		e is InputEventMouseButton
		and e.pressed
		and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]
		and Rect2(0, 16, 130, settings.size() * 9).has_point(pt)
	):
		var row = int((pt.y - 16) / 9)
		adjust(settings, ranges, row, 1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		drag = -1
		if not e.pressed:
			return
		for i in visible_buttons(g):
			var b = buttons[i]
			if Rect2(b[0], b[1], b[2], 10).has_point(pt):
				activate(g, i)
				return
		if Rect2(70, 16, 60, settings.size() * 9).has_point(pt):
			drag = int((pt.y - 16) / 9)
	if drag >= 0:
		var limit = ranges[drag]
		var v = lerpf(limit[0], limit[1], clampf((pt.x - 72) / 54.0, 0, 1))
		settings[settings.keys()[drag]] = clampi(
			roundi(v / limit[2]) * limit[2], limit[0], limit[1]
		)


func draw(g):
	if g.movement_panel.opened:
		g.movement_panel.draw(g)
		return
	var settings = g.camera.tuning if g.camera_page else g.sim.tune
	var ranges = g.camera.RANGES if g.camera_page else LIMITS
	var buttons = CAMERA_BUTTONS if g.camera_page else MENU_BUTTONS
	var mouse = g.source_point(g.get_local_mouse_position()) - Vector2(g.menu_x, 3)
	g.draw_set_transform(Vector2(g.menu_x, 3))
	g.plate(0, 0, 132, 174, g.MINT, g.INK)
	g.ui.tuning_tabs(g)
	var ids = visible_buttons(g)
	var using_pad = g.ui.pad_active(g)
	for slot in ids.size():
		var i = ids[slot]
		var b = buttons[i]
		var title = b[3]
		if g.camera_page and g.net.role == "client" and i == 1:
			title = "BACK"
		if not g.camera_page and i == 1 and g.paused:
			title = "RUN"
		if i == 9:
			var kit = g.sim.lab_weapon if g.sim.lab else g.sim.starter
			title = "KIT " + ("EMPTY" if kit < 0 else g.Sim.GUNS[kit])
		var hot = (
			(not using_pad and Rect2(b[0], b[1], b[2], 10).has_point(mouse))
			or index == settings.size() + slot
		)
		var active = (i == 5 and g.hitboxes) or (i == 6 and g.sim.practice)
		if g.camera_page:
			active = (i == 4 and g.camera.dynamic) or (i == 5 and not g.camera.dynamic)
		g.box(b[0], b[1], b[2], 10, g.GOLD if hot else g.MINT if active else g.VIOLET)
		g.label(title, b[0] + b[2] * 0.5, b[1] + 2, g.INK if hot or active else g.MILK, 1, true)
	var keys = settings.keys()
	for i in keys.size():
		var y = 18 + i * 9
		var key = keys[i]
		var value = settings[key]
		var limits = ranges[i]
		var fill = round(54.0 * (value - limits[0]) / (limits[1] - limits[0]))
		if i == index:
			g.box(3, y - 2, 126, 9, g.VIOLET)
			g.box(2, y - 2, 2, 9, g.GOLD)
		g.label(
			"Rounds" if key == "Wins" and g.sim.party.fixed_rounds else key,
			5,
			y,
			g.GOLD if i == index else g.DIM
		)
		g.label(str(value), 68 - str(value).length() * 4, y, g.MILK)
		g.box(72, y + 1, 55, 3, g.NAVY)
		g.box(72, y + 1, fill, 3, g.MINT)
		g.box(71 + fill, y - 1, 3, 7, g.GOLD if drag == i else g.MILK)
	if g.camera_page:
		g.label("ZOOM %d%%" % roundi(g.camera.zoom * 100), 66, 100, g.MINT, 1, true)
	if g.net.role != "client":
		var tabkeys = "LB/RB" if using_pad else "[ ]"
		g.prompts([[tabkeys, "TABS"]], 145, 66)
	g.draw_set_transform(Vector2.ZERO)
