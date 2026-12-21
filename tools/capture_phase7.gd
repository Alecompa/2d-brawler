extends SceneTree

const Maps = preload("res://assets/maps/arenas.gd")
const STEP = 1.0 / 120
var g


func _initialize():
	run.call_deferred()


const Tour = preload("res://tools/phase7_match.gd")
const CLIPS = {
	Maps.TRAIN: preload("res://tools/train_clip.gd"),
	Maps.CONCERT: preload("res://tools/concert_clip.gd"),
	Maps.FLOOD: preload("res://tools/flood_clip.gd"),
	Maps.ERUPTION: preload("res://tools/eruption_clip.gd"),
	Maps.DARK: preload("res://tools/dark_clip.gd"),
}
const STARTS = {
	Maps.SKYHOOK: [Vector2(364, 392), Vector2(1040, 392)],
	Maps.HARBOUR: [Vector2(640, 540), Vector2(200, 424)],
	Maps.STORM: [Vector2(460, 448), Vector2(810, 448)],
	Maps.RAIN: [Vector2(240, 506), Vector2(240, 622)],
	Maps.SNOW: [Vector2(640, 484), Vector2(380, 344)]
}


func record(id, name, original = false):
	var s = g.sim
	s.practice = false
	s.party.fixed_rounds = true
	s.tune.Wins = 10
	s.start(2, 707, id)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	var clip = CLIPS.get(id)
	if clip:
		clip.setup(s)
	elif not original:
		for p in s.players:
			p.pos = STARTS[id][p.id]
			p.last_pos = p.pos
	seed(707)
	g.clock_time = 0
	g.camera.dynamic = id == Maps.TRAIN
	g.reset_view()
	var frames = 180 if id == Maps.DARK else 120
	for frame in (1 if original else frames):
		g.paused = false
		for sub in 6:
			var tick = frame * 6 + sub
			var inputs = [0, 0]
			if clip:
				inputs = clip.controls(s, tick)
			elif id == Maps.STORM and tick >= 328 and tick <= 393:
				inputs[1] = s.JUMP
			elif id == Maps.RAIN:
				var leg = tick % 360
				var direction = s.RIGHT if tick < 360 else s.LEFT
				inputs = [direction if leg < 268 else 0, direction if leg < 205 else 0]
			if not s.done:
				s.tick(inputs, STEP)
				for event in s.events:
					g.effect(event)
			else:
				s.finish_frame(STEP)
			g._process(STEP)
		await RenderingServer.frame_post_draw
		var image = root.get_texture().get_image()
		image.resize(480 if id == Maps.TRAIN else 320, 270 if id == Maps.TRAIN else 180, Image.INTERPOLATE_NEAREST)
		var filename = name + "-original.png" if original else "%s-%03d.png" % [name, frame]
		if image.save_png("res://dist/phase7/" + filename) != OK:
			return false
	print("Captured ", name, " / ", id)
	return not clip or clip.passed(s)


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
	var failed = 0
	for name in Tour.ARENAS:
		if "--pair" in OS.get_cmdline_user_args() and name not in ["train", "concert"]:
			continue
		var id = Tour.ARENAS[name]
		if Maps.ORIGINAL.has(id) and not await record(Maps.ORIGINAL[id], name, true):
			failed += 1
		if not await record(id, name):
			push_error("Unexpected clip outcome " + name)
			failed += 1
	g.free()
	quit(failed)
