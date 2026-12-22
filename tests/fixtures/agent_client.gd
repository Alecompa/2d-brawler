extends RefCounted

# A JSON-lines client for the headless agent inside a test's own process.
# Each wait yields frames so the agent's server can answer.
const Headless = preload("res://code/headless/headless.gd")
const Agent = preload("res://code/headless/agent.gd")
var tree
var peer = StreamPeerTCP.new()
var buffer = PackedByteArray()
var game
var agent


func _init(scene_tree):
	tree = scene_tree


# Load the arena with default settings and attach an agent on a free port.
func start(args):
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = ""
	tree.root.add_child(game)
	agent = Agent.new(game, Headless.parse("agent", ["--port", "0"] + args))
	game.add_child(agent)
	peer.connect_to_host("127.0.0.1", agent.port())
	for i in 600:
		await tree.process_frame
		peer.poll()
		if peer.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			return true
	return false


func send(request):
	peer.put_data((JSON.stringify(request) + "\n").to_utf8_buffer())
	for i in 600:
		await tree.process_frame
		peer.poll()
		var available = peer.get_available_bytes()
		if available > 0:
			buffer.append_array(peer.get_data(available)[1])
		var end = buffer.find(10)
		if end >= 0:
			var line = buffer.slice(0, end).get_string_from_utf8()
			buffer = buffer.slice(end + 1)
			return JSON.parse_string(line)
	return {"ok": false, "error": "No reply to " + JSON.stringify(request), "state": {}, "events": []}


# Leave the podium and stop sound players so the engine exits cleanly.
func stop():
	peer.disconnect_from_host()
	game.lobby()
	for player in game.mixer.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	await tree.create_timer(0.3).timeout
