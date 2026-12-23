extends RefCounted

const Book = preload("res://code/ui/collection.gd")
const ROWS = ["Profile", "Outfit", "Fur", "Head", "Face", "Body", "Tail", "Voice", "Victory"]
const GREY = Color("acacb4")
const OPEN = {KEY_C: -2, KEY_K: -1}
const BACK = {KEY_Q: -2, KEY_SLASH: -1}
var cards = [null, null, null, null]
var preview = preload("res://code/ui/podium.gd").new()


class Draft:
	var row = 1
	var profile
	var parts
	var locked = 0

	func _init(slot, look):
		profile = slot
		parts = look.duplicate()

	func item():
		if locked:
			return locked
		if row == 0:
			return profile
		if row == 1:
			for id in Book.NAMES.size():
				if Book.preset(id).slice(0, 5) == parts.slice(0, 5):
					return id
			return -1
		return parts[row - 2]

	func label():
		var id = item()
		match row:
			0: return "Guest" if profile < 0 else "Player %d" % (profile + 1)
			1: return Book.NAMES[id] if id >= 0 else "Custom"
			7: return Book.VOICES[id]
			8: return Book.POSES[id]
		return Book.PARTS[row - 2][id] if id else "Original"

	func with_item(id):
		var result = parts.duplicate()
		if row == 1:
			var outfit = Book.preset(id)
			for j in 5:
				result[j] = outfit[j]
		else:
			result[row - 2] = id
		return result


func clear():
	cards.fill(null)


func remove(i):
	cards.remove_at(i)
	cards.append(null)


func open(g, i):
	if i < 0 or i >= g.devices.size():
		return false
	if g.net.role == "client":
		if i != g.net.own or g.net.pad == null:
			return false
	elif g.devices[i] < -2:
		return false
	cards[i] = Draft.new(g.collection.seats[i], g.collection.looks[i])
	if g.roster.seat_for(g, g.roster.driver) == i:
		g.roster.focus = false
	return true


# One player per voice, so a new meow cuts the last one off.
func voice(g, i, id, pitch = 1.0):
	var index = g.sim.party.skins[i] if not id else 7 + Book.OPTIONS[5].find(id)
	g.mixer.sounds["meow" + str(index)].pitch_scale = pitch
	g.play("meow" + str(index))


func change_profile(g, i, step):
	var card = cards[i]
	var slot = card.profile
	for attempt in 5:
		slot = posmod(slot + 1 + step, 5) - 1
		if slot < 0 or slot == g.collection.seats[i]:
			break
		if slot not in g.collection.seats and not cards.any(func(d): return d != null and d.profile == slot):
			break
	if slot == card.profile:
		return
	card.profile = slot
	if slot == g.collection.seats[i]:
		card.parts = g.collection.looks[i].duplicate()
	else:
		card.parts = Book.EMPTY.duplicate() if slot < 0 else g.collection.profiles[slot].look.duplicate()


func cycle(g, i, step):
	var card = cards[i]
	if card.row == 0:
		change_profile(g, i, step)
		return
	var current = card.item()
	var id
	if card.row == 1:
		id = posmod(maxi(current, 0) + step, Book.NAMES.size())
	else:
		var ids = Book.OPTIONS[card.row - 2]
		id = ids[posmod(ids.find(current) + step, ids.size())]
	if card.row == 7:
		voice(g, i, id)
	# A locked preview never overwrites the last wearable combination.
	card.locked = 0 if g.collection.owned(card.profile, id) else id
	if not card.locked:
		card.parts = card.with_item(id)


func apply(g, i):
	var card = cards[i]
	var book = g.collection
	if card.locked or not card.parts.all(func(id): return book.owned(card.profile, id)):
		g.play("ui_back")
		return
	if card.profile != book.seats[i]:
		# A new player may have joined while this card was browsing profiles.
		if card.profile >= 0 and card.profile in book.seats:
			open(g, i)
			g.net.say("PROFILE IN USE")
			return
		book.bind_seat(g, i, card.profile)
	book.looks[i] = card.parts.duplicate()
	if g.net.role == "client":
		g.net.dress.rpc_id(1, PackedByteArray(card.parts), -1, -1)
		if card.profile >= 0:
			book.profiles[card.profile].look = card.parts.duplicate()
			book.save()
	else:
		book.remember(g, i, false)
	cards[i] = null
	g.play("ui_pick")


func choose(g, i, action):
	var card = cards[i]
	match action:
		g.ui.UP, g.ui.DOWN, JOY_BUTTON_LEFT_STICK:
			card.locked = 0
			card.row = posmod(card.row + (-1 if action == g.ui.UP else 1), ROWS.size())
			g.play("ui_move")
		g.ui.LEFT, g.ui.RIGHT:
			cycle(g, i, -1 if action == g.ui.LEFT else 1)
			g.play("ui_move")
		g.ui.CANCEL:
			cards[i] = null
			g.play("ui_back")
		g.ui.OKAY:
			apply(g, i)
		_:
			return false
	return true


# Use the lobby's existing navigation sample so the stick dead zone is read once.
func handle(g, e, n, key):
	if e is InputEventMouseButton and e.pressed:
		var pt = g.source_point(e.position)
		for i in g.devices.size():
			var x = 46 + 76 * i
			if cards[i] == null or not Rect2(x-36, 27, 72, 93).has_point(pt):
				continue
			if e.button_index == MOUSE_BUTTON_RIGHT:
				return choose(g, i, g.ui.CANCEL)
			if e.button_index != MOUSE_BUTTON_LEFT:
				return false
			if pt.y < 43:
				return choose(g, i, g.ui.UP if pt.x < x else g.ui.DOWN)
			if pt.y < 98:
				return choose(g, i, g.ui.LEFT if pt.x < x else g.ui.RIGHT)
			if cards[i].locked:
				return true
			return choose(g, i, g.ui.OKAY if pt.x < x else g.ui.CANCEL)
		return false
	var device
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:
		device = e.device
	elif key in OPEN or key in BACK or key in g.roster.WASD:
		device = OPEN.get(key, BACK.get(key, -2))
		n = g.roster.WASD.get(key, g.ui.CANCEL if key in BACK else g.ui.OKAY)
	elif key in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		device = -1
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE] and not g.roster.focus:
		# Shared keys are unambiguous only when one keyboard is editing.
		for kb in [-2, -1]:
			var index = g.roster.seat_for(g, kb)
			if index >= 0 and cards[index] != null:
				if device != null:
					return true
				device = kb
	if device == null:
		return false
	var i = g.roster.seat_for(g, device)
	if i < 0:
		return false
	if cards[i] == null:
		return (key in OPEN or n == JOY_BUTTON_LEFT_STICK) and open(g, i)
	# A draft owns its controller until Equip or Back. In particular Start,
	# X, Y and the shoulders must not launch a match or hide the card.
	choose(g, i, n)
	return true


func draw_card(g, i, x, device):
	var card = cards[i]
	var c = g.COLORS[i]
	var locked = card.locked
	var look = card.with_item(locked) if locked else card.parts
	var cat = g.sim.party.skins[i]
	var p = g.collection.profiles[card.profile] if card.profile >= 0 else null
	if p != null and card.profile != g.collection.seats[i] and p.cat >= 0:
		cat = p.cat
	g.plate(x-36, 27, 72, 93, c, g.INK)
	g.box(x-34, 29, 68, 13, c)
	g.label("↑", x-30, 33, g.INK)
	g.label(ROWS[card.row], x, 33, g.INK, 1, true)
	g.label("↓", x+28, 33, g.INK)
	for j in 10:
		g.box(x-34, 43+j*4, 68, 3, g.NAVY.lerp(c, 0.016*j))
	g.grey_preview = locked != 0
	if card.row == 8:
		preview.elapsed = fmod(g.clock_time, preview.LOOP)
		preview.dancer(g, i, x, 85, 0, look, cat)
	else:
		g.model_cat(look, cat, c, x, 85, 2)
	g.grey_preview = false
	g.label("P%d" % (i+1), x-31, 46, c)
	if locked:
		g.stamp([".###.", "#...#", "#...#", "#####", "##.##", "#####"], x+25, 46, {"#": g.GOLD})
	g.box(x-34, 86, 68, 11, Color("30303b") if locked else c)
	g.label("<", x-31, 89, g.MILK if locked else g.INK)
	g.label(card.label(), x, 89, GREY if locked else g.INK, 1, true)
	g.label(">", x+29, 89, g.MILK if locked else g.INK)
	if locked:
		if p == null:
			g.label("GUEST", x, 100, g.GOLD, 1, true)
			g.label("NEEDS PROFILE", x, 110, g.MILK, 1, true)
			return
		var minutes = mini(p.ticks/7200, Book.MINUTES[locked])
		var count = mini(p.counts[locked], Book.GOALS[locked])
		g.label("%d/%d MIN" % [minutes, Book.MINUTES[locked]], x, 100, g.GOLD, 1, true)
		g.label("%d/%d %s" % [count, Book.GOALS[locked], Book.FEATS[locked]], x, 110, g.MILK, 1, true)
		return
	for j in ROWS.size():
		g.box(x-29+j*7, 100, 4, 2, c if card.row == j else g.VIOLET)
	var save = "C" if device == -2 else "K" if device == -1 else "A"
	var back = "Q" if device == -2 else "/" if device == -1 else "B"
	g.label(save+" EQUIP", x-17, 109, g.MINT, 1, true)
	g.label(back+" BACK", x+17, 109, g.MILK, 1, true)
