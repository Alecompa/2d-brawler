extends "res://code/ui/menu.gd"

# Keep the normal mapping, controller guide, display preferences and mixer.
# Match rules and lobby tabs don't belong to an in-progress delivery.
const PAGES = ["Display", "Button mapping", "Controller guide"]
var instant = false


func active(g):
	return page != "" or g.audio_panel.opened or return_settings


func begin(g, audio = false):
	sync(g)
	profile = 2 if g.arcade.human >= 0 else g.arcade.human + 2
	open("Settings")
	if audio:
		act(g, "Audio", 1, -1)


func close(g):
	g.audio_panel.opened = false
	g.audio_panel.drag = -1
	return_settings = false
	open("")


func tabs(_g):
	return PAGES if page in PAGES else []


func choices(g, screen):
	match screen:
		"Settings":
			return ["Audio", "Display", "Button mapping", "Controller guide", "Dialogue", "Back"]
		"Display":
			return ["CRT", "Fullscreen", "Dynamic camera", "Hit effects", "Rumble", "Back"]
	return super.choices(g, screen)


func value(g, row):
	if row == "Dialogue":
		return "Instant" if instant else "Typed"
	return super.value(g, row)


func act(g, row, d, device):
	if row == "Dialogue":
		instant = not instant
		g.play("ui_pick")
	else:
		super.act(g, row, d, device)


func input(g, e):
	pad_input = g.ui.pad_input
	if not capturing and e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F10:
			close(g)
			return
		if e.keycode == KEY_F4 and not g.audio_panel.opened:
			begin(g, true)
			return
	if not handle(g, e) and g.audio_panel.opened:
		g.audio_panel.handle(g, e)
	if return_settings and not g.audio_panel.opened:
		restore_settings(g)


func draw(g):
	pad_input = g.ui.pad_input
	if g.audio_panel.opened:
		g.audio_panel.draw(g)
		return
	if page not in ["Settings", "Display"]:
		super.draw(g)
		return
	var display = page == "Display"
	g.plate(26, 22 if display else 5, 268, 152 if display else 169, g.MINT, g.INK)
	if display:
		Sheets.draw(g, PAGES, 0, pad_active(g))
	else:
		g.label("Settings", 160, 12, g.MINT, 2, true)
	layout_page = page
	pointer.clear()
	var rows = choices(g, page)
	for i in rows.size():
		var y = 30 + 21*i
		var hot = index == i
		var c = g.INK if hot else g.MILK
		pointer.append(Rect2(41, y, 238, 19))
		g.plate(41, y, 238, 19, g.GOLD if hot else g.VIOLET, g.GOLD if hot else g.NAVY)
		var text = value(g, rows[i])
		if text == "":
			g.label(rows[i], 160, y + 5, c, 2, true)
		else:
			g.label(rows[i], 50, y + 5, c, 2)
			g.label(text, 271 - text.length()*8, y + 5, g.INK if hot else g.MINT, 2)
	var pad = pad_active(g)
	g.prompts([["A" if pad else "Enter", "Select"], ["B" if pad else "Esc", "Back"]], 160)
