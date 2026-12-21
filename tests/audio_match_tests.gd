extends SceneTree

const ARENAS = [5, 3, 9, 8, 7]
const SONGS = ["Mango Static", "Signal Rush", "Satellite Fever", "Slag Hammer", "Lantern Run"]
var game

var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	game = load("res://scenes/arena.tscn").instantiate()
	root.add_child.call_deferred(game)
	game.mixer.autoplay = true
	game.mixer.settings_path = "user://audio-test-%d.cfg" % OS.get_process_id()
	game.bindings.path = game.mixer.settings_path
	run.call_deferred()


func check_feedback():
	var sim = game.sim
	var mixer = game.mixer
	var first = sim.players[0]
	check(not mixer.intense(sim), "No boost at start")
	first.boost = 1.0
	check(mixer.intense(sim), "Boost raises intensity")
	first.boost = 0.0
	for i in [2, 3]:
		sim.players[i].alive = false
	check(mixer.intense(sim), "Final two raise intensity")
	mixer.update_music(sim, "play", false, false, 0, 1)
	check(is_equal_approx(mixer.music.pitch_scale, 1.0), "Adaptive music disabled")
	for i in [2, 3]:
		sim.players[i].alive = true

	for i in 5:
		var life = 0.01 if i in [0, 2, 3] else 0.25
		game.sparks.append({kind = "ghost", p = Vector2(i, 0), v = Vector2.UP, life = life})
		game.rings.append({life = life, p = Vector2(i, 0)})
	game.Effects.update(game, 0.1)
	for items in [game.sparks, game.rings]:
		check(items.size() == 2 and items[0].p.x == 1 and items[1].p.x == 4, "Stable layers")
	game.Effects.update(game, 0.2)
	check(game.sparks.is_empty() and game.rings.is_empty(), "Effects expire")


func run():
	game.set_physics_process(false)
	check(game.devices.is_empty(), "Title waits for input")
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_SPACE
	game._input(e)
	game.roster.rotation = ARENAS.duplicate()
	for level in 3:
		game.bots(1, level)
	game.sim.party.fixed_rounds = true
	game.sim.tune.Wins = ARENAS.size()
	game.launch()
	await process_frame
	await process_frame
	check(game.devices == [-2, -3, -3, -3], "Input plus three opponents")
	check(game.sim.party.bot_levels == [-1, 0, 1, 2], "Mixed levels")
	check(
		game.sim.party.fixed_rounds and game.sim.tune.Wins == ARENAS.size(), "One round per track"
	)
	check_feedback()
	for i in ARENAS.size():
		check(game.sim.map == ARENAS[i], "Arena rotation")
		game.mixer.play_song(SONGS[i])
		check(game.mixer.title == SONGS[i], "Track selection")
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
	print("Match audio: ", failures, " failures")
	quit(failures)
