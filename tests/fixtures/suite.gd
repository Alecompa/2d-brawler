extends RefCounted

# One instance per headless suite. Implement run() and return failures.
const DT = 1.0 / 120
var checks = 0
var failures = 0


func check(ok, label):
	checks += 1
	if not ok:
		push_error(label)
		failures += 1
