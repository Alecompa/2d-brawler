extends SceneTree
# Render at the native art scale. This stage supplies controlled inputs to the
# same fighter, ledge, accessory and skyline renderers used in live rounds.
const CLIPS = {"cat-panic": 48, "cat-fall": 40, "cat-nap": 48, "cat-win": 48}
const FRAMES = "res://dist/phase4/cat-frames"


class Stage:
	extends "res://code/rendering/art.gd"
	var sim = preload("res://code/gameplay/match.gd").new()
	var sky = preload("res://code/rendering/skyline.gd").new()
	var clip
	var cat

	func prepare(name):
		clip = name
		sim.start(1, 23, 0)
		cat = sim.players[0]
		poses = Poses.new()
		COLORS[0] = {
			"cat-panic": GOLD, "cat-fall": PALETTE[0], "cat-nap": MINT, "cat-win": PALETTE[3]
		}[clip]
		sky.index = {"cat-panic": 1, "cat-fall": 2, "cat-nap": 7, "cat-win": 0}[clip]
		sky.position = {
			"cat-panic": Vector2(-123, -70),
			"cat-fall": Vector2(-118, -84),
			"cat-nap": Vector2(-108, -46),
			"cat-win": Vector2(-142, -60)
		}[clip]
		sky.queue_redraw()
		if clip == "cat-nap":
			for i in 16:
				poses.update(cat, i * 0.25, false, false)
		if clip == "cat-fall":
			cat.ground = false
			cat.v.y = 910

	func _ready():
		sky.show_behind_parent = true
		add_child(sky)

	func _draw():
		var t = clock_time
		var point = Vector2(40, 34)
		var panic = clip == "cat-panic"
		var win = clip == "cat-win" and t >= 0.2
		box(0, 0, 80, 45, Color(INK, 0.28))
		if clip == "cat-fall":
			point.y = 32 + roundi(sin(PI * t))
			for i in 14:
				var off = posmod(i * 19 + roundi(90 * t), 60)
				var x = 4 + posmod(i * 37, 72)
				if abs(x - point.x) > 14:
					box(x, 50 - off, 1, i % 5 + 2, Color(MINT, 0.5))
		else:
			ledge(8, 34, 64, PINK if panic else MINT, true)
		if panic:
			point.x = 33
			var x = 85 - mini(30, roundi(t * 50))
			if t > 1.65:
				x = 55 + roundi((t - 1.65) * 55)
			weapon(Vector2(x, 29), 2)
			if fmod(t, 0.2) < 0.08:
				box(x - 1, 22, 3, 3, MILK)
				box(x - 2, 23, 5, 1, GOLD)
			panic = (x - point.x) * 4 < 150
		var face = fighter(cat, point, false, sim.movement, panic, win)
		if not win:
			var skin = {"cat-panic": 0, "cat-fall": 2, "cat-nap": 4, "cat-win": 6}[clip]
			accessory(face + Vector2(0, -10), skin, COLORS[0])


func _initialize():
	run.call_deferred()


func run():
	if DisplayServer.get_name() == "headless":
		push_error("A graphics driver is required for cat clips")
		quit(1)
		return
	var view = SubViewport.new()
	view.size = Vector2i(80, 45)
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var stage = Stage.new()
	view.add_child(stage)
	for clip in CLIPS:
		var folder = FRAMES.path_join(clip)
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) != OK:
			quit(1)
			return
		stage.prepare(clip)
		for frame in CLIPS[clip]:
			stage.clock_time = frame / 20.0 + (4 if clip == "cat-nap" else 0)
			stage.queue_redraw()
			stage.sky.traffic.queue_redraw()
			await RenderingServer.frame_post_draw
			var image = view.get_texture().get_image()
			if image.save_png(folder.path_join("%03d.png" % frame)) != OK:
				quit(1)
				return
		print("Captured ", clip)
	quit()
