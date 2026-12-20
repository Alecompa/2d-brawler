extends SceneTree

const Maps = preload("res://assets/maps/arenas.gd")
const STEP = 1.0 / 120
var g


func _initialize():
	run.call_deferred()


func record(id, name):
	var s = g.sim
	var train = id == Maps.TRAIN
	s.start(2, 707, id)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	var a = s.players[0]
	var b = s.players[1]
	a.pos = Vector2(496, 448) if train else Vector2(416, 480)
	b.pos = Vector2(1154, 448) if train else Vector2(864, 260)
	for p in s.players:
		p.last_pos = p.pos
	s.machines.time = 1.25 if train else 0.0
	g.reset_view()
	var hit = false
	var avoided = true
	var rode = false
	var missed = false
	for frame in 100:
		g.paused = false
		for sub in 6:
			var tick = frame * 6 + sub
			var bits = 0
			if train:
				if tick >= 275 and tick < 396:
					bits = s.LEFT
					if tick >= 340:
						bits |= s.DOWN
			elif tick == 252:
				bits = s.DOWN | s.JUMP
			elif tick >= 426:
				bits = s.JUMP
			s.tick([0, bits], STEP)
			hit = hit or a.warp > 0
			avoided = avoided and b.warp <= 0
			rode = rode or (a.ground and a.pos.y == 260)
			missed = missed or (tick > 540 and b.ground and b.pos.y == 620)
			for event in s.events:
				g.effect(event)
			g._process(STEP)
		await RenderingServer.frame_post_draw
		var image = root.get_texture().get_image()
		image.resize(320, 180, Image.INTERPOLATE_NEAREST)
		if image.save_png("res://dist/phase7/%s-%03d.png" % [name, frame]) != OK:
			return false
	print(name, " hit ", hit, " avoided ", avoided, " rode ", rode, " missed ", missed)
	return (hit and avoided) if train else (rode and missed)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://phase7-capture-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.set_process_input(false)
	g.muted = true
	root.size = Vector2i(960, 540)
	await process_frame
	g.roster.title = false
	g.devices = [-2, -1]
	g.camera.dynamic = false
	g.mode = "play"
	seed(707)
	var train = await record(Maps.TRAIN, "train")
	var concert = await record(Maps.CONCERT, "concert")
	g.free()
	quit(0 if train and concert else 1)
