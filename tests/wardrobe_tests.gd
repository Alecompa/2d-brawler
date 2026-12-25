extends SceneTree

const Book = preload("res://code/ui/collection.gd")
var failures = 0

func check(ok,msg):
	if not ok:
		push_error(msg)
		failures += 1

func _initialize():
	run.call_deferred()

func key(g,k):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = k
	g._input(e)

func run():
	var book = Book.new()
	for slot in Book.PARTS.size():
		for id in Book.OPTIONS[slot]:
			if id:
				check(Book.PARTS[slot].has(id) and Book.PARTS[slot][id].length() <= 12, "Card part label")
	book.path = "user://wardrobe-test-%d.cfg" % OS.get_process_id()
	check(Book.clean([9,1,1,2,-1,5,7]) == [0,0,0,2,0,0,0],"Invalid slot IDs")
	for id in range(3,9):
		var p = Book.fresh()
		book.profiles[0] = p
		p.counts[id] = Book.GOALS[id]
		p.ticks = Book.MINUTES[id]*7200-1
		check(not book.owned(0,id),"Time gate")
		p.ticks += 1
		p.counts[id] -= 1
		check(not book.owned(0,id),"Feat gate")
		p.counts[id] += 1
		check(book.owned(0,id) and not book.owned(-1,id),"Saved profile only")
		check(Book.clean(Book.preset(id)) == Book.preset(id),"Catalogue")
	book.seats[0] = 0
	book.profiles[0] = Book.fresh()
	var gains = [0,0,0,50,0,0,0,0,1]
	book.credit(0,"first",72000,gains)
	book.credit(0,"first",72000,gains)
	check(book.profiles[0].ticks == 72000 and book.owned(0,3),"One reward per result")
	book.profiles[0].look = Book.preset(3)
	book.save()
	var copy = Book.new()
	copy.path = book.path
	copy.restore()
	check(copy.profiles == book.profiles,"Save round trip")
	var f = FileAccess.open(book.path,FileAccess.WRITE)
	f.store_string("[format]\nversion=99\n")
	f.close()
	var future = Book.new()
	future.path = book.path
	future.restore()
	check(not future.writable,"Preserve newer versions")
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(book.path+suffix))
	var g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://wardrobe-input-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	root.add_child(g)
	check(g.collection.path == "","Tests isolated from real save")
	g.collection.path = ""
	g.roster.title = false
	g.toggle_device(-2)
	g.toggle_device(-1)
	var cards = g.wardrobe.cards
	key(g, KEY_C)
	key(g, KEY_D)
	key(g, KEY_RIGHT)
	check(g.sim.party.skins[1] == 2 and cards[0].item() == 1, "Other seat still chooses its cat")
	key(g, KEY_K)
	key(g, KEY_LEFT)
	key(g, KEY_S)
	key(g, KEY_D)
	check(cards[0].parts[0] == 2 and cards[1].locked == 8, "Two independent keyboards")
	key(g, KEY_K)
	check(g.collection.looks[1] == Book.EMPTY and cards[1] != null, "Locked draft cannot equip")
	key(g, KEY_DOWN)
	key(g, KEY_RIGHT)
	check(cards[1].parts[0] == 1 and not cards[1].locked, "Leaving locked preview restores draft")
	key(g, KEY_C)
	var mixed = Book.preset(1)
	mixed[0] = 2
	check(g.collection.looks[0] == mixed and cards[1] != null, "Apply only the first mixed outfit")
	key(g, KEY_SLASH)
	check(cards[1] == null and g.collection.looks[1] == Book.EMPTY, "Cancel second outfit")
	# Opening the same free profile on two cards must never bind both seats.
	for code in [KEY_C, KEY_K, KEY_W, KEY_UP, KEY_D, KEY_RIGHT]:
		key(g, code)
	check(cards[0].profile == 2 and cards[1].profile == 3, "Reserve distinct profiles")
	key(g, KEY_Q)
	key(g, KEY_ESCAPE)
	g.roster.click(g, Vector2(132,112))
	check(cards[1] != null, "Pointer open")
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	for point in [Vector2(148,90), Vector2(150,33), Vector2(148,90), Vector2(104,111)]:
		click.position = point
		g._input(click)
	check(g.collection.looks[1] == mixed, "Pointer mixes and equips")
	key(g, KEY_K)
	key(g, KEY_DOWN)
	g.remove_seat(0)
	check(g.collection.seats[0] == 1 and cards[0].row == 2, "Draft follows shifted seat")
	g.pads = [4,5]
	g.toggle_device(4)
	g.toggle_device(5)
	var pad = InputEventJoypadButton.new()
	pad.pressed = true
	for device in [4,5]:
		pad.device = device
		pad.button_index = JOY_BUTTON_LEFT_STICK
		g._input(pad)
		g._input(pad)
		pad.button_index = JOY_BUTTON_DPAD_RIGHT if device == 5 else JOY_BUTTON_DPAD_LEFT
		g._input(pad)
	check(cards[0].row == 2 and cards[1].item() == 1 and cards[2].item() == 1, "LS cycles a single card")
	pad.button_index = JOY_BUTTON_B
	g._input(pad)
	check(cards[2] == null and cards[1] != null and g.devices.size() == 3, "B cancels without leaving")
	pad.device = 4
	pad.button_index = JOY_BUTTON_A
	g._input(pad)
	check(g.collection.looks[1] == Book.preset(1) and cards[0] != null, "Pad equips independently")
	g.remove_seat(2)
	key(g, KEY_SLASH)
	g.collection.profiles[1].ticks = 121 * 7200
	g.collection.profiles[1].counts.fill(100)
	for code in [KEY_K, KEY_UP, KEY_UP, KEY_RIGHT, KEY_UP, KEY_RIGHT, KEY_K]:
		key(g, code)
	check(g.collection.looks[0].slice(5) == [3,3], "Voice and victory remain editable")
	g.collection.profiles[1].counts.fill(0)
	g.collection.profiles[1].ticks = 0
	key(g, KEY_K)
	key(g, KEY_RIGHT)
	# The same inputs and seed produce identical outcomes with a mixed outfit.
	var reference = g.Sim.new()
	reference.combat.preview = g.sim.combat.preview
	reference.duel.active = g.sim.duel.active
	reference.start(2,909,0)
	g.sim.start(2,909,0)
	g.collection.looks[0] = [1,2,3,4,5,6,8]
	var frame = g.highlights.record(g)
	g.collection.looks[0][1] = 4
	check(frame.looks[0][1] == 2,"Highlights retain the original outfit")
	for tick in 240:
		var masks = [34 if tick%2 == 0 else 66,1]
		reference.tick(masks,1.0/120)
		g.sim.tick(masks,1.0/120)
		if reference.done:
			break
	check(g.sim.players == reference.players and g.sim.scores == reference.scores and g.sim.rng.state == reference.rng.state,"Cosmetic parity")
	g.launch()
	check(cards.count(null) == 4, "Starting closes all drafts")
	g.collection.ticks = 120
	g.sim.party.stats[0][0] = 51
	g.collection.finish(g)
	g.collection.finish(g)
	check(g.collection.profiles[1].counts[3] == 51 and g.collection.profiles[0].ticks == 120,"Separate progress")
	g.launch()
	g.sim.practice = true
	g.collection.finish(g)
	check(g.collection.profiles[0].counts[8] == 1,"Skip practice")
	g.free()
	await create_timer(0.25).timeout
	print("Wardrobe checks: ",failures," failures")
	quit(failures)
