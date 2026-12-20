extends "res://code/ui/wardrobe.gd"

# Opt-in lobby proposal. Keep one uncommitted preset per input. The existing
# wardrobe owns custom parts, local saves, network submission and validation.
var browsing = {}


func open(g, i):
	if g.net.role != "local":
		return super.open(g, i)
	if not super.open(g, i):
		return false
	browsing[device] = preset
	seat = -1
	g.roster.focus = false
	return true


func choose(g, input, action):
	var i = g.roster.seat_for(g, input)
	if i < 0:
		browsing.erase(input)
		return
	var current = browsing[input]
	match action:
		g.ui.LEFT, g.ui.RIGHT:
			var step = 1 if action == g.ui.RIGHT else -1
			browsing[input] = posmod(maxi(current, 0) + step, Book.NAMES.size())
			g.play("ui_move")
		g.ui.DOWN, g.ui.CANCEL:
			browsing.erase(input)
			g.play("ui_back")
		g.ui.UP, g.ui.OKAY:
			if action == g.ui.OKAY and not g.collection.owned(g.collection.seats[i], current):
				g.play("ui_back")
				return
			if not super.open(g, i):
				return
			if current >= 0:
				select_set(current)
			browsing.erase(input)
			if action == g.ui.OKAY:
				apply(g)


func handle(g, e):
	if g.mode != "lobby" or g.roster.title or g.net.role != "local":
		browsing.clear()
	if seat >= 0 or browsing.is_empty() or g.ui.page or g.net.panel or g.audio_panel.opened or g.debug:
		return super.handle(g, e)
	if e is InputEventMouseButton and e.pressed:
		var pt = g.source_point(e.position)
		for input in browsing.keys():
			if input not in g.devices:
				continue
			var x = 46 + 76 * g.devices.find(input)
			if not Rect2(x-34, 43, 68, 75).has_point(pt):
				continue
			if e.button_index == MOUSE_BUTTON_RIGHT:
				choose(g, input, g.ui.CANCEL)
			elif e.button_index == MOUSE_BUTTON_LEFT:
				if pt.y < 97:
					choose(g, input, g.ui.LEFT if pt.x < x else g.ui.RIGHT)
				elif not g.collection.owned(g.collection.seats[g.devices.find(input)], browsing[input]):
					choose(g, input, g.ui.UP)
				elif pt.y >= 108:
					choose(g, input, g.ui.UP if pt.x < x else g.ui.DOWN)
				else:
					choose(g, input, g.ui.OKAY)
			return true
	var source = -99
	var n = -1
	if e is InputEventKey and e.pressed:
		source = -2 if e.keycode in g.roster.WASD or e.keycode == KEY_C else -1
		if e.keycode == KEY_ESCAPE:
			browsing.clear()
			return true
		if source in browsing:
			n = g.roster.WASD.get(e.keycode, g.ui.nav(e))
			if e.keycode in [KEY_C, KEY_K]:
				n = g.ui.OKAY
			if e.echo and n == g.ui.OKAY:
				return true
	elif e is InputEventJoypadButton or e is InputEventJoypadMotion:
		source = e.device
		if source in browsing:
			n = g.ui.nav(e)
			if n == JOY_BUTTON_LEFT_STICK:
				n = g.ui.OKAY
	if n in [g.ui.UP, g.ui.DOWN, g.ui.LEFT, g.ui.RIGHT, g.ui.OKAY, g.ui.CANCEL]:
		choose(g, source, n)
		return true
	return super.handle(g, e)


func draw(g):
	if seat >= 0:
		super.draw(g)
		return
	if g.mode != "lobby" or g.roster.title or g.net.role != "local":
		browsing.clear()
		return
	if g.ui.page or g.net.panel or g.audio_panel.opened or g.debug:
		return
	for input in browsing.keys():
		var i = g.devices.find(input)
		if i == -1:
			browsing.erase(input)
			continue
		draw_card(g, i, input, browsing[input])
	if not browsing.is_empty():
		g.box(0, 157, 320, 23, g.INK)
		g.prompts([["←→", "OUTFIT"], ["↑", "MIX"], ["↓", "BACK"], ["C/K/A", "EQUIP"]], 162)


func draw_card(g, i, input, id):
	var x = 46 + i*76
	var c = g.COLORS[i]
	var slot = g.collection.seats[i]
	var locked = not g.collection.owned(slot, id)
	var grey = Color("acacb4")
	var look = Book.preset(id) if id >= 0 else g.collection.looks[i]
	var title = Book.NAMES[id] if id >= 0 else "Custom"
	g.box(x-34, 43, 68, 75, g.INK)
	for j in 10:
		g.box(x-34, 43+j*4, 68, 3, g.NAVY.lerp(c, 0.016*j))
	g.grey_preview = locked
	g.model_cat(look, g.sim.party.skins[i], c, x, 85, 2)
	g.grey_preview = false
	g.label("P%d" % (i+1), x-31, 46, c)
	if locked:
		padlock(g, x+25, 46, g.GOLD)
	g.box(x-34, 86, 68, 11, Color("30303b") if locked else c)
	var text_color = grey if locked else g.INK
	g.label("<", x-31, 89, g.MILK if locked else g.INK)
	g.label(title, x, 89, text_color, 1, true)
	g.label(">", x+29, 89, g.MILK if locked else g.INK)
	if locked:
		var p = Book.fresh() if slot < 0 else g.collection.profiles[slot]
		var minutes = mini(p.ticks/7200, Book.MINUTES[id])
		var count = mini(p.counts[id], Book.GOALS[id])
		g.label("%d/%d MIN" % [minutes, Book.MINUTES[id]], x, 100, g.GOLD, 1, true)
		g.label("%d/%d %s" % [count, Book.GOALS[id], Book.FEATS[id]], x, 110, g.MILK, 1, true)
	else:
		var key = "C" if input == -2 else "K" if input == -1 else "A"
		g.label(key+" EQUIP", x, 100, g.MINT, 1, true)
		g.label("↑ MIX   ↓ BACK", x, 110, g.MILK, 1, true)
