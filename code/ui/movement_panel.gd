extends RefCounted

var opened = false
var combat = false
var duel = false
var controller = -1
var selected = 0
var drag = -1
var toolbar = 0
const BUTTONS = [[4, 29, "BACK"], [35, 30, "RESET"], [67, 38, "TRAIN"], [107, 21, "<>"]]


# The duel sheet swaps the Train button for a switch over the whole rule set.
func buttons(game):
	if not duel:
		return BUTTONS
	return [BUTTONS[0], BUTTONS[1], [67, 38, "ALL OFF" if game.sim.duel.active else "ALL ON"], BUTTONS[3]]


func sheet(game):
	return game.sim.duel if duel else game.sim.combat if combat else game.sim.movement


func action(game, m, i):
	match i:
		0:
			game.set_debug(true)
		1:
			m.reset()
		2 when duel:
			m.active = not m.active
		2:
			game.train()
		3:
			game.flip_panel()


func adjust(m, i, direction):
	var key = m.row_names[i]
	var r = m.ROWS[key]
	m.values[key] = clampi(m.values[key] + direction * r[3], r[1], r[2])


func toggle_row(game, m):
	var feature = m.ROWS[m.row_names[selected]][4]
	if combat:
		game.sim.toggle_combat(feature)
	else:
		m.toggle(feature)


func row_count(m, preview):
	if preview or duel:
		return m.ROWS.size()
	return m.row_names.find("Blade speed" if combat else "Perfect ms")


# Fit the full preview rack on the native grid. Keep the pointer hit
# rectangles aligned with the same six-pixel rows used by the labels.
func rows_area(count):
	return Rect2(4, 25, 124, 138) if count > 21 else Rect2(4, 26, 124, 130)


func handle(game, e):
	var m = sheet(game)
	var key = e.keycode if e is InputEventKey and e.pressed else 0
	var btn = e.button_index if e is InputEventJoypadButton and e.pressed else -1
	if e is InputEventJoypadButton and e.device != controller:
		if btn == JOY_BUTTON_Y:
			controller = e.device
		elif btn == JOY_BUTTON_BACK:
			game.set_debug(false)
		return true
	var count = row_count(m, game.sim.combat.preview)
	if drag >= count:
		drag = -1
	selected = clampi(selected, 0, count)
	if key in [KEY_F5, KEY_V] and e.echo:
		return true
	if key in [KEY_F5, KEY_V] and (duel or combat != (key == KEY_V)):
		combat = key == KEY_V
		duel = false
		selected = 0
		drag = -1
		return true
	if key in [KEY_ESCAPE, KEY_TAB, KEY_F1, KEY_F5, KEY_V] or btn in [JOY_BUTTON_BACK, JOY_BUTTON_B]:
		game.set_debug(false)
		return true
	if btn in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
		selected = posmod(selected + (1 if btn == JOY_BUTTON_DPAD_DOWN else -1), count + 1)
	if selected == count:
		if btn in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
			toolbar = posmod(toolbar + (1 if btn == JOY_BUTTON_DPAD_RIGHT else -1), BUTTONS.size())
		if btn == JOY_BUTTON_A:
			action(game, m, toolbar)
	else:
		if btn in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
			adjust(m, selected, 1 if btn == JOY_BUTTON_DPAD_RIGHT else -1)
		if btn == JOY_BUTTON_A:
			toggle_row(game, m)
	if combat and (btn == JOY_BUTTON_Y or (key == KEY_K and not e.echo)):
		game.cycle_kit()
		return true
	if btn == JOY_BUTTON_X and not duel:
		game.train()
	if not e is InputEventMouse:
		return e is InputEventJoypadButton
	var area = rows_area(count)
	var pt = game.source_point(e.position) - Vector2(game.menu_x, 3)
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			drag = -1
		if not e.pressed:
			return true
		if e.button_index == MOUSE_BUTTON_LEFT:
			if combat and Rect2(4, 15, 92, 10).has_point(pt):
				game.cycle_kit()
				return true
			for i in BUTTONS.size():
				var b = BUTTONS[i]
				if Rect2(b[0], maxf(159, area.end.y), b[1], 10).has_point(pt):
					action(game, m, i)
					return true
		if area.has_point(pt):
			selected = int((pt.y - area.position.y) * count / area.size.y)
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				adjust(m, selected, 1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			elif e.button_index == MOUSE_BUTTON_LEFT:
				if pt.x < 75:
					toggle_row(game, m)
				else:
					drag = selected
	if drag >= 0:
		var name = m.row_names[drag]
		var r = m.ROWS[name]
		var value = lerpf(r[1], r[2], clampf((pt.x - 77) / 49.0, 0, 1))
		m.values[name] = clampi(roundi(value / r[3]) * r[3], r[1], r[2])
	return true


func draw(game):
	var m = sheet(game)
	var count = row_count(m, game.sim.combat.preview)
	var area = rows_area(count)
	var bottom = maxf(159, area.end.y)
	game.draw_set_transform(Vector2(game.menu_x, 3))
	game.plate(0, 0, 132, 174, game.MINT, game.INK)
	game.ui.tuning_tabs(game)
	var bar = buttons(game)
	for b in bar:
		game.box(
			b[0],
			bottom,
			b[1],
			10,
			game.GOLD if selected == count and b == bar[toolbar] else game.VIOLET
		)
		game.label(
			b[2],
			b[0] + b[1] * 0.5,
			bottom + 2,
			game.INK if selected == count and b == bar[toolbar] else game.MILK,
			1,
			true
		)
	if combat:
		var kit = "EMPTY" if game.sim.starter < 0 else game.sim.GUNS[game.sim.starter]
		game.label("LB/RB" if controller >= 0 else "[ ]", 6, 18, game.MINT)
		game.box(34, 16, 61, 9, game.VIOLET)
		game.label(("Y" if controller >= 0 else "K") + " KIT " + kit, 36, 18, game.GOLD)
	else:
		game.label("LB/RB TABS" if controller >= 0 else "[ ] TABS", 6, 18, game.MINT)
	game.label(
		"B CLOSE" if controller >= 0 else "V CLOSE" if combat else "ESC" if duel else "F5 CLOSE", 99, 18, game.DIM
	)
	for i in count:
		var name = m.row_names[i]
		var r = m.ROWS[name]
		var v = m.values[name]
		var top = area.position.y + ceili(i * area.size.y / count)
		var y = top + (0 if count > 21 else 1 if count > 14 else 2)
		var height = mini(9, int(area.size.y / count))
		var active = m.enabled(r[4]) and (not duel or m.active)
		var accent = game.MINT if active else game.PINK
		if selected == i:
			game.box(3, top, 126, height, game.VIOLET)
			game.box(2, top, 2, height, game.GOLD)
		game.box(6, y, 5, 5, accent)
		if not active:
			game.box(7, y + 1, 3, 3, game.INK)
		game.label(name, 14, y, game.GOLD if selected == i else game.MILK if active else game.DIM)
		var value = str(v) if active else "OFF"
		game.label(value, 74 - 4 * value.length(), y, accent)
		var fill = roundi(49.0 * (v - r[1]) / (r[2] - r[1]))
		game.box(77, y + 1, 50, 3, game.VIOLET)
		game.box(77, y + 1, fill, 3, accent)
		game.box(
			76 + fill,
			y if count > 21 else y - 1,
			3,
			5 if count > 21 else 7,
			game.GOLD if selected == i else game.MILK
		)
	game.draw_set_transform(Vector2.ZERO)
