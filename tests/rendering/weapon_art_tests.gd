extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")

var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func pixels(image, x, color):
	var count = 0
	for i in range(x - 16, x + 17):
		for j in range(63, 94):
			if image.get_pixel(i, j).to_rgba32() == color.to_rgba32():
				count += 1
	return count


func run():
	var g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://art-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.roster.title = false
	g.devices = [-2, -1]
	g.mode = "play"
	g.camera.dynamic = false
	var sim = g.sim
	sim.combat.preview = true
	sim.start(2, 87, sim.TRAINING)
	g.reset_view()
	sim.loot.clear()
	var combat = sim.Combat
	for p in sim.players:
		p.gun = combat.BOOMERANG if p.id == 0 else combat.LID
		p.ammo = 1
		p.face = 1 - 2 * p.id
	for i in 3:
		var s = sim.combat.projectile(sim, sim.players[0], Vector2.RIGHT * 750.0, 1.0)
		s.gun = combat.LID if i == 2 else combat.BOOMERANG
		s.thrown = true
		s.banks = 1 if i == 1 else 0
		s.pos = Vector2(80 + i * 80, 78) * 4.0
		s.last_pos = s.pos
	var frames = []
	for i in 8:
		g.clock_time = i / 24.0
		g._process(0.0)
		await RenderingServer.frame_post_draw
		var area = Rect2i(g.ART_BORDER, g.ART_BORDER, 320, 180)
		var frame = g.surface.get_texture().get_image().get_region(area)
		Capture.save(frame, "weapon-%d" % i)
		check(pixels(frame, 80, g.GOLD) > 3, "Gold blade on outward pass")
		check(pixels(frame, 160, g.PINK) > 3, "Magenta blade on return")
		check(pixels(frame, 240, g.PALETTE[1]) > 3, "Cyan throwing lid")
		var fingerprint = hash(frame.get_region(Rect2i(74, 72, 13, 13)).get_data())
		check(fingerprint not in frames, "Eight distinct blade angles")
		frames.append(fingerprint)
	g.free()
	print("Weapon art: ", failures, " failures")
	quit(failures)
