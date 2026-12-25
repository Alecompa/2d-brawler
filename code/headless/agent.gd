extends Node

# Plays the real game scene in lockstep for scripts and AI agents. A client
# connects to 127.0.0.1 over TCP and sends one JSON command per line. Each
# command gets one JSON reply line. The match only advances during "step", so
# a slow client never misses a frame. Seat 1 is the agent and bots fill the
# rest. The same seed and the same steps replay the same match.
const Observe = preload("res://code/headless/observe.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
# Bit order of the ten inputs shared by players and bots.
const KEYS = ["left", "right", "up", "down", "jump", "grab", "fire", "dash", "throw", "meow"]
const MODES = ["ready", "play", "result", "pick", "over"]
const LONGEST_STEP = 7200
const SEAT = 0
const KEYBOARD = -1
const HELP = {
	"state": "current match state",
	"map": "arena bounds, ledges and moving surfaces",
	"step": "hold keys for ticks (120 per second): {\"keys\": [\"right\", \"jump\"], \"ticks\": 12, \"until\": \"play\"}",
	"screenshot": "save the window as PNG: {\"path\": \"/tmp/shot.png\"}; needs a display",
	"restart": "new match with the same settings, optionally {\"seed\": 7}",
	"quit": "close the game"
}
var game
var options
var server = TCPServer.new()
var clients = []
var busy = false
var ticks = 0
var dealt = -1


func _init(scene, settings):
	game = scene
	options = settings
	name = "HeadlessAgent"


func _ready():
	# Lockstep: only commands advance the match.
	game.set_physics_process(false)
	# Keep screenshots on the live match instead of the closing replay.
	game.bindings.auto_replay = false
	var err = server.listen(options.port, "127.0.0.1")
	if err != OK:
		printerr("Agent cannot listen on 127.0.0.1:%d: %s" % [options.port, error_string(err)])
		get_tree().quit(1)
		return
	new_match()
	print("FUSE_AGENT_READY %d" % server.get_local_port())


func port():
	return server.get_local_port()


func new_match():
	seed(options.seed)
	game.roster.title = false
	while not game.devices.is_empty():
		game.remove_seat(0)
	game.toggle_device(KEYBOARD)
	for level in options.levels:
		game.bots(1, level)
	game.sim.combat.preview = not options.classic
	game.sim.duel.active = not options["old-rules"]
	game.sim.party.fixed_rounds = false
	game.sim.tune.Wins = options.wins
	game.roster.rotation = options.arenas.duplicate()
	game.scripted = {SEAT: 0}
	game.launch()
	ticks = 0
	deal()


# The scene draws bot seeds from the global generator, which effects also use.
# Seed them from the match instead so replays stay exact.
func deal():
	dealt = game.sim.round_no
	for i in game.devices.size():
		if game.devices[i] == game.BOT:
			game.brains[i] = Brain.new(options.seed * 4096 + dealt * 4 + i)


func _process(_dt):
	while server.is_connection_available():
		clients.append({"peer": server.take_connection(), "buffer": PackedByteArray()})
	if busy:
		return
	for client in clients.duplicate():
		var peer = client.peer
		peer.poll()
		if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			clients.erase(client)
			continue
		var available = peer.get_available_bytes()
		if available > 0:
			client.buffer.append_array(peer.get_data(available)[1])
		var end = client.buffer.find(10)
		if end < 0 and client.buffer.size() > 1 << 20:
			clients.erase(client)
			peer.disconnect_from_host()
			continue
		while end >= 0:
			var line = client.buffer.slice(0, end).get_string_from_utf8().strip_edges()
			client.buffer = client.buffer.slice(end + 1)
			end = client.buffer.find(10)
			if line.is_empty():
				continue
			busy = true
			var reply = await respond(line)
			busy = false
			peer.put_data((JSON.stringify(reply) + "\n").to_utf8_buffer())
			if reply.get("closing", false):
				get_tree().quit()
				return


func respond(line):
	var request = JSON.parse_string(line)
	if not request is Dictionary:
		return fail("Send one JSON object per line, for example {\"cmd\": \"state\"}")
	match request.get("cmd", ""):
		"state":
			return {"ok": true, "state": state()}
		"map":
			return {"ok": true, "map": Observe.geometry(game.sim)}
		"step":
			return step(request)
		"screenshot":
			return await screenshot(request)
		"restart":
			var value = request.get("seed", options.seed)
			if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or value != floorf(value):
				return fail("seed must be a whole number")
			options.seed = int(value)
			new_match()
			return {"ok": true, "state": state()}
		"quit":
			return {"ok": true, "closing": true}
		"help":
			return {"ok": true, "commands": HELP, "keys": KEYS, "modes": MODES}
	return fail("Unknown command. Try {\"cmd\": \"help\"}")


func step(request):
	var mask = 0
	var keys = request.get("keys", [])
	if not keys is Array:
		return fail("keys must be a list such as [\"right\", \"jump\"]")
	for key in keys:
		var bit = KEYS.find(str(key).to_lower())
		if bit < 0:
			return fail("Unknown key %s. Keys: %s" % [key, ", ".join(KEYS)])
		mask |= 1 << bit
	var count = request.get("ticks", 1)
	if typeof(count) not in [TYPE_INT, TYPE_FLOAT] or count < 1 or count > LONGEST_STEP or count != floorf(count):
		return fail("ticks must be a whole number from 1 to %d" % LONGEST_STEP)
	var until = str(request.get("until", ""))
	if until != "" and until not in MODES:
		return fail("until must be one of " + ", ".join(MODES))
	var events = []
	var stepped = 0
	game.scripted[SEAT] = mask
	while stepped < int(count):
		# Losing window focus pauses local games. The agent decides instead.
		game.paused = false
		var live = game.mode == "play"
		game.step_game(DT)
		ticks += 1
		stepped += 1
		if live:
			for e in game.sim.events:
				events.append(Observe.event(e, ticks))
		if game.sim.round_no != dealt:
			deal()
		if game.mode == until:
			break
	return {"ok": true, "stepped": stepped, "events": events, "state": state()}


func state():
	var sim = game.sim
	var seats = Observe.players(sim)
	for p in seats:
		p.seat = "agent" if p.id == SEAT else "bot"
		if p.seat == "bot":
			p.level = Brain.LEVELS[game.bot_level(p.id)]
	return {
		"tick": ticks,
		"mode": game.mode,
		"round": sim.round_no,
		"wins_needed": sim.tune.Wins,
		"scores": sim.scores.duplicate(),
		"round_winner": sim.winner if sim.done else -1,
		"champion": sim.champion(),
		"arena": Observe.arena(sim),
		"you": SEAT,
		"players": seats,
		"loot": Observe.loot(sim),
		"shots": Observe.shots(sim)
	}


func screenshot(request):
	if DisplayServer.get_name() == "headless":
		return fail("Screenshots need a display. Start without --headless, for example under xvfb-run.")
	var path = str(request.get("path", "user://agent-%d.png" % ticks))
	# Two frames: one to draw the latest state and one to finish presenting it.
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image = get_viewport().get_texture().get_image()
	var err = image.save_png(path)
	if err != OK:
		return fail("Cannot save %s: %s" % [path, error_string(err)])
	return {"ok": true, "path": ProjectSettings.globalize_path(path), "size": [image.get_width(), image.get_height()]}


func fail(message):
	return {"ok": false, "error": message}
