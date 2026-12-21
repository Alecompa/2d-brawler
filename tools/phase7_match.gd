extends SceneTree

const Maps = preload("res://assets/maps/arenas.gd")
const ARENAS = {
	"train": Maps.TRAIN, "concert": Maps.CONCERT, "skyhook": Maps.SKYHOOK,
	"harbour": Maps.HARBOUR, "storm": Maps.STORM, "flood": Maps.FLOOD,
	"rain": Maps.RAIN, "snow": Maps.SNOW, "eruption": Maps.ERUPTION, "dark": Maps.DARK,
	"freight": Maps.FREIGHT
}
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
		for name in ARENAS:
			if "--" + name in options:
				game.open_lab(ARENAS[name])
				if ARENAS[name] == Maps.FREIGHT:
					game.lab_equip(game.sim.Combat.BOOMERANG)
				if ARENAS[name] == Maps.TRAIN:
					game.camera.dynamic = true
				return false
		game.roster.rotation = ARENAS.values()
		for level in 3:
			game.bots(1, level)
		game.sim.party.fixed_rounds = true
		game.sim.tune.Wins = ARENAS.size()
		game.camera.dynamic = true
		seed(707)
		game.launch()
	return false
