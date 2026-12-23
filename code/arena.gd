extends "res://code/rendering/art.gd"
const TeamArt = preload("res://code/party_night/team_art.gd")
const Cards = preload("res://code/party_night/cards.gd")
var cards = Cards.new()
var team_scored = false
const PotatoDisplay = preload("res://code/party_night/display.gd")
const PotatoCues = preload("res://code/party_night/cues.gd")
var potato_cues = PotatoCues.new()
const Effects = preload("res://code/rendering/effects.gd")
const Mixer = preload("res://code/audio/mixer.gd")
const Sim = preload("res://code/gameplay/match.gd")
const Skyline = preload("res://code/rendering/skyline.gd")
const BOT = -3
const Brain = preload("res://code/gameplay/bot.gd")
const Headless = preload("res://code/headless/headless.gd")
var ui = preload("res://code/ui/menu.gd").new()
var bindings = preload("res://code/ui/bindings.gd").new()
var highlights = preload("res://code/ui/highlights.gd").new()
# Every match is recorded as positions and buttons. The theater plays one back.
var tape = preload("res://code/replay/tape.gd").new()
var theater = preload("res://code/replay/theater.gd").new()
var series = preload("res://code/gameplay/series.gd").new()
var brains = []
var crt = ColorRect.new()
var collection = Closet.new()
var wardrobe = preload("res://code/ui/wardrobe.gd").new()
var roster = preload("res://code/ui/lobby.gd").new()
var sprint = preload("res://code/ui/challenges/sprint.gd").new()
# Default keyboard seats in action order: left, right, aim up, down, jump,
# grab, fire, dash, throw and meow. Up aims and a separate key jumps.
const KEYS = [
	[KEY_A, KEY_D, KEY_W, KEY_S, KEY_SPACE, KEY_G, KEY_H, KEY_SHIFT, KEY_F, KEY_E],
	[KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_CTRL, KEY_SEMICOLON, KEY_APOSTROPHE, KEY_L, KEY_O, KEY_P]
]
var sim = Sim.new()
var arcade
var net = preload("res://code/network/network.gd").new()
var sky = Skyline.new()
const ART_BORDER = 32
var surface = SubViewport.new()
var picture = TextureRect.new()
var world = preload("res://code/rendering/world.gd").new()
var camera = preload("res://code/rendering/framing.gd").new()
var camera_page = false
var diagnostics = preload("res://code/ui/diagnostics.gd").new()
var movement_panel = preload("res://code/ui/movement_panel.gd").new()

var pads = Input.get_connected_joypads()
var devices = []
var mode = "lobby"
var timer = 0.0

var paused = false
var debug = false
var hitboxes = false
var menu_x = 3
var bits = [0, 0, 0, 0]
# Seat to input bits from a headless agent. They replace that seat's device.
var scripted = {}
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
	sim.duel.active = true


func _ready():
	var headless = Headless.requested()
	if headless or "--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args():
		collection.path = ""
		tape.folder = ""
	# Headless runs use default settings and never save preferences.
	if headless:
		bindings.path = ""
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
	Input.joy_connection_changed.connect(connection)
	if DisplayServer.get_name() == "headless" and "--build-smoke" in OS.get_cmdline_user_args():
		preload("res://code/build_smoke.gd").check.call_deferred(self)
	elif headless:
		Headless.start.call_deferred(self, headless)
	else:
		get_window().files_dropped.connect(func(paths): ui.replays.dropped(self, paths))
		ui.replays.start.call_deferred(self, OS.get_cmdline_user_args())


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
		if crt.visible or theater.showing or (mode not in ["lobby", "sprint"] and (camera.dynamic or sim.map >= Sim.MEDIUM))
		else Window.CONTENT_SCALE_MODE_VIEWPORT
	)

	if get_window().content_scale_mode != display_mode:
		get_window().content_scale_mode = display_mode


func update_view(dt):
	update_display()
	var scale_factor = maxf(1, get_window().get_final_transform().get_scale().x)
	var source = theater.view if theater.showing else highlights.view if highlights.showing else self
	world.bunker.select(source.sim.dojo.active)
	if world.game != source:
		world.game = source
		world.poses = Poses.new()
		camera.fresh = true
	if source != self:
		camera.offset = source.origin
		camera.zoom = source.zoom
		camera.center = (Vector2(160, 90) - source.origin) / source.zoom
	else:
		var full_stage = mode == "lobby" or (arcade and arcade.stop in ["crane", "roof"])
		camera.update(sim, dt, scale_factor, full_stage, render_fraction())
		camera.offset += impact.kick
	if sky.index != source.sim.map:
		sky.index = source.sim.map
		sky.queue_redraw()
		surface.size = Vector2i(source.sim.bounds * 0.25) + Vector2i.ONE * ART_BORDER * 2
	picture.visible = mode != "lobby" or theater.showing
	# WHEN_VISIBLE discovers a newly shown texture one frame too late.
	surface.render_target_update_mode = (
		SubViewport.UPDATE_ALWAYS if picture.visible else SubViewport.UPDATE_DISABLED
	)
	if picture.visible:
		picture.material.set_shader_parameter("zoom", camera.zoom)
		picture.material.set_shader_parameter("origin", camera.offset)
		if not impact.hold or highlights.showing or theater.showing:
			world.queue_redraw()
	var shift = (camera.center - source.sim.bounds * 0.125) * camera.tuning["Parallax %"] * 0.01
	sky.scroll(shift)
	if crt.visible:
		crt.material.set_shader_parameter(
			"wide", mode != "lobby" and (camera.dynamic or sim.map >= Sim.MEDIUM)
		)


func seat_tag(id):
	return ("B" if devices[id] == BOT else "P") + str(id + 1)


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
	if roster.teams(self) and net.role != "client":
		roster.lineup.remove(i)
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
		if not arcade:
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
		if mode == "sprint":
			sprint.pause(self)
			return
		if arcade:
			arcade.pause(self)
		elif mode == "lobby":
			remove_seat(devices.find(id))
			lobby()
		elif sim.teams.active:
			lobby()  # Removes missing seats and keeps the remaining team assignments.
		else:
			if sim.pick.active:
				sim.pick.departed |= 1 << devices.find(id)
			paused = true


func lobby():
	if mode == "sprint":
		sprint.rooms(self)
		return
	roster.home.restore(self)
	sim.teams.active = false
	roster.remote_lineup.active = false
	sim.pick.active = false
	roster.remote_pick = false
	sim.potato.active = false
	roster.remote_hot = false
	collection.token = ""
	series.reset()
	if sim.dojo.active:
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


func reset_view(keep_history = false):
	impact = Impact.new()
	if not arcade:
		if not keep_history and sim.round_no <= 1:
			highlights.reset(series.games > 0 and mode != "lobby")
		net.reset_round()
	surface.size = Vector2i(sim.bounds * 0.25) + Vector2i.ONE * ART_BORDER * 2
	team_scored = false
	cards = Cards.new()
	potato_cues = PotatoCues.new()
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
	sim.start(1, 12345, posmod(index, Sim.TRAINING))
	tape.begin()
	reset_view()
	mode = "play"
	paused = false


func lab_equip(d):
	var player = sim.players[0]
	if sim.dojo.active:
		sim.lab_weapon = player.gun if player.gun >= 0 or d > 0 else 0
	sim.lab_weapon = posmod(sim.lab_weapon + d, sim.combat.gun_count())
	while not sim.combat.available(sim.lab_weapon):
		sim.lab_weapon = posmod(sim.lab_weapon + d, sim.combat.gun_count())
	sim.combat.clear_action(player)
	player.gun = sim.lab_weapon
	player.ammo = Sim.LOAD[player.gun]
	player.cd = 0


func train():
	if roster.playable(self):
		return
	roster.home.borrow_seat(self)
	if net.role == "client" or devices.is_empty() or missing():
		return
	set_debug(false)
	if sim.lab:
		sim.lab = false
		camera.dynamic = bindings.dynamic
	wardrobe.clear()
	sim.practice = true
	sim.dojo.active = true
	if devices.size() != 1 or net.role != "local":
		sim.dojo.partner = 0
	sim.start(devices.size() + int(sim.dojo.partner != 0), randi(), Sim.TRAINING)
	sim.lab_weapon = sim.players[0].gun
	tape.begin()
	reset_view()
	mode = "play"
	paused = false


func launch():
	if roster.teams(self):
		if net.role == "client":
			return
		if missing() or (mode != "lobby" and devices.size() != 4):
			lobby()
			return
		if not devices.any(func(id): return id != BOT):
			return
		while devices.size() < 4:
			sim.party.bot_levels[devices.size()] = -1
			devices.append(BOT)
	if devices.size() < 2 or missing():
		return
	wardrobe.clear()
	collection.begin()
	sim.potato.active = roster.hot(self)
	sim.pick.active = roster.picking(self)
	sim.teams.restore(roster.lineup.snapshot() if roster.teams(self) else [])
	var first = -1
	if sim.teams.active and roster.rotation.is_empty():
		first = 1
	elif sim.potato.active and roster.rotation.is_empty():
		first = 1 if devices.size() >= 3 else 0
	sim.start(devices.size(), randi(), first, roster.rotation)
	tape.begin()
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
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and arcade:
		if mode in ["ready", "play", "result"] and not paused:
			arcade.pause(self)
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if mode == "sprint":
			sprint.pause(self)
		highlights.library.cancel()
	if (
		what == NOTIFICATION_APPLICATION_FOCUS_OUT
		and net.role == "local"
		and mode in ["play", "ready", "pick"]
	):
		paused = true


# Match the shader's display-to-source warp when hit-testing controls.
func source_point(point):
	if not crt.visible:
		return point
	var half_size = Vector2(160, 90)
	var q = point / half_size - Vector2.ONE
	return point + q * Vector2(q.y * q.y, q.x * q.x) * 0.016 * half_size


func display_shortcuts(key):
	match key:
		KEY_M:
			mixer.toggle_mute()
		KEY_C:
			toggle_crt()
		KEY_F11:
			fullscreen()


func _input(e):
	if theater.showing:
		if (
			e is InputEventJoypadButton and e.pressed
			or e is InputEventJoypadMotion and abs(e.axis_value) > 0.65
		):
			ui.pad_input = true
		elif e is InputEventKey and e.pressed:
			ui.pad_input = false
		theater.handle(self, e)
		return
	if mode == "pick" and not paused and not debug and not net.panel and not audio_panel.opened and ui.page.is_empty():
		if cards.handle(self, e):
			return
	if (
		e is InputEventJoypadButton and e.pressed
		or e is InputEventJoypadMotion and abs(e.axis_value) > 0.65
	):
		ui.pad_input = true
	elif e is InputEventKey and e.pressed or e is InputEventMouseButton and e.pressed:
		ui.pad_input = false
	if mode == "sprint":
		sprint.handle(self, e)
		return
	if arcade:
		arcade.handle(self, e)
		return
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
				ui.tuning.pointer(self, e)
				return
			if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE, KEY_TAB, KEY_F1]:
				set_debug(false)
				return
	if net.handle(e):
		return
	if debug and e is InputEventMouse:
		ui.tuning.pointer(self, e)
		return
	var key = e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var btn = e.button_index if e is InputEventJoypadButton and e.pressed else -1
	if sim.dojo.active and net.role != "client" and not debug and not paused:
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
	display_shortcuts(key)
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
	if ui.page != "" or audio_panel.opened or net.panel or net.editing or theater.showing:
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
		tape.step(self)
		return
	step_game(dt)
	tape.step(self)
	net.publish()


func step_game(dt):
	if mode == "sprint":
		sprint.step(self, controls(devices[0]))
		return
	if arcade:
		arcade.step(self, dt)
		return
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
	for seat in scripted:
		if seat < devices.size():
			bits[seat] = scripted[seat]
	if paused:
		return
	if mode == "pick":
		var seat = sim.pick.picker
		var command = bits[seat] if devices[seat] <= net.REMOTE else cards.command
		if sim.pick.advance(sim, command, devices[seat] == BOT):
			next_round()
	elif mode == "ready":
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
			timer = sim.duel.result_time(
				sim, 1.05 if sim.pick.active and sim.champion() < 0 else 1.45, 0.85
			)
	elif mode == "result":
		sim.finish_frame(dt)
		timer -= dt
		if timer <= 0:
			if sim.champion() >= 0:
				if sim.teams.active:
					series.record(sim.teams.totals(sim), sim.teams.sides[sim.champion()])
				else:
					series.record(sim.scores, sim.champion())
				collection.finish(self)
				mode = "over"
			elif sim.pick.offer(sim):
				mode = "pick"
				net.reset_round()  # Discard late combat inputs before accepting a card.
			else:
				next_round()


func next_round():
	sim.next()
	reset_view()
	mode = "ready"
	timer = 1.4 if sim.party.glitch and not sim.pick.active else 0.85
	if sim.party.glitch and not sim.pick.active:
		play("warp")


func _process(dt):
	if sim.teams.active and mode == "result" and sim.winner >= 0 and not team_scored:
		team_scored = true
		play("team_point")
	if mode == "pick" and not paused:
		cards.update(self)
	if sim.potato.active and mode in ["play", "result"] and not paused:
		for sound in potato_cues.sample(sim.potato):
			play(sound)
			if sound == "potato_pop":
				var p = sim.players[sim.potato.victim]
				Effects.spawn(self, ["detonate", p.pos - Vector2(0, 22), p.id, 65])
	impact.update(self, dt)
	theater.update(self, dt)
	if not arcade:
		highlights.update(self, dt)
		if not highlights.automatic:
			ui.podium.update(self, dt)
	mixer.update_coils(sim, mode == "play" and not paused)
	mixer.update_ambience(sim.map if mode in ["ready", "play", "result"] else -1, paused, dt)
	if mode == "play" and not paused:
		alerts.update(self)
	ui.picker.update(self, ui)
	mixer.update_music(sim, mode, paused, bindings.adaptive, clock_time, dt)
	if arcade:
		arcade.music.update(self, arcade, dt)
	update_view(dt)
	if not paused:
		if sim.slow > 0:
			dt *= sim.combat.values["Time %"] * 0.01
		clock_time += dt
		update_lifts(dt)
		Effects.update(self, dt)
	queue_redraw()


func update_lifts(dt):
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
				break
		lifts[i] = move_toward(lifts[i], target, dt * 80) if lifts[i] != null else target


func effect(e):
	tape.hear(e)
	impact.react(self, e)
	sound(e, self)
	Effects.spawn(self, e)
	if sparks.size() > Effects.MAX_SPARKS:
		sparks = sparks.slice(-Effects.MAX_SPARKS)


# The source is this scene or a recording, with its own cats and props.
func sound(e, source):
	var kind = e[0]
	if kind in ["break", "collapse"]:
		var material = source.sim.scenery.CRATE if kind == "collapse" else e[3]
		play(source.sim.scenery.SOUNDS[material])
	elif kind == "fire" and e.size() > 3:
		play("fire" + str(e[3]))
	elif kind == "meow":
		wardrobe.voice(self, e[2], source.collection.looks[e[2]][5], e[3] if e.size() > 3 else 1.0)
	elif kind != "shell":
		play(kind)


func play(key):
	mixer.play_effect(key)


func _exit_tree():
	tape.cut()


func set_debug(state):
	ui.tuning.index = 0
	debug = state
	movement_panel.opened = false
	movement_panel.combat = false
	movement_panel.duel = false
	movement_panel.controller = -1
	movement_panel.drag = -1
	camera_page = false
	ui.tuning.drag = -1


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
		if sim.teams.active:
			sim.teams.add_point(sim, sim.winner, -1)
		else:
			sim.scores[sim.winner] -= 1
	sim.round_no -= 1
	sim.pick.clear()
	sim.next(index)
	reset_view()
	mode = "play"
	paused = false


func flip_panel():
	menu_x = 185 if menu_x == 3 else 3


func cycle_kit():
	if roster.hot(self):
		return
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


func seats():
	box(0, 0, devices.size() * 80 if sim.dojo.active else 320, 17, INK)
	for i in 4:
		var x = i * 80
		if i >= devices.size():
			break
		var c = COLORS[i]
		box(x + 1, 1, 78, 14, NAVY)
		box(x + 1, 15, 78, 1, c)
		box(x + 1, 1, 2, 14, c)
		cat_icon(Vector2(x + 11, 8), sim.party.skins[i], c, collection.looks[i])
		label(seat_tag(i), x + 21, 5, c)
		var p = sim.players[i]
		if not sim.potato.active and sim.party.rules.Overcharge:
			box(
				x + 3,
				14,
				roundi(74 * (p.boost / 3.0 if p.boost > 0 else p.charge / 100.0)),
				1,
				GOLD if p.boost > 0 else MINT
			)
		if sim.teams.active:
			TeamArt.emblem(self, sim.teams.sides[i], x + 40, 8)
		elif not sim.practice:
			label("%02d" % sim.scores[i], x + 34, 3, c, 2)
		elif sim.dojo.active:
			if sim.duel.dashes(sim):
				label("DASH", x + 34, 2, DIM if p.spent else c)
			stamp([".rrr.", "r...r", "r.r.r", "r...r", ".rrr."], x + 32, 8, {"r": PINK})
			label("%03d" % mini(999, sim.dojo.hits[i]), x + 39, 8, MILK)
		elif sim.duel.dashes(sim):
			label("DASH", x + 34, 5, DIM if p.spent else c)
		if not p.alive:
			label("OUT", x + 56, 5, PINK)
		elif sim.potato.active:
			PotatoDisplay.card(self, sim.potato, p, x)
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


# WIN burns down like a fuse. The last cat has to outlive the spark.
func burning_word(sim = self.sim):
	var seat = sim.players.find_custom(func(p): return p.alive)
	if seat < 0:
		return
	var left = clampf(sim.fuse / sim.duel.seconds("Win ms"), 0, 1)
	var c = COLORS[seat]
	var from = 130
	var width = 60
	var tip = from + roundi(width * left)
	label("WIN", 160, 24, Color(INK, 0.8), 4, true)
	label("WIN", 160, 23, VIOLET, 4, true)
	# Redraw the unburned part in the winner's color, one column at a time.
	for i in 3:
		for column in 3:
			var x = 138 + i * 16 + column * 4
			for row in 5:
				if x < tip and FONT["WIN"[i]][row].to_int() & (4 >> column):
					box(x, 23 + row * 4, mini(4, tip - x), 4, c)
	box(from, 46, width, 2, Color(INK, 0.8))
	box(from, 46, tip - from, 2, c)
	var flash = int(clock_time * 30) % 3
	stamp([".g.", "gwg", ".g."], tip - 1, 45, {"g": GOLD, "w": MILK})
	for i in 3:
		box(tip + [-3, 3, 1][(i + flash) % 3], 43 + [0, 2, 5][(i * 2 + flash) % 3], 1, 1, [GOLD, MILK, PINK][i])


func hud():
	if sim.teams.active:
		TeamArt.hud(self)
		return
	if sim.potato.active and mode in ["ready", "play"]:
		PotatoDisplay.strip(self, sim.potato)
		return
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
	if sim.pick.active and sim.party.glitch and mode in ["ready", "play"]:
		var card = sim.party.glitch
		var text = Cards.TITLES[card]
		var width = 8 + text.length() * 4
		plate(5, 168, width, 10, Cards.tint(self, card))
		label(text, 9, 171, Cards.tint(self, card))
		if mode == "ready":
			banner(text, Cards.HELP[card], Cards.tint(self, card))
	elif mode == "ready" and sim.party.glitch:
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
	if mode == "play" and sim.fuse > 0:
		burning_word()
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
		if w < 0 and sim.pick.out_of_shots(sim) and sim.players.any(func(p): return p.alive):
			winner = "DRAW / NO SHOTS"
		if sim.pick.active and sim.champion() < 0 and sim.pick.picker >= 0:
			upcoming = "FIRST OUT   " + seat_tag(sim.pick.picker)
		if sim.potato.active and not sim.potato.out.is_empty():
			upcoming = PotatoDisplay.result(self, sim.potato)
		banner(winner, upcoming, COLORS[w] if w >= 0 else MILK)


# Interpolate simulation samples before rounding once to the virtual display.
func render_fraction():
	return Engine.get_physics_interpolation_fraction() if mode in ["play", "sprint"] and not paused else 1.0


func screen_pos(body):
	return (net.Presentation.sample(body, render_fraction()) * 0.25).round()


func _draw():
	if mode == "sprint":
		sprint.draw(self)
		return
	if arcade:
		arcade.ticket.draw(self, arcade)
		return
	if theater.showing:
		TeamArt.markers(self, theater.view)
		PotatoDisplay.marker(self, theater.view)
		theater.draw(self)
		return
	if highlights.showing:
		TeamArt.markers(self, highlights.view)
		PotatoDisplay.marker(self, highlights.view)
		highlights.draw(self)
		return
	if mode == "lobby":
		roster.draw(self)
	elif mode == "pick":
		seats()
		cards.draw(self)
	else:
		# Labels stay readable at every zoom level.
		for p in sim.players:
			if sim.teams.active or not p.alive or devices.size() == 1 or p.id == sim.potato.carrier:
				continue
			var pos = camera.offset + camera.zoom * screen_pos(p)
			var x = clampi(roundi(pos.x), 6, 314)
			var height = tag_height(p, collection.looks[p.id])
			var y = roundi(pos.y - height * camera.zoom) - 9
			if y < 17 or y > 154:
				continue
			box(x - 5, y, 11, 7, INK)
			label(
				seat_tag(p.id), x - 3, y + 1, COLORS[p.id]
			)
			box(x - 1, y + 7, 3, 1, COLORS[p.id])
		TeamArt.markers(self, self)
		PotatoDisplay.marker(self, self)
		hud()
		seats()
		diagnostics.draw(self)
	if paused and net.role == "client":
		banner("HOST PAUSED", "START SETTINGS" if ui.pad_active(self) else "F10 SETTINGS", GOLD)
	if debug:
		ui.tuning.draw(self)
	net.overlay()
	if audio_panel.opened:
		audio_panel.draw(self)
	ui.draw(self)
