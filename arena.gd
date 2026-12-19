extends "res://art.gd"
const Sim = preload("res://match.gd")
const Skyline = preload("res://skyline.gd")
const BOT = -3
const Brain = preload("res://bot.gd")
var brains = []
var crt = ColorRect.new()
var swapped_keyboard = false
const KEYS = [
	[KEY_A, KEY_D, KEY_Q, KEY_S, KEY_W, KEY_E, KEY_F],
	[KEY_LEFT, KEY_RIGHT, KEY_SLASH, KEY_DOWN, KEY_UP, KEY_COMMA, KEY_PERIOD]
]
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
var sim = Sim.new()
var net = preload("res://network.gd").new()
var sky = Skyline.new()
const ART_BORDER = 32
var surface = SubViewport.new()
var picture = TextureRect.new()
var world = preload("res://world.gd").new()
var camera = preload("res://framing.gd").new()
var camera_page = false
var devices = [-2, -1]
var mode = "lobby"
var timer = 0.0

var paused = false
var debug = false
var hitboxes = false
var menu_x = 3
var drag = -1
var defaults = sim.tune.duplicate()
var bits = [0, 0, 0, 0]
var sparks = []
var lifts = []
var rings = []

var sounds = {}
var muted = false


func _ready():
	net.name = "Network"
	add_child(net)
	add_child(sky)
	sky.show_behind_parent = true
	# Keep the entire stage on a single native pixel grid, including
	# effects just outside its bounds. The HUD and skyline remain independent.
	surface.transparent_bg = true
	surface.disable_3d = true
	surface.gui_disable_input = true
	add_child(surface)
	surface.canvas_transform = Transform2D(0, Vector2.ONE * ART_BORDER)
	world.game = self
	surface.add_child(world)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.size = Vector2(320, 180)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.show_behind_parent = true
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.texture = surface.get_texture()
	picture.material = ShaderMaterial.new()
	picture.material.shader = preload("res://pixel_zoom.gdshader")
	picture.material.set_shader_parameter("border", float(ART_BORDER))
	picture.visible = false
	add_child(picture)
	Input.use_accumulated_input = false
	get_window().min_size = Vector2i(320, 180)
	make_sounds()
	crt.visible = false
	crt.size = Vector2(320, 180)
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crt.material = ShaderMaterial.new()
	crt.material.shader = preload("res://crt.gdshader")
	add_child(crt)
	lobby()
	Input.joy_connection_changed.connect(connection)


func toggle_crt():
	crt.visible = not crt.visible
	update_display()


func update_display():
	# Keep 320x180 HUD coordinates but give the world access to physical pixels.
	var display_mode = (
		Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		if crt.visible or (mode != "lobby" and (camera.dynamic or sim.map >= Sim.MEDIUM))
		else Window.CONTENT_SCALE_MODE_VIEWPORT
	)

	if get_window().content_scale_mode != display_mode:
		get_window().content_scale_mode = display_mode


func update_view(dt):
	update_display()
	var scale_factor = maxf(1, get_window().get_final_transform().get_scale().x)
	camera.update(sim, dt, scale_factor, mode == "lobby")
	picture.visible = mode != "lobby"
	# WHEN_VISIBLE discovers a newly shown texture one frame too late.
	surface.render_target_update_mode = (
		SubViewport.UPDATE_ALWAYS if picture.visible else SubViewport.UPDATE_DISABLED
	)
	if picture.visible:
		picture.material.set_shader_parameter("zoom", camera.zoom)
		picture.material.set_shader_parameter("origin", camera.offset)
		world.queue_redraw()
	var shift = (camera.center - sim.bounds * 0.125) * camera.tuning["Parallax %"] * 0.01
	sky.scroll(shift)
	if crt.visible:
		crt.material.set_shader_parameter(
			"wide", mode != "lobby" and (camera.dynamic or sim.map >= Sim.MEDIUM)
		)


func bots(delta):
	if delta > 0:
		if devices.count(BOT) >= 3:
			return
		if net.role == "local" and devices == [-2, -1]:
			devices.pop_back()
			swapped_keyboard = true
		if devices.size() >= 4:
			return
		devices.append(BOT)
	elif devices.has(BOT):
		devices.remove_at(devices.rfind(BOT))
		if swapped_keyboard and not devices.has(BOT):
			if devices == [-2]:
				devices.append(-1)
			swapped_keyboard = false
	lobby()


func connection(id, connected):
	if net.role == "client":
		if not connected and net.pad == id:
			net.pad = -2
		return
	if not connected and devices.has(id):
		if mode == "lobby":
			devices.erase(id)
			lobby()
		else:
			paused = true


func lobby():
	mode = "lobby"
	paused = false
	set_debug(false)
	sim.practice = false

	sim.start(devices.size(), 1)
	sim.round_no = 0
	sim.next(0)
	reset_view()


func reset_view():
	net.reset_round()
	surface.size = Vector2i(sim.bounds * 0.25) + Vector2i.ONE * ART_BORDER * 2
	brains.clear()
	for i in devices.size():
		brains.append(Brain.new(randi()) if devices[i] == BOT else null)
	camera.fresh = true
	sky.index = sim.map
	sky.queue_redraw()
	sparks.clear()
	lifts.clear()
	rings.clear()


func launch():
	if devices.size() < 2 or missing():
		return
	sim.start(devices.size(), randi())
	reset_view()
	mode = "ready"
	timer = 1.15
	paused = false
	play("grab")


func missing():
	for device in devices:
		if device >= 0 and not Input.get_connected_joypads().has(device):
			return true
	return false


func toggle_device(id):
	if devices.has(id):
		devices.erase(id)
	elif devices.size() < 4:
		devices.append(id)
	elif id >= 0:
		for k in [-1, -2]:
			if devices.has(k):
				devices[devices.find(k)] = id
				break
	lobby()


func _notification(what):
	if (
		what == NOTIFICATION_APPLICATION_FOCUS_OUT
		and net.role == "local"
		and mode in ["play", "ready"]
	):
		paused = true


# Match the shader's display-to-source warp when hit-testing controls.
func source_point(point):
	if not crt.visible:
		return point
	var half_size = Vector2(160, 90)
	var q = point / half_size - Vector2.ONE
	return point + q * Vector2(q.y * q.y, q.x * q.x) * 0.016 * half_size


func _input(e):
	if not net.panel and not net.editing:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F3:
			if debug and camera_page:
				set_debug(false)
			else:
				set_debug(true)
				camera_page = true
			return
		if debug and camera_page:
			if e is InputEventMouse:
				menu_input(e)
				return
			if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE, KEY_TAB, KEY_F1]:
				set_debug(false)
				return
	if net.handle(e):
		return
	if debug and e is InputEventMouse:
		menu_input(e)
		return
	if (
		mode == "lobby"
		and e is InputEventMouseButton
		and e.pressed
		and e.button_index == MOUSE_BUTTON_LEFT
	):
		if Rect2(109, 74, 28, 11).has_point(source_point(e.position)):
			bots(-1)
		elif Rect2(183, 74, 28, 11).has_point(source_point(e.position)):
			bots(1)
		elif Rect2(250, 170, 70, 10).has_point(source_point(e.position)):
			toggle_crt()
		elif Rect2(111, 87, 98, 22).has_point(source_point(e.position)):
			launch()
		return
	var key = e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var btn = e.button_index if e is InputEventJoypadButton and e.pressed else -1
	if key in [KEY_F1, KEY_TAB] or btn == JOY_BUTTON_BACK:
		set_debug(not debug)
	if key == KEY_C:
		toggle_crt()
	if key == KEY_M:
		muted = not muted
	if key == KEY_F11:
		var win = get_window()
		win.mode = (
			Window.MODE_WINDOWED if win.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		)
	if key == KEY_ESCAPE and debug:
		set_debug(false)
		return
	if key == KEY_L and (paused or debug or mode == "over"):
		devices = devices.filter(func(d): return d < 0 or Input.get_connected_joypads().has(d))
		lobby()
		return
	if mode == "lobby":
		if key in [KEY_B, KEY_EQUAL, KEY_PLUS, KEY_KP_ADD] or btn == JOY_BUTTON_RIGHT_SHOULDER:
			bots(1)
		if key in [KEY_MINUS, KEY_KP_SUBTRACT] or btn == JOY_BUTTON_LEFT_SHOULDER:
			bots(-1)
		if key == KEY_1:
			toggle_device(-2)
		if key == KEY_2:
			toggle_device(-1)
		if btn == JOY_BUTTON_Y:
			devices = devices.filter(func(d): return d >= 0 or d <= net.REMOTE)
			if not devices.has(e.device) and devices.size() < 4:
				devices.append(e.device)
			lobby()
		if btn == JOY_BUTTON_A and not devices.has(e.device):
			toggle_device(e.device)
		if btn == JOY_BUTTON_B and devices.has(e.device):
			toggle_device(e.device)
	if key in [KEY_ENTER, KEY_SPACE] or btn == JOY_BUTTON_START:
		if mode in ["lobby", "over"]:
			launch()
		elif btn == JOY_BUTTON_START and not missing():
			paused = not paused
	if key == KEY_ESCAPE and mode != "lobby" and not missing():
		paused = not paused
	if key == KEY_R and debug:
		restart_round(sim.map)


func controls(id):
	var mask = 0
	if id < 0:
		for i in 7:
			if Input.is_physical_key_pressed(KEYS[id + 2][i]):
				mask |= 1 << i
	else:
		var x = Input.get_joy_axis(id, JOY_AXIS_LEFT_X)
		var y = Input.get_joy_axis(id, JOY_AXIS_LEFT_Y)
		for i in 7:
			if Input.is_joy_button_pressed(
				id,
				[
					JOY_BUTTON_DPAD_LEFT,
					JOY_BUTTON_DPAD_RIGHT,
					JOY_BUTTON_DPAD_UP,
					JOY_BUTTON_DPAD_DOWN,
					JOY_BUTTON_A,
					JOY_BUTTON_X,
					JOY_BUTTON_RIGHT_SHOULDER
				][i]
			):
				mask |= 1 << i
		if x < -0.28:
			mask |= 1
		if x > 0.28:
			mask |= 2
		if y < -0.55:
			mask |= 4
		if y > 0.55:
			mask |= 8
		if Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT) > 0.3:
			mask |= 64
	return mask


func _physics_process(dt):
	net.begin_tick()
	if net.role == "client":
		return
	step_game(dt)
	net.publish()


func step_game(dt):
	for i in devices.size():
		if devices[i] == BOT:
			bits[i] = (
				brains[i].controls(sim, sim.players[i], dt) if mode == "play" and not paused else 0
			)
		else:
			bits[i] = (
				net.remote_keys(devices[i]) if devices[i] <= net.REMOTE else controls(devices[i])
			)
	if paused:
		return
	if mode == "ready":
		timer -= dt
		if timer <= 0:
			mode = "play"
			play("grab")
	elif mode == "play":
		sim.tick(bits, dt)
		for event in sim.events:
			if net.role == "host" and not net.links.is_empty():
				net.events.append(event)
			effect(event)
		if sim.done:
			mode = "result"
			timer = 1.45
	elif mode == "result":
		timer -= dt
		if timer <= 0:
			if sim.scores.max() >= sim.tune.Wins:
				mode = "over"
			else:
				sim.next()
				reset_view()
				mode = "ready"
				timer = 0.85


func _process(dt):
	update_view(dt)
	if not paused:
		clock_time += dt
		# Ease crowded pickups apart without moving the grab radius.
		lifts.resize(sim.loot.size())
		for i in sim.loot.size():
			var item = sim.loot[i]
			var target = 3.0
			for player in sim.players:
				if (
					player.alive
					and player.gun >= 0
					and abs(player.pos.x - item.pos.x) < 86
					and abs(player.pos.y - item.pos.y - 16) < 30
				):
					target = 11.0
			lifts[i] = move_toward(lifts[i], target, dt * 80) if lifts[i] != null else target
		for s in sparks:
			s.p += s.v * dt
			s.v.y += 1050 * dt
			s.life -= dt
		sparks = sparks.filter(func(s): return s.life > 0)
		for s in rings:
			s.life -= dt
		rings = rings.filter(func(s): return s.life > 0)
	queue_redraw()


func effect(e):
	play(e[0])
	if e[0] == "boom":
		rings.append({p = e[1], life = 0.24})
	for i in 26 if e[0] in ["ko", "boom"] else 6:
		var scale_v = 430 if e[0] in ["ko", "boom"] else 150
		sparks.append(
			{
				p = e[1],
				v = Vector2(randf_range(-scale_v, scale_v), randf_range(-scale_v, 20)),
				life = randf_range(0.1, 0.44),
				c = MILK if i % 2 else (GOLD if e[2] < 0 else COLORS[e[2]])
			}
		)


func make_sounds():
	for spec in [
		["jump", 300, 770, 0.1],
		["fire", 680, 45, 0.09],
		["ko", 330, 32, 0.31],
		["boom", 150, 30, 0.36],
		["grab", 670, 1250, 0.09]
	]:
		var stream = AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		var bytes = PackedByteArray()
		var n = int(spec[3] * 22050)
		bytes.resize(n * 2)
		var phase = 0.0
		for i in n:
			var t = float(i) / n
			phase += lerpf(spec[1], spec[2], t) * TAU / 22050
			var wave = sign(sin(phase)) * 0.5
			if spec[0] in ["fire", "boom", "ko"]:
				wave += randf_range(-0.65, 0.65)
			bytes.encode_s16(i * 2, int(wave * 6200 * (1 - t)))
		stream.data = bytes
		var player = AudioStreamPlayer.new()
		player.stream = stream
		player.max_polyphony = 4
		add_child(player)
		sounds[spec[0]] = player


func play(sound):
	if not muted:
		sounds[sound].play()


func set_debug(state):
	debug = state
	camera_page = false
	drag = -1


func restart_round(index):
	if devices.size() < 2 or missing():
		return
	if mode in ["lobby", "over"]:
		launch()
	elif sim.done and sim.winner >= 0:
		sim.scores[sim.winner] -= 1
	sim.round_no -= 1
	sim.next(index)
	reset_view()
	mode = "play"
	paused = false


const MENU_BUTTONS = [
	[4, 4, 31, "CLOSE"],
	[37, 4, 31, "PAUSE"],
	[70, 4, 31, "LOBBY"],
	[103, 4, 25, "<>"],
	[4, 107, 38, "DEFAULTS"],
	[44, 107, 41, "HITBOXES"],
	[87, 107, 41, "RESPAWN"],
	[4, 119, 35, "RESTART"],
	[41, 119, 32, "NEXT"],
	[75, 119, 53, "KIT"],
	[76, 131, 52, "F3 CAMERA"]
]

const CAMERA_BUTTONS = [
	[4, 4, 31, "CLOSE"],
	[37, 4, 31, "TUNE"],
	[70, 4, 31, "RESET"],
	[103, 4, 25, "<>"],
	[4, 83, 60, "DYNAMIC"],
	[68, 83, 60, "FIXED"],
	[4, 116, 60, "MEDIUM"],
	[68, 116, 60, "LARGE"]
]


func camera_button(i):
	match i:
		0:
			set_debug(false)
		1:
			if net.role == "client":
				set_debug(false)
			else:
				camera_page = false
		2:
			camera.tuning = camera.DEFAULTS.duplicate()
			camera.dynamic = true
			camera.fresh = true
		3:
			menu_x = 185 if menu_x == 3 else 3
		4, 5:
			camera.dynamic = i == 4
		6, 7:
			if net.role != "client":
				restart_round(Sim.MEDIUM if i == 6 else Sim.LARGE)


func menu_input(e):
	var settings = camera.tuning if camera_page else sim.tune
	var ranges = camera.RANGES if camera_page else LIMITS
	var buttons = CAMERA_BUTTONS if camera_page else MENU_BUTTONS
	var pt = source_point(e.position) - Vector2(menu_x, 3)
	if (
		e is InputEventMouseButton
		and e.pressed
		and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]
		and Rect2(0, 16, 130, settings.size() * 9).has_point(pt)
	):
		var row = int((pt.y - 16) / 9)
		var limit = ranges[row]
		var key = settings.keys()[row]
		settings[key] = clampi(
			settings[key] + limit[2] * (1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1),
			limit[0],
			limit[1]
		)
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		drag = -1
		if not e.pressed:
			return
		for i in buttons.size():
			var b = buttons[i]
			if Rect2(b[0], b[1], b[2], 10).has_point(pt):
				if camera_page:
					camera_button(i)
					return
				match i:
					0:
						set_debug(false)
					1:
						paused = not paused
					2:
						devices = devices.filter(
							func(d): return d < 0 or Input.get_connected_joypads().has(d)
						)
						lobby()
					3:
						menu_x = 185 if menu_x == 3 else 3
					4:
						sim.tune = defaults.duplicate()
					5:
						hitboxes = not hitboxes
					6:
						sim.practice = not sim.practice
						restart_round(sim.map)
					7:
						restart_round(sim.map)
					8:
						restart_round((sim.map + 1) % Sim.MAPS.size())
					10:
						camera_page = true
					9:
						sim.starter = (sim.starter + 2) % 5 - 1
						restart_round(sim.map)
				return
		if Rect2(70, 16, 60, settings.size() * 9).has_point(pt):
			drag = int((pt.y - 16) / 9)
	if drag >= 0:
		var limit = ranges[drag]
		var v = lerpf(limit[0], limit[1], clampf((pt.x - 72) / 54.0, 0, 1))
		settings[settings.keys()[drag]] = clampi(
			roundi(v / limit[2]) * limit[2], limit[0], limit[1]
		)


func menu():
	var settings = camera.tuning if camera_page else sim.tune
	var ranges = camera.RANGES if camera_page else LIMITS
	var buttons = CAMERA_BUTTONS if camera_page else MENU_BUTTONS
	var mouse = source_point(get_local_mouse_position()) - Vector2(menu_x, 3)
	draw_set_transform(Vector2(menu_x, 3))
	plate(0, 0, 132, 174, MINT, INK)
	for i in buttons.size():
		var b = buttons[i]
		var title = b[3]
		if camera_page and net.role == "client":
			if i == 1:
				title = "BACK"
			if i >= 6:
				continue
		if not camera_page and i == 1 and paused:
			title = "RUN"
		if i == 9:
			title = "KIT " + ("EMPTY" if sim.starter < 0 else Sim.GUNS[sim.starter])
		var hot = Rect2(b[0], b[1], b[2], 10).has_point(mouse)
		var active = (i == 5 and hitboxes) or (i == 6 and sim.practice)
		if camera_page:
			active = (i == 4 and camera.dynamic) or (i == 5 and not camera.dynamic)
		box(b[0], b[1], b[2], 10, MINT if hot else PINK if active else VIOLET)
		label(title, b[0] + b[2] * 0.5, b[1] + 2, INK if hot else MILK, 1, true)
	for i in settings.size():
		var y = 18 + i * 9
		var key = settings.keys()[i]
		var value = settings[key]
		var limits = ranges[i]
		var fill = round(54.0 * (value - limits[0]) / (limits[1] - limits[0]))
		label(key, 5, y, DIM)
		label(str(value), 68 - str(value).length() * 4, y, MILK)
		box(72, y + 1, 55, 3, NAVY)
		box(72, y + 1, fill, 3, MINT)
		box(71 + fill, y - 1, 3, 7, GOLD if drag == i else MILK)
	if camera_page:
		label("ZOOM %d%%   %s" % [roundi(camera.zoom * 100), Sim.NAMES[sim.map]], 5, 98, MINT)
		label("LOCAL VIEW ONLY" if net.role == "client" else "START MAP / RESET ROUND", 5, 108, DIM)
		label("F3   CLOSE CAMERA", 5, 135, GOLD)
		label("SCROLL OR DRAG TO ADJUST", 5, 146, DIM)
		label("FIXED SHOWS THE FULL ARENA", 5, 157, DIM)
		draw_set_transform(Vector2.ZERO)
		return
	label(
		"%d FPS  /  " % Engine.get_frames_per_second() + ("PAUSED" if paused else mode),
		5,
		133,
		MINT
	)
	for i in devices.size():
		var line = ("B%d " if devices[i] == BOT else "P%d ") % (i + 1)
		for k in 7:
			if bits[i] & (1 << k):
				line += ["L ", "R ", "UP ", "DN ", "JUMP ", "PICK ", "FIRE"][k]
		label(line, 5, 141 + i * 8, COLORS[i])
	draw_set_transform(Vector2.ZERO)


func seats():
	box(0, 0, 320, 17, INK)
	for i in 4:
		var x = i * 80
		var active = i < devices.size()
		var c = COLORS[i] if active else VIOLET
		box(x + 1, 1, 78, 14, NAVY)
		box(x + 1, 15, 78, 1, c)
		box(x + 1, 1, 2, 14, c)
		stamp(HEAD, x + 5, 2, palette(c))
		label(("B" if active and devices[i] == BOT else "P") + str(i + 1), x + 21, 5, c)
		if not active:
			label("A + JOIN", x + 37, 5, DIM)
			continue
		var id = devices[i]
		var device = (
			("YOU" if i == net.own else "NET")
			if id <= net.REMOTE
			else (
				"BOT"
				if id == BOT
				else ["WASD", "ARROWS"][id + 2] if id < 0 else "PAD" + str(id + 1)
			)
		)
		if mode == "lobby":
			label(device, x + 34, 5)
			stamp(["....c", "...cc", "c.cc.", ".cc.."], x + 68, 6, {"c": MINT})
		else:
			var p = sim.players[i]
			label("%02d" % sim.scores[i], x + 34, 3, c, 2)
			if not p.alive:
				label("OUT", x + 56, 5, PINK)
			elif p.gun >= 0:
				weapon(Vector2(x + 59, 8), p.gun)
				label(str(p.ammo), x + 71, 5, GOLD)
			else:
				label("--", x + 59, 5, DIM)


func lobby_art():
	logo()
	plate(74, 59, 172, 11, INK)
	label(
		(
			"1 WASD   2 ARROWS   A PAD   N NETWORK"
			if net.role == "client"
			else "1/2 KEYS   A JOIN   B LEAVE   Y PAD ONLY"
		),
		160,
		62,
		MILK,
		1,
		true
	)
	var n = devices.size()
	plate(109, 74, 28, 11, PINK)
	label("- LB", 123, 77, MILK, 1, true)
	plate(138, 74, 44, 11, INK)
	label("BOTS %d/3" % devices.count(BOT), 160, 77, GOLD, 1, true)
	plate(183, 74, 28, 11, MINT)
	label("+ RB", 197, 77, MILK, 1, true)
	for side in 2:
		var x = 52 + 216 * side
		var d = 1 - 2 * side
		ledge(10 + 216 * side, 119, 84, COLORS[side])
		hero(x, 119, side, d)
	if net.role == "client":
		plate(106, 74, 108, 11, INK)
		label(
			"CONTROLS " + ("WASD" if net.pad == -2 else "ARROWS" if net.pad == -1 else "PAD"),
			160,
			77,
			MINT,
			1,
			true
		)
	var hover = (
		not debug and Rect2(111, 87, 98, 22).has_point(source_point(get_local_mouse_position()))
	)
	plate(111, 87, 98, 22, INK, (MILK if hover else GOLD) if n >= 2 else VIOLET)
	box(115, 89, 90, 1, MILK)
	label("WAIT" if net.role == "client" else "PLAY" if n >= 2 else "OPEN", 160, 93, INK, 2, true)
	for side in 2:
		label(
			">" if side == 0 else "<",
			122 + 70 * side + round(sin(clock_time * 5)) * (1 - 2 * side),
			93,
			INK,
			2
		)
	plate(119, 111, 82, 11, INK)
	label(
		"HOST STARTS" if net.role == "client" else "SPACE / START" if n >= 2 else "NEED 2 PLAYERS",
		160,
		114,
		MILK,
		1,
		true
	)
	box(0, 139, 320, 41, INK)
	for i in 3:
		var x = [0, 107, 214][i]
		var c = [COLORS[0], COLORS[1], MINT][i]
		box(x + 1, 139, 104, 1, c)
		label(["WASD", "ARROWS", "GAMEPAD"][i], x + 53, 144, c, 1, true)
		label(
			["W JUMP   E GRAB", "UP JUMP   , GRAB", "A JUMP   X GRAB"][i],
			x + 53,
			153,
			MILK,
			1,
			true
		)
		label(
			["F FIRE   Q AIM", ". FIRE    / AIM", "RT FIRE  UP AIM"][i], x + 53, 161, MILK, 1, true
		)
	box(0, 170, 320, 10, NAVY)
	label(
		(
			"N NETWORK  ESC OPTIONS   F11 FULL   M AUDIO"
			if net.role == "client"
			else "B ADD BOT   - REMOVE   TAB TUNE   F11 FULL   M AUDIO"
		),
		6,
		173,
		DIM
	)
	label("C CRT " + ("ON" if crt.visible else "OFF"), 261, 173, MINT)


func banner(title, subtitle, c):
	var width = maxi(132, title.length() * 8 + 16)
	plate(160 - width * 0.5, 72, width, 35, c)
	label(title, 160, 79, c, 2, true)
	label(subtitle, 160, 96, MILK, 1, true)


func hud():
	box(0, 164, 320, 16, INK)
	box(0, 164, 320, 1, VIOLET)
	label("R%02d" % sim.round_no, 5, 170, MINT)
	label(Sim.NAMES[sim.map], 24, 170)
	label("PRACTICE" if sim.practice else "FIRST TO " + str(sim.tune.Wins), 160, 170, GOLD, 1, true)
	label(
		"C CRT  N NET  ESC OPTIONS" if net.role == "client" else "C CRT  TAB TUNE  ESC PAUSE",
		211,
		170,
		DIM
	)
	if mode == "ready":
		plate(114, 22, 92, 18, INK, GOLD)
		label("GET READY", 160, 26, INK, 2, true)
	if mode in ["result", "over"]:
		var w = sim.winner
		var caption = (
			"DRAW" if w < 0 else ("BOT %d WINS" if devices[w] == BOT else "P%d WINS") % (w + 1)
		)
		if mode == "over":
			caption += " THE MATCH"
		banner(
			caption,
			(
				("WAIT FOR HOST" if net.role == "client" else "SPACE REMATCH  /  L LOBBY")
				if mode == "over"
				else "NEXT ARENA..."
			),
			COLORS[w] if w >= 0 else MILK
		)


# Interpolate simulation samples before rounding once to the virtual display.
func screen_pos(body):
	var alpha = (
		Engine.get_physics_interpolation_fraction() if mode == "play" and not paused else 1.0
	)
	return (body.last_pos.lerp(body.pos, alpha) * 0.25).round()


func _draw():
	if mode == "lobby":
		lobby_art()
	else:
		# Labels stay readable at every zoom level.
		for p in sim.players:
			if not p.alive:
				continue
			var pos = camera.offset + camera.zoom * screen_pos(p)
			var x = clampi(roundi(pos.x), 6, 314)
			var y = roundi(pos.y - 17 * camera.zoom) - 9
			if y < 17 or y > 154:
				continue
			box(x - 5, y, 11, 7, INK)
			label(
				("B" if devices[p.id] == BOT else "P") + str(p.id + 1), x - 3, y + 1, COLORS[p.id]
			)
			box(x - 1, y + 7, 3, 1, COLORS[p.id])
		hud()
	seats()
	if paused and not debug:
		box(0, 0, 320, 180, Color(INK, 0.74))
		banner(
			"PAD LOST" if missing() else "PAUSED",
			(
				"HOST PAUSED   /   N NETWORK"
				if net.role == "client"
				else "L LOBBY  /  ESC OR START RESUME"
			),
			GOLD
		)
		label("HOLD JUMP FOR HEIGHT   /   DOWN + JUMP TO DROP", 160, 116, MILK, 1, true)
	if debug:
		menu()
	net.overlay()
