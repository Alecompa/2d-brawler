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


func pad(button = JOY_BUTTON_A):
	D.pad(g, button, PAD)


func tick(bits = 0):
	g.arcade.fight(g, bits, D.DT)


func wait_phase(name):
	for i in 800:
		if g.mode != "play" or g.sim.crane.phase == name:
			break
		tick()
	check(g.mode == "play" and g.sim.crane.phase == name, "Reach " + name)


func boss_ticket(route, power):
	var r = g.arcade
	r.new_run(g)
	r.run_seed = D.FREIGHT
	r.route = route
	r.power = power
	r.stamps = 4
	r.first = 4
	r.stop = power
	r.ticks = 321
	r.show(g, "boss")


func paths():
	var r = g.arcade
	for route in ["freight", "market"]:
		for power in ["orbit", "storm"]:
			boss_ticket(route, power)
			pad()
			D.settle(g)
			var b = g.sim.crane
			var ride = false
			var locks = 0
			var hits = []
			for i in 1650:
				if g.mode != "play":
					break
				tick(D.crane_keys(g.sim))
				if b.phase == "warn" and b.age == 0:
					locks += 1
					check(b.duration >= 100, "Time to evade")
				if b.phase == "open":
					check(g.sim.floors.size() == 3, "Both arms exist throughout window")
					var p = g.sim.players[0]
					ride = ride or (p.ground and p.pos.y == b.y and b.y < b.LOW)
				for event in g.sim.events:
					if event[0] == "crane_snap":
						hits.append(b.counter)
			check(locks == 3 and ride, "Single then double slam with ride")
			check(hits == ["Arm ride", "Up shot"], "One latch per opening")
			D.settle(g)
			check(r.page == "fork" and r.score() == 6250, "Five stamps")
			check(not r.ledger.new_best, "Records wait for the roof")


func retry_and_refill():
	boss_ticket("market", "storm")
	var r = g.arcade
	pad()
	D.settle(g)
	var s = g.sim
	var b = s.crane
	wait_phase("warn")
	var x = b.x
	pad(JOY_BUTTON_START)
	for i in 170:
		g.step_game(D.DT)
	check(b.age == 0 and b.x == x, "Warning paused")
	pad()
	wait_phase("drop")
	check(b.x == x, "Lock never tracks during warning")
	for i in 21:
		tick()
	check(g.mode == "result" and s.cause == "Caught under the claw", "Telegraphed loss")
	D.settle(g)
	check(r.page == "retry", "Retry after slam")
	pad()
	check(r.punches == 1 and r.stamps == 4 and r.ticks > 321, "Keep prior progress")
	check(s.crane != b and s.crane.broken == 0 and s.players[0].ammo == 2, "Fresh boss and kit")
	check(D.stick(g, PAD), "Controller after boss retry")
	b = s.crane
	var p = s.players[0]
	for i in 90:
		tick(s.FIRE)
	check(not p.ammo, "Scatter exhausted")
	for i in 120:
		if p.pos.x < 85:
			break
		tick(s.LEFT)
	for i in 12:
		tick()
	check(absf(p.pos.x - b.LEFT_DEPOT) < 70, "Reach left refill on foot")
	tick(s.GRAB)
	check(p.gun == 0 and p.ammo == s.LOAD[0], "Ordinary grab from empty")
	for i in 160:
		tick()
	check(p.alive and s.loot[0].wait <= 0, "Safe while depot restocks")
	pad(JOY_BUTTON_START)
	pad(g.ui.RIGHT)
	pad()
	check(r.punches == 0 and s.crane.phase == "track" and p != s.players[0], "Paid restart")
	D.settle(g)
	for i in 400:
		if g.mode != "play":
			break
		tick()
	D.settle(g)
	check(r.page == "results" and r.stamps == 4 and r.score() == 5000, "Final loss")
	check(not r.ledger.new_best, "Loss sets no record")


func retry_after_break():
	boss_ticket("freight", "orbit")
	pad()
	D.settle(g)
	var r = g.arcade
	var b = g.sim.crane
	# Ride the first arm, then deliberately stand still on the follow-up alarm.
	for i in 1500:
		if g.mode != "play":
			break
		tick(0 if b.second else D.crane_keys(g.sim))
	check(b.broken == 1 and b.second and not g.sim.players[0].alive, "Lost on second slam")
	D.settle(g)
	check(r.page == "retry", "Retry offered after a partial clear")
	pad()
	check(g.sim.crane.broken == 0 and not g.sim.crane.second, "Reset both latches and combo")
	check(D.stick(g, PAD), "Controller moves after losing the second latch")
	D.beat_crane(g)
	check(r.page == "fork" and r.stamps == 5 and r.score() == 6000, "Win after boss retry")


func evade():
	# Sample the deck, including both end stops, without audio or impact effects.
	var r = g.arcade
	for start in [16, 72, 268, 480, 640, 800, 1012, 1208, 1264]:
		boss_ticket("freight", "orbit")
		pad()
		D.settle(g)
		var b = g.sim.crane
		var p = g.sim.players[0]
		p.pos.x = start
		wait_phase("warn")
		var x = b.x
		for i in 90:
			tick()
		# When the magnet stops short of an end depot, staying put is safe.
		var escape = g.Sim.RIGHT if start < 640 else g.Sim.LEFT
		if absf(x - start) > b.HALF:
			escape = 0
		for i in 55:
			tick(escape)
		check(b.x == x, "Silhouette stays fixed")
		wait_phase("open")
		check(p.alive, "Escape from %d" % start)
		wait_phase("track")
		check(not b.broken and g.sim.floors.size() == 1, "Missed window retracts")


func drill():
	var r = g.arcade
	r.new_run(g)
	var records = r.ledger.best.duplicate(true)
	pad(g.ui.LEFT)
	pad(g.ui.LEFT)
	pad()
	check(r.drill and r.page == "boss", "Practice entrance")
	pad()
	D.beat_crane(g)
	check(r.page == "drill_end" and r.outcome == 0 and r.ledger.best == records, "Unranked win")
	pad()
	check(D.stick(g, PAD), "Practice replay movement")
	pad(JOY_BUTTON_START)
	pad(g.ui.DOWN)
	pad(g.ui.RIGHT)
	pad()
	pad(g.ui.RIGHT)
	pad()
	check(not g.arcade and g.devices == [-2], "Restore couch after boss exit")


func run():
	Ledger.prefix = "user://test-clamp"
	g = load("res://scenes/arena.tscn").instantiate()
	g.muted = true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.bindings.impacts = false
	g.connection(PAD, true)
	if not g.arcade:
		g.roster.home.start_arcade(g)
	paths()
	retry_and_refill()
	retry_after_break()
	evade()
	drill()
	print("Crane: ", failures, " failures")
	quit(failures)
