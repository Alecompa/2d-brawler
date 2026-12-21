extends SceneTree

const D = preload("res://tests/fixtures/delivery.gd")
const Ledger = preload("res://code/gameplay/arcade/ledger.gd")
const Delivery = preload("res://assets/arcade/delivery.gd")
var g
var failures = 0
var pad_id


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func pad(button = JOY_BUTTON_A):
	D.pad(g, button, pad_id)


func click_choice(i):
	D.click(g, g.arcade.ticket.rects(g, g.arcade)[i].get_center())


func finish(winner):
	D.settle(g)
	for p in g.sim.players:
		if p.id != winner:
			g.sim.kill(p)
	g.step_game(D.DT)
	D.settle(g)


func reopen():
	if not g.devices:
		g.toggle_device(-2)
		g.collection.seats[0] = 2
	g.roster.home.start_arcade(g)


# Also run these as separate Godot processes through Play Arcade.command.
func stage(n, night = false):
	if not g.arcade:
		reopen()
	var r = g.arcade
	pad_id = 2 + n
	var final_score = 9750 if night else 10250
	g.connection(pad_id, true)
	if n == 1:
		check(r.page == "intro", "Fresh ticket")
		if night:
			check(r.ledger.unlocked(), "Day record unlocked hard mode")
			pad(g.ui.UP)
			pad()
			pad(g.ui.RIGHT)
			pad()
			pad(g.ui.LEFT)
			pad(g.ui.DOWN)
			check(r.ledger.uniform and r.hard and r.punches == 1, "Choose hard and outfit")
		else:
			check(not r.ledger.unlocked() and not r.ledger.toggle_uniform(), "Locked on first run")
		r.run_seed = D.FREIGHT
		pad()
		check(D.stick(g, pad_id), "Move on initial controller")
		finish(1)
		pad()
		finish(0)
		check(r.page == "fork" and r.score() == 1000 and r.ticks == 14, "No first try bonus")
		pad(g.ui.DOWN)
		pad()
		check(not g.arcade and g.devices == [-2], "Saved fork restores keyboard")
	else:
		check(r.page == "saved" and r.run_seed == D.FREIGHT, "Read ticket")
		if r.page != "saved":
			return
		check(r.hard == night and r.ledger.uniform == night, "Shift and outfit restored")
		check(r.punches == (0 if night else 1) and r.stamps == n - 1 and r.first == n - 2, "Progress preserved")
		if n <= 5:
			check(r.ticks == [14, 27, 53, 66][n - 2], "Active ticks preserved")
		else:
			check(r.ticks > 1100, "Previous boss time preserved")
		pad(g.ui.LEFT)
		pad()
		check(r.drill and r.page == "finale", "Practice with a save")
		pad(g.ui.CANCEL)
		check(r.page == "saved" and r.ledger.checkpoint, "Practice keeps saved ticket")
		pad(g.ui.RIGHT)
		pad()
		check(r.page == "discard", "Confirm before discarding")
		pad(g.ui.CANCEL)
		pad()
		check(r.human == pad_id and r.ledger.checkpoint.is_empty(), "Claim with current pad")
		check(r.page == ["fork", "duel", "fork", "boss", "fork", "rematch", "finale"][n - 2], "Return to correct ticket")
		check(r.score() == 1000 + 1250 * (n - 2), "No double award on resume")
		pad()
		check(D.stick(g, pad_id), "Live stick moves cat after resume")
		if n == 2:
			check(r.stop == "freight", "Seeded route order")
			finish(0)
			pad(g.ui.RIGHT)
			pad()
			check(not g.arcade, "Saved at duel ticket")
		elif n == 3:
			check(g.sim.players[0].gun == g.Sim.Combat.BAT, "Restored bat")
			g.connection(pad_id, false)
			check(g.paused and r.menu(g) == "missing", "Pause on disconnect after resume")
			g.connection(3, true)
			D.pad(g, JOY_BUTTON_START, 3)
			check(g.paused and r.human == 3, "Bind replacement controller safely")
			D.pad(g, JOY_BUTTON_A, 3)
			check(D.stick(g, 3), "Replacement stick moves the cat")
			finish(0)
			finish(0)
			D.pad(g, g.ui.DOWN, 3)
			D.pad(g, g.ui.OKAY, 3)
			check(not g.arcade, "Saved at power fork")
			g.connection(3, false)
		elif n == 4:
			finish(0)
			pad(g.ui.RIGHT)
			pad()
			check(not g.arcade, "Saved before Clamp")
		elif n == 5:
			check(g.sim.crane and g.sim.players[0].gun == r.stops[r.power].reward, "Restored boss kit")
			D.beat_crane(g)
			pad(g.ui.DOWN)
			pad()
			check(not g.arcade, "Saved at Upper City fork")
		elif n in [6, 7]:
			if n == 7:
				check(g.sim.players[0].gun == r.stops[r.upper].reward, "Restored rematch kit")
			finish(0)
			pad(g.ui.RIGHT)
			pad()
			check(not g.arcade, "Saved before rematch or roof")
		else:
			check(g.sim.roof and r.stamps == 7, "Resumed rooftop fight")
			D.beat_roof(g)
			check(r.page == "ending", "Sunrise after resume")
			pad()
			check(r.score() == final_score and r.rank_name() == "B", "Victory bonus once")
			var disk = Ledger.new(r.profile)
			check(not disk.checkpoint and disk.best[r.record_key()].score == final_score, "Record replaces save")
			click_choice(3)
			check(r.page == "report", "Open scorecard")
			pad(g.ui.CANCEL)
			check(r.page == "results" and r.score() == final_score, "Scorecard never awards twice")
			click_choice(2)
	g.connection(pad_id, false)
	print("Ticket stage ", n, " pad ", pad_id, " score ", r.score(), " ticks ", r.ticks)


func finish_upper():
	click_choice(0)
	finish(0)
	click_choice(0)
	finish(0)
	click_choice(0)
	D.beat_roof(g)
	check(g.arcade.page == "ending", "Ending")
	click_choice(0)


func records():
	var b = Ledger.new(2)
	check(b.record("freight", 4750, 1200, 5, "A") and b.new_best, "Points before speed")
	check(b.record("freight", 4750, 1201, 6, "A") and not b.new_best, "Slower tie")
	check(b.record("freight", 4750, 1199, 7, "A") and b.new_best, "Faster tie")
	check(b.record("market", 4000, 1300, 8, "B") and b.new_best, "Separate routes")
	var disk = Ledger.new(2)
	check(disk.best.size() == 4 and disk.best.freight.seed == 7, "Prior records coexist with finale")
	check(b.record("freight/orbit", 7250, 100, 20, "S"), "Keep five-stop records")
	check(Ledger.new(3).best.is_empty(), "Independent profiles")
	var sample = {seed = 42, route = "market", stamps = 2, first = 2, punches = 2, ticks = 35}
	check(Ledger.new(-1).save(sample) and Ledger.new(-1).checkpoint == sample, "Guest session")
	check(not FileAccess.file_exists(Ledger.new(-1).path), "No Guest file")
	Ledger.guest.clear()
	for item in [{"stamps":3}, {"first":0}, {"route":"bad"}, {"seed":-1}, {"ticks":"0"}]:
		check(not Ledger.valid_checkpoint(sample.merged(item, true)), "Reject invalid field")
	check(b.save(sample), "Checkpoint with best records")
	reopen()
	click_choice(0)
	click_choice(0)
	check(g.sim.players[0].gun == Delivery.BOW, "Market kit on resume")
	finish(1)
	finish(0)
	finish(0)
	click_choice(0)
	finish(0)
	click_choice(0)
	D.beat_crane(g)
	finish_upper()
	check(g.arcade.score() == 11000 and g.arcade.rank_name() == "A", "One lost exchange")
	click_choice(2)


func failure_paths():
	var book = Ledger.new(2)
	var file = ConfigFile.new()
	file.set_value("arcade", "data", {version = 999})
	check(file.save(book.path) == OK, "Write incompatible fixture")
	var old = FileAccess.get_file_as_bytes(book.path)
	reopen()
	check(g.arcade.page == "stale", "Stale file offers new run")
	click_choice(0)
	check(FileAccess.get_file_as_bytes(book.path) == old, "Original unchanged")
	click_choice(0)
	finish(0)
	var r = g.arcade
	r.ledger.path = "user://no-such-directory/arcade.cfg"
	click_choice(2)
	check(g.arcade == r and r.page == "fork" and r.error != "", "Failed save keeps ticket")
	r.ledger.path = book.path
	click_choice(2)
	check(FileAccess.get_file_as_bytes(book.path + ".old") == old, "Incompatible file preserved")
	reopen()
	click_choice(1)
	click_choice(1)
	check(g.arcade.page == "intro" and not Ledger.new(2).checkpoint, "Discard only on confirmation")
	D.key(g, KEY_ESCAPE)


func checkpoint_routes():
	var keys = {}
	for route in Delivery.STOPS.yard.exits:
		for power in Delivery.STOPS.train.exits:
			var old = {seed = 42, route = route, power = power, stamps = 4,
				first = 4, punches = 2, ticks = 35, zip_loss = false}
			check(Ledger.valid_checkpoint(old), "Existing Skyhook ticket")
			for upper in Delivery.STOPS.crane.exits:
				var c = old.merged({upper = upper, stamps = 7, first = 7}, true)
				check(Ledger.valid_checkpoint(c), "Finale checkpoint")
				keys[route + "/" + power + "/" + upper] = {seed = 42, rank = "S", score = 11000, ticks = 2000}
				check(not Ledger.valid_checkpoint(c.merged({upper = ""}, true)), "Missing Upper City branch")
	check(keys.size() == 8 and Ledger.valid_records(keys), "Eight independent records")


func dialogue_and_draw():
	reopen()
	var r = g.arcade
	var taps = 0
	for i in 300:
		var before = r.age
		g.step_game(D.DT)
		if r.ticket.Art.type_tick(r, before):
			taps += 1
			check(r.age >= 0.28 and r.age < 1.8, "Clicks stay inside speech")
	check(taps >= 12 and taps <= 24 and g.mixer.channel("ui_type") == "Menus", "Typing cadence")
	r.settings.instant = true
	r.age = 0.32
	check(not r.ticket.Art.type_tick(r, 0.28), "Instant text is silent")
	click_choice(0)
	finish(-1)
	check(r.score() == 0 and r.punches == 2, "Free draw")


func run():
	Ledger.prefix = "user://test-arcade-ticket"
	g = load("res://scenes/arena.tscn").instantiate()
	g.muted = true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.crt.visible = false
	var part = OS.get_environment("FUSE_ARCADE_STAGE").to_int()
	if part in range(1, 9):
		stage(part, OS.get_environment("FUSE_NIGHT") == "1")
	else:
		for night in [false, true]:
			for n in range(1, 9):
				stage(n, night)
		records()
		failure_paths()
		checkpoint_routes()
		dialogue_and_draw()
	print("Arcade ticket: ", failures, " failures")
	quit(failures)
