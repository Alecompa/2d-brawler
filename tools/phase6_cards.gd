extends SceneTree

func _initialize():
	run.call_deferred()


func run():
	var g = load("res://scenes/arena.tscn").instantiate()
	g.collection.path = ""
	g.bindings.path = "user://phase6-cards-controls.cfg"
	g.mixer.settings_path = "user://phase6-cards-audio.cfg"
	root.add_child(g)
	root.title = "Fuse Cats / Lobby wardrobe"
	g.roster.title = false
	g.toggle_device(-2)
	g.toggle_device(-1)
	var capture = "--capture" in OS.get_cmdline_user_args()
	if capture:
		g.muted = true
	for j in 2:
		if not capture and j < g.pads.size():
			g.toggle_device(g.pads[j])
		else:
			g.bots(1, j+1)
	g.sim.party.skins = [1,0,6,5]
	for i in [2, 3]:
		if g.devices[i] == g.BOT:
			g.collection.looks[i] = g.Closet.preset(2*i)
		else:
			var p = g.collection.profiles[g.collection.seats[i]]
			p.ticks = 121 * 7200
			p.counts.fill(100)
	g.collection.profiles[1].ticks = 6*7200
	g.collection.profiles[1].counts[3] = 38
	g.wardrobe.open(g,0)
	g.wardrobe.open(g,1)
	# First profile can mix the whole collection. Second shows unlock progress.
	g.collection.profiles[0].ticks = 121 * 7200
	g.collection.profiles[0].counts.fill(100)
	for step in 2:
		g.wardrobe.cycle(g, 0, 1)
	for step in 3:
		g.wardrobe.cycle(g, 1, 1)
	g.wardrobe.choose(g, 0, g.ui.DOWN)
	g.wardrobe.cycle(g, 0, -1)
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		frame.resize(960,540,Image.INTERPOLATE_NEAREST)
		var result = frame.save_png("res://dist/phase6/lobby-cards.png")
		g.free()
		await create_timer(0.25).timeout
		quit(result)
