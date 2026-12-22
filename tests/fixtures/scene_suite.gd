extends SceneTree

# Scene tests get a private Godot process. Each run() owns its async work
# and exits with quit(failures), including after rendering or input events.
var failures = 0


func _initialize():
	call_deferred("run")


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1
