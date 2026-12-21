extends RefCounted

# Card directions belong to the device that sent the event. Only the player
# who focused the action strip steers it. Other players keep editing their cats.
const WASD = {
	KEY_A: JOY_BUTTON_DPAD_LEFT,
	KEY_D: JOY_BUTTON_DPAD_RIGHT,
	KEY_W: JOY_BUTTON_DPAD_UP,
	KEY_S: JOY_BUTTON_DPAD_DOWN
}
const TINTS = ["Rose", "Ice", "Gold", "Lime", "Lilac", "Peach", "Mint", "Snow"]
const ACCENTS = {
	"Play": 6,
	"Train": 1,
	"Sides": 1,
	"Bots": 4,
	"Arena": 5,
	"Rules": 2,
	"Settings": 7,
	"Network": 3,
	"Back": 4,
	"Exit": 0
}
const STRIP_Y = 130
const EXIT_RECT = Rect2(273, 6, 38, 13)
const BACK_RECT = Rect2(9, 6, 38, 13)
var title = true
var home = preload("res://code/ui/home.gd").new()
var rotation = []
var focus = false
var restore_strip = false
var driver = -2
var action = 0
# Keep the marker attached to the input when another seat leaves.
var selecting_color = {}
var remote_colors = 0
var remote_hot = false
var remote_pick = false
var lineup = preload("res://code/party_night/teams.gd").new()
var remote_lineup = preload("res://code/party_night/teams.gd").new()
var hover = -1


func seat_for(g, id):
	if g.net.role == "client":
		return g.net.own if id == g.net.pad else -1
	return g.devices.find(id)


# Only the selected row on each card is shared. Each computer owns its menus.
func color_mask(devices):
	var mask = 0
	for i in devices.size():
		if selecting_color.get(devices[i], false):
			mask |= 1 << i
	return mask


func cursor(g, i):
	if g.devices[i] == g.BOT:
		return ""
	if g.net.role == "client" and i != g.net.own:
		return "color" if remote_colors & (1 << i) else "cat"
	var device = g.net.pad if g.net.role == "client" else g.devices[i]
	if device == null:
		return ""
	if focus and driver == device:
		return "menu"
	return "color" if selecting_color.get(device, false) else "cat"


func toggle(g, id):
	selecting_color.erase(id)
	# Joining and leaving reinitializes the scene. The menu still belongs
	# to the original player unless that player was the one who left.
	var keep_focus = focus and driver != id
	g.toggle_device(id)
	if keep_focus:
		focus = true


func return_to_title(g):
	selecting_color.clear()
	hover = -1
	g.net.leave()
	g.net.expires = 0
	while not g.devices.is_empty():
		g.remove_seat(0)
	g.ui.open("")
	g.lobby()
	home.go(g, "home")


func can_explore(g):
	return g.net.role == "local" and g.devices.size() == 1 and g.devices[0] != g.BOT


func arena_index():
	return 0 if rotation.is_empty() else rotation.front() + 1


func rotation_label(g):
	if rotation.is_empty():
		return "Shuffle"
	return g.sim.NAMES[rotation.front()] if rotation.size() == 1 else "%d arenas" % rotation.size()


func hot(g):
	return remote_hot if g.net.role == "client" else home.hot()


func picking(g):
	return remote_pick if g.net.role == "client" else home.picking()


func teams(g):
	return remote_lineup.active if g.net.role == "client" else home.teams()


func setup(g):
	return remote_lineup if g.net.role == "client" else lineup


func playable(g):
	return hot(g) or picking(g) or teams(g)


func actions(g):
	if teams(g) and g.net.role != "client":
		return ["Play", "Sides", "Bots", "Arena", "Rules", "Settings", "Network", "Back", "Exit"]
	if playable(g) and g.net.role == "host":
		return ["Play", "Bots", "Arena", "Rules", "Settings", "Network", "Back", "Exit"]
	if home.party and not home.playable() and g.net.role == "local":
		return ["Play", "Train", "Bots", "Arena", "Settings", "Back", "Exit"]
	return (
		["Arena", "Rules", "Settings", "Network", "Back", "Exit"]
		if g.net.role == "client"
		else ["Play", "Train", "Bots", "Arena", "Rules", "Settings", "Network", "Back", "Exit"]
	)


func activate(g, row, d):
	# A keyboard user who entered via the action strip should return there.
	restore_strip = focus and row in ["Arena", "Rules", "Bots", "Settings", "Network"]
	focus = false
	if row in ["Rules", "Arena", "Exit"]:
		g.play("ui_pick")
	elif row == "Back":
		g.play("ui_back")
	if row == "Back":
		if g.net.role == "local":
			home.leave_cards(g)
		else:
			g.ui.open("Return to title?")
	elif row == "Exit":
		g.ui.open("Exit game?")
	elif row == "Rules":
		g.ui.open("Rules")
	elif row == "Sides" and teams(g):
		if g.net.role != "client":
			lineup.cycle(d)
			g.play("team_swap")
	elif row == "Train" and home.party and g.net.role != "local":
		g.net.say("DISCONNECT TO CHANGE GAME")
	elif row == "Train" and home.party:
		home.changing_game = true
		home.go(g, "games", home.game_type)
	elif row == "Play" and home.party and not home.playable():
		home.go(g, "preview")
	elif row == "Play" and teams(g):
		if g.devices.any(func(id): return id != g.BOT):
			g.launch()
		else:
			g.net.say("JOIN FIRST")
	elif row == "Play" and can_explore(g):
		g.bots(1)
		g.launch()
	elif row == "Play" and g.devices.size() < 2:
		g.net.say("JOIN OR ADD A BOT FIRST")
	elif row == "Train":
		if g.devices.is_empty():
			g.net.say("JOIN FIRST")
		else:
			g.train()
	elif row == "Arena":
		g.ui.open("Arena")
		g.ui.index = arena_index()
	else:
		g.ui.act(g, row, d, driver)


func edit(g, i, cat, d, swatch = -1):
	var party = g.sim.party
	var guest = g.net.role == "client"
	if (
		i < 0
		or i >= g.devices.size()
		or (i != g.net.own if guest else g.devices[i] <= g.net.REMOTE)
	):
		return
	var device = g.net.pad if guest else g.devices[i]
	if device != null and device >= -2:
		selecting_color[device] = not cat
	if cat:
		var choice = posmod(party.skins[i] + d, party.CATS.size())
		if guest:
			g.net.cycle_cat.rpc_id(1, d)
		else:
			party.skins[i] = choice
	elif guest:
		g.net.cycle_color.rpc_id(1, d, swatch)
	elif swatch >= 0:
		g.select_color(i, swatch)
	else:
		g.change_color(i, d)
	if not guest:
		g.collection.remember(g,i,not cat)


func switch_input(g, i, d):
	var guest = g.net.role == "client"
	if guest and i != g.net.own:
		return
	var current = g.net.pad if guest else g.devices[i]
	if current != null and current < -2:
		return
	var available = [-2, -1]
	available.append_array(g.pads)
	if not guest:
		available = available.filter(func(id): return id == current or id not in g.devices)
	var next = available[posmod(available.find(current) + d, available.size())]
	selecting_color.erase(next)
	if guest:
		g.net.pad = next
	else:
		g.devices[i] = next
	focus = false


func click(g, pt):
	if g.ui.presets.allowed(g) and g.ui.presets.BUTTON.has_point(pt):
		g.ui.presets.begin(g)
		return
	var rows = actions(g)
	for j in rows.size():
		var rect = button_rect(rows.size(), j)
		if rect.has_point(pt):
			hover = -1
			activate(g, rows[j], -1 if pt.x < rect.get_center().x else 1)
			return
	for i in 4:
		var x = 46 + i * 76
		if not Rect2(x - 36, 27, 72, 93).has_point(pt):
			continue
		var d = -1 if pt.x < x else 1
		focus = false
		if i >= g.devices.size():
			if g.net.role != "client":
				for id in [-2, -1]:
					if id not in g.devices:
						toggle(g, id)
						return
				g.ui.open_bots(g)
			return
		if pt.y >= 109 and pt.x >= x-12 and g.wardrobe.open(g,i):
			return
		if pt.y < 44 and g.devices[i] == g.BOT and g.net.role != "client":
			g.ui.change_bot(g, i, d)
		elif pt.y < 44:
			switch_input(g, i, d)
		else:
			var swatch = (
				floori((pt.x - x + 28) / 7)
				if pt.y >= 101 and pt.y < 110 and abs(pt.x - x) < 28
				else -1
			)
			edit(g, i, pt.y < 101, d, swatch)


func handle(g, e, n, key):
	if title:
		home.handle(g, e, n, key)
		return true
	if g.wardrobe.handle(g, e, n, key):
		return true
	var m = g.ui
	var guest = g.net.role == "client"
	if (key == KEY_P or n == JOY_BUTTON_RIGHT_STICK) and m.presets.allowed(g):
		m.presets.begin(g)
		return true
	if n == m.CANCEL and e is InputEventMouseButton:
		if focus:
			focus = false
		else:
			activate(g, "Back", 1)
		return true
	if e is InputEventMouseMotion:
		hover = -1
		var point = g.source_point(e.position)
		var count = actions(g).size()
		for j in count:
			if button_rect(count, j).has_point(point):
				hover = j
		return true
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		click(g, g.source_point(e.position))
		return true
	if e is InputEventKey and e.echo:
		return true
	var pad = e is InputEventJoypadButton or e is InputEventJoypadMotion
	var id = e.device if pad else -2 if key in WASD else -1
	if key != 0 or n >= 0:
		hover = -1
	if key in [KEY_ENTER, KEY_KP_ENTER, KEY_BRACKETLEFT, KEY_BRACKETRIGHT]:
		id = -1 if seat_for(g, -1) >= 0 else -2
	if key in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT]:
		n = JOY_BUTTON_LEFT_SHOULDER if key == KEY_BRACKETLEFT else JOY_BUTTON_RIGHT_SHOULDER
	if n in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		if focus and driver != id:
			return true
		driver = id
		g.play("ui_move")
		var tabs = actions(g).size() - 2
		var step = 1 if n == JOY_BUTTON_RIGHT_SHOULDER else -1
		action = posmod(
			action + step if focus else (0 if guest else actions(g).find("Bots")) if step > 0 else tabs - 1, tabs
		)
		focus = true
		return true
	if key == KEY_ESCAPE and not focus:
		activate(g, "Back", 1)
		return true
	if key in [KEY_1, KEY_2]:
		if guest:
			g.net.pad = -2 if key == KEY_1 else -1
		else:
			toggle(g, -2 if key == KEY_1 else -1)
		return true
	if focus and key == KEY_ESCAPE:
		focus = false
		g.play("ui_back")
		return true
	var seat = seat_for(g, id)
	if key in WASD:
		n = WASD[key]
	# With no card to recolour, navigate directly to the header or action strip.
	if seat < 0 and not focus and n in [m.UP, m.DOWN]:
		driver = id
		focus = true
		action = actions(g).find("Back") if n == m.UP else 0
		g.play("ui_move")
		return true
	var confirming = focus and driver == id and n == m.OKAY
	if pad and seat < 0 and not confirming and n in [m.OKAY, JOY_BUTTON_START]:
		if guest:
			g.net.pad = id
		else:
			toggle(g, id)
		return true
	if (
		focus
		and id != driver
		and (pad or driver >= 0)
		and n in [m.OKAY, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START]
	):
		return true
	if (
		focus
		and (driver == id or (driver < 0 and not pad and key not in WASD))
		and n in [m.OKAY, m.CANCEL, m.LEFT, m.RIGHT, m.UP, m.DOWN]
	):
		var rows = actions(g)
		if n != m.OKAY:
			g.play("ui_back" if n == m.CANCEL else "ui_move")
		action = posmod(action, rows.size())
		if n == m.CANCEL:
			focus = false
		elif n in [m.UP, m.DOWN]:
			var count = rows.size() - 2
			if action < count:
				action = count if action < count * 0.5 else count + 1
			else:
				action = 0 if action == count else count - 1
		elif n in [m.LEFT, m.RIGHT]:
			action = posmod(action + (-1 if n == m.LEFT else 1), rows.size())
		elif n == m.OKAY:
			activate(g, rows[action], 1)
		return true
	if n == m.OKAY:
		g.play("ui_pick")
		driver = id
		focus = true
		action = 0
		return true
	if pad and n == m.CANCEL:
		if not focus and not guest and not g.devices.any(func(d): return d >= -2):
			activate(g, "Back", 1)
		elif seat >= 0 and not guest:
			if g.devices.size() == 1 and g.net.role == "local":
				activate(g, "Back", 1)
			else:
				toggle(g, id)
		return true
	if n in [m.LEFT, m.RIGHT, m.UP, m.DOWN]:
		edit(g, seat, n in [m.LEFT, m.RIGHT], -1 if n in [m.LEFT, m.UP] else 1)
		return true
	if guest:
		return false
	if key == KEY_SPACE or n == JOY_BUTTON_START:
		activate(g, "Play", 1)
	elif key == KEY_T or n == JOY_BUTTON_X:
		activate(g, "Sides" if teams(g) else "Train", 1)
	elif n == JOY_BUTTON_Y:
		driver = id
		focus = false
		g.ui.open_bots(g)
	elif key in [KEY_B, KEY_EQUAL, KEY_PLUS, KEY_KP_ADD]:
		g.bots(1)
	elif key in [KEY_MINUS, KEY_KP_SUBTRACT]:
		g.bots(-1)
	elif home.party and not home.playable() and key in [KEY_H, KEY_J]:
		return true
	else:
		return false
	return true


func input_name(g, id):
	if id == null:
		return "NO PAD"
	if id == g.BOT:
		return "CPU"
	if id <= g.net.REMOTE:
		return "ONLINE"
	if id >= 0:
		return "PAD %d" % (id + 1)
	if g.bindings.maps[id + 2] != g.bindings.defaults[id + 2]:
		return "KEYS %d" % (id + 3)
	return "WASD" if id == -2 else "ARROWS"


func card(g, i):
	var x = 46 + i * 76
	var guest = g.net.role == "client"
	if i >= g.devices.size():
		g.plate(x - 36, 27, 72, 93, g.VIOLET, Color(g.INK, 0.82))
		g.label("P%d" % (i + 1), x, 34, g.DIM, 1, true)
		g.box(x - 1, 57, 3, 15, g.VIOLET)
		g.box(x - 7, 63, 15, 3, g.VIOLET)

		if i == g.devices.size() and not guest:
			var msg = (
				"1 WASD"
				if -2 not in g.devices
				else "2 ARROWS" if -1 not in g.devices else "B ADD BOT"
			)
			g.label(msg, x, 96, g.MILK, 1, true)
			if g.pads.any(func(p): return p not in g.devices):
				g.label("A JOIN", x, 107, g.MINT, 1, true)
		return
	var id = g.devices[i]
	var own = guest and i == g.net.own
	if g.wardrobe.cards[i] != null:
		g.wardrobe.draw_card(g, i, x, g.net.pad if own else id)
		return
	var marker = cursor(g, i)
	var editable = own if guest else id > g.net.REMOTE
	var c = g.COLORS[i]
	var skin = g.sim.party.skins[i]
	g.plate(x - 36, 27, 72, 93, c, g.INK)
	g.box(x - 34, 29, 68, 13, c)
	var caption = input_name(g, g.net.pad if own else id)
	if id == g.BOT:
		caption = "B%d  %s" % [i + 1, g.Brain.LEVELS[g.bot_level(i)]]
	elif own:
		caption = "YOU  " + caption
	elif not editable:
		caption = "P%d  ONLINE" % (i + 1)
	g.label(caption, x, 33, g.INK, 1, true)
	if editable:
		g.label("<", x - 31, 33, g.INK)
		g.label(">", x + 29, 33, g.INK)
	for j in 10:
		g.box(x - 34, 43 + j * 4, 68, 3, g.NAVY.lerp(c, 0.022 * j))
	for j in 7:
		var y = 81 - posmod(int(g.clock_time * 13) + j * 13 + i * 5, 37)
		g.box(x - 29 + j * 9, y, 1, 1, Color(c, 0.7))
	var bob = roundi(1.5 * sin(g.clock_time * 3 + i))
	var center = 63 if skin == 1 else 66
	if g.Closet.original(g.collection.looks[i]):
		g.draw_set_transform(Vector2(x, center + bob), 0, Vector2(3, 3))
		g.cat_icon(Vector2.ZERO, skin, c)
		g.draw_set_transform(Vector2.ZERO)
	else:
		g.model_cat(g.collection.looks[i],skin,c,x,85+clampi(bob,0,1),2)
	var device = g.net.pad if own else id
	var can_dress = editable and device != null and id != g.BOT
	if can_dress:
		g.box(x-12,109,46,9,g.NAVY)
		var hint = "LS" if device >= 0 else "C" if device == -2 else "K"
		g.label(hint+" WARDROBE",x+11,111,g.MILK,1,true)
	if marker != "":
		var badge = "P%d" % (i + 1)
		var by = 45
		g.plate(x - 33, by, 13, 9, g.INK, c)
		g.label(badge, x - 30, by + 2, g.INK)
		if marker == "cat":
			g.stamp(["c..", "cc.", "ccc", "cc.", "c.."], x - 20, by + 2, {"c": c})
		elif marker == "menu":
			g.stamp(["ccccc", ".ccc.", "..c.."], x - 29, by + 9, {"c": c})
	g.label(g.sim.party.CATS[skin], x, 88, c if marker == "cat" else g.MILK, 2, true)
	if editable:
		g.label("<", x - 30, 91, c)
		g.label(">", x + 28, 91, c)
	var tint = g.sim.party.colors[i]
	for j in 8:
		var sx = x - 27 + j * 7
		if j == tint:
			g.box(sx - 1, 102, 7, 7, g.MILK)
			if marker == "color":
				g.stamp(["ccccc", ".ccc.", "..c.."], sx, 98, {"c": c})
		var owner = g.sim.party.colors.find(j)
		var taken = j != tint and owner >= 0 and owner < g.devices.size()
		g.box(sx, 103, 5, 5, g.PALETTE[j].darkened(0.65) if taken else g.PALETTE[j])
		if taken:
			g.box(sx + 1, 105, 3, 1, g.INK)
	g.label(TINTS[tint], x-23 if can_dress else x, 111, c, 1, true)


func button_rect(count, i):
	if i == count - 2:
		return BACK_RECT
	if i == count - 1:
		return EXIT_RECT
	if count == 9:
		# Give the long labels a few more pixels without changing the strip width.
		var edges = [10, 50, 91, 130, 171, 212, 264, 312]
		return Rect2(edges[i], STRIP_Y, edges[i + 1] - edges[i] - 2, 14)
	var width = 300 / (count - 2)
	return Rect2(11 + i * width, STRIP_Y, width - 2, 14)


func card_hints(g, pad):
	var available = [g.net.pad] if g.net.role == "client" else g.devices.duplicate()
	if focus:
		available.erase(driver)
	var arrows = -1 in available
	var wasd = -2 in available
	var controller = available.any(func(id): return id != null and id >= 0)
	if not (wasd or arrows or controller):
		return []
	if wasd and not (pad and controller):
		if arrows:
			return [["AD/←→", "CAT"], ["WS/↑↓", "COLOR"]]
		return [["AD", "CAT"], ["WS", "COLOR"]]
	return [["←→", "CAT"], ["↑↓", "COLOR"]]


func draw(g):
	if title:
		home.art.draw(g, home)
		return
	var guest = g.net.role == "client"
	g.box(0, 0, 320, 180, Color(g.INK, 0.37))
	g.box(0, 0, 320, 21, g.INK)
	var party_night = playable(g) or (home.party and not guest)
	g.label("PARTY NIGHT" if party_night else "CAT SELECT", 160, 5, g.PINK if party_night else g.MINT, 2, true)
	if g.ui.presets.allowed(g):
		g.ui.presets.draw_button(g)
	var status = "ONLINE" if guest else "HOST" if g.net.role == "host" else "LOCAL"
	if guest and g.net.own < 0:
		status = "CONNECTING"
	if status != "LOCAL":
		g.label(status, 82, 8, g.DIM, 1, true)
	for i in 4:
		card(g, i)
		if teams(g) and g.wardrobe.cards[i] == null:
			g.TeamArt.card(g, setup(g), i)
	var rows = actions(g)
	g.box(0, 122, 320, 58, g.INK)
	var party = g.sim.party
	var summary = (
		"%s   /   %s   /   %s"
		% [party.VARIANTS[party.variant], g.sim.goal_label(), rotation_label(g)]
	)
	if hot(g):
		var stage = rotation_label(g)
		if rotation.is_empty():
			stage = "Split Summit" if g.devices.size() >= 3 else "Sunset Relay"
		summary = "Hot Potato   /   %s   /   %s" % [g.sim.goal_label(), stage]
	elif teams(g):
		var fire = "FRIENDLY FIRE ON" if setup(g).friendly else "FRIENDLY FIRE OFF"
		summary = "2 VS 2  /  %s  /  %s" % [g.sim.goal_label(), fire]
	elif picking(g):
		summary = "Loser's Pick   /   %s   /   %s" % [g.sim.goal_label(), rotation_label(g)]
	elif party_night:
		summary = home.PARTY[home.game_type] + "   /   " + rotation_label(g)
	g.label(summary, 160, STRIP_Y + 19, g.GOLD, 1, true)
	var play_text = "Preview" if party_night and not playable(g) else "VS Bot" if can_explore(g) else "Play"
	if teams(g):
		play_text = "Play"
	for i in rows.size():
		var r = button_rect(rows.size(), i)
		var row = rows[i]
		var hot = (action if focus else hover) == i
		var color = g.GOLD if hot else g.MINT if row == "Play" else g.VIOLET
		if row == "Exit" and not hot:
			color = g.PINK
		var lit = hot or (row == "Play" and (g.devices.size() >= 2 or can_explore(g)))
		g.plate(r.position.x, r.position.y, r.size.x, r.size.y, color, color if lit else g.NAVY)
		if hot and focus:
			var seat = seat_for(g, driver)
			if seat >= 0:
				var point_x = roundi(r.get_center().x) - 3
				var point_y = int(r.position.y) - 5
				g.stamp(
					["ccccccc", ".ccccc.", "..ccc..", "...c..."],
					point_x,
					point_y,
					{"c": g.COLORS[seat]}
				)
		var caption = row
		if row == "Play":
			caption = play_text
		elif row == "Train" and home.party:
			caption = "Game"
		var left = roundi(r.get_center().x - (caption.length() * 4 + 7) * 0.5)
		var y = roundi(r.get_center().y - 3)
		g.icon("Train" if row == "Sides" else row, left, y, g.INK if lit else g.PALETTE[ACCENTS[row]])
		g.label(caption, left + 8, y, g.INK if lit else g.MILK)
	var pad = g.ui.pad_active(g)
	var tips = [["A", "MENU"], ["LB/RB", "TABS"]] if pad else [["ENTER", "MENU"]]
	if focus:
		tips = (
			[["LB/RB", "TABS"], ["A", "SELECT"], ["B", "BACK"]]
			if pad
			else [["ENTER", "SELECT"], ["ESC", "BACK"]]
		)
	elif not guest:
		tips += (
			[["Y", "BOTS"], ["START", play_text]]
			if pad
			else [["B/-", "BOTS"], ["SPACE", play_text]]
		)
	if teams(g) and not focus and not guest:
		tips = [["X" if pad else "T", "SIDES"], ["A" if pad else "ENTER", "MENU"],
			["START" if pad else "SPACE", "PLAY"]]
	# The menu owner steers the strip. Other players can still edit their cards.
	var hints = card_hints(g, pad)
	if not focus and hints.is_empty() and not guest:
		tips = [["↑", "BACK / EXIT"], ["↓", "MENU"], ["A" if pad else "1 / 2", "JOIN"]]
	if not focus and g.wardrobe.cards.any(func(card): return card != null):
		var mix = [["↑↓", "SLOT"], ["←→", "ITEM"], ["LS", "NEXT"], ["A", "EQUIP"], ["B", "BACK"]]
		if not g.ui.pad_input:
			mix = [["WS/↑↓", "SLOT"], ["AD/←→", "ITEM"], ["C/K", "EQUIP"], ["Q OR /", "BACK"]]
		g.prompts(mix, 162)
	else:
		g.prompts(hints + tips, 162)
	if g.net.editing or g.net.panel:
		g.box(0, 0, 320, 180, Color(g.INK, 0.9))
		if g.net.editing:
			g.plate(60, 109, 200, 66, g.VIOLET, g.INK)
