extends RefCounted

const SteamMenu = preload("res://code/ui/steam_menu.gd")
const UP = JOY_BUTTON_DPAD_UP
const DOWN = JOY_BUTTON_DPAD_DOWN
const LEFT = JOY_BUTTON_DPAD_LEFT
const RIGHT = JOY_BUTTON_DPAD_RIGHT
const OKAY = JOY_BUTTON_A
const CANCEL = JOY_BUTTON_B
const KEYS = {
	KEY_UP: UP,
	KEY_DOWN: DOWN,
	KEY_LEFT: LEFT,
	KEY_RIGHT: RIGHT,
	KEY_ENTER: OKAY,
	KEY_KP_ENTER: OKAY,
	KEY_ESCAPE: CANCEL
}
const PROFILES = ["Keyboard 1", "Keyboard 2", "Controller"]
const FEEDBACK = {"Final replay": "auto_replay", "Hit effects": "impacts", "Rumble": "rumble"}
var presets = preload("res://code/party_night/preset_menu.gd").new()
var pool_parent = "Party"
var page = ""
var index = 0
var profile = 2
var capturing = false
var message = ""
var axes = {}
var tuning = preload("res://code/ui/tuning.gd").new()
var net_index = 0
var digit = 0
var network_parent = ""
const KEYPAD_BACK = Rect2(66, 131, 40, 11)
const KEYPAD_DELETE = Rect2(214, 131, 40, 11)
const NET_CLOSE = Rect2(260, 21, 12, 12)
const CANCEL_BIND = Rect2(131, 159, 58, 12)
var last_base = "Lobby"
var return_settings = false
var layout_page = ""
var pointer = []
var pad_input = null
const Sheets = preload("res://code/ui/sheets.gd")
var guide_art = preload("res://code/ui/pad_guide.gd").new()
var replays = preload("res://code/ui/replays.gd").new()
var picker = preload("res://code/ui/arena_picker.gd").new()
var podium = preload("res://code/ui/podium.gd").new()
var next_bot = 1
var return_debug = false
var settings_row = "Audio"
var mapping_parent = "Settings"


func pad_active(g):
	return g.has_pad() if pad_input == null else pad_input and g.has_pad()


func open_bots(g):
	if g.net.role != "client":
		next_bot = g.bindings.bot_level
		open("Bots")


func change_bot(g, i, d):
	if g.net.role != "client" and i < g.devices.size() and g.devices[i] == g.BOT:
		g.sim.party.bot_levels[i] = posmod(g.bot_level(i) + d, g.Brain.LEVELS.size())


func show_diagnostics(g):
	return_debug = true
	g.set_debug(false)
	open("Debug text")


func restore_settings(g):
	return_settings = false
	open("Settings")
	index = maxi(0, choices(g, page).find(settings_row))


func tabs(g):
	if (
		g.mode == "lobby"
		and not g.roster.title
		and page in ["Bots", "Arena", "Rules", "Settings", "Network"]
	):
		if g.roster.home.party and not g.roster.playable(g) and g.net.role == "local":
			return ["Bots", "Arena", "Settings"]
		return (
			(["Bots"] if g.net.role != "client" else []) + ["Arena", "Rules", "Settings", "Network"]
		)
	if page in ["Display", "Button mapping", "Controller guide", "Party"]:
		return (
			["Display", "Button mapping", "Controller guide"]
			+ ([] if g.net.role == "client" or g.roster.playable(g) else ["Party"])
		)
	return []


func tuning_index(g):
	if g.camera_page:
		return 3
	if g.movement_panel.opened:
		return 4 if g.movement_panel.duel else 1 if g.movement_panel.combat else 2
	return 0


func tuning_tabs(g):
	if g.net.role != "client":
		Sheets.draw(g, Sheets.TUNING, tuning_index(g), pad_active(g), true)


func switch_tab(g, d, device):
	if g.debug:
		if g.net.role == "client":
			return
		var m = g.movement_panel
		var i = posmod(tuning_index(g) + d, Sheets.TUNING.size())
		g.set_debug(true)
		g.camera_page = i == 3
		m.opened = i in [1, 2, 4]
		m.controller = device if m.opened else -1
		m.combat = i == 1
		m.duel = i == 4
		m.selected = 0
		return
	var pages = tabs(g)
	if pages.is_empty():
		return
	var tab = pages[posmod(pages.find(page) + d, pages.size())]
	mapping_parent = "Settings"
	if tab == "Bots":
		open_bots(g)
	else:
		open(tab)
	if tab == "Arena":
		index = g.roster.arena_index()


func open(name):
	if page == "Debug text" and name != page:
		return_debug = false
	page = name
	index = 0
	capturing = false
	message = ""
	pointer.clear()


func base(g):
	if g.paused and g.net.role != "client":
		return "Pause"
	if g.mode == "lobby":
		return "Lobby"
	if g.mode == "over":
		return "Awards"
	return ""


func sync(g):
	var current = base(g)
	if current != last_base:
		last_base = current
		index = 0
		pointer.clear()
		if (
			page
			in [
				"Arena",
				"Bots",
				"Lab arena",
				"Replay",
				"Network",
				"Online friends",
				"Party",
				"Glitch pool",
				"Weapon pool",
				"Presets",
				"Rules",
				"Return to title?",
				"Exit game?"
			]
		):
			open("")


func choices(g, screen):
	var guest = g.net.role == "client"
	match screen:
		"Debug text":
			return g.diagnostics.flags.keys() + ["Back"]
		"Bots":
			var rows = []
			if not guest and g.devices.size() < 4 and g.devices.count(g.BOT) < 3:
				rows.append("Add bot")
			for i in g.devices.size():
				if g.devices[i] == g.BOT:
					rows += ["Bot %d" % (i + 1), "Remove %d" % (i + 1)]
			return rows + ["Back"]
		"Exit game?":
			return ["Cancel", "Exit game"]
		"Return to title?":
			return ["Cancel", "Return to title"]
		"Rules":
			if g.roster.hot(g):
				return ["Victory", "Target", "Arena toys", "Ghost cats", "Back"]
			if g.roster.teams(g):
				return ["Victory", "Target", "Friendly fire", "Starting kit", "Overcharge",
					"Arena toys", "Ghost cats", "Ghost nudges", "Game set", "Duel rules", "Weapon pool", "Back"]
			if g.roster.picking(g):
				return ["Victory", "Target", "Starting kit", "Overcharge", "Arena toys",
					"Ghost cats", "Ghost nudges", "Glitch pool", "Game set", "Duel rules", "Weapon pool", "Back"]
			return (
				["Mode", "Victory", "Target", "Starting kit"]
				+ g.sim.party.rules.keys()
				+ ["Glitch pool", "Game set", "Duel rules"]
				+ ([] if guest else ["Bot level"])
				+ ["Back"]
			)
		"Lab arena":
			return g.sim.NAMES.slice(0, g.sim.TRAINING)
		"Arena":
			return ["All arenas"] + g.sim.NAMES.slice(0, g.sim.TRAINING)
		"Pause":
			if g.sim.dojo.active:
				var drills = ["Resume", "Lab weapon", "Lab camera"]
				if g.net.role == "local" and g.devices.size() == 1:
					drills.append("Partner")
				return drills + ["Reset lab", "Settings", "Tuning", "Lobby"]
			if g.sim.lab:
				return [
					"Resume",
					"Lab arena",
					"Reset map",
					"Lab weapon",
					"Lab camera",
					"Settings",
					"Tuning",
					"Lobby"
				]
			return ["Resume", "Settings", "Tuning", "Lobby"]
		"Awards":
			var items = [] if guest else ["Rematch"]
			if not g.highlights.best.is_empty():
				items.append("Replay")
			items.append("Settings")
			items.append("Network" if guest else "Lobby")
			return items
		"Settings":
			var items = ["Audio", "Display", "Button mapping", "Controller guide"]
			if not guest:
				items += ["Tuning"] if g.roster.playable(g) else ["Party", "Tuning"]
			items += ["Camera"] + ([] if guest else ["Bot level"]) + ["Replays", "Back"]
			return items
		"Replays":
			return replays.rows()
		"Display":
			return (
				["CRT", "Fullscreen", "Dynamic camera"] + FEEDBACK.keys() + ["Debug text", "Back"]
			)
		"Network", "Connecting", "Steam invite", "Online friends":
			if screen == "Network" and g.roster.playable(g) and g.net.role == "local":
				return ["Host LAN", "Join LAN", "Diagnostics", "Back"]
			return SteamMenu.rows(g, screen)
		"Party":
			return g.sim.party.rules.keys() + ["Glitch pool", "Back"]
		"Weapon pool":
			return g.sim.GUNS.slice(g.sim.Combat.DOUBLE, g.sim.combat.gun_count()) + ["Back"]
		"Glitch pool":
			return g.sim.party.MODES.slice(1) + ["Back"]
		"Button mapping":
			return (
				["Layout"]
				+ g.bindings.ACTIONS
				+ ["Reset pad" if profile == 2 else "Reset keyboards", "Back"]
			)
		"Controller guide":
			return ["Button mapping", "Back"]
	return []


func value(g, row):
	var s = g.sim
	var party = s.party
	if page == "Weapon pool" and row in s.GUNS:
		return flag(s.combat.enabled(row))
	if page == "Replays":
		return replays.value(row)
	if row in FEEDBACK:
		return flag(g.bindings.get(FEEDBACK[row]))
	if page == "Debug text" and row in g.diagnostics.flags:
		return flag(g.diagnostics.flags[row])
	if page == "Bots" and row != "Back" and not row.begins_with("Remove"):
		var level = next_bot if row == "Add bot" else g.bot_level(row.right(1).to_int() - 1)
		return "< " + g.Brain.LEVELS[level] + " >"
	match row:
		"Bot level":
			return "< " + g.Brain.LEVELS[g.bindings.bot_level] + " >"
		"Partner":
			return "< " + s.dojo.PARTNERS[s.dojo.partner] + " >"
		"Lab weapon":
			if s.dojo.active:
				var gun = s.players[0].gun
				return "< " + (s.GUNS[gun] if gun >= 0 else "Empty") + " >"
			return "< " + s.GUNS[s.lab_weapon] + " >"
		"Lab camera":
			return "Follow" if g.camera.dynamic else "Full map"
		"Lab arena":
			return s.NAMES[s.map]
		"Friendly fire":
			return flag(g.roster.setup(g).friendly)
		"Mode":
			return party.VARIANTS[party.variant]
		"Victory":
			return "Most wins" if party.fixed_rounds else "First to"
		"Target":
			return (
				("%d rounds" if party.fixed_rounds else "%d wins") % s.tune.Wins
				if s.tune.Wins != 1
				else "1 round" if party.fixed_rounds else "1 win"
			)
		"Game set":
			return "Expanded" if s.combat.preview else "Original"
		"Duel rules":
			return flag(s.duel.active)
		"Starting kit":
			if not g.roster.playable(g) and party.variant == party.Variant.ARMS_RACE:
				return "By score"
			return "Empty" if s.starter < 0 else s.GUNS[s.starter]
		"Glitch pool":
			return "%d / 6" % party.pool.size()

	match row:
		"Layout":
			return "< " + PROFILES[profile] + " >"
		"CRT":
			return flag(g.crt.visible)
		"Fullscreen":
			return flag(g.get_window().mode == Window.MODE_FULLSCREEN)
		"Dynamic camera":
			return flag(g.camera.dynamic)
		"Adaptive music":
			return flag(g.bindings.adaptive)
		"Glitches":
			if party.variant == party.Variant.CHAOS:
				return "Every round"
			if party.variant == party.Variant.ARMS_RACE:
				return "Off"
			var v = g.sim.party.rules.Glitches
			return "OFF" if not v else "EVERY %d" % v
	if row in g.sim.party.MODES:
		return flag(g.sim.party.MODES.find(row) in g.sim.party.pool)
	if row in g.sim.party.rules:
		return flag(g.sim.party.rules[row])
	if row in g.bindings.ACTIONS:
		return g.bindings.title(profile, g.bindings.ACTIONS.find(row))
	return ""


func flag(v):
	return "ON" if v else "OFF"


func back(g):
	if page == "Connecting":
		g.net.leave("CANCELLED")
		return
	if page == "Steam invite":
		g.net.steam.invitation = 0
		g.net.steam.inviter = 0
		open("")
		return
	if page == "Online friends":
		open("Network")
		return
	# A late Meow must not dismiss the podium. Leaving requires the Lobby row.
	if page == "" and base(g) == "Awards":
		return
	g.play("ui_back")
	if page == "":
		if g.paused and not g.missing():
			g.paused = false

	elif page == "Debug text":
		if return_debug:
			return_debug = false
			open("")
			g.set_debug(true)
			tuning.index = g.sim.tune.size() + tuning.visible_buttons(g).find(10)
		else:
			open("Display")
			index = choices(g, page).find("Debug text")
	elif page in ["Glitch pool", "Weapon pool"]:
		var prev = page
		open(pool_parent)
		index = choices(g, page).find(prev)
	elif page == "Button mapping" and mapping_parent == "Controller guide":
		open(mapping_parent)
	elif page == "Replays" and replays.from_home:
		open("")
	elif page in ["Button mapping", "Controller guide", "Party", "Display", "Replays"]:
		settings_row = page
		restore_settings(g)
	else:
		var parent = base(g)
		var prev = page
		open("")
		if parent in ["Pause", "Awards"]:
			index = maxi(0, choices(g, parent).find(prev))
		elif (
			parent == "Lobby"
			and (pad_active(g) or g.roster.restore_strip)
			and prev in ["Bots", "Arena", "Rules", "Network", "Settings"]
		):
			g.roster.restore_strip = false
			g.roster.action = g.roster.actions(g).find(prev)
			g.roster.focus = g.roster.action >= 0
			if pad_active(g) and g.roster.driver not in g.pads:
				g.roster.driver = g.pads[0]


func act(g, row, d, device):
	if row != "Back":
		g.play("ui_pick")
	if (page == "Network" or page in SteamMenu.PAGES) and SteamMenu.act(g, row, device):
		return
	var cfg = g.bindings
	if row in FEEDBACK:
		var setting = FEEDBACK[row]
		cfg.set(setting, not cfg.get(setting))
		cfg.save()
		return
	var s = g.sim
	var party = s.party
	var r = party.rules
	if page == "Arena":
		if g.net.role != "client" and g.mode == "lobby":
			var rotation = g.roster.rotation
			var id = s.NAMES.find(row)
			if row == "All arenas":
				rotation.clear()
			elif id in rotation:
				rotation.erase(id)
			elif id >= 0 and id < s.TRAINING:
				rotation.append(id)
		return
	if page == "Replays" and row != "Back":
		replays.act(g, row)
		return
	if page == "Debug text" and row in g.diagnostics.flags:
		g.diagnostics.flags[row] = not g.diagnostics.flags[row]
		return
	if page == "Bots" and row != "Back":
		if g.net.role == "client" or g.mode != "lobby":
			return
		var i = row.right(1).to_int() - 1
		if row == "Add bot":
			g.bots(1, next_bot)
		elif row.begins_with("Remove"):
			if i >= 0 and i < g.devices.size() and g.devices[i] == g.BOT:
				g.remove_seat(i)
				g.lobby()
		else:
			change_bot(g, i, d)
		index = mini(index, choices(g, page).size() - 1)
		pointer.clear()
		return
	if (
		page in ["Rules", "Glitch pool", "Weapon pool", "Party"]
		and g.net.role == "client"
		and row not in ["Back", "Glitch pool", "Weapon pool"]
	):
		return
	if page == "Weapon pool" and row in s.GUNS:
		s.toggle_combat(row)
		if not s.combat.available(s.lab_weapon):
			s.lab_weapon = 0
		return
	match row:
		"Bot level":
			if g.net.role != "client":
				cfg.bot_level = posmod(cfg.bot_level + d, g.Brain.LEVELS.size())
				cfg.save()
		"Lab arena":
			open(row)
			index = s.map
		"Partner":
			var weapon = s.players[0].gun
			s.dojo.partner = posmod(s.dojo.partner + d, s.dojo.PARTNERS.size())
			g.train()
			g.paused = true
			if weapon >= 0 and weapon < s.GUNS.size() and s.combat.available(weapon):
				s.players[0].gun = weapon
				s.players[0].ammo = s.LOAD[weapon]
		"Reset lab":
			g.train()
		"Reset map":
			g.open_lab(s.map)
		"Lab weapon":
			g.lab_equip(d)
		"Lab camera":
			g.camera.dynamic = not g.camera.dynamic
			g.camera.fresh = true
		"Cancel":
			open("")
		"Return to title":
			g.roster.return_to_title(g)
		"Exit game":
			g.net.leave()
			g.get_tree().quit()
		"Friendly fire":
			if g.mode == "lobby" and g.roster.teams(g) and g.net.role != "client":
				g.roster.lineup.friendly = not g.roster.lineup.friendly
		"Mode":
			party.variant = posmod(party.variant + d, party.VARIANTS.size())
		"Victory":
			party.fixed_rounds = not party.fixed_rounds
		"Target":
			s.tune.Wins = posmod(s.tune.Wins - 1 + d, 15) + 1
		"Game set":
			s.combat.preview = not s.combat.preview
			if not s.combat.available(s.starter):
				s.starter = -1
			if not s.combat.available(s.lab_weapon):
				s.lab_weapon = 0
		"Duel rules":
			s.duel.active = not s.duel.active
		"Starting kit":
			if g.roster.playable(g) or party.variant != party.Variant.ARMS_RACE:
				s.cycle_starter(d)
		"Glitch pool", "Weapon pool":
			pool_parent = page
			open(row)
		"Play", "Rematch":
			g.launch()
		"Resume":
			if not g.missing():
				g.paused = false
		"Lobby":
			g.lobby()
		"Bots":
			open_bots(g)
		"Debug text":
			return_debug = false
			open(row)
		"Back":
			back(g)
		"Replay":
			g.highlights.time = 0
			open(row)
		"Settings", "Display", "Controller guide", "Arena", "Network", "Button mapping", "Party":
			if row == "Button mapping":
				mapping_parent = page
			open(row)
		"Replays":
			replays.enter(g, false)
		"Layout":
			profile = posmod(profile + d, 3)
		"Reset pad", "Reset keyboards":
			cfg.reset(profile)
			message = "DEFAULTS RESTORED"
		"CRT":
			g.toggle_crt()
		"Fullscreen":
			g.fullscreen()
		"Adaptive music":
			cfg.adaptive = not cfg.adaptive
			cfg.save()
		"Dynamic camera":
			g.camera.dynamic = not g.camera.dynamic
			cfg.dynamic = g.camera.dynamic
			cfg.save()
		"Glitches":
			if party.variant != party.Variant.CLASSIC:
				return
			r.Glitches = [0, 4, 5][posmod([0, 4, 5].find(r.Glitches) + d, 3)]
		"Audio", "Tuning", "Camera", "Diagnostics":
			settings_row = row
			return_settings = page == "Settings"
			open("")
			if row == "Audio":
				g.audio_panel.opened = true
			elif row == "Diagnostics":
				net_index = 0
				network_parent = row
				g.net.panel = true
			else:
				g.set_debug(true)
				g.camera_page = row == "Camera"
		"Host", "Host LAN":
			open("")
			g.net.open_session(true)
		"Join", "Join LAN":
			digit = 0
			network_parent = row
			open("")
			g.net.address = ""
			g.net.editing = true
		"Disconnect":
			open("")
			g.net.leave()
		_:
			if row in g.sim.party.MODES:
				var mode = g.sim.party.MODES.find(row)
				var pool = g.sim.party.pool
				if mode in pool:
					pool.erase(mode)
				else:
					pool.append(mode)
			elif row in r:
				r[row] = not r[row]
			elif row in cfg.ACTIONS:
				capturing = true
				message = ""
			elif page == "Lab arena":
				open("")
				g.open_lab(s.NAMES.find(row))


func capture(g, e):
	var code = -1
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			capturing = false
			message = ""
			return
		if profile != 2:
			code = e.physical_keycode if e.physical_keycode else e.keycode
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_BACK or (profile != 2 and e.button_index == CANCEL):
			capturing = false
			message = ""
			return
		if profile == 2:
			code = e.button_index
	elif profile == 2 and e is InputEventJoypadMotion and e.axis_value > 0.65:
		if e.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			code = 100 if e.axis == JOY_AXIS_TRIGGER_LEFT else 101
	if code < 0:
		return
	if g.bindings.bind(profile, index - 1, code):
		capturing = false
		message = "SAVED"
	else:
		message = "RESERVED"


func nav(e):
	if e is InputEventKey and e.pressed:
		return KEYS.get(e.keycode, -1)
	if e is InputEventJoypadButton and e.pressed:
		return e.button_index
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var id = e.device * 10 + e.axis
		if abs(e.axis_value) < 0.35:
			axes[id] = 0
		if abs(e.axis_value) > 0.65 and axes.get(id, 0) != sign(e.axis_value):
			axes[id] = sign(e.axis_value)
			if e.axis == JOY_AXIS_LEFT_X:
				return RIGHT if e.axis_value > 0 else LEFT
			return DOWN if e.axis_value > 0 else UP
	return -1


func tab_input(g, e, n, key):
	var pages = Sheets.TUNING if g.debug else tabs(g)
	if pages.is_empty() or (g.debug and g.net.role == "client"):
		return false
	var device = e.device if e is InputEventJoypadButton else -1
	if (
		n in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]
		or key in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT]
	):
		switch_tab(
			g, 1 if n == JOY_BUTTON_RIGHT_SHOULDER or key == KEY_BRACKETRIGHT else -1, device
		)
		return true
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var pt = g.source_point(e.position)
		if g.debug:
			pt -= Vector2(g.menu_x, 3)
		elif pt.y >= 5 and pt.y < 22:
			for side in [-1, 1]:
				var x = 29 if side < 0 else 294
				if absf(pt.x - x) <= 7:
					switch_tab(g, side, device)
					return true
		var current = tuning_index(g) if g.debug else pages.find(page)
		for i in pages.size():
			if Sheets.rect(i, pages.size(), g.debug).has_point(pt):
				if current != i:
					switch_tab(g, i - current, device)
				return true
	return false


func handle(g, e):
	sync(g)
	var click = e is InputEventMouseButton and e.pressed
	var go_back = click and e.button_index == MOUSE_BUTTON_RIGHT
	if capturing:
		if (
			go_back
			or (
				click
				and e.button_index == MOUSE_BUTTON_LEFT
				and CANCEL_BIND.has_point(g.source_point(e.position))
			)
		):
			capturing = false
			message = ""
			return true
		capture(g, e)
		return true
	if e is InputEventKey and e.echo and e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		return true
	var n = CANCEL if go_back else nav(e)
	var key = e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	if page == "Presets":
		presets.handle(g, e, n, key)
		return true
	if page == "Connecting" and key in [KEY_N, KEY_F2]:
		return false
	if return_settings and not (g.audio_panel.opened or g.debug or g.net.panel or return_debug):
		restore_settings(g)
	if not g.net.editing and not g.net.panel:
		network_parent = ""
	if g.net.editing and e is InputEventKey and key in [KEY_ENTER, KEY_KP_ENTER]:
		return false
	if g.net.editing or g.net.panel:
		if click and e.button_index == MOUSE_BUTTON_LEFT:
			return network_click(g, g.source_point(e.position))
		return network(g, n)
	if g.audio_panel.opened:
		if e is InputEventJoypadButton or e is InputEventJoypadMotion:
			var keys = {
				UP: KEY_UP,
				DOWN: KEY_DOWN,
				LEFT: KEY_LEFT,
				RIGHT: KEY_RIGHT,
				OKAY: KEY_ENTER,
				CANCEL: KEY_ESCAPE,
				JOY_BUTTON_X: KEY_M,
				JOY_BUTTON_Y: KEY_Y
			}
			if keys.has(n):
				var k = InputEventKey.new()
				k.keycode = keys[n]
				k.pressed = true
				g.audio_panel.handle(g, k)
			return true
		return false
	if (
		g.debug
		and g.movement_panel.opened
		and g.movement_panel.controller >= 0
		and (e is InputEventJoypadButton or e is InputEventJoypadMotion)
		and e.device != g.movement_panel.controller
	):
		# Another player's dash or fire must not change the live editor tab.
		return true
	if tab_input(g, e, n, key):
		g.play("ui_move")
		return true
	if g.debug:
		if g.movement_panel.opened:
			if n == CANCEL:
				g.set_debug(false)
				return true
			if (
				(e is InputEventJoypadButton or e is InputEventJoypadMotion)
				and g.movement_panel.controller < 0
				and n >= 0
			):
				g.movement_panel.controller = e.device
			if n in [UP, DOWN, LEFT, RIGHT, OKAY] and not e is InputEventJoypadButton:
				var j = InputEventJoypadButton.new()
				j.pressed = true
				j.device = g.movement_panel.controller
				j.button_index = n
				g.movement_panel.handle(g, j)
				return true
			return false
		return tuning.navigate(g, n)
	if n == JOY_BUTTON_START and g.net.role == "client" and g.mode != "lobby":
		open("Settings" if page == "" else "")
		return true
	if key == KEY_F10 and page not in SteamMenu.PAGES:
		open("Settings" if page == "" else "")
		return true
	var screen = page if page else base(g)
	if not screen:
		return false
	if screen == "Lobby":
		return g.roster.handle(g, e, n, key)
	if screen == "Replay":
		if g.highlights.library.handle(g, e):
			return true
		if (
			n in [OKAY, CANCEL]
			or (
				e is InputEventMouseButton
				and e.pressed
				and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]
			)
		):
			back(g)
		return true
	var rows = choices(g, screen)
	if rows.is_empty():
		return false
	index = posmod(index, rows.size())
	if screen in ["Arena", "Lab arena"] and e is InputEventMouseButton and e.pressed:
		if picker.scroll(e, g.source_point(e.position), self, rows.size()):
			return true
	if e is InputEventMouseMotion and layout_page == screen:
		for i in mini(pointer.size(), rows.size()):
			if pointer[i].has_point(g.source_point(e.position)):
				index = i
	if (
		e is InputEventMouseButton
		and e.pressed
		and e.button_index == MOUSE_BUTTON_LEFT
		and layout_page == screen
	):
		var pt = g.source_point(e.position)
		if screen in ["Arena", "Lab arena"] and picker.DONE.has_point(pt):
			back(g)
			return true
		for i in mini(pointer.size(), rows.size()):
			if pointer[i].has_point(pt):
				index = i
				var row = rows[i]
				var dx = pt.x - pointer[i].get_center().x
				if screen == "Bots" and row != "Back" and not row.begins_with("Remove") and dx > 41:
					var direction = -1 if dx < 72 else 1
					if row == "Add bot":
						next_bot = posmod(next_bot + direction, 3)
					else:
						change_bot(g, row.right(1).to_int() - 1, direction)
				else:
					# The arrows flank the value on the right, not the row centre.
					var text = row_text(g, screen, row)
					var direction = 1
					if text.begins_with("< "):
						var pivot = pointer[i].end.x - 8 - text.length() * 2
						if pt.x >= pivot - text.length() * 2 - 4 and pt.x < pivot:
							direction = -1
					act(g, row, direction, e.device)
				return true
	if (
		(screen == "Controller guide" and n in [LEFT, RIGHT])
		or (
			screen == "Awards"
			and n in [LEFT, RIGHT, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]
		)
	):
		index = posmod(index + (1 if n in [RIGHT, JOY_BUTTON_RIGHT_SHOULDER] else -1), rows.size())
	elif rows[index] == "Add bot" and n in [LEFT, RIGHT]:
		next_bot = posmod(next_bot + (1 if n == RIGHT else -1), 3)
	elif n in [UP, DOWN]:
		index = posmod(index + (1 if n == DOWN else -1), rows.size())
		g.play("ui_move")
		message = ""
	elif n == CANCEL:
		back(g)
	elif (
		n == OKAY
		or (
			n in [LEFT, RIGHT]
			and screen not in ["Arena", "Lab arena"]
			and not value(g, rows[index]).is_empty()
			and rows[index] not in g.bindings.ACTIONS
			and rows[index] not in ["Lab arena", "Glitch pool"]
		)
	):
		act(g, rows[index], -1 if n == LEFT else 1, e.device)
	else:
		return page != ""
	return true


func keypad_rect(i):
	return Rect2(110 + i % 4 * 25, 119 + floori(i / 4.0) * 12, 24, 11)


func net_rect(i):
	return Rect2(49 + 56 * i, 135, 54, 12)


func network_click(g, pt):
	if g.net.editing:
		if KEYPAD_BACK.has_point(pt):
			return network(g, CANCEL)
		if KEYPAD_DELETE.has_point(pt):
			return network(g, JOY_BUTTON_X)
		for i in 12:
			if keypad_rect(i).has_point(pt):
				digit = i
				return network(g, OKAY)
	elif NET_CLOSE.has_point(pt):
		return network(g, CANCEL)
	else:
		for i in 4:
			var r = net_rect(i)
			if r.has_point(pt):
				net_index = i
				return network(g, OKAY if i >= 2 else LEFT if pt.x < r.get_center().x else RIGHT)
	return true


func network(g, n):
	var net = g.net
	if net.editing:
		if n == CANCEL:
			net.editing = false
		elif n in [LEFT, RIGHT, UP, DOWN]:
			digit = posmod(digit + {LEFT: -1, RIGHT: 1, UP: -4, DOWN: 4}[n], 12)
		elif n == OKAY:
			if digit == 11:
				net.open_session(false)
			elif net.address.length() < 15:
				net.address += "1234567890."[digit]
		elif n == JOY_BUTTON_X:
			net.address = net.address.left(-1)
		else:
			return false
	elif net.panel:
		if n == CANCEL:
			net.panel = false
		elif n in [UP, DOWN, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
			net_index = posmod(net_index + (1 if n in [DOWN, JOY_BUTTON_RIGHT_SHOULDER] else -1), 4)
		elif n in [LEFT, RIGHT, OKAY]:
			var d = 1 if n != LEFT else -1
			match net_index:
				0:
					net.lag = clampi(net.lag + 25 * d, 0, 300)
				1:
					net.loss = clampi(net.loss + 5 * d, 0, 50)
				2:
					if n == OKAY:
						net.loss = 0
						net.lag = 0
				3:
					if n == OKAY:
						if net.role == "local":
							net.panel = false
						else:
							net.leave()
		else:
			return false
	if (
		network_parent
		and not (net.editing or net.panel)
		and (n == CANCEL or (n == OKAY and net.role == "local"))
	):
		open("Network")
		index = maxi(0, choices(g, page).find(network_parent))
		network_parent = ""
	return true


func row_text(g, screen, row):
	var text = value(g, row)
	if (
		screen == "Rules"
		and row in ["Mode", "Victory", "Target", "Starting kit", "Glitches", "Game set"]
		and g.net.role != "client"
		and text not in ["By score", "Every round"]
		and not (row == "Glitches" and g.sim.party.variant != 0)
	):
		return "< " + text + " >"
	return text


func draw(g):
	sync(g)
	if g.net.editing:
		for button in [KEYPAD_BACK, KEYPAD_DELETE]:
			g.plate(
				button.position.x, button.position.y, button.size.x, button.size.y, g.VIOLET, g.NAVY
			)
			g.label(
				"BACK" if button == KEYPAD_BACK else "DELETE",
				button.get_center().x,
				button.position.y + 3,
				g.MILK,
				1,
				true
			)
		for i in 12:
			var r = keypad_rect(i)
			var x = r.position.x
			var y = r.position.y
			g.box(x, y, 24, 11, g.GOLD if digit == i else g.NAVY)
			g.label(
				"JOIN" if i == 11 else "1234567890."[i],
				x + 12,
				y + 3,
				g.INK if digit == i else g.MILK,
				1,
				true
			)
		if pad_active(g):
			g.prompts([["A", "TYPE"], ["X", "DELETE"], ["B", "BACK"]], 157)
		else:
			g.prompts([["ENTER", "JOIN"], ["ESC", "BACK"]], 157)
		return
	if g.net.panel:
		g.plate(
			NET_CLOSE.position.x,
			NET_CLOSE.position.y,
			NET_CLOSE.size.x,
			NET_CLOSE.size.y,
			g.PINK,
			g.NAVY
		)
		g.label("X", NET_CLOSE.get_center().x, NET_CLOSE.position.y + 3, g.MILK, 1, true)
		var actions = [
			"< DELAY >", "< LOSS >", "RESET", "CLOSE" if g.net.role == "local" else "DISCONNECT"
		]
		for i in actions.size():
			var r = net_rect(i)
			var hot = net_index == i
			g.plate(
				r.position.x,
				r.position.y,
				r.size.x,
				r.size.y,
				g.GOLD if hot else g.VIOLET,
				g.GOLD if hot else g.NAVY
			)
			g.label(
				actions[i], r.get_center().x, r.position.y + 3, g.INK if hot else g.MILK, 1, true
			)
		if pad_active(g):
			g.prompts([["LB/RB", "TABS"], ["<>", "ADJUST"], ["A", "SELECT"], ["B", "BACK"]], 149)
		else:
			g.prompts([["<>", "ADJUST"], ["ENTER", "SELECT"], ["ESC", "BACK"]], 149)
		return
	if g.debug or g.audio_panel.opened:
		return
	if return_settings and not return_debug:
		restore_settings(g)
	var screen = page if page else base(g)
	if not screen or screen == "Lobby":
		return
	if screen == "Presets":
		presets.draw(g)
		return
	if screen == "Replay":
		g.highlights.draw(g)
		return
	layout_page = screen
	pointer.clear()
	var rows = choices(g, screen)
	index = posmod(index, rows.size())
	var guide = screen == "Controller guide"
	if screen == "Awards":
		podium.draw(g, self, rows)
		return
	var pages = tabs(g)
	var selecting = screen in ["Arena", "Lab arena"]
	var mapping = screen == "Button mapping"
	var height = 9 if screen == "Weapon pool" or (screen == "Rules" and rows.size() > 13) else 10 if mapping or screen == "Rules" else 15 if rows.size() < 10 else 13
	var width = 202
	var center_y = 91
	var top = center_y - rows.size() * height / 2
	if guide or mapping:
		top = 145 if guide else 28
	g.box(0, 0, 320, 180, Color(g.INK, 0.82))
	if not pages.is_empty():
		g.box(0, 0, 320, 21, g.INK)
		g.plate(17, 21, 286, 153, g.MINT, g.INK)
		Sheets.draw(g, pages, pages.find(page), pad_active(g))
	else:
		g.plate(17 if selecting else 29, 6, 286 if selecting else 262, 168, g.MINT, g.INK)
		g.label("Arena" if selecting else screen, 160, 12, g.MINT, 2, true)
	if screen == "Network" or screen in SteamMenu.PAGES:
		SteamMenu.draw(g, screen)
	if selecting:
		picker.draw(g, self, rows)
		return
	if guide:
		guide_art.draw(g)
	for i in rows.size():
		var row = rows[i]
		var rect = Rect2(160 - width / 2, top + height * i, width, height - 1)
		if guide:
			rect = Rect2(51 + i * 111, 143, 107, 13)
		pointer.append(rect)
		var focus = index == i
		var x = rect.position.x
		var y = rect.position.y
		var text = row_text(g, screen, row)
		if capturing and focus:
			text = (
				"Try another"
				if message == "RESERVED"
				else "Press a button" if profile == 2 else "Press a key"
			)
		var c = g.INK if focus else g.MILK
		g.plate(
			x,
			y,
			rect.size.x,
			rect.size.y,
			g.GOLD if focus else g.VIOLET,
			g.GOLD if focus else g.NAVY
		)
		var baseline = y + floori((rect.size.y - 5) / 2)
		if screen == "Bots" and row != "Back":
			if row == "Add bot":
				g.icon("Bots", x + 8, baseline, g.INK if focus else g.MINT)
				g.label("+ ADD BOT", x + 22, baseline, c)
			else:
				var seat = row.right(1).to_int() - 1
				var tint = g.COLORS[seat]
				if row.begins_with("Remove"):
					g.label(
						"- REMOVE B%d" % (seat + 1),
						rect.get_center().x,
						baseline,
						g.INK if focus else g.DIM,
						1,
						true
					)
					continue
				g.cat_icon(Vector2(x + 12, y + 8), g.sim.party.skins[seat], tint)
				g.label(
					"B%d  %s" % [seat + 1, g.sim.party.CATS[g.sim.party.skins[seat]]],
					x + 24,
					baseline,
					g.INK if focus else tint
				)
			g.label(text, x + 173, baseline, g.INK if focus else g.MINT, 1, true)
		elif screen == "Online friends" and row.begins_with("Invite "):
			var id = g.net.steam.friends[row.substr(7).to_int() - 1]
			g.label(SteamMenu.name_for(g.net.steam, id), x + 8, baseline, c)
			g.label("INVITE", x + 170, baseline, g.INK if focus else g.MINT)
		elif text == "":
			g.label(row, rect.get_center().x, baseline, c, 1, true)
		else:
			g.label("Bot default" if row == "Bot level" else row, x + 8, baseline, c)
			g.label(
				text,
				x + rect.size.x - 8 - 4 * text.length(),
				baseline,
				g.INK if focus else g.DIM if text == "OFF" else g.MINT
			)
	var hint = ""
	if mapping and message:
		hint = message
	elif screen == "Replays":
		hint = replays.hint(g)
	if screen in ["Exit game?", "Return to title?"]:
		var warning = "CLOSE FUSE CATS?"
		if g.net.role != "local":
			warning = (
				"ENDS THE SESSION FOR ALL PLAYERS"
				if g.net.role == "host"
				else "DISCONNECTS YOU FROM THE HOST"
			)
		g.label(warning, 160, 56, g.PINK, 1, true)
	if screen in ["Party", "Rules"] and g.net.role == "client":
		g.label("HOST RULES", 160, 152, g.DIM, 1, true)
	if screen == "Glitch pool" and g.sim.party.pool.is_empty():
		g.label("EMPTY POOL  /  CLASSIC ONLY", 160, 149, g.GOLD, 1, true)
	if screen == "Pause" and g.missing():
		hint = "PAD LOST   RECONNECT OR RETURN TO LOBBY"
	if capturing:
		g.plate(
			CANCEL_BIND.position.x,
			CANCEL_BIND.position.y,
			CANCEL_BIND.size.x,
			CANCEL_BIND.size.y,
			g.PINK,
			g.NAVY
		)
		g.label("CANCEL", 160, 162, g.MILK, 1, true)
		g.label("ESC", 115, 162, g.DIM, 1, true)
		g.label("BACK", 205, 162, g.DIM, 1, true)
	elif hint:
		g.label(hint, 160, 162, g.DIM, 1, true)
	else:
		var tips = (
			[["A", "SELECT"], ["B", "BACK"]]
			if pad_active(g)
			else [["ENTER", "SELECT"], ["ESC", "BACK"]]
		)
		if (
			screen == "Rules"
			and g.net.role == "client"
			and rows[index] not in ["Glitch pool", "Weapon pool", "Back"]
		):
			tips.pop_front()
		if screen == "Bots" and rows[index] == "Add bot":
			tips.push_front(["<>", "LEVEL"])
			tips[-2][1] = "ADD"
		g.prompts(tips, 160)
