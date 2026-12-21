extends SceneTree

const Wire = preload("res://code/network/snapshot.gd")
var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func key(code):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = code
	g._input(e)


func button(code, id):
	var e = InputEventJoypadButton.new()
	e.device = id
	e.pressed = true
	e.button_index = code
	g._input(e)


func click(x, y):
	var e = InputEventMouseButton.new()
	e.position = Vector2(x, y)
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	g._input(e)


func scene(prefix):
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.toggle_device(-2)
	g.roster.rotation = [7]
	g.roster.home.party = true
	g.roster.home.go(g, "lobby")
	g.ui.presets.store.prefix = prefix


func run():
	var prefix = "user://test-party-%s-" % OS.get_process_id()
	scene(prefix)
	var p = g.ui.presets
	var s = g.sim
	g.roster.home.game_type = 2
	g.roster.rotation = [8, 2, 0]
	s.tune.Wins = 7
	s.party.fixed_rounds = true
	s.party.rules["Ghost cats"] = false
	g.roster.lineup.friendly = true
	g.roster.lineup.cycle(1)
	s.starter = s.Combat.BLADE
	g.ui.open("Rules")
	g.ui.index = g.ui.choices(g, "Rules").find("Weapon pool")
	key(KEY_ENTER)
	key(KEY_DOWN)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(not s.combat.enabled("Katana") and s.starter == -1, "Pool removes disabled kit")
	key(KEY_ESCAPE)
	check(g.ui.page == "Rules" and g.ui.choices(g, "Rules")[g.ui.index] == "Weapon pool", "Pool back")
	key(KEY_ESCAPE)
	s.starter = s.Combat.BUBBLE
	key(KEY_P)
	check(g.ui.page == "Presets" and p.action == 1, "Open on empty slot")
	key(KEY_ENTER)
	for code in [KEY_S, KEY_U, KEY_N, KEY_SPACE, KEY_2, KEY_ENTER]:
		key(code)
	var saved = p.slots[0]
	check(saved and saved.name == "SUN 2" and p.action == 0, "Keyboard name")
	if not saved:
		quit(1)
		return
	var raw = JSON.parse_string(FileAccess.get_file_as_string(p.store.path(0)))
	var fields = ["version","mode","name","arenas","target","fixed","rules","friendly","sides","expanded","starter","weapons"]
	check(raw.size() == fields.size() and raw.has_all(fields) and raw.rules.size() == 4, "Only host fields saved")
	check(not p.store.save_slot(g, 0, "NO", false), "Occupied slots protected")
	check("SUN 2" not in str(Wire.pack(g, 0, 0, [])), "Name stays off wire")
	key(KEY_RIGHT)
	key(KEY_ENTER)
	key(KEY_X)
	key(KEY_ENTER)
	check(p.state == p.CONFIRM and not p.replace, "Explicit overwrite defaults to cancel")
	key(KEY_ENTER)
	check(p.store.read_slot(g, 0).name == "SUN 2", "Cancel keeps disk file")
	key(KEY_ESCAPE)
	g.free()
	scene(prefix)
	p = g.ui.presets
	s = g.sim
	g.toggle_device(-1)
	g.net.address = "192.0.2.123"
	s.party.skins[0] = 5
	s.party.variant = s.party.Variant.CHAOS
	s.combat.toggle("Slow")
	var looks = g.collection.looks.duplicate(true)
	var bindings = g.bindings.maps.duplicate(true)
	click(232, 10)
	check(p.slots[0].name == "SUN 2" and p.action == 0, "Fresh lobby reads disk by pointer")
	click(298, 31)
	check(p.page == 1 and g.roster.hot(g) and g.roster.rotation.is_empty(), "Preview has no side effects")
	key(KEY_ESCAPE)
	check(not g.roster.lineup.friendly and s.combat.enabled("Katana"), "Cancel preview")
	button(JOY_BUTTON_RIGHT_STICK, 8)
	button(JOY_BUTTON_RIGHT_SHOULDER, 8)
	check(p.page == 1, "Pad preview")
	button(JOY_BUTTON_A, 8)
	check(g.roster.teams(g) and g.roster.lineup.sides == [0,0,1,1] and g.roster.lineup.friendly, "Positional teams")
	check(g.roster.rotation == [8,2,0] and s.tune.Wins == 7 and s.party.fixed_rounds, "Order and victory")
	check(not s.party.rules["Ghost cats"] and not s.combat.enabled("Katana") and s.starter == 17, "Restored rules")
	check(not s.combat.enabled("Slow") and s.party.variant == s.party.Variant.CHAOS, "Unrelated rules untouched")
	check(g.devices == [-2,-1] and s.party.skins[0] == 5 and g.collection.looks == looks, "Same local seats and looks")
	check(g.bindings.maps == bindings and g.net.address == "192.0.2.123", "Bindings and address unchanged")
	key(KEY_SPACE)
	check(s.teams.active and s.map == 8 and g.devices.count(g.BOT) == 2, "Two humans launch with two bots")
	s.next()
	check(s.map == 2, "Rotation advances in saved order")
	g.lobby()
	key(KEY_P)
	var motion = InputEventJoypadMotion.new()
	motion.axis = JOY_AXIS_LEFT_Y
	motion.axis_value = 1.0
	g._input(motion)
	check(p.slot == 1, "Stick selects next slot")
	button(JOY_BUTTON_A, 8)
	button(JOY_BUTTON_DPAD_RIGHT, 8)
	button(JOY_BUTTON_A, 8)
	button(JOY_BUTTON_START, 8)
	check(p.slots[1].name == "B", "Pad naming and save")
	click(50, 36)
	click(159, 147)
	click(35, 75)
	click(281, 140)
	click(189, 110)
	check(p.slots[0].name == "A" and p.slots[1].name == "B", "Explicit pointer replacement, independent slots")
	key(KEY_ESCAPE)
	invalid(p, saved)
	g.roster.home.game_type = 1
	s.combat.preview = false
	s.party.pool = []
	check(p.store.save_slot(g, 2, "NO CARDS", true), "Save Classic only")
	var pick = p.store.read_slot(g, 2)
	check(pick.cards.is_empty() and not pick.expanded and pick.starter == -1, "Deliberate empty pool and missing kit")
	pick.classic_only = false
	pick.cards = [999, -5]
	check(p.Store.resolve(g, pick).cards == range(1,7), "Missing cards use default pool")
	s.party.pool = [5,1,4]
	p.store.save_slot(g, 2, "DEAL", true)
	g.roster.home.game_type = 0
	s.party.pool = []
	p.Store.apply(g, p.store.read_slot(g, 2))
	check(g.roster.picking(g) and s.party.pool == [5,1,4], "Ordered cards")
	g.roster.home.game_type = 0
	p.store.save_slot(g, 2, "FUSE", true)
	var hot = p.store.read_slot(g, 2)
	check(not hot.has("weapons") and not hot.has("cards") and not hot.has("sides"), "Chase saves only active rules")
	g.roster.home.game_type = 2
	s.starter = 3
	p.Store.apply(g, hot)
	check(g.roster.hot(g) and s.starter == 3, "Potato does not replace kit")
	g.roster.home.leave_cards(g)
	check(g.roster.rotation == [7] and not p.allowed(g), "Versus rotation restored")
	g.roster.home.back(g)
	check(s.combat.preview and s.starter == -1 and s.combat.available(6), "Versus kit and pool restored")
	check(s.party.pool == range(1,7) and not s.party.fixed_rounds and s.tune.Wins == 5, "Versus rules restored")
	print("Save a Party ", failures, " failures")
	quit(int(failures > 0))


func invalid(p, original):
	var bad = original.duplicate(true)
	bad.arenas = [12, 21, -1, 12, 0.1, null, "4", 3]
	bad.weapons = [99, -1]
	var fixed = p.Store.resolve(g, bad)
	check(fixed.arenas == [12,3] and fixed.weapons == range(18), "Missing IDs, duplicates and weapon fallback")
	bad.arenas = [999]
	bad.weapons = [5,7]
	check(p.Store.resolve(g, bad).arenas == [] and bad.weapons == [0,1,2,3,5,7] and bad.starter == -1, "Shuffle and core weapons")
	for pair in [["version",2],["name",true],["mode","future"],["rules",{}],["fixed",1],["target",2.5],
			["sides",[0,0,0,1]],["weapons",null],["arenas","123"]]:
		bad = original.duplicate(true)
		bad[pair[0]] = pair[1]
		check(p.Store.resolve(g, bad).is_empty(), "Invalid " + pair[0])
	var file = FileAccess.open(p.store.path(2), FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	key(KEY_P)
	key(KEY_UP)
	check(p.slots[2] == {} and p.action == 1, "Corrupt occupied slot")
	key(KEY_ENTER)
	key(KEY_ENTER)
	check(p.state == p.CONFIRM, "Corrupt file also requires overwrite")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	check(FileAccess.get_file_as_string(p.store.path(2)) == "broken", "Cancel preserved corrupt file")
