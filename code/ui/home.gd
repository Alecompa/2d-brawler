extends RefCounted

const CATEGORIES = ["Versus", "Party Night", "Solo"]
const PARTY = ["Hot Potato", "Loser's Pick", "Teams"]
const SOLO = ["Claw Lab", "Map Lab", "Challenges", "Arcade"]
const RETURN = Rect2(271, 5, 42, 14)
var back_hover = false
var art = preload("res://code/ui/home_art.gd").new()
var screen = "home"
var cursor_index = 0
var party = false
var game_type = 0
var changing_game = false
var keyboard = -2
var pending = 0
var reserved = []
var arcade_card = preload("res://code/rendering/arcade/records.gd").new()
var versus_rotation = null
var party_rotation = []


func hot():
	return party and game_type == 0


func picking():
	return party and game_type == 1


func teams():
	return party and game_type == 2


func playable():
	return hot() or picking() or teams()


func go(g, dest, at = 0):
	back_hover = false
	if dest == "solo":
		arcade_card.refresh(g)
	screen = dest
	cursor_index = at
	g.roster.title = dest != "lobby"
	if dest == "home":
		g.ui.presets.leave_party(g)
		party = false
	if dest == "lobby" and playable() and versus_rotation == null:
		g.ui.presets.enter_party(g)
		versus_rotation = g.roster.rotation
		g.roster.rotation = party_rotation
	elif versus_rotation != null and (not playable() or (dest == "games" and not changing_game)):
		party_rotation = g.roster.rotation
		g.roster.rotation = versus_rotation
		versus_rotation = null
	g.roster.action = 0
	g.roster.hover = -1
	g.roster.focus = false
	g.roster.restore_strip = false
	g.wardrobe.clear()


func back(g):
	g.play("ui_back")
	match screen:
		"home":
			g.ui.open("Exit game?")
		"input":
			g.quick_lab = false
			g.quick_claw = false
			g.quick_challenges = false
			go(g, "home", pending)
		"games":
			if changing_game:
				go(g, "lobby")
			else:
				go(g, "home", 1)
		"solo":
			go(g, "home", 2)
		"preview":
			go(g, "lobby")
		"challenges":
			go(g, "solo", 2)


func leave_cards(g):
	changing_game = false
	if party:
		go(g, "games", game_type)
	else:
		go(g, "home")


# Practice borrows the first human without changing any saved profile or
# displacing the rest of the roster. Restore before checking for unplugged pads.
func borrow_seat(g):
	if screen not in ["solo", "challenges"] or g.devices.size() < 2:
		return
	var i = g.devices.find_custom(func(id): return id != g.BOT)
	if i < 0:
		return
	var rules = g.sim.party
	reserved = [g.devices, rules.skins, rules.colors, g.collection.looks]
	g.devices = [g.devices[i]]
	rules.skins = rules.skins.duplicate()
	rules.colors = rules.colors.duplicate()
	g.collection.looks = g.collection.looks.duplicate()
	for row in [rules.skins, rules.colors, g.collection.looks]:
		row.push_front(row.pop_at(i))
	g.sync_colors()


func restore(g):
	if reserved.is_empty():
		return
	g.devices = reserved[0]
	g.sim.party.skins = reserved[1]
	g.sim.party.colors = reserved[2]
	g.collection.looks = reserved[3]
	reserved.clear()


# The local Arcade shortcut starts with an empty couch. Use the same entry
# as Solo, with a provisional keyboard seat until the player starts the run.
func start_arcade(g):
	go(g, "solo", 3)
	select(g, -2)


func select(g, device):
	g.play("ui_pick")
	if screen == "input":
		if device == null or device < 0:
			device = cursor_index - 2
		go(g, "home", pending)
		if g.quick_challenges:
			g.quick_challenges = false
			g.roster.toggle(g, device)
			go(g, "challenges")
			return
		if g.quick_claw:
			g.quick_claw = false
			g.roster.toggle(g, device)
			go(g, "solo")
			g.train()
			return
		if g.quick_lab:
			g.roster.toggle(g, device)
			go(g, "solo", 1)
			g.open_lab(0)
			return
	match screen:
		"challenges":
			g.sprint.select_card(g)
		"home":
			if cursor_index >= 3:
				g.ui.open("Settings" if cursor_index == 3 else "Exit game?")
				return
			if not g.devices.any(func(id): return id != g.BOT):
				if device == null:
					pending = cursor_index
					go(g, "input")
					return
				g.roster.toggle(g, device)
			party = cursor_index == 1
			changing_game = false
			go(g, ["lobby", "games", "solo"][cursor_index], game_type if party else 0)
		"games":
			game_type = cursor_index
			go(g, "lobby")
		"solo":
			if cursor_index == 2:
				go(g, "challenges")
				return
			if not g.devices.any(func(id): return id != g.BOT):
				if device == null:
					pending = 2
					go(g, "input")
					return
				g.roster.toggle(g, device)
			if cursor_index == 3:
				preload("res://code/gameplay/arcade/run.gd").new().enter(g, device)
			elif cursor_index == 0:
				g.train()
			else:
				g.ui.open("Lab arena")
				g.ui.index = g.roster.arena_index() - 1 if g.roster.rotation else 0
		_:
			back(g)


func handle(g, e, n, key):
	if e is InputEventKey and e.echo:
		return
	var solo_menu = screen in ["solo", "challenges", "input"]
	if n == g.ui.CANCEL or (solo_menu and n == JOY_BUTTON_BACK):
		back(g)
		return
	if screen == "challenges" and g.sprint.room_input(g, e, n, key):
		return
	var bounds = g.sprint.card_buttons(g) if screen == "challenges" else art.rects(screen)
	if e is InputEventMouse:
		var click = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
		var pt = g.source_point(e.position)
		var hit = RETURN.grow(3) if solo_menu else RETURN
		back_hover = screen != "home" and hit.has_point(pt)
		if click and back_hover:
			back(g)
			return
		for i in bounds.size():
			if bounds[i].has_point(pt):
				cursor_index = i
				if click:
					select(g, null)
				break
		return
	if n >= 0 or key:
		back_hover = false
	if key in [KEY_1, KEY_2]:
		keyboard = -2 if key == KEY_1 else -1
		if screen == "input":
			cursor_index = keyboard + 2
	if key in g.roster.WASD:
		keyboard = -2
		n = g.roster.WASD[key]
	if n in [g.ui.OKAY, JOY_BUTTON_START] or key in [KEY_SPACE, KEY_1, KEY_2]:
		select(g, e.device if e is InputEventJoypadButton else keyboard)
		return
	if key in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT]:
		n = g.ui.LEFT if key == KEY_BRACKETLEFT else g.ui.RIGHT
	if n not in [g.ui.LEFT, g.ui.RIGHT, g.ui.UP, g.ui.DOWN, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		return
	var d = -1 if n in [g.ui.LEFT, g.ui.UP, JOY_BUTTON_LEFT_SHOULDER] else 1
	if screen == "home":
		if n in [g.ui.UP, g.ui.DOWN]:
			cursor_index = [3, 3, 4, 0, 2][cursor_index]
		elif cursor_index < 3:
			cursor_index = posmod(cursor_index + d, 3)
		else:
			cursor_index = 7 - cursor_index
	else:
		cursor_index = posmod(cursor_index + d, bounds.size())
	g.play("ui_move")
