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
	check(
		game.sim.party.fixed_rounds and game.sim.tune.Wins == ARENAS.size(), "One round per track"
	)
	for i in ARENAS.size():
		check(game.sim.map == ARENAS[i], "Playtest rotation")
		check(game.mixer.title == SONGS[i], "Music follows arena")
		game._process(0.25)
		check(game.mixer.district == (ARENAS[i] if i < 3 else -1), "Ambience follows the map")
		check(game.world.poses.startled.is_empty(), "Clear reactions between rounds")
		game.step_game(2)
		if i == 0:
			var sim = game.sim
			var target = sim.players[0]
			var shot = sim.combat.projectile(sim, sim.players[1], Vector2.RIGHT * 900, 2)
			shot.gun = 0
			shot.last_pos = target.pos + Vector2(-4, -52)
			shot.pos = target.pos + Vector2(4, -52)
			game.paused = true
			game._process(0.01)
			check(game.world.poses.startled.is_empty(), "No flyby while paused")
			game.paused = false
			game._process(0.01)
			check(
				game.world.poses.startled.has(target.id) and game.mixer.sounds.flyby.playing,
				"Flyby starts sound and flinch"
			)
			sim.shots.erase(shot)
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
	game.mode = "over"
	var music = game.mixer.music
	var volume = game.mixer.gain("Music")
	game._process(0.01)
	var fanfare = game.mixer.sounds.victory
	check(fanfare.playing and music.volume_db < volume - 15, "Fanfare ducks music")
	var playback = fanfare.get_stream_playback()
	game._process(0.4)
	check(
		fanfare.get_stream_playback() == playback and game.ui.podium.elapsed > 0,
		"One theme per finish"
	)
	game.lobby()
	game._process(0.1)
	check(
		not fanfare.playing and is_equal_approx(music.volume_db, volume), "Back restores the song"
	)
	game.mixer.muted = true
	game.mode = "over"
	game._process(0.01)
	check(not fanfare.playing, "Respect muted finishes")
	game.mixer.muted = false
	game.lobby()
	await process_frame
	check(game.mode == "lobby", "Return to normal lobby")
	for sound in game.mixer.sounds.values():
		sound.stop()
	game.mixer.music.stop()
	await create_timer(0.3).timeout
	print("Review playtest: ", failures, " failures")
	quit(failures)
