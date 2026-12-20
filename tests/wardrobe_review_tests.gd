extends "res://tools/phase6_match.gd"

func _initialize():
	quick = true
	super()
	check_preview.call_deferred()

func check_preview():
	await process_frame
	game.muted = true
	game.roster.title = false
	game.toggle_device(-2)
	await process_frame
	await process_frame
	var book = game.collection
	if game.devices.size() != 4 or book.owned(0,3) or book.path != "":
		push_error("Expected isolated near-unlock preview")
		quit(1)
		return
	var rewards = []
	book.outfit_unlocked.connect(func(who, id): rewards.append([who, id]))
	game.mode = "play"
	for i in 3:
		game.sim.kill(game.sim.players[i],3)
	for tick in 240:
		game.step_game(1.0/120)
	if game.mode != "over" or not book.owned(0,3) or book.owned(0,4) or "Live Wire" not in book.notice:
		push_error("Unlock preview failed")
		quit(1)
		return
	var sound = game.mixer.sounds.ui_unlock
	game.muted = false
	game.mixer.levels.Menus = 80
	game.mixer.levels.Master = 80
	game.mixer.apply_mix()
	if rewards != [[0, 3]] or not book.unlock_pending or sound.playing:
		push_error("Expected one pending unlock until the podium")
		quit(1)
		return
	game.ui.podium.update(game, 0)
	game.ui.podium.update(game, 0.41)
	if book.unlock_pending or not sound.playing:
		push_error("Missing unlock sound")
		quit(1)
		return
	sound.stop()
	game.ui.podium.update(game, 0.5)
	if sound.playing:
		push_error("Repeated unlock sound")
		quit(1)
		return
	game.lobby()
	game.wardrobe.open(game,0)
	game.wardrobe.cycle(game, 0, 1)
	game.wardrobe.cycle(game, 0, 1)
	game.wardrobe.apply(game, 0)
	if book.looks[0] != game.Closet.preset(3):
		push_error("Earned look unavailable")
		quit(1)
		return
	print("Wardrobe preview passed")
	for cue in game.mixer.sounds.values():
		cue.stop()
	game.free()
	game = null
	await create_timer(0.25).timeout
	quit(0)
