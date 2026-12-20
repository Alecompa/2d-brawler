extends RefCounted

# Physical keys stay put when the player swaps actions in Bindings.
const CROSS = ["UP", "LEFT", "RIGHT", "DOWN"]
const FACE = ["Y", "X", "B", "A"]
const SHELL = Color("413875")
const EDGE = Color("988dff")


func assignments(bindings):
	var actions = {}
	for i in bindings.ACTIONS.size():
		var code = bindings.maps[2][i]
		actions[bindings.BUTTONS[code]] = bindings.ACTIONS[i]
	if bindings.rt:
		actions["RT"] = "Fire"
	return actions


func active(g, key):
	var code = g.bindings.BUTTONS.find_key(key)
	for pad in g.pads:
		if code >= 100:
			var axis = JOY_AXIS_TRIGGER_LEFT if code == 100 else JOY_AXIS_TRIGGER_RIGHT
			if Input.get_joy_axis(pad, axis) > (0.3 if key == "RT" and g.bindings.rt else 0.4):
				return true
		elif Input.is_joy_button_pressed(pad, code):
			return true
	return false


func tint(g, key):
	match key:
		"A":
			return g.MINT
		"B":
			return g.PALETTE[0]
		"X":
			return g.PALETTE[1]
		"Y":
			return g.GOLD
		"LB", "LT", "RB", "RT":
			return g.PALETTE[4]
	return g.MILK


func cap(g, key, x, y, w = 11):
	var held = active(g, key)
	var c = tint(g, key)
	g.plate(x - w / 2 - 1, y - 6, w + 2, 14, g.INK)
	g.plate(x - w / 2, y - 5, w, 12, c.darkened(0.52), c.darkened(0.52))
	g.plate(x - w / 2, y - 5 + int(held) * 2, w, 10, c, g.INK if held else c)
	g.label(key, x, y - 3 + int(held) * 2, c if held else g.INK, 1, true)


func dpad(g, x, y):
	for i in 2:
		var c = g.INK if i == 0 else g.VIOLET
		g.box(x - 6 + i, y - 16 + i, 13 - 2 * i, 33 - 2 * i, c)
		g.box(x - 16 + i, y - 6 + i, 33 - 2 * i, 13 - 2 * i, c)
	for i in 4:
		var d = [Vector2.UP, Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN][i]
		var held = active(g, CROSS[i])
		var pos = Vector2(x, y) + d * 10
		g.plate(pos.x - 5, pos.y - 5, 11, 11, g.INK, g.MINT if held else g.NAVY)
		g.label("↑←→↓"[i], pos.x - 1, pos.y - 2, g.INK if held else g.MILK)
	g.box(x - 2, y - 2, 5, 5, g.NAVY)


func draw(g):
	var actions = assignments(g.bindings)
	paws(g, actions)
	var guest = g.net.role == "client"
	g.prompts(
		[
			["L STICK", "MOVE / AIM"],
			["BACK", "NETWORK" if guest else "TUNING"],
			["START", "SETTINGS" if guest else "PAUSE"]
		],
		128
	)


func wing(g, keys, actions, x):
	var used = keys.filter(func(k): return k in actions)
	var step = mini(17, 91 / used.size())
	var y = 76 - (used.size() - 1) * step / 2
	for key in used:
		var both = key == "RB" and g.bindings.rt
		var hot = active(g, key) or (both and active(g, "RT"))
		var c = tint(g, key)
		g.plate(x, y - 6, 64, 13, c if hot else SHELL, g.NAVY)
		g.plate(x + 2, y - 4, 27, 9, c, c if not hot else g.INK)
		var symbol = "↑←→↓"[CROSS.find(key)] if key in CROSS else key
		g.label("RB/RT" if both else symbol, x + 15, y - 2, g.INK if not hot else c, 1, true)
		g.label(actions[key], x + 33, y - 2, g.GOLD if hot else g.MILK)
		y += step


func paws(g, actions):
	wing(g, ["LT", "LB"] + CROSS + ["LS"], actions, 24)
	var right = ["RB"] if g.bindings.rt else ["RT", "RB"]
	wing(g, right + FACE + ["RS"], actions, 232)
	# Symmetric shoulders and tapered handles, on the 320 x 180 grid.
	for side in [-1, 1]:
		var x = 160 + side * 40
		var k = "L" if side < 0 else "R"
		cap(g, k + "T", x, 34, 19)
		cap(g, k + "B", x, 46, 29)
		for i in 8:
			var start = 138 if side < 0 else 178 - 2 * i
			g.box(start, 33 + i * 2, 5 + 2 * i, 2, EDGE)
			if i > 1:
				g.box(start + 2, 33 + i * 2, 1 + 2 * i, 2, SHELL)
				g.box(start + 4, 33 + i * 2, 2 * i - 4, 2, g.PINK)
		for i in 15:
			var corner = maxi(0, i - 11) ** 2
			var edge = 160 + side * (57 + mini(9, i) - corner / 2)
			var w = 34 - maxi(i - 5, 0) * 2 - corner
			var start = edge if side < 0 else edge - w + 1
			g.box(start, 80 + 3 * i, w, 3, EDGE)
			g.box(start + 2, 80 + 3 * i, w - 4, 3, SHELL if i < 13 else EDGE)
			if i in [8, 10, 12]:
				g.box(start + 4, 80 + 3 * i, w - 8, 1, g.PALETTE[1] if side < 0 else g.PINK)
	for i in 3:
		var c = [EDGE, g.VIOLET, SHELL][i]
		g.plate(102 + i, 49 + i, 117 - 2 * i, 47 - 2 * i, c, c)
		g.plate(99 + i, 55 + i, 123 - 2 * i, 33 - 2 * i, c, c)
	g.plate(136, 53, 49, 26, g.VIOLET, g.INK)
	g.draw_set_transform(Vector2(160, 66), 0, Vector2(2, 2))
	g.cat_icon(Vector2.ZERO, 0, g.MINT)
	g.draw_set_transform(Vector2.ZERO)
	for side in [-1, 1]:
		for i in 3:
			g.box(158 + side * 17, 62 + i * 4, 5, 1, g.PINK)
		var x = 160 + side * 19
		g.plate(x - 12, 80, 25, 24, SHELL, g.INK)
		g.plate(
			x - 9, 82, 19, 18, g.MINT if active(g, "LS" if side < 0 else "RS") else EDGE, g.VIOLET
		)
		g.plate(x - 6, 84, 13, 13, SHELL, g.NAVY)
		g.box(x - 3, 86, 7, 1, g.VIOLET)
	g.box(155, 84, 11, 2, g.PINK)
	for i in 3:
		g.box(156 + 4 * i, 90, 2, 2, g.MINT)
	dpad(g, 119, 72)
	for i in 4:
		cap(g, FACE[i], 201 + [0, -12, 12, 0][i], 72 + [-12, 0, 0, 12][i])
