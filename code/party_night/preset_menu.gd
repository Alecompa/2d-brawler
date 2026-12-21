extends RefCounted

const Store = preload("res://code/party_night/presets.gd")
const Art = preload("res://code/party_night/preset_art.gd")
const BUTTON = Rect2(212, 5, 54, 14)
const PREV = Rect2(118, 25, 20, 14)
const NEXT = Rect2(289, 25, 20, 14)
const KEYS = Store.NAMES
const ACTIONS = ["Apply", "Save here", "Cat Select"]
enum { BROWSE, NAME, CONFIRM }

var store = Store.new()
var slots = []
var slot = 0
var action = 0
var page = 0
var state = BROWSE
var draft = ""
var typing = false
var cursor = 0
var replace = false
var notice = ""
var current
var versus = {}


# Party rules can span several games. Put shared fields back when returning
# to Home, including switches hidden by the Original weapon set.
func enter_party(g):
	if not versus.is_empty() or g.net.role == "client":
		return
	versus = Store.capture_rules(g.sim, "versus")
	versus.lab = g.sim.lab_weapon


func leave_party(g):
	if versus.is_empty():
		return
	var s = g.sim
	Store.apply_rules(s, versus)
	s.lab_weapon = versus.lab
	versus.clear()


func allowed(g):
	return Store.allowed(g)


func begin(g):
	if not allowed(g):
		return
	current = Store.capture(g, "")
	slots.clear()
	for i in Store.COUNT:
		slots.append(store.read_slot(g, i))
	g.ui.open("Presets")
	var first = slots.find_custom(func(data): return data != null and not data.is_empty())
	select_slot(first if first >= 0 else 0)
	g.play("ui_pick")


func select_slot(i):
	slot = i
	action = 0 if slots[i] else 1
	page = 0
	state = BROWSE
	notice = ""


func pages():
	var mode = slots[slot].mode if slots[slot] else current.mode
	var labels = ["Preview", "Rules", "Arenas"]
	if mode != Store.MODES[0]:
		labels.append("Weapons")
	if mode == Store.MODES[1]:
		labels.append("Cards")
	return labels


func cancel(g):
	g.play("ui_back")
	notice = ""
	if state == BROWSE:
		g.ui.open("")
	else:
		state = BROWSE


func activate(g):
	match action:
		0:
			if Store.apply(g, slots[slot]):
				g.ui.open("")
				g.play("ui_preset_load")
		1:
			state = NAME
			draft = slots[slot].name if slots[slot] else ["HOT POTATO", "WILD CARDS", "TEAM NIGHT"][g.roster.home.game_type]
			typing = false
			notice = ""
			cursor = 0
			g.play("ui_pick")
		2:
			cancel(g)


func finish(g):
	if not Store.valid_name(draft):
		notice = "Enter a name"
		return
	if state == NAME and slots[slot] != null:
		state = CONFIRM
		replace = false
		notice = ""
		g.play("ui_pick")
		return
	var ok = store.save_slot(g, slot, draft, state == CONFIRM and replace)
	slots[slot] = store.read_slot(g, slot)
	select_slot(slot)
	if ok and slots[slot]:
		notice = "Saved to slot %d" % (slot + 1)
		g.play("ui_preset_save")
	else:
		notice = "Save failed"
		g.play("ui_back")


func type_key(g, i):
	if i == 39:
		finish(g)
		return
	if i == 38:
		draft = draft.left(-1)
	else:
		if not typing:
			draft = ""
		if draft.length() < Store.LIMIT:
			draft += KEYS[i]
	typing = true
	notice = ""
	g.play("ui_move")


func click(g, pt):
	match state:
		NAME:
			if Art.BACK.has_point(pt):
				cancel(g)
			for i in 40:
				if Art.key_rect(i).has_point(pt):
					cursor = i
					type_key(g, i)
		CONFIRM:
			if Art.NO.has_point(pt):
				cancel(g)
			elif Art.YES.has_point(pt):
				replace = true
				finish(g)
		BROWSE:
			for i in Store.COUNT:
				if Art.slot_rect(i).has_point(pt):
					select_slot(i)
					g.play("ui_move")
					return
			for i in ACTIONS.size():
				if Art.action_rect(i).has_point(pt) and (i != 0 or slots[slot]):
					action = i
					activate(g)
					return
			if PREV.has_point(pt) or NEXT.has_point(pt):
				page = posmod(page + (1 if NEXT.has_point(pt) else -1), pages().size())
				g.play("ui_move")


func handle(g, e, n, key):
	var m = g.ui
	if not allowed(g):
		m.open("")
		return
	if n == m.CANCEL:
		cancel(g)
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		click(g, g.source_point(e.position))
		return
	var dx = int(n == m.RIGHT) - int(n == m.LEFT)
	var dy = int(n == m.DOWN) - int(n == m.UP)
	if state == NAME:
		if dx or dy:
			cursor = posmod(cursor + dx + dy * 10, 40)
			g.play("ui_move")
		elif key == KEY_BACKSPACE or n == JOY_BUTTON_X:
			type_key(g, 38)
		elif key in [KEY_ENTER, KEY_KP_ENTER] or n == JOY_BUTTON_START:
			finish(g)
		elif n == m.OKAY:
			type_key(g, cursor)
		elif key and key < 128:
			var code = e.unicode if e.unicode else key
			var i = KEYS.find(String.chr(code).to_upper())
			if i >= 0:
				type_key(g, i)
		return
	if state == CONFIRM:
		if dx:
			replace = dx > 0
			g.play("ui_move")
		elif n == m.OKAY:
			if replace:
				finish(g)
			else:
				cancel(g)
		return
	if n == m.OKAY:
		activate(g)
		return
	if dy:
		select_slot(posmod(slot + dy, Store.COUNT))
	elif dx:
		action = posmod(action + dx, ACTIONS.size())
		if action == 0 and not slots[slot]:
			action = posmod(action + dx, ACTIONS.size())
	elif n in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER] or key in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT]:
		var next = n == JOY_BUTTON_RIGHT_SHOULDER or key == KEY_BRACKETRIGHT
		page = posmod(page + (1 if next else -1), pages().size())
	else:
		return
	notice = ""
	g.play("ui_move")


func draw_button(g):
	Art.button(g, BUTTON, "RS Presets" if g.ui.pad_active(g) else "P Presets", false, g.MINT)


func draw(g):
	Art.draw(g, self)
