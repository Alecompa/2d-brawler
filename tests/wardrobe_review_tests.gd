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
	game.mode = "play"
	for i in 3:
		game.sim.kill(game.sim.players[i],3)
	for tick in 240:
		game.step_game(1.0/120)
	if game.mode != "over" or not book.owned(0,3) or book.owned(0,4) or "Live Wire" not in book.notice:
		push_error("Unlock preview failed")
		quit(1)
		return
	game.lobby()
	game.wardrobe.open(game,0)
	game.wardrobe.cycle(game,1)
	game.wardrobe.cycle(game,1)
	game.wardrobe.apply(game)
	if book.looks[0] != game.Closet.preset(3):
		push_error("Earned look unavailable")
		quit(1)
		return
	print("Wardrobe preview passed")
	game.free()
	game = null
	quit(0)
