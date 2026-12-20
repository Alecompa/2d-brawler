extends SceneTree
# Staged 25 fps close-ups. The display, poses and weapon are game renderers.
const Clips = preload("res://tools/capture_cats.gd")
const OUT = "res://dist/phase4/reaction-frames"
const CLIPS = {"cat-flinch": 50, "cat-meow": 50, "cat-heft": 40}


class ReactionStage:
	extends Clips.Stage
	var skin = 0

	func prepare(name):
		clip = name
		sim.start(1, 23, 0)
		cat = sim.players[0]
		poses = Poses.new()
		COLORS[0] = {"cat-flinch": PALETTE[3], "cat-meow": PALETTE[1], "cat-heft": PALETTE[2]}[clip]
		skin = {"cat-flinch": 2, "cat-meow": 0, "cat-heft": 6}[clip]
		sky.index = {"cat-flinch": 6, "cat-meow": 4, "cat-heft": 3}[clip]
		sky.position = Vector2(-125, -64)
		sky.queue_redraw()
		if clip == "cat-heft":
			cat.gun = sim.Combat.DOUBLE

	func _draw():
		var t = fmod(clock_time, 1.0)
		var point = Vector2(36, 34)
		box(0, 0, 80, 45, Color(INK, 0.28))
		ledge(8, 34, 64, PINK if clip == "cat-meow" else MINT, true)
		if clip == "cat-flinch":
			var x = 132 - roundi(t * 240)
			var pos = Vector2(x, 17)
			if abs(x - point.x) < 6:
				poses.startle(0, clock_time)
			draw_line(pos + Vector2(6, 0), pos, PINK, 3)
			draw_line(pos + Vector2(6, 0), pos, MILK, 1)
			box(pos.x - 1, pos.y - 1, 3, 3, MILK)
		elif clip == "cat-meow":
			cat.voice = 0.8 - t if t >= 0.2 and t < 0.8 else 0
			if cat.voice > 0:
				plate(point.x + 5, point.y - 23, 21, 9, COLORS[0], INK)
				label("MEOW", point.x + 8, point.y - 21, MILK)
		var face = fighter(cat, point, false, sim.movement)
		accessory(face + Vector2(0, -10), skin, COLORS[0])


func _initialize():
	run.call_deferred()


func run():
	if DisplayServer.get_name() == "headless":
		push_error("A graphics driver is required for reaction clips")
		quit(1)
		return
	var view = SubViewport.new()
	view.size = Vector2i(80, 45)
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var stage = ReactionStage.new()
	view.add_child(stage)
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT)) != OK:
		quit(1)
		return
	for clip in CLIPS:
		stage.prepare(clip)
		for frame in CLIPS[clip]:
			stage.clock_time = frame / 25.0
			stage.queue_redraw()
			stage.sky.traffic.queue_redraw()
			await RenderingServer.frame_post_draw
			var image = view.get_texture().get_image()
			if image.save_png(OUT.path_join("%s-%03d.png" % [clip, frame])) != OK:
				quit(1)
				return
		print("Captured ", clip)
	quit()
