extends "res://code/rendering/art.gd"
const Contacts = preload("res://code/rendering/contacts.gd")
const Mixer = preload("res://code/audio/mixer.gd")
const Sim = preload("res://code/gameplay/match.gd")
const Skyline = preload("res://code/rendering/skyline.gd")
const BOT = -3
const Brain = preload("res://code/gameplay/bot.gd")
var ui = preload("res://code/ui/menu.gd").new()
var bindings = preload("res://code/ui/bindings.gd").new()
var highlights = preload("res://code/ui/highlights.gd").new()
var series = preload("res://code/gameplay/series.gd").new()
var brains = []
var crt = ColorRect.new()
var quick_claw = "--claw-lab" in OS.get_cmdline_user_args()
var claw_layout = 1 if "--deep-shaft" in OS.get_cmdline_user_args() else 0
var quick_lab = "--map-lab" in OS.get_cmdline_user_args()
var collection = Closet.new()
var wardrobe = preload("res://code/ui/wardrobe.gd").new()
var roster = preload("res://code/ui/lobby.gd").new()
# Default keyboard seats in action order: left, right, aim up, down, jump,
# grab, fire, dash, throw and meow. Up aims and a separate key jumps.
const KEYS = [
	[KEY_A, KEY_D, KEY_W, KEY_S, KEY_SPACE, KEY_G, KEY_H, KEY_SHIFT, KEY_F, KEY_E],
	[KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_CTRL, KEY_SEMICOLON, KEY_APOSTROPHE, KEY_L, KEY_O, KEY_P]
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
var diagnostics = preload("res://code/ui/diagnostics.gd").new()
var movement_panel = preload("res://code/gameplay/movement_panel.gd").new()

var pads = Input.get_connected_joypads()
var devices = []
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
const Impact = preload("res://code/rendering/impact.gd")
var impact = Impact.new()
var alerts = preload("res://code/audio/alerts.gd").new()
var audio_panel = preload("res://code/audio/panel.gd").new()
var muted: bool:
	get:
		return mixer.muted
	set(value):
		mixer.muted = value


func _init():
	super()  # Build the shared pixel font before the first menu.
	sim.combat.preview = true


func _ready():
	if "--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args():
		collection.path = ""
	collection.restore()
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
	world.COLORS = COLORS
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
	if quick_lab or quick_claw:
		roster.home.go(self, "input")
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
	var source = highlights.view if highlights.showing else self
	world.bunker.select(source.sim.dojo.layout)
	if world.game != source:
		world.game = source
		world.poses = Poses.new()
		camera.fresh = true
	if source != self:
		camera.offset = source.origin
		camera.zoom = source.zoom
		camera.center = (Vector2(160, 90) - source.origin) / source.zoom
	else:
		camera.update(sim, dt, scale_factor, mode == "lobby", render_fraction())
		camera.offset += impact.kick
	if sky.index != source.sim.map:
		sky.index = source.sim.map
		sky.queue_redraw()
		surface.size = Vector2i(source.sim.bounds * 0.25) + Vector2i.ONE * ART_BORDER * 2
	picture.visible = mode != "lobby"
	# WHEN_VISIBLE discovers a newly shown texture one frame too late.
	surface.render_target_update_mode = (
		SubViewport.UPDATE_ALWAYS if picture.visible else SubViewport.UPDATE_DISABLED
	)
	if picture.visible:
		picture.material.set_shader_parameter("zoom", camera.zoom)
		picture.material.set_shader_parameter("origin", camera.offset)
		if not impact.hold or highlights.showing:
			world.queue_redraw()
	var shift = (camera.center - source.sim.bounds * 0.125) * camera.tuning["Parallax %"] * 0.01
	sky.scroll(shift)
	if crt.visible:
		crt.material.set_shader_parameter(
			"wide", mode != "lobby" and (camera.dynamic or sim.map >= Sim.MEDIUM)
		)


func bot_level(i):
	var level = sim.party.bot_levels[i]
	return bindings.bot_level if level < 0 else level


func bots(delta, level = -1):
	if delta > 0 and devices.size() < 4 and devices.count(BOT) < 3:
		sim.party.bot_levels[devices.size()] = level
		devices.append(BOT)
		lobby()
	elif delta < 0 and devices.has(BOT):
		remove_seat(devices.rfind(BOT))
		lobby()


func remove_seat(i):
	wardrobe.remove(i)
	collection.remove(i)
	devices.remove_at(i)
	sim.party.bot_levels.remove_at(i)
	sim.party.bot_levels.append(-1)
	for choices in [sim.party.skins, sim.party.colors]:
		choices.append(choices.pop_at(i))


func sync_colors():
	for i in 4:
		COLORS[i] = PALETTE[sim.party.colors[i]]


func change_color(i, direction):
	var choice = sim.party.colors[i]
	for step in PALETTE.size():
		choice = posmod(choice + direction, PALETTE.size())
		if select_color(i, choice):
			break


func select_color(i, choice):
	var colors = sim.party.colors
	var other = colors.find(choice)
	if other >= 0 and other < devices.size():
		return false
	if other >= 0:
		colors[other] = colors[i]
	colors[i] = choice
	sync_colors()
	return true


func has_pad():
	return not pads.is_empty()


func connection(id, connected):
	if connected:
		if not pads.has(id):
			ui.pad_input = true
			pads.append(id)
	else:
		highlights.library.cancel()
		pads.erase(id)
		if roster.driver == id:
			roster.focus = false
		if movement_panel.controller == id:
			set_debug(false)
	if net.role == "client":
		if not connected and net.pad == id:
			net.pad = null
			wardrobe.clear()
			roster.focus = false
			net.say("PAD LOST   A REJOIN OR 1 / 2 KEYS")
		return
	if not connected and devices.has(id):
		if mode == "lobby":
			remove_seat(devices.find(id))
			lobby()
		else:
			paused = true


func lobby():
	roster.home.restore(self)
	collection.token = ""
	series.reset()
	if sim.dojo.layout >= 0:
		camera.dynamic = bindings.dynamic
	if sim.lab:
		sim.lab = false
		camera.dynamic = bindings.dynamic
	if net.role != "client":
		for i in range(devices.size() - 1, -1, -1):
			if devices[i] >= 0 and devices[i] not in pads:
				remove_seat(i)
	sync_colors()
	roster.focus = false
	mode = "lobby"
	paused = false
	set_debug(false)
	sim.practice = false

	sim.start(devices.size(), 1)
	sim.round_no = 0
	sim.next(0)
	reset_view()


func reset_view():
	impact = Impact.new()
	if sim.round_no <= 1:
		highlights.reset(series.games > 0 and mode != "lobby")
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
	world.poses = Poses.new()
	alerts = preload("res://code/audio/alerts.gd").new()


func open_lab(index):
	roster.home.borrow_seat(self)
	if net.role != "local" or devices.size() != 1 or devices[0] == BOT or missing():
		return
	if not sim.lab:
		camera.dynamic = false
		sim.lab_weapon = 0
	wardrobe.clear()
	sim.lab = true
	sim.practice = true
	quick_lab = false
	sim.start(1, 12345, posmod(index, Sim.TRAINING))
	reset_view()
	mode = "play"
	paused = false


func lab_equip(d):
	var player = sim.players[0]
	if sim.dojo.layout >= 0:
		sim.lab_weapon = player.gun if player.gun >= 0 or d > 0 else 0
	sim.lab_weapon = posmod(sim.lab_weapon + d, sim.combat.gun_count())
	while not sim.combat.available(sim.lab_weapon):
		sim.lab_weapon = posmod(sim.lab_weapon + d, sim.combat.gun_count())
	sim.combat.clear_action(player)
	player.gun = sim.lab_weapon
	player.ammo = Sim.LOAD[player.gun]
	player.cd = 0


func train():
	roster.home.borrow_seat(self)
	if net.role == "client" or devices.is_empty() or missing():
		return
	set_debug(false)
	if sim.lab:
		sim.lab = false
		camera.dynamic = bindings.dynamic
	wardrobe.clear()
	sim.practice = true
	# Keep protocol 26 training compatible until a layout is chosen.
	sim.dojo.layout = claw_layout if net.role == "local" else -1
	if devices.size() != 1 or net.role != "local":
		sim.dojo.partner = 0
	sim.start(devices.size() + int(sim.dojo.partner != 0), randi(), Sim.TRAINING)
	sim.lab_weapon = sim.players[0].gun
	reset_view()
	mode = "play"
	paused = false


func launch():
	if devices.size() < 2 or missing():
		return
	wardrobe.clear()
	collection.begin()
	sim.start(devices.size(), randi(), -1, roster.rotation)
	reset_view()
	mode = "ready"
	timer = 1.15
	paused = false
	play("ui_pick")


func missing():
	for device in devices:
		if device >= 0 and not pads.has(device):
			return true
	return false


func toggle_device(id):
	if devices.has(id):
		remove_seat(devices.find(id))
	elif devices.size() < 4:
		devices.append(id)
		collection.join(self,devices.size()-1)
	else:
		net.say("LOBBY FULL")
		return
	lobby()


func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		highlights.library.cancel()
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
	if (
		e is InputEventJoypadButton and e.pressed
		or e is InputEventJoypadMotion and abs(e.axis_value) > 0.65
	):
		ui.pad_input = true
	elif e is InputEventKey and e.pressed or e is InputEventMouseButton and e.pressed:
		ui.pad_input = false
	if highlights.automatic and mode == "over":
		if highlights.skip(e):
			highlights.automatic = false
		return
	if ui.handle(self, e):
		return
	if not net.panel and not net.editing and audio_panel.handle(self, e):
		return
	if not net.panel and not net.editing:
		if net.role != "client":
			if movement_panel.opened and movement_panel.handle(self, e):
				return
			if (
				(e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_F5, KEY_V])
				or (
					debug
					and e is InputEventJoypadButton
					and e.pressed
					and e.button_index == JOY_BUTTON_Y
				)
			):
				set_debug(true)
				movement_panel.opened = true
				if e is InputEventJoypadButton:
					movement_panel.controller = e.device
					movement_panel.combat = false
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
	if sim.dojo.layout >= 0 and not debug and not paused:
		if key == KEY_F8:
			train()
			return
		if key == KEY_F9 and key not in bindings.maps[0] and key not in bindings.maps[1]:
			lab_equip(-1 if e.shift_pressed else 1)
			return
	if sim.lab and not debug and not paused:
		# Keep any existing custom keyboard binding ahead of lab shortcuts.
		if devices[0] < 0 and key in bindings.maps[devices[0] + 2]:
			return
		if key in [KEY_F6, KEY_F7, KEY_F8]:
			open_lab(sim.map + {KEY_F6: -1, KEY_F7: 1, KEY_F8: 0}[key])
			return
		if key == KEY_F9:
			lab_equip(-1 if e.shift_pressed else 1)
			return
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
	# Space is a jump key, so only Enter or Start leaves the podium.
	if key in [KEY_ENTER, KEY_SPACE] or btn == JOY_BUTTON_START:
		if mode == "over" and key != KEY_SPACE:
			launch()
		elif mode != "lobby" and btn == JOY_BUTTON_START and not missing():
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
			brains[i].level = bot_level(i)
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
			play("round")
	elif mode == "play":
		collection.ticks += 1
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
			if sim.champion() >= 0:
				series.record(sim.scores, sim.champion())
				collection.finish(self)
				mode = "over"
			else:
				sim.next()
				reset_view()
				mode = "ready"
				timer = 1.4 if sim.party.glitch else 0.85
				if sim.party.glitch:
					play("warp")


func _process(dt):
	impact.update(self, dt)
	highlights.update(self, dt)
	if not highlights.automatic:
		ui.podium.update(self, dt)
	mixer.update_coils(sim, mode == "play" and not paused)
	mixer.update_ambience(sim.map if mode in ["ready", "play", "result"] else -1, paused, dt)
	if mode == "play" and not paused:
		alerts.update(self)
	ui.picker.update(self, ui)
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
	impact.react(self, e)
	var kind = e[0]
	if kind in ["break", "collapse"]:
		var collapse = kind == "collapse"
		var material = sim.scenery.CRATE if collapse else e[3]
		play(sim.scenery.SOUNDS[material])
		if sim.combat.enabled("Sparks"):
			var count = 36 if collapse else 16
			for i in roundi(count * sim.combat.values["Sparks %"] * 0.01):
				var offset = randf_range(-0.5, 0.5) * e[3] if collapse else 0.0
				var v = Vector2(randf_range(-310, 310), randf_range(-470, -80))
				var c = MILK if i % 4 == 0 else sim.scenery.COLORS[material]
				sparks.append(
					{
						p = e[1] + Vector2(offset, 0),
						v = v,
						c = c,
						life = randf_range(0.35, 0.82),
						kind = "debris",
						material = material
					}
				)
			if sparks.size() > 320:
				sparks = sparks.slice(-320)
		return
	if kind == "fire" and e.size() > 3:
		play("fire" + str(e[3]))
	elif kind == "meow":
		wardrobe.voice(self,e[2],collection.looks[e[2]][5])
	elif kind != "shell":
		play(kind)
	if kind in ["empty", "dry", "alarm"]:
		return
	if kind == "heart":
		sparks.append({kind = kind, p = e[1], v = Vector2(0, -280), life = 0.46, c = PINK})
		return
	if kind == "magnet":
		rings.append(
			{
				kind = kind,
				p = e[1],
				end = e[3],
				gun = e[4],
				radius = sim.combat.values["Magnet dist"],
				life = Contacts.LIFE
			}
		)
	if kind == "burst":
		rings.append({kind = kind, p = e[1], outgoing = e[3], life = Contacts.LIFE})
	if kind == "swap":
		for point in [e[1], e[3]]:
			rings.append({kind = kind, p = point, life = Contacts.LIFE})
	if kind in ["boom", "detonate"]:
		var radius = e[3] if kind == "detonate" else sim.tune["Blast radius"]
		rings.append({p = e[1], life = 0.24, radius = radius})
		for particle in sparks:
			var delta = particle.p - e[1]
			if delta.length() < radius and particle.kind != "ghost":
				particle.v += delta.normalized() * 420
	if not sim.combat.enabled("Sparks"):
		return
	if (
		kind in ["catch", "perfect", "stomp", "bonk", "bank", "block", "return"]
		and sim.combat.values["Sparks %"] > 0
	):
		var outgoing = e[3] if e.size() > 3 else Vector2.UP
		rings.append({kind = kind, p = e[1], life = Contacts.LIFE, outgoing = outgoing})
	if kind == "shell":
		sparks.append(
			{kind = kind, p = e[1], v = Vector2(-e[3] * 150, -240), life = 0.82, c = GOLD}
		)
		return
	var tint = GOLD if e[2] < 0 else COLORS[e[2]]
	if kind in ["blop", "bubble", "trap"]:
		tint = Color("7bfaff")
	if kind in ["unbox", "shock", "sizzle", "perfect", "riposte", "stomp", "crush"]:
		tint = GOLD
	if kind == "ko":
		sparks.append({p = e[1], v = Vector2(0, -95), kind = "ghost", life = 0.68, c = tint})
	var big = kind in ["unbox", "ko", "boom", "detonate", "bonk"]
	var count = roundi((24 if big else 6) * sim.combat.values["Sparks %"] * 0.01)
	for i in count:
		var v = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(70, 420 if big else 160)
		if kind == "unbox":
			v.y = -absf(v.y) - 80
			tint = [GOLD, MINT, PINK, MILK][i % 4]
		elif kind in ["boom", "detonate"]:
			v *= 1.5
			tint = GOLD if i % 2 else Color("ff6230")
		elif kind in ["catch", "steal", "hook", "stomp", "perfect", "crush"]:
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
	if sim.lab:
		open_lab(index)
		return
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


func tuning_button(i):
	match i:
		0:
			set_debug(false)
		1:
			paused = not paused
		2:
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
		10:
			ui.show_diagnostics(self)
		9:
			cycle_kit()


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
				tuning_button(i)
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
	if sim.lab:
		lab_equip(1)
		return
	sim.cycle_starter(1)
	if sim.map == Sim.TRAINING:
		sim.round_no -= 1
		sim.next(sim.map)
		reset_view()
	elif mode != "lobby":
		restart_round(sim.map)


func hidden_button(i):
	return (
		(i in [1, 2] and mode == "lobby")
		or (i == 6 and (sim.map == Sim.TRAINING or sim.lab))
		or (i == 8 and not sim.lab and devices.size() < 2)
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
	ui.tuning_tabs(self)
	for i in buttons.size():
		var b = buttons[i]
		if not camera_page and hidden_button(i):
			continue
		var title = b[3]
		if camera_page and net.role == "client":
			if i == 1:
				title = "BACK"
			if i >= 6:
				continue
		if not camera_page and i == 1 and paused:
			title = "RUN"
		if i == 9:
			var kit = sim.lab_weapon if sim.lab else sim.starter
			title = "KIT " + ("EMPTY" if kit < 0 else Sim.GUNS[kit])
		var hot = (
			(not ui.pad_active(self) and Rect2(b[0], b[1], b[2], 10).has_point(mouse))
			or ui.debug_index == settings.size() + ui.debug_rows(self).find(i)
		)
		var active = (i == 5 and hitboxes) or (i == 6 and sim.practice)
		if camera_page:
			active = (i == 4 and camera.dynamic) or (i == 5 and not camera.dynamic)
		box(b[0], b[1], b[2], 10, GOLD if hot else MINT if active else VIOLET)
		label(title, b[0] + b[2] * 0.5, b[1] + 2, INK if hot or active else MILK, 1, true)
	for i in settings.size():
		var y = 18 + i * 9
		var key = settings.keys()[i]
		var value = settings[key]
		var limits = ranges[i]
		var fill = round(54.0 * (value - limits[0]) / (limits[1] - limits[0]))
		if i == ui.debug_index:
			box(3, y - 2, 126, 9, VIOLET)
			box(2, y - 2, 2, 9, GOLD)
		label(
			"Rounds" if key == "Wins" and sim.party.fixed_rounds else key,
			5,
			y,
			GOLD if i == ui.debug_index else DIM
		)
		label(str(value), 68 - str(value).length() * 4, y, MILK)
		box(72, y + 1, 55, 3, NAVY)
		box(72, y + 1, fill, 3, MINT)
		box(71 + fill, y - 1, 3, 7, GOLD if drag == i else MILK)
	if camera_page:
		label("ZOOM %d%%" % roundi(camera.zoom * 100), 66, 100, MINT, 1, true)
	if net.role != "client":
		var tabkeys = "LB/RB" if ui.pad_active(self) else "[ ]"
		prompts([[tabkeys, "TABS"]], 145, 66)
	draw_set_transform(Vector2.ZERO)


func seats():
	box(0, 0, devices.size() * 80 if sim.dojo.layout >= 0 else 320, 17, INK)
	for i in 4:
		var x = i * 80
		if i >= devices.size():
			break
		var c = COLORS[i]
		box(x + 1, 1, 78, 14, NAVY)
		box(x + 1, 15, 78, 1, c)
		box(x + 1, 1, 2, 14, c)
		cat_icon(Vector2(x + 11, 8), sim.party.skins[i], c, collection.looks[i])
		label(("B" if devices[i] == BOT else "P") + str(i + 1), x + 21, 5, c)
		var p = sim.players[i]
		if sim.party.rules.Overcharge:
			box(
				x + 3,
				14,
				roundi(74 * (p.boost / 3.0 if p.boost > 0 else p.charge / 100.0)),
				1,
				GOLD if p.boost > 0 else MINT
			)
		if not sim.practice:
			label("%02d" % sim.scores[i], x + 34, 3, c, 2)
		elif sim.dojo.layout >= 0:
			label("DASH", x + 34, 2, DIM if p.spent or not sim.movement.enabled("Dash") else c)
			stamp([".rrr.", "r...r", "r.r.r", "r...r", ".rrr."], x + 32, 8, {"r": PINK})
			label("%03d" % sim.dojo.hits[i], x + 39, 8, MILK)
		elif sim.movement.enabled("Dash"):
			label("DASH", x + 34, 5, DIM if p.spent else c)
		if not p.alive:
			label("OUT", x + 56, 5, PINK)
		elif p.gun >= 0:
			weapon(Vector2(x + 59, 8), p.gun)
			if sim.Combat.endless(sim, p.gun):
				stamp([".##.##.", "#..#..#", ".##.##."], x + 69, 6, {"#": GOLD})
			else:
				label(str(p.ammo), x + 71, 5, PINK if p.ammo == 0 else GOLD)
		else:
			label("--", x + 59, 5, DIM)


func banner(title, subtitle, c):
	var width = maxi(132, title.length() * 8 + 16)
	plate(160 - width * 0.5, 72, width, 35, c)
	label(title, 160, 79, c, 2, true)
	label(subtitle, 160, 96, MILK, 1, true)


func hud():
	if not sim.practice and mode in ["ready", "play"]:
		var goal = sim.goal_label()
		if sim.party.fixed_rounds:
			goal = (
				"OVERTIME"
				if sim.round_no > sim.tune.Wins
				else "ROUND %d/%d" % [sim.round_no, sim.tune.Wins]
			)
		var w = 10 + goal.length() * 4
		plate(160 - w / 2, 168, w, 10, VIOLET)
		label(goal, 160, 171, GOLD, 1, true)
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
		var upcoming = "NEXT ARENA..."
		if sim.champion() >= 0:
			upcoming = "MATCH COMPLETE"
		elif sim.party.fixed_rounds and sim.round_no >= sim.tune.Wins:
			upcoming = "TIED / OVERTIME"
		var winner = (
			"DRAW" if w < 0 else ("B%d WINS" if devices[w] == BOT else "P%d WINS") % (w + 1)
		)
		banner(winner, upcoming, COLORS[w] if w >= 0 else MILK)


# Interpolate simulation samples before rounding once to the virtual display.
func render_fraction():
	return Engine.get_physics_interpolation_fraction() if mode == "play" and not paused else 1.0


func screen_pos(body):
	return (body.last_pos.lerp(body.pos, render_fraction()) * 0.25).round()


func _draw():
	if highlights.showing:
		highlights.draw(self)
		return
	if mode == "lobby":
		roster.draw(self)
	else:
		# Labels stay readable at every zoom level.
		for p in sim.players:
			if not p.alive or devices.size() == 1:
				continue
			var pos = camera.offset + camera.zoom * screen_pos(p)
			var x = clampi(roundi(pos.x), 6, 314)
			var height = tag_height(p, collection.looks[p.id])
			var y = roundi(pos.y - height * camera.zoom) - 9
			if y < 17 or y > 154:
				continue
			box(x - 5, y, 11, 7, INK)
			label(
				("B" if devices[p.id] == BOT else "P") + str(p.id + 1), x - 3, y + 1, COLORS[p.id]
			)
			box(x - 1, y + 7, 3, 1, COLORS[p.id])
		hud()
		seats()
		diagnostics.draw(self)
	if paused and net.role == "client":
		banner("HOST PAUSED", "START SETTINGS" if ui.pad_active(self) else "F10 SETTINGS", GOLD)
	if debug:
		menu()
	net.overlay()
	if audio_panel.opened:
		audio_panel.draw(self)
	ui.draw(self)
