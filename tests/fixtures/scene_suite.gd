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


# Rounds end with the last knockout, as they did before the duel rules. The
# duel suite covers the win fuse and the longer rest.
static func quick_rounds(sim):
	for rule in ["Win fuse", "Long rest"]:
		if not sim.duel.disabled.has(rule):
			sim.duel.toggle(rule)
