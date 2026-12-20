extends "res://code/rendering/art.gd"
const Mixer = preload("res://code/audio/mixer.gd")
const Sim = preload("res://code/gameplay/match.gd")
const Skyline = preload("res://code/rendering/skyline.gd")
const BOT = -3
const Brain = preload("res://code/gameplay/bot.gd")
var ui = preload("res://code/ui/menu.gd").new()
var bindings = preload("res://code/ui/bindings.gd").new()
var highlights = preload("res://code/ui/highlights.gd").new()
var brains = []
var crt = ColorRect.new()
var swapped_keyboard = false
const KEYS = [
	[KEY_A, KEY_D, KEY_Q, KEY_S, KEY_W, KEY_E, KEY_F, KEY_R, KEY_X, KEY_Z],
	[
		KEY_LEFT,
		KEY_RIGHT,
		KEY_SLASH,
		KEY_DOWN,
		KEY_UP,
		KEY_COMMA,
		KEY_PERIOD,
		KEY_SEMICOLON,
		KEY_APOSTROPHE,
		KEY_BRACKETRIGHT
	]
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
var net = preload("res://code/network/network.gd").new()
var sky = Skyline.new()
const ART_BORDER = 32
var surface = SubViewport.new()
var picture = TextureRect.new()
var world = preload("res://code/rendering/world.gd").new()
var camera = preload("res://code/rendering/framing.gd").new()
var camera_page = false
var movement_panel = preload("res://code/gameplay/movement_panel.gd").new()

var pads = Input.get_connected_joypads()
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

var mixer = Mixer.new()
var audio_panel = preload("res://code/audio/panel.gd").new()
var muted: bool:
	get:
		return mixer.muted
	set(value):
		mixer.muted = value


func _ready():
	bindings.setup(KEYS)
	camera.dynamic = bindings.dynamic
	if bindings.fullscreen:
		get_window().mode = Window.MODE_FULLSCREEN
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
	picture.material.shader = preload("res://assets/shaders/pixel_zoom.gdshader")
	picture.material.set_shader_parameter("border", float(ART_BORDER))
	picture.visible = false
	add_child(picture)
	Input.use_accumulated_input = false
	get_window().min_size = Vector2i(320, 180)
	add_child(mixer)
	crt.visible = bindings.crt
	crt.size = Vector2(320, 180)
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crt.material = ShaderMaterial.new()
	crt.material.shader = preload("res://assets/shaders/crt.gdshader")
	add_child(crt)
	lobby()
	Input.joy_connection_changed.connect(connection)


func fullscreen():
	var win = get_window()
	bindings.fullscreen = win.mode != Window.MODE_FULLSCREEN
	win.mode = Window.MODE_FULLSCREEN if bindings.fullscreen else Window.MODE_WINDOWED
	bindings.save()


func toggle_crt():
	crt.visible = not crt.visible
	bindings.crt = crt.visible
	bindings.save()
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


func has_pad():
	return not pads.is_empty()


func connection(id, connected):
	if connected:
		if not pads.has(id):
			pads.append(id)
	else:
		pads.erase(id)
		if movement_panel.controller == id:
			set_debug(false)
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


func train():
	if net.role == "client" or devices.is_empty() or missing():
		return
	set_debug(false)
	sim.practice = true
	sim.start(devices.size(), randi())
	sim.round_no = 0
	sim.next(Sim.TRAINING)
	reset_view()
	mode = "play"
	paused = false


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
		if device >= 0 and not pads.has(device):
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
	if ui.handle(self, e):
		return
	if not net.panel and not net.editing and audio_panel.handle(self, e):
		return
	if not net.panel and not net.editing:
		if net.role != "client":
			if movement_panel.opened and movement_panel.handle(self, e):
				return
			if (
				(e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_G, KEY_V])
				or (
					debug
					and e is InputEventJoypadButton
					and e.pressed
					and e.button_index in [JOY_BUTTON_Y, JOY_BUTTON_RIGHT_SHOULDER]
				)
			):
				set_debug(true)
				movement_panel.opened = true
				if e is InputEventJoypadButton:
					movement_panel.controller = e.device
					movement_panel.combat = e.button_index == JOY_BUTTON_RIGHT_SHOULDER
				else:
					movement_panel.combat = e.keycode == KEY_V
				return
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
	var key = e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var btn = e.button_index if e is InputEventJoypadButton and e.pressed else -1
	if key in [KEY_F1, KEY_TAB] or btn == JOY_BUTTON_BACK:
		set_debug(not debug)
	if key == KEY_C:
		toggle_crt()
	if key == KEY_M:
		mixer.toggle_mute()
	if key == KEY_F11:
		fullscreen()
	if key == KEY_ESCAPE and debug:
		set_debug(false)
		return
	if btn == JOY_BUTTON_B and debug:
		set_debug(false)
		return
	if (key == KEY_L or btn == JOY_BUTTON_B) and (paused or debug or mode == "over"):
		devices = devices.filter(func(d): return d < 0 or pads.has(d))
		lobby()
		return
	if mode == "lobby":
		if key == KEY_T or btn == JOY_BUTTON_X:
			train()
			return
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
	if key == KEY_F8 and debug:
		restart_round(sim.map)


func controls(id):
	if ui.page != "" or audio_panel.opened or net.panel or net.editing:
		return 0
	if (
		movement_panel.opened
		and (
			(id >= 0 and movement_panel.controller == id)
			or (id == -1 and movement_panel.controller < 0)
		)
	):
		return 0
	if debug and mode == "play" and not movement_panel.opened and (id >= 0 or id == -1):
		return 0
	return bindings.mask(id)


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
		sim.finish_frame(dt)
		timer -= dt
		if timer <= 0:
			if sim.scores.max() >= sim.tune.Wins:
				mode = "over"
			else:
				sim.next()
				reset_view()
				mode = "ready"
				timer = 1.4 if sim.party.glitch else 0.85
				if sim.party.glitch:
					play("warp")


func _process(dt):
	highlights.sample(self, dt)
	if ui.page == "Replay":
		highlights.time += dt
	var intense = (
		mode == "play"
		and not paused
		and (
			sim.party.glitch != 0
			or sim.players.any(func(p): return p.boost > 0)
			or (sim.players.size() > 2 and sim.players.filter(func(p): return p.alive).size() <= 2)
		)
	)
	var pitch = 1.0
	if bindings.adaptive:
		if mode == "ready" and sim.party.glitch:
			pitch = 0.70 if int(clock_time * 9) % 2 else 1.24
		elif sim.slow > 0:
			pitch = 0.76
		elif intense:
			pitch = 1.08
		elif mode == "lobby":
			pitch = 0.96
	mixer.music.pitch_scale = move_toward(mixer.music.pitch_scale, pitch, dt * 0.6)
	update_view(dt)
	if not paused:
		if sim.slow > 0:
			dt *= sim.combat.values["Time %"] * 0.01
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
			var dest = s.p + s.v * dt
			if s.kind != "ghost":
				var y = sim.land_y(s.p, dest)
				if y < 10000 and s.v.y > 0:
					dest.y = y - 1
					s.v *= Vector2(0.65, -0.45)
				s.v.y += 1050 * dt
			s.p = dest
			s.life -= dt
		sparks = sparks.filter(func(s): return s.life > 0)
		for s in rings:
			s.life -= dt
		rings = rings.filter(func(s): return s.life > 0)
	queue_redraw()


func effect(e):
	var kind = e[0]
	if kind == "meow":
		play("meow" + str(sim.party.skins[e[2]]))
	elif kind != "shell":
		play(kind)
	if kind == "heart":
		sparks.append({kind = kind, p = e[1], v = Vector2(0, -280), life = 0.46, c = PINK})
		return
	if kind == "boom":
		rings.append({p = e[1], life = 0.24})
		for particle in sparks:
			var delta = particle.p - e[1]
			if delta.length() < sim.tune["Blast radius"] and particle.kind != "ghost":
				particle.v += delta.normalized() * 420
	if not sim.combat.enabled("Sparks"):
		return
	if kind == "shell":
		sparks.append(
			{kind = kind, p = e[1], v = Vector2(-e[3] * 150, -240), life = 0.82, c = GOLD}
		)
		return
	var tint = GOLD if e[2] < 0 else COLORS[e[2]]
	if kind == "ko":
		sparks.append({p = e[1], v = Vector2(0, -95), kind = "ghost", life = 0.68, c = tint})
	var big = kind in ["ko", "boom", "bonk"]
	var count = roundi((24 if big else 6) * sim.combat.values["Sparks %"] * 0.01)
	for i in count:
		var v = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(70, 420 if big else 160)
		if kind == "boom":
			v *= 1.5
		elif kind in ["catch", "steal", "hook"]:
			v.y = -abs(v.y) - 90
		elif kind == "bank":
			v.y = -abs(v.y) * 1.5
		elif kind == "fire":
			v += sim.players[e[2]].aim * 260
		sparks.append(
			{
				kind = kind,
				p = e[1],
				v = v,
				life = randf_range(0.1, 0.44),
				c = MILK if i % 3 == 0 else tint
			}
		)
	if sparks.size() > 320:
		sparks = sparks.slice(-320)


func play(sound):
	mixer.play_effect(sound)


func set_debug(state):
	ui.debug_index = 0
	debug = state
	movement_panel.opened = false
	movement_panel.combat = false
	movement_panel.controller = -1
	movement_panel.drag = -1
	camera_page = false
	drag = -1


func restart_round(index):
	if index == Sim.TRAINING:
		train()
		return
	if devices.size() < 2 or missing():
		return
	if sim.map == Sim.TRAINING:
		sim.practice = false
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
	[89, 131, 39, "F3 CAMERA"],
	[4, 131, 40, "G MOVE"],
	[46, 131, 41, "V COMBAT"]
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
			if not camera_page and hidden_button(i):
				continue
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
						devices = devices.filter(func(d): return d < 0 or pads.has(d))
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
						restart_round((sim.map + 1) % Sim.TRAINING)
					11, 12:
						movement_panel.opened = true
						movement_panel.combat = i == 12
					10:
						camera_page = true
					9:
						cycle_kit()
				return
		if Rect2(70, 16, 60, settings.size() * 9).has_point(pt):
			drag = int((pt.y - 16) / 9)
	if drag >= 0:
		var limit = ranges[drag]
		var v = lerpf(limit[0], limit[1], clampf((pt.x - 72) / 54.0, 0, 1))
		settings[settings.keys()[drag]] = clampi(
			roundi(v / limit[2]) * limit[2], limit[0], limit[1]
		)


func cycle_kit():
	sim.starter = (sim.starter + 2) % (Sim.GUNS.size() + 1) - 1
	while not sim.combat.available(sim.starter):
		sim.starter = (sim.starter + 2) % (Sim.GUNS.size() + 1) - 1
	if sim.map == Sim.TRAINING:
		sim.round_no -= 1
		sim.next(sim.map)
		reset_view()
	elif mode != "lobby":
		restart_round(sim.map)


func hidden_button(i):
	return (
		(i in [1, 2] and mode == "lobby")
		or (i == 6 and sim.map == Sim.TRAINING)
		or (i == 8 and devices.size() < 2)
	)


func menu():
	if movement_panel.opened:
		movement_panel.draw(self)
		return
	var settings = camera.tuning if camera_page else sim.tune
	var ranges = camera.RANGES if camera_page else LIMITS
	var buttons = CAMERA_BUTTONS if camera_page else MENU_BUTTONS
	var mouse = source_point(get_local_mouse_position()) - Vector2(menu_x, 3)
	draw_set_transform(Vector2(menu_x, 3))
	plate(0, 0, 132, 174, MINT, INK)
	for i in buttons.size():
		var b = buttons[i]
		if not camera_page and hidden_button(i):
			continue
		var title = b[3]
		if i == 11 and has_pad():
			title = "Y MOVE"
		if i == 12 and has_pad():
			title = "RB COMBAT"
		if camera_page and net.role == "client":
			if i == 1:
				title = "BACK"
			if i >= 6:
				continue
		if not camera_page and i == 1 and paused:
			title = "RUN"
		if i == 9:
			title = "KIT " + ("EMPTY" if sim.starter < 0 else Sim.GUNS[sim.starter])
		var hot = (
			Rect2(b[0], b[1], b[2], 10).has_point(mouse)
			or ui.debug_index == settings.size() + ui.debug_rows(self).find(i)
		)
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
		if i == ui.debug_index:
			box(3, y - 2, 126, 9, VIOLET)
		label(key, 5, y, MILK if i == ui.debug_index else DIM)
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
	if mode == "lobby":
		label("X TRAIN" if has_pad() else "T TRAIN", 44, 6, GOLD)
	for i in devices.size():
		var line = ("B%d " if devices[i] == BOT else "P%d ") % (i + 1)
		for k in 9:
			if bits[i] & (1 << k):
				line += ["L ", "R ", "UP ", "DN ", "JUMP ", "PICK ", "FIRE ", "DASH ", "TOSS"][k]
		label(line, 5, 141 + i * 8, COLORS[i])
	draw_set_transform(Vector2.ZERO)


func seats():
	box(0, 0, 320, 17, INK)
	for i in 4:
		var x = i * 80
		var active = i < devices.size()
		if not active and mode != "lobby":
			continue
		var c = COLORS[i] if active else VIOLET
		box(x + 1, 1, 78, 14, NAVY)
		box(x + 1, 15, 78, 1, c)
		box(x + 1, 1, 2, 14, c)
		cat_icon(Vector2(x + 11, 8), sim.party.skins[i], c)
		label(("B" if active and devices[i] == BOT else "P") + str(i + 1), x + 21, 5, c)
		if not active:
			if mode == "lobby":
				label("OPEN", x + 37, 5, DIM)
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
			if id in [-1, -2] and bindings.maps[id + 2] != bindings.defaults[id + 2]:
				device = "KEYS " + str(id + 3)
			label(device, x + 34, 5)
			stamp(["....c", "...cc", "c.cc.", ".cc.."], x + 68, 6, {"c": MINT})
		else:
			var p = sim.players[i]
			if sim.party.rules.Overcharge:
				box(
					x + 3,
					14,
					roundi(74 * (p.boost / 3.0 if p.boost > 0 else p.charge / 100.0)),
					1,
					GOLD if p.boost > 0 else MINT
				)
			if sim.map == Sim.TRAINING:
				label(
					"DASH" if sim.movement.enabled("Dash") else "LAB",
					x + 34,
					5,
					DIM if p.spent else c
				)
			else:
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
	for side in 2:
		var x = 52 + 216 * side
		ledge(10 + 216 * side, 119, 84, COLORS[side])
		hero(x, 119, side, 1 - 2 * side)
		label(sim.party.CATS[sim.party.skins[side]], x, 132, COLORS[side], 1, true)


func banner(title, subtitle, c):
	var width = maxi(132, title.length() * 8 + 16)
	plate(160 - width * 0.5, 72, width, 35, c)
	label(title, 160, 79, c, 2, true)
	label(subtitle, 160, 96, MILK, 1, true)


func hud():
	box(0, 164, 320, 16, INK)
	box(0, 164, 320, 1, VIOLET)
	if sim.map != Sim.TRAINING:
		label("R%02d" % sim.round_no, 5, 170, MINT)
	label(Sim.NAMES[sim.map], 5 if sim.map == Sim.TRAINING else 24, 170)
	if sim.party.glitch:
		label(sim.party.MODES[sim.party.glitch], 160, 170, PINK, 1, true)
	elif sim.map == Sim.TRAINING:
		var hint = (
			"INSTANT RESPAWN"
			if net.role == "client"
			else ("BACK  Y MOVE / RB COMBAT" if has_pad() else "G MOVE    V COMBAT")
		)
		label(hint, 160, 170, GOLD, 1, true)
	else:
		label(
			"PRACTICE" if sim.practice else "FIRST TO " + str(sim.tune.Wins),
			160,
			170,
			GOLD,
			1,
			true
		)
	if mode == "play" and not paused and not debug and not audio_panel.opened and not net.panel:
		var action = (
			("START MENU" if has_pad() else "F10 MENU")
			if net.role == "client"
			else ("START PAUSE" if has_pad() else "ESC PAUSE")
		)
		label(action, 267, 170, DIM)
	if mode == "ready" and sim.party.glitch:
		for i in 8:
			box(
				posmod(roundi(clock_time * 370) + i * 81, 320),
				40 + i * 12,
				32 + i * 4,
				2,
				Color(PINK if i % 2 else MINT, 0.55)
			)
		banner("SYSTEM GLITCH", sim.party.MODES[sim.party.glitch], PINK)
	elif mode == "ready":
		plate(114, 22, 92, 18, INK, GOLD)
		label("GET READY", 160, 26, INK, 2, true)
	if mode == "result" and sim.slow <= 0:
		var w = sim.winner
		banner(
			"DRAW" if w < 0 else "P%d WINS" % (w + 1),
			"NEXT ARENA...",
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
	if paused and net.role == "client":
		banner("HOST PAUSED", "F10 SETTINGS", GOLD)
	if debug:
		menu()
	net.overlay()
	if audio_panel.opened:
		audio_panel.draw(self)
	ui.draw(self)
