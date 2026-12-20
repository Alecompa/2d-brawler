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
	key(g,KEY_C)
	key(g,KEY_RIGHT)
	key(g,KEY_ENTER)
	check(g.collection.looks[0] == Book.preset(1),"Equip starter")
	key(g,KEY_K)
	for i in 3:
		key(g,KEY_RIGHT)
	key(g,KEY_ENTER)
	check(g.wardrobe.seat == 1 and g.collection.looks[1] == Book.EMPTY,"Locked draft")
	key(g,KEY_ESCAPE)
	g.roster.click(g,Vector2(132,112))
	check(g.wardrobe.seat == 1,"Pointer open")
	key(g,KEY_ESCAPE)
	g.wardrobe = preload("res://tools/phase6_card_picker.gd").new()
	key(g, KEY_C)
	key(g, KEY_K)
	key(g, KEY_D)
	key(g, KEY_LEFT)
	check(g.wardrobe.browsing == {-2:2, -1:8}, "Independent keyboard cards")
	key(g, KEY_K)
	check(g.collection.looks[1] == Book.EMPTY and -1 in g.wardrobe.browsing, "Locked card cannot equip")
	key(g, KEY_C)
	check(g.collection.looks[0] == Book.preset(2) and -1 in g.wardrobe.browsing, "Equip only one seat")
	key(g, KEY_UP)
	check(g.wardrobe.seat == 1 and g.wardrobe.locked_item(g.collection) == 8, "Inspect locked preset in editor")
	key(g, KEY_ESCAPE)
	g.roster.click(g,Vector2(132,112))
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(148,90)
	g._input(click)
	click.position = Vector2(122,103)
	g._input(click)
	check(g.collection.looks[1] == Book.preset(1), "Pointer card selection")
	g.remove_seat(0)
	check(g.collection.seats[0] == 1,"Profile moves with seat")
	g.pads = [4]
	g.toggle_device(4)
	var pad = InputEventJoypadButton.new()
	pad.device = 4
	pad.pressed = true
	pad.button_index = JOY_BUTTON_LEFT_STICK
	g._input(pad)
	check(4 in g.wardrobe.browsing, "Pad opens own card")
	pad.button_index = JOY_BUTTON_DPAD_LEFT
	g._input(pad)
	pad.button_index = JOY_BUTTON_A
	g._input(pad)
	check(g.collection.looks[1] == Book.preset(1), "Pad chooses Big Break from saved Night Market")
	g.wardrobe = preload("res://code/ui/wardrobe.gd").new()
	pad.button_index = JOY_BUTTON_LEFT_STICK
	g._input(pad)
	check(g.wardrobe.seat == 1,"Pad opens own seat")
	pad.button_index = JOY_BUTTON_B
	g._input(pad)
	check(g.wardrobe.seat == -1,"Cancel")
	# The same inputs and seed produce identical outcomes with a mixed outfit.
	var reference = g.Sim.new()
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
