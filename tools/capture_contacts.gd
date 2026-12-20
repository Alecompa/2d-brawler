extends SceneTree

const OUT = "res://dist/phase4/frames"
const DT = 1.0 / 120.0


func _initialize():
	run.call_deferred()


func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://contact-capture.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.crt.visible = false
	g.roster.title = false
	g.devices = [-2]
	g.mode = "play"
	g.camera.dynamic = false
	var s = g.sim
	s.practice = true
	for kind in ["bonk", "bank", "catch"]:
		seed(72)
		s.start(2, 44, 0)
		g.reset_view()
		g.clock_time = 3.2
		s.loot.clear()
		var p = s.players[0]
		p.pos = Vector2(561, 487)
		p.last_pos = p.pos
		p.face = 1
		p.gun = s.Combat.BAT if kind == "bonk" else -1
		p.ammo = 4
		var seen = false
		for i in 108:
			if i == 22:
				var shot = s.combat.projectile(s, p, Vector2(-625, 0), 2)
				shot.owner = 1
				shot.gun = 0
				shot.pos = p.pos + Vector2(218, -22)
				if kind == "catch":
					shot.thrown = true
					shot.v.y = -125
					shot.ammo = 6
				if kind == "bank":
					shot.gun = s.Combat.RICO
					shot.pos = Vector2(773, 330)
					shot.v = Vector2(-390, 515)
				shot.last_pos = shot.pos
			var action = 0
			if i == 49 and kind == "bonk":
				action = s.FIRE
			if i == 54 and kind == "catch":
				action = s.GRAB
			s.tick([action, 0], DT)
			for event in s.events:
				if event[0] == kind:
					seen = true
				g.effect(event)
			g._process(DT)
			if i % 2 == 0:
				await RenderingServer.frame_post_draw
				var im = root.get_texture().get_image().get_region(Rect2i(105, 88, 112, 52))
				if im.save_png(OUT + "/%s-%02d.png" % [kind, i / 2]) != OK:
					quit(1)
					return
		if not seen:
			push_error("Missing contact " + kind)
			quit(1)
			return
	print("Captured three contact sequences")
	quit()
