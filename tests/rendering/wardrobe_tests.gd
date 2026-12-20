extends SceneTree

var g
var failures = 0

func _initialize():
	run.call_deferred()

func capture(key):
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	image.resize(960,540,Image.INTERPOLATE_NEAREST)
	if image.save_png("user://phase6-"+key+".png") != OK:
		failures += 1
	await process_frame

func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://wardrobe-render-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	g.roster.title = false
	g.toggle_device(-2)
	for i in 3:
		g.bots(1,i)
	for i in 4:
		g.collection.looks[i] = g.Closet.preset([2,4,6,8][i])
	await process_frame
	await capture("lobby")
	g.wardrobe.open(g,0)
	g.wardrobe.cycle(g, 0, 1)
	await capture("editor")
	g.wardrobe.choose(g, 0, g.ui.UP)
	g.wardrobe.choose(g, 0, g.ui.UP)
	g.wardrobe.cycle(g, 0, -1)
	await capture("victory")
	g.launch()
	g.mode = "play"
	for i in 96:
		g.camera.dynamic = i%2 == 0
		g.crt.visible = i%4 >= 2
		for j in 4:
			var p = g.sim.players[j]
			g.collection.looks[j] = g.Closet.preset(1+i/12)
			g.sim.party.skins[j] = (i+j)%8
			g.COLORS[j] = g.PALETTE[(i/2+j)%8]
			p.face = 1 if i%2 else -1
			p.stride = i*0.5
			p.v.x = 280*p.face
			p.slide = 0.1 if j == 1 else 0
			p.clinging = j == 2
			p.dash = 0.1 if j == 3 else 0
		g._process(0.016)
		await RenderingServer.frame_post_draw
		if i == 22 or i == 23:
			await capture("play%d" % i)
	g.crt.visible = false
	g.mode = "over"
	g.sim.scores = [5,3,2,1]
	g.sim.winner = 0
	for i in 4:
		g.collection.looks[i] = g.Closet.preset(i+1)
	for id in [3,4,6,8]:
		g.collection.looks[0][6] = id
		g._process(0.11)
		await capture("pose%d" % id)
	print("Wardrobe render checks: ",failures," failures. ",OS.get_user_data_dir())
	g.free()
	quit(failures)
