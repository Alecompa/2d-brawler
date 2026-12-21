extends SceneTree

# Pure suites share one engine startup, but each gets a fresh instance.
func _initialize():
	var failed = false
	for path in OS.get_cmdline_user_args():
		var start = Time.get_ticks_msec()
		print("Running ", path)
		var suite = load("res://" + path)
		if suite == null or not suite.can_instantiate():
			push_error("Cannot load " + path)
			failed = true
			continue
		var result = suite.new().run()
		if typeof(result) != TYPE_INT or result != 0:
			push_error("Failed " + path)
			failed = true
		print(path, " ", Time.get_ticks_msec() - start, " ms")
	print("Batch complete")
	quit(int(failed))
