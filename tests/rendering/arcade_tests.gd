extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")
const D = preload("res://tests/fixtures/delivery.gd")
const Ledger = preload("res://code/gameplay/arcade/ledger.gd")
var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func snap(label):
	await process_frame
	g.paused = false
	g._process(0)
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	check(Capture.save(image, "delivery-" + label) == OK, "Save " + label)
	return image


# Compare only the region under test, excluding background motion and the HUD.
func region(image, x, y, w, h):
	var scale = image.get_width() / 320
	return image.get_region(Rect2i(x * scale, y * scale, w * scale, h * scale)).get_data()


func boss(r, stop, samples):
	r.start_stop(g, stop)
	D.settle(g)
	var seen = {}
	for i in 4200:
		if g.mode != "play":
			break
		var b = g.sim.boss
		var key = b.phase + str(b.hits if stop == "roof" else b.broken)
		if b.age == samples.get(key, -1) and not seen.has(key):
			var shot = await snap(stop + "-" + key)
			seen[key] = hash(region(shot, 0, 18, 320, 142))
		var bits = D.roof_keys(g.sim) if stop == "roof" else D.crane_keys(g.sim)
		r.fight(g, bits, D.DT)
	check(g.mode == "result" and r.outcome == 0, stop + " counters")
	check(seen.size() == samples.size(), stop + " warning and counter frames")
	var unique = {}
	for value in seen.values():
		unique[value] = true
	check(unique.size() == samples.size(), stop + " distinct world frames")
	D.settle(g)


func run():
	Ledger.prefix = "user://render-arcade"
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	Capture.manual_frames(g)
	g.muted = true
	g.crt.visible = false
	g.roster.home.start_arcade(g)
	var r = g.arcade
	r.run_seed = D.FREIGHT
	g.step_game(0.62)
	var typing = await snap("typing")
	g.step_game(2.0)
	var intro = await snap("intro")
	check(region(typing, 94, 70, 212, 26) != region(intro, 94, 70, 212, 26), "Typed text")
	r.stamps = 1
	r.show(g, "fork")
	g.step_game(2.0)
	var left = await snap("freight")
	D.key(g, KEY_RIGHT)
	var right = await snap("market")
	check(region(left, 15, 126, 138, 10) != region(right, 15, 126, 138, 10), "Selected kit")
	r.route = "freight"
	r.power = "orbit"
	r.stamps = 4
	g.bindings.impacts = false
	await boss(r, "crane", {"warn0": 40, "open0": 180, "impact1": 5})
	r.upper = "canyon"
	r.stamps = 7
	r.first = 7
	await boss(r, "roof", {"lock0": 85, "open0": 62, "crack1": 105, "sweep2": 80})
	check(r.page == "ending", "Delivery ending")
	g.step_game(5.0)
	await snap("dawn")
	D.key(g, KEY_ENTER)
	g.step_game(2.0)
	await snap("results")
	D.key(g, KEY_ESCAPE)
	await snap("solo-records")
	check(g.roster.home.arcade_card.leaders[0][0].rank == "S", "Solo refreshes the active profile")
	D.key(g, KEY_ENTER)
	D.key(g, KEY_UP)
	D.key(g, KEY_ENTER)
	D.key(g, KEY_RIGHT)
	D.key(g, KEY_ENTER)
	g.step_game(2.0)
	g.crt.visible = true
	await snap("night-intro")
	D.key(g, KEY_TAB)
	D.key(g, KEY_ENTER)
	g.step_game(1.0)
	await snap("records")
	print("Arcade renders: ", failures, " failures")
	quit(failures)
