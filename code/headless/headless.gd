extends RefCounted

# Windowless modes start from the main scene, so exported builds have them too.
# Their arguments follow "--":
#   godot --headless --path . -- --bot-matches --matches 50 --players 4
#   godot --headless --path . -- --agent --port 28742
#   godot --headless --path . -- --replay --file latest --round 3 --from 12
# Bot matches run the bare simulation as fast as possible and write a JSON
# report. The agent mode plays the real game scene in lockstep over local TCP.
# The replay mode reads a recorded match as text.
const Arenas = preload("res://assets/maps/arenas.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const MODES = ["bot-matches", "agent", "replay"]
# The type of each default sets how its value is read. Flags are booleans.
const OPTIONS = {
	"bot-matches": {
		"matches": 10,
		"players": 2,
		"levels": "normal",
		"arenas": "all",
		"wins": 5,
		"seed": 1,
		"round-limit": 120.0,
		"max-rounds": 60,
		"classic": false,
		"old-rules": false,
		"out": "user://bot-matches.json",
		"quiet": false
	},
	"agent": {
		"port": 28742,
		"opponents": 1,
		"levels": "normal",
		"arenas": "all",
		"wins": 5,
		"seed": 1,
		"classic": false,
		"old-rules": false
	},
	"replay": {
		"file": "latest",
		"folder": "user://replays",
		"round": 0,
		"from": 0.0,
		"to": 0.0,
		"every": 0.25,
		"pictures": "",
		"out": ""
	}
}
const USAGE = {
	"bot-matches": """Usage: godot --headless --path . -- --bot-matches [options]
Plays bot-only Versus matches on the bare simulation and writes a JSON report.
  --matches N        matches to play (10)
  --players N        bots per match, 2 to 4 (2)
  --levels LIST      bot levels per seat: chill, normal, fierce or 0 to 2 (normal)
  --arenas LIST      arena names or numbers in rotation order, or all (all, shuffled)
  --wins N           round wins that take a match (5)
  --seed N           seed of the first match; match k uses seed + k (1)
  --round-limit S    simulated seconds before a round counts as a timeout (120)
  --max-rounds N     rounds before an undecided match stops (60)
  --classic          Classic rules instead of Expanded
  --old-rules        without the duel rules
  --out PATH         JSON report path (user://bot-matches.json)
  --quiet            print only the summary""",
	"agent": """Usage: godot --headless --path . -- --agent [options]
Plays the real game in lockstep for scripts and agents over 127.0.0.1 TCP.
Send one JSON command per line, for example {"cmd": "help"}. Seat 1 is yours.
  --port N           TCP port, 0 picks a free one (28742)
  --opponents N      bot opponents, 1 to 3 (1)
  --levels LIST      bot levels per opponent: chill, normal, fierce or 0 to 2 (normal)
  --arenas LIST      arena names or numbers in rotation order, or all (all, shuffled)
  --wins N           round wins that take a match (5)
  --seed N           match seed; the same seed and inputs replay exactly (1)
  --classic          Classic rules instead of Expanded
  --old-rules        without the duel rules
Screenshots need a display: drop --headless, for example under xvfb-run.""",
	"replay": """Usage: godot --headless --path . -- --replay [options]
Reads a recorded match, one JSON object per line. Without a round it lists them.
  --file WHICH       latest, a recording number or a .fuse path (latest)
  --folder PATH      where recordings are kept (user://replays)
  --round N          follow this round, 0 lists every round (0)
  --from S --to S    part of the round in seconds (all of it)
  --every S          seconds between two rows of positions (0.25)
  --pictures DIR     also save a PNG per row, needs a display
  --out PATH         write to a file instead of the terminal"""
}


static func requested(args = OS.get_cmdline_user_args()):
	for mode in MODES:
		if "--" + mode in args:
			return mode
	return ""


static func start(game, mode):
	var options = parse(mode, OS.get_cmdline_user_args())
	var tree = game.get_tree()
	if options is String:
		if options == "help":
			print(USAGE[mode])
			tree.quit()
		else:
			printerr(options, "\n", USAGE[mode])
			tree.quit(2)
		return
	if mode == "bot-matches":
		# The scene stays idle. Matches run on their own simulations.
		game.set_process(false)
		game.set_physics_process(false)
		game.set_process_input(false)
		tree.quit(preload("res://code/headless/bot_matches.gd").new(options).run())
	elif mode == "replay":
		game.set_physics_process(false)
		game.add_child(preload("res://code/headless/replay_reader.gd").new(game, options))
	else:
		game.add_child(preload("res://code/headless/agent.gd").new(game, options))


# Returns the options as a Dictionary, "help", or an error message.
static func parse(mode, args):
	var spec = OPTIONS[mode]
	var result = spec.duplicate()
	var i = 0
	while i < args.size():
		var arg = args[i]
		i += 1
		if arg == "--" + mode:
			continue
		if not arg.begins_with("--"):
			return "Unexpected argument " + arg
		var key = arg.substr(2)
		var value = null
		if "=" in key:
			value = key.substr(key.find("=") + 1)
			key = key.left(key.find("="))
		if key == "help":
			return "help"
		if key not in spec:
			return "Unknown option --" + key
		if typeof(spec[key]) == TYPE_BOOL:
			if value != null and value.to_lower() not in ["true", "false", "1", "0"]:
				return "--%s takes no value" % key
			result[key] = value == null or value.to_lower() in ["true", "1"]
			continue
		if value == null:
			if i >= args.size():
				return "Missing value for --" + key
			value = args[i]
			i += 1
		match typeof(spec[key]):
			TYPE_INT:
				if not value.is_valid_int():
					return "--%s needs a whole number" % key
				result[key] = value.to_int()
			TYPE_FLOAT:
				if not value.is_valid_float():
					return "--%s needs a number" % key
				result[key] = value.to_float()
			_:
				result[key] = value
	return check(mode, result)


static func check(mode, options):
	if mode == "replay":
		if options.round < 0 or options.from < 0 or options.to < 0 or options.every <= 0:
			return "--round, --from and --to cannot be negative and --every must be positive"
		return options
	var bots = mode == "bot-matches"
	var seats = options.players if bots else options.opponents
	var limits = [2, 4] if bots else [1, 3]
	if seats < limits[0] or seats > limits[1]:
		return "--%s must be %d to %d" % ["players" if bots else "opponents", limits[0], limits[1]]
	var arenas = arena_ids(options.arenas)
	if arenas is String:
		return arenas
	var levels = bot_levels(options.levels, seats)
	if levels is String:
		return levels
	options.arenas = arenas
	options.levels = levels
	if options.wins < 1:
		return "--wins must be at least 1"
	if bots:
		if options.matches < 1 or options["max-rounds"] < 1 or options["round-limit"] <= 0:
			return "--matches, --max-rounds and --round-limit must be positive"
	elif options.port < 0 or options.port > 65535:
		return "--port must be 0 to 65535"
	return options


# An empty list keeps the game's shuffled bag of every competitive arena.
static func arena_ids(text):
	if text.strip_edges().to_lower() in ["", "all", "random"]:
		return []
	var ids = []
	for part in text.split(",", false):
		var id = arena_id(part.strip_edges())
		if id < 0:
			return "Unknown arena %s. Use 0 to %d or a name such as Sunset Relay." % [
				part.strip_edges(), Arenas.TRAINING - 1
			]
		ids.append(id)
	return ids


# Claw Lab is a training stage and stays out of Versus.
static func arena_id(word):
	if word.is_valid_int():
		var n = word.to_int()
		return n if n >= 0 and n < Arenas.TRAINING else -1
	for i in Arenas.TRAINING:
		if squash(Arenas.NAMES[i]) == squash(word):
			return i
	return -1


static func squash(text):
	return text.to_lower().replace(" ", "").replace("-", "").replace("_", "")


# One level fills every seat. A shorter list repeats its last level.
static func bot_levels(text, seats):
	var levels = []
	for part in text.split(",", false):
		var word = part.strip_edges().to_lower()
		var level = word.to_int() if word.is_valid_int() else -1
		for n in Brain.LEVELS.size():
			if Brain.LEVELS[n].to_lower() == word:
				level = n
		if level < 0 or level >= Brain.LEVELS.size():
			return "Unknown bot level %s. Use chill, normal, fierce or 0 to 2." % part.strip_edges()
		levels.append(level)
	if levels.is_empty():
		return "--levels needs at least one level"
	if levels.size() > seats:
		return "%d bot levels for %d bots" % [levels.size(), seats]
	while levels.size() < seats:
		levels.append(levels[-1])
	return levels
