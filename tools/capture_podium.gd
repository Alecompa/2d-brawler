extends SceneTree

const OUT = "res://dist/phase4/reaction-frames"


class FinishStage:
	extends "res://tools/capture_cats.gd".Stage
	var podium = preload("res://code/ui/podium.gd").new()

	func _draw():
		box(0, 0, 160, 90, Color(INK, 0.62))
		for i in 32:
			box((i * 43) % 160, (i * 11 + floori(clock_time * 28.125)) % 90, 2, 3, PALETTE[i % 7])
		var marks = [GOLD, MILK, PALETTE[5], DIM]
		for i in 4:
			var x = [60, 20, 100, 140][i]
			var y = 63 + i * 4
			plate(x - 19, y, 38, 32, marks[i], NAVY)
			label(str(i + 1), x, y + 4, marks[i], 2, true)
			podium.dancer(self, i, x, y, i)


func _initialize():
	run.call_deferred()


func run():
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	var view = SubViewport.new()
	view.size = Vector2i(160, 90)
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var stage = FinishStage.new()
	view.add_child(stage)
	stage.sim.start(4, 17, 0)
	stage.sim.party.skins = [0, 1, 2, 3]
	stage.sky.index = 0
	stage.sky.position = Vector2(-80, -45)
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT)) != OK:
		quit(1)
		return
	for frame in 80:
		stage.clock_time = frame / 25.0
		stage.podium.elapsed = stage.clock_time
		stage.queue_redraw()
		await RenderingServer.frame_post_draw
		var image = view.get_texture().get_image()
		if image.save_png(OUT.path_join("podium-%03d.png" % frame)) != OK:
			quit(1)
			return
	print("Captured podium")
	quit()
