extends "res://tests/fixtures/scene_suite.gd"

# Drive the headless agent through its TCP protocol inside one process.
const Client = preload("res://tests/fixtures/agent_client.gd")
var client


func run():
	client = Client.new(self)
	var args = ["--opponents", "2", "--levels", "chill,fierce", "--arenas", "sunset relay", "--wins", "2", "--seed", "5"]
	if not await client.start(args):
		check(false, "Connect to the agent")
		quit(failures)
		return
	check(client.agent.port() > 0, "Listen on a free port")
	await opening()
	await commands()
	var first = await full_match()
	var second = await full_match()
	check(first == second, "Replay a whole match from the same seed and steps")
	await client.stop()
	quit(failures)


func send(request):
	var reply = await client.send(request)
	check(reply is Dictionary, "Reply with one JSON object")
	return reply


func opening():
	var s = (await send({"cmd": "state"})).get("state", {})
	check(s.get("mode") == "ready" and s.players.size() == 3, "Start a three-cat match")
	check(s.arena.name == "Sunset Relay" and s.wins_needed == 2, "Apply arena and win target")
	check(s.players[0].seat == "agent" and s.players[2].level == "Fierce", "Seat the agent before the bots")
	var m = (await send({"cmd": "map"})).get("map", {})
	check(m.get("bounds") == [1280.0, 720.0] and m.ledges.size() >= 4, "Describe the stage")
	var reply = await send({"cmd": "step", "ticks": 600, "until": "play"})
	check(reply.ok and reply.state.mode == "play" and reply.stepped < 600, "Stop at the start of play")
	var x = reply.state.players[0].pos[0]
	var tick = reply.state.tick
	reply = await send({"cmd": "step", "keys": ["right"], "ticks": 30})
	var me = reply.state.players[0]
	check(me.pos[0] > x + 40 and me.velocity[0] > 0 and me.facing == 1, "Run right on command")
	check(reply.stepped == 30 and reply.state.tick == tick + 30, "Count ticks")


func commands():
	for bad in [
		{"cmd": "step", "keys": ["sideways"]},
		{"cmd": "step", "ticks": 0},
		{"cmd": "step", "ticks": 1.5},
		{"cmd": "step", "until": "lunch"},
		{"cmd": "restart", "seed": "x"},
		{"cmd": "teleport"},
		[1, 2]
	]:
		var reply = await send(bad)
		check(not reply.ok and reply.error != "", "Refuse " + JSON.stringify(bad))
	var shot = await send({"cmd": "screenshot", "path": "user://never.png"})
	check(not shot.ok and "display" in shot.error, "Explain that screenshots need a display")
	var help = await send({"cmd": "help"})
	check(help.ok and help.keys.size() == 10 and "step" in help.commands, "List commands and keys")


func full_match():
	await send({"cmd": "restart", "seed": 5})
	var knockouts = 0
	var reply = {}
	for chunk in 20:
		reply = await send({"cmd": "step", "keys": ["left"] if chunk % 2 else [], "ticks": 1800, "until": "over"})
		knockouts += reply.events.filter(func(e): return e.kind == "ko").size()
		if reply.state.mode == "over":
			break
	var s = reply.state
	check(s.mode == "over" and s.champion >= 0 and s.scores[s.champion] == 2, "Play a match to the podium")
	check(knockouts >= 2, "Report knockouts as events")
	return s
