extends SceneTree

var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	run.call_deferred()


func run():
	var a = load("res://scenes/arena.tscn").instantiate()
	a.bindings.path = "user://crt-test-%d.cfg" % OS.get_process_id()
	root.add_child(a)
	a.set_physics_process(false)
	a.muted = true
	for i in 3:
		a.bots(1)
	for i in 4:
		if i == 1:
			a.toggle_crt()
		if i == 2:
			a.launch()
			a.sim.next(a.sim.LARGE)
			a.reset_view()
			a.mode = "play"
		if i == 3:
			a.lobby()
			a.toggle_crt()
		a.paused = false
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var im = root.get_texture().get_image()
		check(
			im.get_size() == (root.size if a.crt.visible else Vector2i(320, 180)), "CRT resolution"
		)
		if i == 1:
			var point = Vector2(301, 174)
			check(a.source_point(point).x > 302 and a.source_point(point).y > 174, "curved click")
			check(im.get_pixel(0, 0).r < 0.02, "rounded corner")
			var play = a.ui.pointer[0]
			var x = roundi((play.position.x + 22) * im.get_width() / 320.0)
			var y = roundi(play.get_center().y * im.get_height() / 180.0)
			check(im.get_pixel(x, y).r > 0.5, "play button")
		im.save_png("user://crt-%d.png" % i)
	print("CRT checks: ", failures, " failures")
	quit(failures)
