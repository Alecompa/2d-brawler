extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")


# A one-art-pixel stripe below a stationary camera center should move
# monotonically when the fighters close in, then separate.
func _initialize():
	run.call_deferred()


func run():
	var a = load("res://scenes/arena.tscn").instantiate()
	a.bindings.path = "user://zoom-%d.cfg" % OS.get_process_id()
	root.add_child(a)
	a.roster.title = false
	a.toggle_device(-2)
	a.toggle_device(-1)
	a.set_physics_process(false)
	a.set_process(false)
	a.sim.next(0)
	a.mode = "play"
	a.update_display()
	var marker = ColorRect.new()
	marker.color = Color.BLACK
	marker.position = Vector2(145, 112)
	marker.size = Vector2(30, 20)
	a.world.add_child(marker)
	var stripe = ColorRect.new()
	stripe.position = Vector2(0, 9)
	stripe.color = Color.WHITE
	stripe.size = Vector2(30, 1)
	marker.add_child(stripe)
	var passed = true
	for factor in [4, 3, 2]:
		root.size = Vector2i(320, 180) * factor
		a.camera.fresh = true
		a.camera.tuning["Max zoom %"] = 150 if factor == 3 else 125
		await process_frame
		await process_frame
		var ok = await sweep(a)
		if not ok:
			passed = false
	quit(0 if passed else 1)


func sweep(a):
	var reversals = 0
	var worst = 0.0
	var max_error = 0.0
	var last = -1.0
	var scale_factor = root.get_final_transform().get_scale().x
	for i in 160:
		var spread = 490 if i == 0 or i >= 90 else 200
		for p in a.sim.players:
			p.pos = Vector2(640 + spread * (2 * p.id - 1), 394)
			p.last_pos = p.pos
		a.paused = false
		a.update_view(1.0 / 60)
		a.queue_redraw()
		await RenderingServer.frame_post_draw
		# Focus may change after update_view. Redraw that same camera sample
		# without the pause overlay before reading brightness from the stripe.
		if a.paused:
			a.paused = false
			a.queue_redraw()
			await RenderingServer.frame_post_draw
		var im = root.get_texture().get_image()
		if i in [0, 45, 89, 120, 159]:
			Capture.save(im, "zoom-%dx-%d" % [scale_factor, i])
		if i == 89 and a.camera.zoom <= 1.1:
			return false
		var expected = im.get_height() * 0.5 + 31.5 * a.camera.zoom * scale_factor
		var total = 0.0
		var moment = 0.0
		for y in range(roundi(expected) - 7, roundi(expected) + 8):
			var weight = im.get_pixel(im.get_width() >> 1, y).r
			total += weight
			moment += weight * (y + 0.5)
		if total < 1:
			push_error("Marker missing")
			return false
		var center = moment / total
		if last >= 0 and (center - last) * (1 if i < 90 else -1) < -0.025:
			reversals += 1
		worst = maxf(worst, absf(total - scale_factor * a.camera.zoom))
		max_error = maxf(max_error, absf(center - expected))
		last = center
	print(
		scale_factor,
		"x reversed frames: ",
		reversals,
		"  peak width error: ",
		worst,
		"  peak position error: ",
		max_error
	)
	return reversals == 0 and worst < 0.04 and max_error < 0.09 and a.camera.zoom == 1.0
