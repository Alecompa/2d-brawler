extends RefCounted

# Exercise real release resources after the main scene has loaded.
static func check(game):
	var tree = game.get_tree()
	if not game.roster.title or game.mode != "lobby" or game.collection.NAMES.is_empty():
		tree.quit(1)
		return
	var build = ProjectSettings.get_setting("application/config/version", "")
	if build.begins_with("steam480-"):
		if not game.net.steam.api or not load("res://steam_probe.gd").inspect_extension():
			tree.quit(1)
			return
		print("GODOTSTEAM_4.24_API_OK")
	elif Engine.has_singleton("Steam"):
		tree.quit(1)
		return
	var count = 0
	for folder in ["res://assets/audio/music/", "res://assets/audio/ambience/", "res://assets/shaders/"]:
		for item in ResourceLoader.list_directory(folder):
			if item.get_extension() in ["mp3", "wav", "gdshader"]:
				if load(folder + item) == null:
					tree.quit(1)
					return
				count += 1
	game.roster.title = false
	game.toggle_device(-2)
	game.bots(1)
	game.launch()
	game.step_game(1.2)
	game.step_game(1.0 / 120.0)
	if game.mode != "play" or game.sim.players.size() != 2 or game.sim.floors.is_empty():
		tree.quit(1)
		return
	print("FUSE_SMOKE_OK ", ProjectSettings.get_setting("application/config/version"), " ", count)
	tree.quit()
