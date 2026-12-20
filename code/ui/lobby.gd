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
const EXIT_RECT = Rect2(273, 4, 38, 13)
const BACK_RECT = Rect2(9, 4, 38, 13)
var title = true
var stage = -1
var focus = false
var driver = -2
var action = 0


func return_to_title(g):
	g.net.leave()
	g.net.expires = 0
	g.devices.clear()
	g.ui.open("")
	g.lobby()
	title = true


func start_input(g, e):
	if (
		(e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE)
		or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B)
	):
		g.ui.open("Exit game?")
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if EXIT_RECT.has_point(g.source_point(e.position)):
			g.ui.open("Exit game?")
			return
		title = false
	elif (
		e is InputEventJoypadButton
		and e.pressed
		and e.button_index in [JOY_BUTTON_A, JOY_BUTTON_START]
	):
		title = false
		g.toggle_device(e.device)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_1, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] or e.keycode in WASD:
			title = false
			g.toggle_device(-2)
		elif e.keycode in [KEY_2, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
			title = false
			g.toggle_device(-1)
	if not title:
		g.play("grab")


func can_explore(g):
	return g.net.role == "local" and g.devices.size() == 1 and g.devices[0] != g.BOT


func actions(g):
	return (
		["Rules", "Settings", "Network", "Back", "Exit"]
		if g.net.role == "client"
		else ["Play", "Train", "Bots", "Arena", "Rules", "Settings", "Network", "Back", "Exit"]
	)


func activate(g, row, d):
	focus = false
	if row == "Back":
		if g.net.role == "local":
			return_to_title(g)
		else:
			g.ui.open("Return to title?")
	elif row == "Exit":
		g.ui.open("Exit game?")
	elif row == "Rules":
		g.ui.open("Rules")
	elif row == "Play" and can_explore(g):
		g.open_lab(maxi(0, stage))
	elif row == "Play" and g.devices.size() < 2:
		g.net.say("JOIN OR ADD A BOT FIRST")
	elif row == "Train":
		if g.devices.is_empty():
			g.net.say("JOIN FIRST")
		else:
			g.train()
	elif row == "Arena":
		g.ui.open("First arena")
		g.ui.index = stage + 1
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
	if guest:
		g.net.pad = next
	else:
		g.devices[i] = next
	focus = false


func click(g, pt):
	var rows = actions(g)
	for j in rows.size():
		var rect = button_rect(rows.size(), j)
		if rect.has_point(pt):
			activate(g, rows[j], -1 if pt.x < rect.get_center().x else 1)
			return
	for i in 4:
		var x = 46 + i * 76
		if not Rect2(x - 36, 27, 72, 93).has_point(pt):
			continue
		var d = -1 if pt.x < x else 1
		if i >= g.devices.size():
			if g.net.role != "client":
				for id in [-2, -1]:
					if id not in g.devices:
						g.toggle_device(id)
						return
				g.bots(1)
			return
		if pt.y < 44:
			switch_input(g, i, d)
		else:
			var swatch = floori((pt.x - x + 28) / 7) if pt.y >= 101 and abs(pt.x - x) < 28 else -1
			edit(g, i, pt.y < 101, d, swatch)


func handle(g, e, n, key):
	var m = g.ui
	var guest = g.net.role == "client"
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		click(g, g.source_point(e.position))
		return true
	if e is InputEventKey and e.echo:
		return true
	var pad = e is InputEventJoypadButton or e is InputEventJoypadMotion
	var id = e.device if pad else -2 if key in WASD else -1
	if key == KEY_ESCAPE and not focus:
		activate(g, "Back", 1)
		return true
	if key in [KEY_1, KEY_2]:
		if guest:
			g.net.pad = -2 if key == KEY_1 else -1
		else:
			g.toggle_device(-2 if key == KEY_1 else -1)
		return true
	var seat = (g.net.own if id == g.net.pad else -1) if guest else g.devices.find(id)
	if pad and seat < 0 and n in [m.OKAY, JOY_BUTTON_START]:
		if guest:
			g.net.pad = id
		else:
			g.toggle_device(id)
		return true
	if (
		focus
		and (driver == id or (driver < 0 and not pad and key not in WASD))
		and n in [m.OKAY, m.CANCEL, m.LEFT, m.RIGHT, m.UP, m.DOWN]
	):
		var rows = actions(g)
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
		driver = id
		focus = true
		action = 0
		return true
	if pad and n == m.CANCEL:
		if seat >= 0 and not guest:
			g.toggle_device(id)
		return true
	if key in WASD:
		n = WASD[key]
	if n in [m.LEFT, m.RIGHT, m.UP, m.DOWN]:
		edit(g, seat, n in [m.LEFT, m.RIGHT], -1 if n in [m.LEFT, m.UP] else 1)
		return true
	if guest:
		return false
	if key == KEY_SPACE or n == JOY_BUTTON_START:
		activate(g, "Play", 1)
	elif key == KEY_T or n == JOY_BUTTON_X:
		activate(g, "Train", 1)
	elif key in [KEY_B, KEY_EQUAL, KEY_PLUS, KEY_KP_ADD] or n == JOY_BUTTON_RIGHT_SHOULDER:
		g.bots(1)
	elif key in [KEY_MINUS, KEY_KP_SUBTRACT] or n == JOY_BUTTON_LEFT_SHOULDER:
		g.bots(-1)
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


func title_art(g):
	g.logo()
	g.plate(273, 4, 38, 13, g.PINK, g.INK)
	g.label("EXIT", 292, 8, g.MILK, 1, true)
	for side in 2:
		var x = 80 + side * 160
		g.ledge(x - 43, 118, 86, g.COLORS[side])
		g.hero(x, 118, side, 1 - side * 2)
	for i in 3:
		g.box(154 + i * 5, 86, 3, 3, g.MILK if int(g.clock_time * 5) % 3 == i else g.VIOLET)
	g.plate(66, 136, 188, 33, g.MINT, g.INK)
	var caption = "PRESS A / START" if g.has_pad() else "PRESS SPACE"
	if g.quick_lab:
		caption = "MAP LAB / " + ("A" if g.has_pad() else "SPACE")
	g.label(caption, 160, 142, g.MILK, 2, true)
	g.label("1  WASD    2  ARROWS    CLICK  LOBBY", 160, 158, g.MINT, 1, true)


func card(g, i):
	var x = 46 + i * 76
	var guest = g.net.role == "client"
	if i >= g.devices.size():
		g.plate(x - 36, 27, 72, 93, g.VIOLET, Color(g.INK, 0.82))
		g.label("P%d" % (i + 1), x, 34, g.DIM, 1, true)
		g.box(x - 1, 57, 3, 15, g.VIOLET)
		g.box(x - 7, 63, 15, 3, g.VIOLET)
		g.label("OPEN", x, 83, g.DIM, 1, true)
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
	var editable = own if guest else id > g.net.REMOTE
	var c = g.COLORS[i]
	var skin = g.sim.party.skins[i]
	g.plate(x - 36, 27, 72, 93, c, g.INK)
	g.box(x - 34, 29, 68, 13, c)
	g.label(
		("YOU" if own else "P%d" % (i + 1)) + "  " + input_name(g, g.net.pad if own else id),
		x,
		33,
		g.INK,
		1,
		true
	)
	if editable and (own or id != g.BOT):
		g.label("<", x - 31, 33, g.INK)
		g.label(">", x + 29, 33, g.INK)
	for j in 10:
		g.box(x - 34, 43 + j * 4, 68, 3, g.NAVY.lerp(c, 0.022 * j))
	for j in 7:
		var y = 81 - posmod(int(g.clock_time * 13) + j * 13 + i * 5, 37)
		g.box(x - 29 + j * 9, y, 1, 1, Color(c, 0.7))
	var bob = roundi(1.5 * sin(g.clock_time * 3 + i))
	var center = 63 if skin == 1 else 66
	g.draw_set_transform(Vector2(x, center + bob), 0, Vector2(3, 3))
	g.cat_icon(Vector2.ZERO, skin, c)
	g.draw_set_transform(Vector2.ZERO)
	g.label(g.sim.party.CATS[skin], x, 88, g.MILK, 2, true)
	if editable:
		g.label("<", x - 30, 91, c)
		g.label(">", x + 28, 91, c)
	var tint = g.sim.party.colors[i]
	for j in 8:
		var sx = x - 27 + j * 7
		if j == tint:
			g.box(sx - 1, 102, 7, 7, g.MILK)
		var owner = g.sim.party.colors.find(j)
		var taken = j != tint and owner >= 0 and owner < g.devices.size()
		g.box(sx, 103, 5, 5, g.PALETTE[j].darkened(0.65) if taken else g.PALETTE[j])
		if taken:
			g.box(sx + 1, 105, 3, 1, g.INK)
	g.label(TINTS[tint], x, 111, c, 1, true)


func button_rect(count, i):
	if i == count - 2:
		return BACK_RECT
	if i == count - 1:
		return EXIT_RECT
	var w = 43 if count == 9 else 100
	return Rect2(161 - (count - 2) * w / 2 + i * w, 125, w - 2, 14)


func draw(g):
	if title:
		title_art(g)
		return
	var guest = g.net.role == "client"
	g.box(0, 0, 320, 180, Color(g.INK, 0.37))
	g.box(0, 0, 320, 21, g.INK)
	g.label("CAT SELECT", 160, 5, g.MINT, 2, true)
	var status = "ONLINE" if guest else "HOST" if g.net.role == "host" else "LOCAL"
	if guest and g.net.own < 0:
		status = "CONNECTING"
	g.label(status, 82, 8, g.DIM, 1, true)
	g.label("%d / 4" % g.devices.size(), 239, 8, g.MILK, 1, true)
	for i in 4:
		card(g, i)
	var rows = actions(g)
	g.box(0, 122, 320, 58, g.INK)
	var party = g.sim.party
	var summary = (
		"%s   /   %s   /   %s"
		% [
			party.VARIANTS[party.variant],
			g.sim.goal_label(),
			"Shuffle" if stage < 0 else g.sim.NAMES[stage]
		]
	)
	g.label(summary, 160, 143, g.GOLD, 1, true)
	for i in rows.size():
		var r = button_rect(rows.size(), i)
		var row = rows[i]
		var hot = focus and action == i
		var color = g.GOLD if hot else g.MINT if row == "Play" else g.VIOLET
		if row == "Exit" and not hot:
			color = g.PINK
		var lit = hot or (row == "Play" and (g.devices.size() >= 2 or can_explore(g)))
		g.plate(r.position.x, r.position.y, r.size.x, r.size.y, color, color if lit else g.NAVY)
		var caption = "-BOT %d+" % g.devices.count(g.BOT) if row == "Bots" else row
		if row == "Play" and g.devices.size() < 2:
			caption = "MAP LAB" if can_explore(g) else "NEED 2"
		g.label(
			caption,
			r.get_center().x,
			floori(r.get_center().y - 2.5),
			g.INK if lit else g.MILK,
			1,
			true
		)
	var hint = (
		"A MENU   B LEAVE   LB/RB BOTS   START PLAY"
		if g.devices.any(func(d): return d >= 0)
		else "ENTER MENU    B / - BOTS    SPACE PLAY"
	)
	if can_explore(g):
		hint = (
			"START MAP LAB   RB ADD BOT   A MENU"
			if g.devices[0] >= 0
			else "SPACE MAP LAB   B ADD BOT   ENTER MENU"
		)
	if guest:
		hint = "1 / 2 INPUT    ENTER MENU" + ("    A PAD / MENU" if g.has_pad() else "")
	if focus:
		hint = (
			"D-PAD MOVE   A SELECT   B BACK"
			if driver >= 0
			else "ARROWS MOVE   ENTER SELECT   ESC BACK"
		)
	g.label(hint, 160, 155, g.MINT, 1, true)
	var joins = (
		"1 WASD   2 ARROWS"
		+ (
			"   A JOIN"
			if g.devices.size() < 4 and g.pads.any(func(p): return p not in g.devices)
			else ""
		)
	)
	var how = "LEFT/RIGHT CAT   UP/DOWN COLOR"
	var wasd = g.net.pad == -2 if guest else -2 in g.devices
	if wasd:
		how = "A/D CAT   W/S COLOR"
		if not guest and g.devices.any(func(id): return id >= -1):
			how += "    L/R CAT   UP/DOWN COLOR"
	if not guest and g.devices.size() < 4 and not focus:
		how += "    " + joins
	g.label(how, 160, 168, g.MILK, 1, true)
