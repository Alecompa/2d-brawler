extends SceneTree

const Maps = preload("res://assets/maps/arenas.gd")
var game
var options = OS.get_cmdline_user_args()
var waiting = "--lobby" not in options


func _initialize():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://phase7-controls.cfg"
	game.mixer.settings_path = "user://phase7-audio.cfg"
	root.add_child.call_deferred(game)
	root.title = "Fuse Cats  /  World expansion"


func _process(_delta):
	if waiting and game.is_node_ready() and not game.roster.title and not game.devices.is_empty():
		waiting = false
		game.sim.party.rules["Arena toys"] = true
		if "--train" in options or "--concert" in options:
			game.open_lab(Maps.TRAIN if "--train" in options else Maps.CONCERT)
		else:
			game.roster.rotation = [Maps.TRAIN, Maps.CONCERT]
			for level in 3:
				game.bots(1, level)
			game.sim.party.fixed_rounds = true
			game.sim.tune.Wins = 2
			game.camera.dynamic = false
			seed(707)
			game.launch()
	return false
