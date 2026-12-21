extends RefCounted


static func enabled():
	return OS.get_environment("FUSE_CAPTURE") == "1"


static func save(frame, name):
	if not enabled():
		return OK
	var result = frame.save_png("user://" + name + ".png")
	if result != OK:
		push_error("Failed to save " + name)
	return result
