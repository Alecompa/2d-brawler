extends SceneTree

# Staged local inputs. Both shots and playback come from the normal arena.
const OUT = "res://dist/phase4/finale"
var g


func _initialize():
	run.call_deferred()


func frame(path, dt = 0.04):
	g._process(dt)
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	image.resize(320, 180, Image.INTERPOLATE_NEAREST)
	if image.save_png(OUT.path_join(path + ".png")) != OK:
		quit(1)


func menus():
	g.roster.title = false
	g.connection(0, true)
	g.connection(1, true)
	g.devices = [0, 1, -2, -1]
	g.lobby()
	g.ui.sync(g)
	g.ui.pad_input = true
	g.sim.party.skins = [0, 6, 2, 4]
	g.roster.edit(g, 1, false, 1)
	g.roster.edit(g, 2, false, -1)
	g.roster.driver = 0
	g.roster.focus = true
	g.roster.action = 3
	g.roster.rotation = [7, 5, 9]
	await frame("lobby")
	g.roster.focus = false
	g.net.role = "client"
	g.net.own = 2
	g.net.pad = -2
	g.roster.remote_colors = 2
	await frame("guest")
	g.net.role = "local"
	g.net.own = -1
	g.net.pad = null
	for screen in ["Arena", "Rules", "Settings", "Display", "Controller guide", "Button mapping"]:
		g.ui.open(screen)
		if screen == "Arena":
			g.ui.index = 8
			await frame("arenas")
		if screen == "Display":
			g.ui.index = 3
		if screen == "Button mapping":
			g.ui.profile = 2
			g.ui.index = 3
		await frame(screen.to_lower().replace(" ", "-"))
	g.ui.open("")
	g.audio_panel.opened = true
	await frame("mixer")
	g.audio_panel.opened = false
	g.ui.pad_input = false
	g.ui.open("Network")
	g.ui.act(g, "Join", 1, -2)
	g.net.address = "192.168.1.25"
	await frame("join")
	g.net.editing = false
	g.net.panel = false
	g.ui.open("")
	g.devices = [-2, g.BOT, g.BOT]
	g.sim.party.bot_levels = [-1, 0, 2, -1]
	g.lobby()
	g.ui.open_bots(g)
	await frame("bots")
	g.ui.open("")
	print("Captured lobby and settings")


func finale():
	g.pads.clear()
	g.ui.pad_input = false
	g.devices = [-2, -1]
	g.sim.tune.Wins = 1
	g.sim.party.skins = [2, 4, 6, 1]
	g.sim.party.colors = [0, 1, 2, 3]
	g.sync_colors()
	g.sim.start(2, 314, 7)
	g.reset_view()
	g.mode = "play"
	g.sim.loot.clear()
	g.sim.scenery.broken = 65535
	g.sim.party.rules["Arena toys"] = false
	g.sim.machines.reset(g.sim)
	for p in g.sim.players:
		p.pos = Vector2(338 + p.id * 598, 224)
		p.last_pos = p.pos
		p.gun = 0 if p.id == 0 else 6
		p.ammo = 4
	g.paused = true
	await frame("pause")
	g.paused = false
	seed(423)
	var ticks = 0
	for i in 48:
		while ticks < roundi((i + 1) * 4.8):
			if g.mode == "play":
				var a = g.sim.RIGHT if ticks < 35 else g.sim.FIRE if ticks == 114 else 0
				g.sim.tick([a, g.sim.LEFT if ticks < 18 else 0], 1.0 / 120)
				for event in g.sim.events:
					g.effect(event)
				if g.sim.done:
					g.mode = "result"
					g.timer = 1.45
			else:
				g.step_game(1.0 / 120)
			ticks += 1
		await frame("finish-%02d" % i)
	if g.mode != "result":
		push_error("Expected a match-winning shot")
		quit(1)
		return
	g.step_game(2)
	for i in 48:
		await frame("replay-%02d" % i)
		if not g.highlights.automatic:
			push_error("Missing automatic replay at frame %d" % i)
			quit(1)
			return
	print("Captured elimination and replay")


func run():
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT)) != OK:
		quit(1)
		return
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://capture-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	g.mixer.autoplay = true
	root.add_child(g)
	g.mixer.play_song("Lantern Run")
	g.set_process(false)
	g.set_physics_process(false)
	g.set_process_input(false)
	root.size = Vector2i(960, 540)
	await process_frame
	await menus()
	if "--menus" not in OS.get_cmdline_user_args():
		await finale()
	g.free()
	await create_timer(0.35).timeout
	quit()
