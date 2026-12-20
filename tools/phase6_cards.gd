extends SceneTree

func _initialize():
	run.call_deferred()


func run():
	var g = load("res://scenes/arena.tscn").instantiate()
	g.wardrobe = preload("res://tools/phase6_card_picker.gd").new()
	g.collection.path = ""
	g.bindings.path = "user://phase6-cards-controls.cfg"
	g.mixer.settings_path = "user://phase6-cards-audio.cfg"
	root.add_child(g)
	root.title = "Fuse Cats / Lobby card proposal"
	g.roster.title = false
	g.toggle_device(-2)
	g.toggle_device(-1)
	var capture = "--capture" in OS.get_cmdline_user_args()
	for j in 2:
		if not capture and j < g.pads.size():
			g.toggle_device(g.pads[j])
		else:
			g.bots(1, j+1)
	g.sim.party.skins = [1,0,6,5]
	g.collection.looks[2] = g.Closet.preset(4)
	g.collection.looks[3] = g.Closet.preset(6)
	g.collection.profiles[1].ticks = 6*7200
	g.collection.profiles[1].counts[3] = 38
	g.wardrobe.open(g,0)
	g.wardrobe.open(g,1)
	g.wardrobe.browsing[-2] = 2
	g.wardrobe.browsing[-1] = 3
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		frame.resize(960,540,Image.INTERPOLATE_NEAREST)
		quit(frame.save_png("res://dist/phase6/lobby-cards.png"))
