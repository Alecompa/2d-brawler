extends "res://tests/rendering/challenge_routes_tests.gd"

const Pilot = preload("res://tests/fixtures/pilot.gd")


func prefix():
	return "pilot-"


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://pilot-%d.cfg" % OS.get_process_id()
	var s = g.sprint
	s.records.folder = "user://pilot-render-%d" % OS.get_process_id()
	root.add_child(g)
	Capture.manual_frames(g)
	g.set_process_input(false)
	g.muted = true
	var home = g.roster.home
	home.go(g, "home", 2)
	home.select(g, -2)
	home.cursor_index = 2
	home.select(g, -2)
	var film = Capture.enabled() and OS.get_environment("FUSE_PILOT_FILM") == "1"
	var groups = Pilot.levels()
	for stage in s.Routes.ROOMS.size():
		var x = 80 + 26 * stage
		for row in range(s.LEVELS.size() - 1, 0, -1):
			click(x, s.Picker.cell(stage, row).get_center().y)
			check(s.room_index == stage and s.level == row + 1, "Preview")
			await frame("l%ds%d-locked" % [row + 1, stage + 1])
			click(160, 146)
			check(s.level == row and g.mode == "lobby", "Go to prior level")
		for row in s.LEVELS.size():
			var slug = "l%ds%d" % [row + 1, stage + 1]
			var samples = groups[row][stage]
			click(x, s.Picker.cell(stage, row).get_center().y)
			check(s.level == row + 1 and s.room_index == stage, "Grid " + slug)
			await frame(slug + "-card")
			click(160, 146)
			check(g.mode == "sprint", "Play " + slug)
			if row == 0 and stage < 6:
				for mask in F.Sprint.inputs(Pilot.gold(samples, s.room)[1]):
					s.step(g, mask)
				check(s.unlocked_now, "Unlock " + slug)
				click(86, 131)
				continue
			await frame(slug + "-start")
			for sample in samples:
				if s.run.verdict:
					key(KEY_ENTER)
				await movie(sample, film)
			key(KEY_R)
			s.pause(g)
			await frame(slug + "-pause", 0, true)
			click(160, 131)
			check(home.screen == "challenges" and s.level == row + 1, "Restore " + slug)
			await frame(slug + "-on")
			click(250, 146)
			await frame(slug + "-off")
			check(s.hidden.get(s.card_profile(g), false), "Hide ghost " + slug)
			click(250, 146)
	for row in s.LEVELS.size():
		for stage in s.Routes.ROOMS.size():
			click(80 + 26 * stage, s.Picker.cell(stage, row).get_center().y)
			check(s.medal_rank(s.card_profile(g), stage, row + 1) == 0, "Gold grid")
			await frame("l%ds%d-full" % [row + 1, stage + 1])
	click(292, 12)
	check(home.screen == "solo", "Back from Level 3")
	print("Pilot renders: ", failures, " failures")
	g.free()
	quit(failures)
