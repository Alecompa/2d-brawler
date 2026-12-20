extends "res://tools/phase4_match.gd"

var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	super()
	game.mixer.autoplay = true
	game.mixer.settings_path = "user://review-test-%d.cfg" % OS.get_process_id()
	game.bindings.path = game.mixer.settings_path
	run.call_deferred()


func run():
	game.set_physics_process(false)
	check(game.devices.is_empty() and waiting, "Title waits for input")
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_SPACE
	game._input(e)
	await process_frame
	await process_frame
	check(game.devices == [-2, -3, -3, -3], "Input plus three opponents")
	check(game.sim.party.bot_levels == [-1, 0, 1, 2], "Mixed levels")
	check(game.sim.party.fixed_rounds and game.sim.tune.Wins == 6, "Six rounds")
	for i in 6:
		check(game.sim.map == ARENAS[i % 3], "Playtest rotation")
		check(game.mixer.title == SONGS[i % 3], "Music follows arena")
		game.step_game(2)
		for j in 35:
			game.step_game(1.0 / 120)
		game.mode = "result"
		game.step_game(2)
		await process_frame
		await process_frame
	game.effect(["bank", Vector2.ZERO, 0, Vector2.LEFT])
	check(game.rings.back().outgoing == Vector2.LEFT, "Reflected spark direction")
	game._process(0.25)
	check(game.rings.is_empty(), "No lingering impact")
	game.sim.combat.toggle("Sparks")
	game.effect(["catch", Vector2.ZERO, 0])
	check(game.rings.is_empty(), "Sparks toggle respected")
	game.lobby()
	await process_frame
	check(game.mode == "lobby", "Return to normal lobby")
	for sound in game.mixer.sounds.values():
		sound.stop()
	game.mixer.music.stop()
	await create_timer(0.3).timeout
	print("Review playtest: ", failures, " failures")
	quit(failures)
