extends "res://tests/fixtures/scene_suite.gd"

# With a display, the agent saves the window as the player sees it.
const Client = preload("res://tests/fixtures/agent_client.gd")


func run():
	var client = Client.new(self)
	if not await client.start(["--arenas", "frozen harbour", "--seed", "3"]):
		check(false, "Connect to the agent")
		quit(failures)
		return
	await client.send({"cmd": "step", "ticks": 600, "until": "play"})
	await client.send({"cmd": "step", "keys": ["right"], "ticks": 40})
	var path = "user://agent-shot-%d.png" % OS.get_process_id()
	var reply = await client.send({"cmd": "screenshot", "path": path})
	check(reply.ok, "Save a screenshot: " + str(reply.get("error", "")))
	var image = Image.load_from_file(ProjectSettings.globalize_path(path)) if reply.ok else null
	var window = DisplayServer.window_get_size()
	check(image != null and image.get_size() == window, "Capture the whole window")
	if image:
		var colours = {}
		for y in range(0, image.get_height(), 16):
			for x in range(0, image.get_width(), 16):
				colours[image.get_pixel(x, y).to_rgba32()] = true
		check(colours.size() > 20, "Draw the arena, not a blank frame")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await client.stop()
	quit(failures)
