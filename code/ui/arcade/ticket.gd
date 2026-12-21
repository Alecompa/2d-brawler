extends RefCounted

const Art = preload("res://code/rendering/arcade/ticket_art.gd")
const Fight = preload("res://code/ui/arcade/fight_hud.gd")
const Board = preload("res://code/rendering/arcade/records.gd")
const BACK = Rect2(6, 4, 43, 14)
const SETTINGS = Rect2(265, 4, 49, 14)
const WITH_SETTINGS = ["fork", "boarding", "duel", "boss", "rematch", "finale", "retry", "results", "report"]
var back_hover = false
var tools_hover = false


func options(g, r):
	match r.menu(g):
		"intro":
			var actions = ["Start", "Settings", "Crane lab", "Roof lab"]
			if r.ledger.unlocked():
				actions.append("Hard / Night" if r.hard else "Normal / Day")
				actions.append("Courier" if r.ledger.uniform else "My outfit")
			return actions
		"scores":
			var actions = ["Day" if r.board_hard else "Night"]
			if r.ledger.leaders(r.board_hard).size() > Board.PAGE_SIZE:
				actions.append("Next")
			actions.append("Back")
			return actions
		"rematch":
			return ["Face Zip", "Save + quit"]
		"finale":
			return ["Face boss", "Back" if r.drill else "Save + quit"]
		"ending":
			return ["Continue"]
		"boss":
			return ["Fight Clamp", "Back" if r.drill else "Save + quit"]
		"drill_end":
			return ["Try again", "Back"]
		"saved":
			return ["Resume", "New run", "Crane lab", "Roof lab"]
		"discard":
			return ["Keep save", "Discard"]
		"stale":
			return ["New run"]
		"report":
			return ["Results"]
		"fork":
			return ["Route 1", "Route 2", "Save + quit"]
		"boarding":
			return ["Board", "Save + quit"]
		"duel":
			return ["Face Zip", "Save + quit"]
		"retry":
			return ["Retry", "Leave run"]
		"pause":
			if r.punches and g.mode in ["ready", "play"]:
				return ["Resume", "Restart stop", "Settings", "Leave run"]
			return ["Resume", "Settings", "Leave run"]
		"results":
			return ["Same route" if r.route else "Same seed", "New run", "Solo", "Scorecard"]
		"leave":
			return ["Keep playing", "Leave run"]
		"missing":
			return ["Leave run"]
	return []


func rects(g, r):
	if r.menu(g) == "ending":
		return [Rect2(95, 154, 130, 21)]
	if r.menu(g) in ["intro", "saved"]:
		var menu = [Rect2(7,134,60,21),Rect2(71,134,78,21),Rect2(153,134,76,21),Rect2(233,134,80,21)]
		if r.menu(g) == "intro" and r.ledger.unlocked():
			menu.append(Rect2(7,109,142,21))
			menu.append(Rect2(153,109,160,21))
		return menu
	if r.menu(g) == "fork":
		return [Rect2(10, 47, 147, 91), Rect2(163, 47, 147, 91), Rect2(163, 140, 147, 18)]
	var n = options(g, r).size()
	if n == 4:
		return [Rect2(24, 108, 133, 21), Rect2(163, 108, 133, 21),
			Rect2(24, 134, 133, 21), Rect2(163, 134, 133, 21)]
	var width = [0, 174, 133, 94][n]
	var rows = []
	for i in n:
		rows.append(Rect2(163 - n * (width + 6) / 2 + i * (width + 6), 134, width, 21))
	return rows


func back(g, r):
	if r.menu(g) not in ["intro", "results", "saved", "stale", "report", "discard"]:
		g.play("ui_back")
	match r.menu(g):
		"scores":
			r.close_scores(g)
		"leave":
			r.confirming = false
			r.focus = 0
		"pause":
			g.paused = false
			r.focus = 0
		"drill_end":
			r.open_ticket(g)
		"ending":
			r.choose(g)
		"boss", "finale":
			if r.drill:
				r.open_ticket(g)
			else:
				r.confirming = true
				r.focus = 0
		"report", "discard":
			r.focus = 0
			r.choose(g)
		"intro", "results", "saved", "stale":
			r.leave(g)
		"":
			r.pause(g)
		_:
			r.confirming = true
			r.focus = 0


func handle(g, r, e):
	if e is InputEventKey and e.echo:
		return
	var key = e.keycode if e is InputEventKey and e.pressed else 0
	match key:
		KEY_M:
			g.mixer.toggle_mute()
		KEY_C:
			g.toggle_crt()
		KEY_F11:
			g.fullscreen()
	var n = g.ui.nav(e)
	var current = r.menu(g)
	if e is InputEventMouse:
		var pointer = g.source_point(e.position)
		back_hover = BACK.grow(3).has_point(pointer)
		tools_hover = SETTINGS.grow(3).has_point(pointer)
	elif n >= 0 or key:
		back_hover = false
		tools_hover = false
	# Enter and pointer clicks confirm the current choice. Only explicit
	# keyboard selection or a controller confirmation changes the driver.
	if current in ["intro", "saved"] and r.can_select_device() and key in [KEY_1, KEY_2]:
		r.select_device(g, -2 if key == KEY_1 else -1)
		g.play("ui_move")
		return
	var click = e is InputEventMouseButton and e.pressed
	if key == KEY_ESCAPE or (click and e.button_index == MOUSE_BUTTON_RIGHT):
		back(g, r)
		return
	var left_click = click and e.button_index == MOUSE_BUTTON_LEFT
	var shortcut = key in [KEY_F4, KEY_F10]
	if current == "":
		# B and Y are gameplay actions. Only Start pauses on a pad.
		if shortcut or n == JOY_BUTTON_START or (left_click and Fight.PAUSE.has_point(g.source_point(e.position))):
			r.pause(g)
			if shortcut:
				r.settings.begin(g, key == KEY_F4)
		return
	if current == "missing" and r.can_select_device() and n == JOY_BUTTON_START:
		r.select_device(g, e.device)
		if not g.missing():
			g.paused = g.mode != "ticket"
			g.play("ui_pick")
		return
	if current == "pause" and n == JOY_BUTTON_START:
		r.select_device(g, e.device)
		back(g, r)
		return
	if n in [g.ui.CANCEL, JOY_BUTTON_BACK]:
		back(g, r)
		return
	if current in ["intro", "saved"] and (key == KEY_TAB or n == JOY_BUTTON_X or (
		left_click and tools_hover
	)):
		g.play("ui_pick")
		r.scores(g)
		return
	var settings_button = current in WITH_SETTINGS
	if current not in ["leave", "missing"] and (shortcut or n == JOY_BUTTON_Y or (
		settings_button and left_click and tools_hover
	)):
		g.play("ui_pick")
		r.settings.begin(g, key == KEY_F4)
		return
	var rows = rects(g, r)
	if e is InputEventMouse:
		var pt = g.source_point(e.position)
		if left_click and back_hover:
			back(g, r)
			return
		for i in rows.size():
			if rows[i].has_point(pt):
				r.focus = i
				if left_click:
					r.choose(g)
				return
	if key in g.roster.WASD:
		n = g.roster.WASD[key]
	if n in [g.ui.OKAY, JOY_BUTTON_START] or (key == KEY_SPACE and current == "intro"):
		r.choose(g, e.device if e is InputEventJoypadButton else null)
	elif n in [g.ui.LEFT, g.ui.RIGHT, g.ui.DOWN, g.ui.UP] and rows.size() > 1:
		if current == "fork":
			if n in [g.ui.UP, g.ui.DOWN]:
				if r.focus == 2:
					r.focus = r.fork_focus
				else:
					r.fork_focus = r.focus
					r.focus = 2
			else:
				r.focus = (1 if n == g.ui.RIGHT else 0) if r.focus == 2 else 1 - r.focus
		elif current == "intro" and rows.size() == 6:
			if n in [g.ui.UP, g.ui.DOWN]:
				r.focus = 4 + r.focus / 2 if r.focus < 4 else (r.focus - 4)*2
			elif r.focus >= 4:
				r.focus = 9 - r.focus
			else:
				r.focus = posmod(r.focus + (-1 if n == g.ui.LEFT else 1),4)
		elif rows.size() == 4 and current not in ["intro", "saved"]:
			r.focus ^= 1 if n in [g.ui.LEFT, g.ui.RIGHT] else 2
		else:
			r.focus = posmod(r.focus + (-1 if n in [g.ui.LEFT, g.ui.UP] else 1), rows.size())
		g.play("ui_move")


func draw(g, r):
	if r.settings.active(g):
		Art.sky(g)
		r.settings.draw(g)
		return
	var current = r.menu(g)
	if current == "ending":
		preload("res://code/rendering/arcade/dawn.gd").draw(g, r)
		return
	if current == "":
		Fight.draw(g, r)
		return
	var rows = rects(g, r)
	var labels = options(g, r)
	var pad = g.ui.pad_active(g)
	var home = g.roster.home.art
	Art.sky(g)
	if current != "scores":
		Art.header(g, r, current)
	home.button(g, BACK, "Back", back_hover, g.VIOLET)
	var tools = current in WITH_SETTINGS
	if current in ["intro","saved"]:
		home.button(g, SETTINGS, "Records", tools_hover, g.MINT)
	elif tools:
		home.button(g, SETTINGS, "Settings", tools_hover, g.VIOLET)
	elif current != "scores":
		g.label("No. %04X" % r.run_seed, 289, 8, g.DIM, 1, true)
	if current == "scores":
		Board.draw(g,r)
	elif current == "fork":
		g.plate(10, 140, 147, 18, g.VIOLET, g.NAVY)
		g.label("%d pts" % r.score(), 83, 144, g.GOLD, 2, true)
	else:
		Art.stub(g, r, current)
	for i in rows.size():
		if current == "fork" and i < 2:
			Art.branch(g, r, i, rows[i])
			continue
		var edge = g.PALETTE[0] if labels[i] in ["Leave run", "Discard"] else g.VIOLET
		if labels[i] == "Save + quit":
			edge = g.MINT
			if r.profile < 0:
				labels[i] = "Save in session"
		if current == "intro" and i == 4:
			edge = g.PALETTE[4] if r.hard else g.MINT
		home.button(g, rows[i], labels[i], r.focus == i, edge, 2)
		if current == "intro" and i == 5:
			g.model_cat(g.collection.looks[0],g.sim.party.skins[0],g.COLORS[0],170,129,1)
			if r.ledger.uniform:
				Art.Courier.uniform(g,Vector2(170,129),1)
	var prompts = [["A" if pad else "Enter", "Select"], ["B" if pad else "Esc", "Back"]]
	if current in ["intro","saved"]:
		if r.can_select_device():
			prompts.push_front(["1 / 2","WASD / Arrows"])
		prompts.append(["X" if pad else "Tab","Records"])
		if rows.size() == 6:
			prompts.push_front(["↑","Shift"])
	elif current == "fork":
		prompts.push_front(["↓", "Save"])
	elif rows.size() > 1:
		prompts.push_front(["↑ ↓" if rows.size() == 4 else "← →", "Choose"])
	if tools:
		prompts.append(["Y" if pad else "F10", "Settings"])
	if r.error and not r.confirming:
		g.box(0, 160, 320, 20, g.INK)
		g.label(r.error, 160, 165, g.PALETTE[0], 2, true)
	else:
		home.foot(g, prompts)
	if not g.paused and not r.confirming:
		Art.wipe(g, r.age)
