extends SceneTree

# Launch the regular arena with isolated preferences. Use the first input
# from the title screen, then hand control back to the normal lobby on exit.
const ARENAS = [5, 3, 9, 8, 7]
const SONGS = ["Mango Static", "Signal Rush", "Satellite Fever", "Slag Hammer", "Lantern Run"]
var game
var waiting = "--lobby" not in OS.get_cmdline_user_args()
var quick = "--one-round" in OS.get_cmdline_user_args()
var launched = false
var last_map = -1


func _initialize():
	game = load("res://scenes/arena.tscn").instantiate()
	game.sim.combat.preview = false
	game.bindings.path = "user://phase4-controls.cfg"
	game.mixer.settings_path = "user://phase4-audio.cfg"
	root.add_child.call_deferred(game)
	root.title = "Fuse Cats  /  Phase 4 playtest"


func _process(_delta):
	if not game.is_node_ready():
		return false
	if waiting and not game.roster.title and not game.devices.is_empty():
		waiting = false
		game.roster.rotation = [7] if quick else ARENAS.duplicate()
		for level in 3:
			game.bots(1, level)
		game.sim.party.fixed_rounds = true
		game.sim.tune.Wins = 1 if quick else ARENAS.size()
		game.launch()
		launched = true
	if launched and game.mode == "lobby":
		launched = false
	if launched and game.mode == "ready" and last_map != game.sim.map:
		last_map = game.sim.map
		var index = ARENAS.find(last_map)
		if index >= 0 and SONGS[index] in game.mixer.tracks:
			game.mixer.play_song(SONGS[index])
	return false
