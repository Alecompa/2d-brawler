extends SceneTree

var game
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, what):
	if not ok:
		push_error(what)
		failures += 1


func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	game._input(e)


func click(x, y):
	var e = InputEventMouseButton.new()
	e.position = Vector2(x, y)
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	game._input(e)
	e.pressed = false
	game._input(e)


func run():
	game = load("res://scenes/arena.tscn").instantiate()
	var m = game.mixer
	m.autoplay = true
	m.settings_path = "user://audio-test-%d.cfg" % OS.get_process_id()
	root.add_child(game)
	game.roster.title = false
	game.toggle_device(-2)
	game.toggle_device(-1)
	game.crt.visible = false
	check(m.tracks.size() == 7 and m.music.playing, "Startup playlist")
	var initial = m.title
	for song in m.tracks.values():
		check(song.get_length() > 50 and not song.loop, "Tracks should play through once")
	m.music.seek(m.music.stream.get_length() - 0.2)
	await create_timer(0.8).timeout
	check(initial != m.title and m.music.playing, "Advance on end")
	var heard = [initial, m.title]
	for i in m.tracks.size() * 3 - 2:
		if heard.size() == m.tracks.size():
			heard.clear()
		var previous = m.title
		m.next_song()
		check(previous != m.title and m.title not in heard, "Shuffle through all songs")
		heard.append(m.title)
	var second = m.music.get_stream_playback()
	game.launch()
	game.lobby()
	check(second == m.music.get_stream_playback(), "Playlist continuity")
	key(KEY_F4)
	check(game.audio_panel.opened, "Open mixer")
	if DisplayServer.get_name() != "headless":
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://audio-preview.png")
	key(KEY_RIGHT)
	check(m.levels.Music == 47, "Keyboard level")
	var panel = game.audio_panel
	var left = panel.WINDOW.position.x + panel.TRACK_X
	var y = panel.WINDOW.position.y + panel.TOP + 6
	click(left, y)
	check(m.levels.Master == 0 and m.music.stream_paused, "Zero master")
	click(left + panel.WIDTH, y)
	click(left + roundi(panel.WIDTH * 0.2), y + 2 * panel.STEP)
	check(is_equal_approx(db_to_linear(m.music.volume_db), 0.47), "Music gain")
	check(is_equal_approx(db_to_linear(m.sounds.fire.volume_db), 0.2), "Weapons gain")
	check(is_equal_approx(db_to_linear(m.sounds.jump.volume_db), 0.85), "Other effects keep gain")
	click(left, y + 4 * panel.STEP)
	check(m.sounds.meow0.volume_db <= -90 and m.sounds.ui_move.volume_db > -90, "Voice isolation")
	click(left, y + 6 * panel.STEP)
	check(m.sounds.ui_pick.volume_db <= -90 and m.sounds.ui_unlock.volume_db <= -90, "Menu volume")
	check(m.beds.size() == 3, "All ambience loops loaded")
	for id in m.beds:
		var bed = m.beds[id]
		check(bed.loop_mode == AudioStreamWAV.LOOP_FORWARD and bed.loop_end > 0, "Loop region")
		m.update_ambience(id, false, 1)
		m.update_ambience(id, false, 1)
		check(m.ambience.playing and m.ambience.stream == bed, "Arena ambience")
		m.update_ambience(id, true, 0.1)
		check(m.ambience.stream_paused, "Paused ambience")
		m.update_ambience(id, false, 0.1)
		check(not m.ambience.stream_paused, "Resume ambience")
	click(left, y + 5 * panel.STEP)
	check(m.ambience.stream_paused and not m.music.stream_paused, "Ambience isolation")
	m.update_ambience(-1, false, 1)
	check(not m.ambience.playing, "Return to quiet lobby")
	key(KEY_M)
	var before_skip = m.title
	key(KEY_ENTER)
	check(m.muted and m.music.stream_paused and m.title != before_skip, "Skip while muted")
	m.play_song("Lantern Run")
	check(m.title == "Lantern Run" and m.music.stream_paused, "Preview respects mute")
	key(KEY_ESCAPE)
	check(not game.audio_panel.opened, "Return to lobby")
	await create_timer(0.45).timeout
	var restored = load("res://code/audio/mixer.gd").new()
	restored.autoplay = true
	restored.settings_path = m.settings_path
	root.add_child(restored)
	check(
		restored.muted and restored.music.stream_paused and m.levels == restored.levels, "Saved mix"
	)
	key(KEY_M)
	check(not m.muted and not m.music.stream_paused, "Resume")
	game.free()
	restored.free()
	await create_timer(0.4).timeout
	print("Audio tests finished with %d failures" % failures)
	quit(1 if failures else 0)
