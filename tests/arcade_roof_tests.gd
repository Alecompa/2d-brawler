extends SceneTree

const D = preload("res://tests/fixtures/delivery.gd")
const Ledger = preload("res://code/gameplay/arcade/ledger.gd")
const PAD = 6
var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func pad(button = JOY_BUTTON_A, id = PAD):
	D.pad(g, button, id)


func enter_roof():
	var r = g.arcade
	r.new_run(g)
	r.route = "market"
	r.power = "storm"
	r.upper = "concert"
	r.stamps = 7
	r.first = 7
	r.stop = "rematch"
	r.ticks = 1303
	r.show(g, "finale")
	pad()
	D.settle(g)


func tick(bits = 0):
	g.arcade.fight(g, bits, D.DT)


func until(phase, hits):
	for i in 4200:
		var b = g.sim.roof
		if b.phase == phase and b.hits == hits:
			return
		if g.mode != "play":
			break
		tick(D.roof_keys(g.sim))
	check(false, "Reach " + phase + str(hits))


func lose():
	for i in 600:
		if g.mode != "play":
			break
		tick()
	check(g.mode == "result" and not g.sim.players[0].alive, "Lost on roof")
	D.settle(g)


func retries():
	enter_roof()
	var r = g.arcade
	var b = g.sim.roof
	until("lock", 0)
	pad(JOY_BUTTON_START)
	for i in 200:
		g.step_game(D.DT)
	check(b.age == 0 and b.target == 408, "Lock paused")
	pad()
	lose()
	check(g.sim.cause == "Caught by the press" and r.page == "retry", "Paw loss")
	pad()
	check(D.stick(g, PAD) and r.punches == 1, "Move on retry")
	until("charge", 1)
	check(g.sim.machines.surfaces.size() == 3, "One wing fell")
	# A tapped jump comes down early. A held jump in the clean route clears it.
	tick(g.Sim.JUMP)
	lose()
	check(g.sim.cause == "Caught in the eye beam" and r.page == "retry", "Beam loss")
	pad()
	check(D.stick(g, PAD) and r.punches == 0, "Move on last retry")
	b = g.sim.roof
	check(b.hits == 0 and b.fallen == 0 and g.sim.machines.surfaces.size() == 4, "Reset roof")
	until("charge", 2)
	check(g.sim.machines.surfaces.size() == 2, "Two surfaces left")
	g.connection(PAD, false)
	check(g.paused and r.menu(g) == "missing", "Pause on disconnect")
	g.connection(7, true)
	pad(JOY_BUTTON_START, 7)
	pad(JOY_BUTTON_A, 7)
	check(D.stick(g, 7), "Replacement stick during combo")
	D.beat_roof(g)
	check(r.page == "ending" and r.score() == 9750 and r.stamps == 8, "Last retry delivery")
	check(r.ledger.best[r.record_key()].score == 9750, "Only record a win")
	pad(g.ui.CANCEL, 7)
	check(r.page == "results", "Skip to results")
	g.connection(PAD, true)


func gaps():
	for side in [1, 2]:
		enter_roof()
		var s = g.sim
		var b = s.roof
		until("crack", side)
		var p = s.players[0]
		var direction = s.LEFT if side == 1 else s.RIGHT
		# Walk onto the marked wing before it detaches.
		for i in b.duration:
			tick(direction if p.ground and p.pos.y == b.FLOOR_Y else direction | s.DOWN | s.JUMP)
		check(b.phase == "fall" and b.fallen == side, "Timed break")
		lose()
		check(s.cause == "Fell from the roof", "Missing wing has no collision")
	enter_roof()
	until("lock", 2)
	pad(JOY_BUTTON_START)
	pad(g.ui.RIGHT)
	pad()
	check(D.stick(g, PAD), "Move on paid restart")
	check(g.arcade.punches == 1 and g.sim.roof.hits == 0 and g.arcade.stamps == 7, "Paid reset")
	g.arcade.punches = 0
	lose()
	check(g.arcade.page == "results" and g.arcade.stamps == 7, "Last punch loss")


func refill():
	for side in [0, 1]:
		enter_roof()
		until("open", 2)
		var s = g.sim
		var p = s.players[0]
		p.ammo = 0
		var target = s.loot[side].pos.x
		for i in 200:
			var bits = 0
			if i == 0:
				bits = s.DOWN | s.JUMP
			if absf(p.pos.x - target) > 25:
				bits |= s.LEFT if p.pos.x > target else s.RIGHT
			tick(bits)
			if p.pos.y == s.roof.FLOOR_Y and absf(p.pos.x-target) < 32:
				break
		tick(s.GRAB)
		check(p.ammo == s.LOAD[0] and p.alive, "Refill on surviving deck")
		for i in 125:
			tick()
		check(s.loot[side].wait <= 0, "Refill returns after one second")


func missed_window():
	enter_roof()
	var b = g.sim.roof
	until("open", 0)
	for i in b.duration:
		tick()
	check(b.phase == "watch" and not b.hits and not b.fallen, "Missed shot repeats the lesson")
	var book = g.arcade.ledger
	var path = book.path
	book.path = "user://no-such-directory/roof.cfg"
	D.beat_roof(g)
	pad()
	check(g.arcade.page == "results" and g.arcade.error != "", "Record failure visible after ending")
	book.path = path


func practice():
	var r = g.arcade
	r.new_run(g)
	var records = r.ledger.best.duplicate(true)
	pad(g.ui.LEFT)
	pad()
	check(r.drill and r.page == "finale", "Roof lab")
	pad()
	D.beat_roof(g)
	check(r.page == "ending" and r.ledger.best == records, "Practice cannot alter best")
	pad()
	check(r.page == "drill_end", "Practice ending")
	pad()
	check(g.arcade.stop == "roof" and D.stick(g, PAD), "Replay roof with stick")
	pad(JOY_BUTTON_START)
	pad(g.ui.DOWN)
	pad(g.ui.RIGHT)
	pad()
	pad(g.ui.RIGHT)
	pad()
	check(not g.arcade and g.devices == [-2], "Restore couch after lab")


func run():
	Ledger.prefix = "user://test-roof"
	g = load("res://scenes/arena.tscn").instantiate()
	g.muted = true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.bindings.impacts = false
	g.connection(PAD, true)
	if not g.arcade:
		g.roster.home.start_arcade(g)
	retries()
	gaps()
	refill()
	missed_window()
	practice()
	print("Roof: ", failures, " failures")
	quit(failures)
