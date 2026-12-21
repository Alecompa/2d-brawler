extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")
var g
var failures = 0


func _initialize():
	run.call_deferred()


func snap(label):
	await process_frame
	g.paused = false
	g._process(0.0)
	await RenderingServer.frame_post_draw
	var frame = root.get_texture().get_image()
	if Capture.save(frame, "presets-" + label) != OK:
		failures += 1
	return frame


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	Capture.manual_frames(g)
	g.muted = true
	g.crt.visible = false
	g.toggle_device(-2)
	g.roster.home.party = true
	g.roster.home.go(g, "lobby")
	var p = g.ui.presets
	p.store.prefix = "user://art-%s-" % OS.get_process_id()
	await snap("lobby")
	p.begin(g)
	await snap("empty")
	g.ui.open("")
	for i in 3:
		g.roster.home.game_type = i
		g.roster.rotation = range(g.sim.TRAINING)
		p.store.save_slot(g, i, ["FUSE FRIDAY", "WILD CARDS", "SUN AND MOON"][i], false)
	g.ui.open("Rules")
	g.ui.index = g.ui.choices(g, "Rules").find("Weapon pool")
	await snap("rule-menu")
	g.ui.act(g, "Weapon pool", 1, -2)
	await snap("pool")
	g.ui.open("")
	p.begin(g)
	p.select_slot(2)
	var screen = await snap("preview")
	check(screen.get_pixel(20, 101).g > 0.75, "Selected slot border")
	check(screen.get_pixel(20, 140).g > 0.75, "Apply selected")
	for i in range(1, p.pages().size()):
		p.page = i
		await snap(p.pages()[i])
	p.select_slot(1)
	p.page = 4
	await snap("cards")
	p.action = 1
	p.activate(g)
	await snap("name")
	p.finish(g)
	screen = await snap("confirm")
	check(screen.get_pixel(88, 102).g > 0.75, "Cancel selected")
	g.toggle_crt()
	await snap("crt")
	print("Preset art ", failures, " failures")
	quit(int(failures > 0))
