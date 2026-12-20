extends SceneTree

var game
var quick = "--unlock" in OS.get_cmdline_user_args()
var waiting = true

func _initialize():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://phase6-controls.cfg"
	game.mixer.settings_path = "user://phase6-audio.cfg"
	game.collection.path = ""
	for p in game.collection.profiles:
		p.ticks = 10*7200-1 if quick else 121*7200
		p.counts.fill(100)
		p.look = game.Closet.preset(1)
	root.add_child.call_deferred(game)
	root.title = "Fuse Cats / Wardrobe preview"

func _process(_dt):
	if not game or not game.is_node_ready() or not waiting or game.roster.title or game.devices.is_empty():
		return false
	waiting = false
	for i in 3:
		game.bots(1,i)
		game.collection.looks[i+1] = game.Closet.preset([2,4,6][i])
	if quick:
		game.sim.party.fixed_rounds = true
		game.sim.tune.Wins = 1
		game.launch()
	else:
		game.wardrobe.open(game,0)
	return false
