extends RefCounted

const WINDOW = Rect2(53, 8, 214, 164)
const ADAPT = Rect2(109, 6, 96, 12)
const MUTE = Rect2(9, 130, 55, 14)
const NEXT = Rect2(70, 130, 74, 14)
const CLOSE = Rect2(150, 130, 55, 14)
const TRACK_X = 58
const WIDTH = 116
const TOP = 34
const STEP = 13
var opened = false
var drag = -1
var selected = 1


func handle(game, e):
	var key = e.keycode if e is InputEventKey and e.pressed else 0
	var mixer = game.mixer
	if key == KEY_F4 and not e.echo:
		opened = not opened
		drag = -1
		game.set_debug(false)
		return true
	if not opened:
		return false
	var names = mixer.levels.keys()
	match key:
		KEY_ESCAPE:
			mixer.play_effect("ui_back")
			opened = false
			drag = -1
		KEY_Y:
			if not e.echo:
				game.ui.act(game, "Adaptive music", 1, e.device)
		KEY_M:
			if not e.echo:
				mixer.toggle_mute()
		KEY_ENTER, KEY_KP_ENTER:
			if not e.echo:
				mixer.next_song()
		KEY_UP, KEY_DOWN:
			mixer.play_effect("ui_move")
			selected = posmod(selected + (1 if key == KEY_DOWN else -1), names.size())
		KEY_LEFT, KEY_RIGHT:
			var name = names[selected]
			mixer.change(name, mixer.levels[name] + (5 if key == KEY_RIGHT else -5))
			if name == "Menus":
				mixer.play_effect("ui_move")
	if not e is InputEventMouse:
		return true
	var point = game.source_point(e.position) - WINDOW.position
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			opened = false
			drag = -1
			mixer.play_effect("ui_back")
			return true
		if e.button_index == MOUSE_BUTTON_LEFT:
			drag = -1
			if not e.pressed:
				return true
			if ADAPT.has_point(point):
				game.ui.act(game, "Adaptive music", 1, e.device)
			elif CLOSE.has_point(point):
				opened = false
			elif MUTE.has_point(point):
				mixer.toggle_mute()
			elif NEXT.has_point(point):
				mixer.next_song()
		if e.pressed and Rect2(6, TOP, 202, STEP * names.size()).has_point(point):
			selected = int((point.y - TOP) / STEP)
			var name = names[selected]
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				mixer.change(
					name,
					mixer.levels[name] + (5 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -5)
				)
			elif e.button_index == MOUSE_BUTTON_LEFT and point.x >= TRACK_X - 3:
				drag = selected
	if drag >= 0:
		mixer.change(names[drag], 100.0 * (point.x - TRACK_X) / WIDTH)
	return true


func draw(game):
	var m = game.mixer
	var mouse = game.source_point(game.get_local_mouse_position()) - WINDOW.position
	game.box(0, 0, 320, 180, Color(game.INK, 0.84))
	game.draw_set_transform(WINDOW.position)
	game.plate(0, 0, WINDOW.size.x, WINDOW.size.y, game.MINT, game.INK)
	game.label("AUDIO", 9, 7, game.MINT, 2)
	game.box(ADAPT.position.x, ADAPT.position.y, ADAPT.size.x, ADAPT.size.y, game.VIOLET)
	game.label(
		"Y   ADAPTIVE  " + ("ON" if game.bindings.adaptive else "OFF"), 157, 9, game.MILK, 1, true
	)
	game.box(8, 21, 198, 10, game.NAVY)
	game.label("NOW PLAYING", 12, 23, game.DIM)
	game.label(m.title, 64, 23, game.GOLD)
	var names = m.levels.keys()
	for i in names.size():
		var name = names[i]
		var v = m.levels[name]
		var y = TOP + 4 + i * STEP
		var color = game.GOLD if selected == i else game.DIM
		if i == selected:
			game.box(7, y - 3, 200, 11, game.NAVY)
		game.label(("> " if selected == i else "  ") + name, 8, y, color)
		var filled = roundi(WIDTH * v / 100.0)
		game.box(TRACK_X, y, WIDTH, 5, game.NAVY)
		game.box(TRACK_X, y, filled, 5, color)
		game.box(TRACK_X + filled - 1, y - 2, 3, 9, game.GOLD if drag == i else game.MILK)
		game.label(str(v) + "%", 184, y, game.DIM if m.muted else game.MILK)
	for button in [MUTE, NEXT, CLOSE]:
		var hover = button.has_point(mouse)
		var text = "CLOSE"
		if button == MUTE:
			text = "UNMUTE" if m.muted else "MUTE"
		if button == NEXT:
			text = "NEXT TRACK"
		game.box(
			button.position.x,
			button.position.y,
			button.size.x,
			button.size.y,
			game.MINT if hover else game.VIOLET
		)
		game.label(
			text,
			button.get_center().x,
			button.position.y + 4,
			game.INK if hover else game.MILK,
			1,
			true
		)
	if game.ui.pad_active(game):
		game.prompts([["A", "SKIP"], ["X", "MUTE"], ["Y", "ADAPT"], ["B", "BACK"]], 149, 107)
	else:
		game.prompts([["ENTER", "SKIP"], ["M", "MUTE"], ["ESC", "BACK"]], 149, 107)
	game.draw_set_transform(Vector2.ZERO)
