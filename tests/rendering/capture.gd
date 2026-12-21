extends RefCounted


# Each graphics suite runs in its own process. Reproduce the same starting
# arena, bot choices and debris, then let the test advance the exact frame.
static func manual_frames(game):
	seed(737)
	game.set_process(false)
	game.set_physics_process(false)


static func enabled():
	return OS.get_environment("FUSE_CAPTURE") == "1"


static func save(frame, name):
	if not enabled():
		return OK
	var result = frame.save_png("user://" + name + ".png")
	if result != OK:
		push_error("Failed to save " + name)
	return result
