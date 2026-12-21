extends SceneTree

const Ledger = preload("res://code/gameplay/arcade/ledger.gd")
const Delivery = preload("res://assets/arcade/delivery.gd")
var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func branches():
	var routes = {}
	var orders = {}
	for n in 36:
		var stops = Delivery.generate(n)
		check(stops == Delivery.generate(n), "Stable offers for a ticket")
		orders[stops.yard.exits.front()] = true
		var choices = {}
		for a in stops.yard.exits:
			check(stops[a].exits == ["train"] and stops[a].reward >= 0, "Train kit")
			for b in stops.train.exits:
				for c in stops.crane.exits:
					var key = "/".join([a, b, c])
					choices[key] = true
					routes[key] = true
					check(stops[b].reward >= 0 and stops[c].reward >= 0, "Both kits exist")
		check(choices.size() == 8, "Three forks on every ticket")
		var old = Delivery.generate(n, false)
		check("harbour" not in old.train.exits and "petal" not in old.crane.exits, "Legacy offers")
	check(orders.size() == 2, "Both fork orders")
	check(routes.size() == 18, "All full routes reachable")


func ranks():
	var r = g.arcade
	r.stamps = 8
	r.punches = 0
	r.first = 6
	check(r.rank_name() == "C" and r.score() == 9500, "Two different retries")
	r.first = 7
	check(r.rank_name() == "B" and r.score() == 9750, "Two retries at one stop")
	var book = Ledger.new(-1)
	var save = {hard = true, mixed = true, seed = 12, route = "", stamps = 1,
		punches = 1, ticks = 123, first = 1}
	check(book.record("market/orbit", 7250, 330, 2, "S"), "Five-stop score")
	check(not book.unlocked() and not book.toggle_uniform() and not book.save(save), "Gate")
	check(book.record("market/harbour/petal", 11000, 400, 2, "A"), "Unlock")
	check(book.save(save) and book.toggle_uniform(), "Unlocked save and outfit")
	book = Ledger.new(-1)
	check(book.uniform and book.checkpoint == save, "Outfit preserves ticket")
	check(book.record("market/harbour/petal", 11000, 410, 3, "S"), "Better rank")
	check(book.record("market/harbour/petal", 11000, 380, 4, "A") and not book.new_best, "Keep S")
	for key in ["market/storm/petal", "freight/orbit/canyon", "freight/storm/petal",
			"freight/harbour/concert"]:
		book.record(key, 11000, 390, 5, "S")
	book.record("night/market/harbour/petal", 10500, 360, 12, "S")
	var board = Ledger.new(-1)
	var rows = board.leaders(false)
	check(rows.size() == 5 and rows[0].ticks == 390 and rows[4].seed == 3, "Sort by time")
	check(board.leaders(true).size() == 1, "Separate leaderboards")
	var original = r.ledger
	r.ledger = board
	r.scores(g)
	r.focus = 1
	r.choose(g)
	check(r.board_offset == 4, "Next page")
	r.choose(g)
	check(r.board_offset == 0, "Wrap")
	r.close_scores(g)
	r.ledger = original


func sweeps():
	var r = g.arcade
	r.hard = true
	for hits in 3:
		for x in [220, 1060]:
			r.start_stop(g, "roof")
			var s = g.sim
			var b = s.roof
			b.hits = hits
			b.change("sweep", 120)
			b.age = 36
			check(b.from_right() == (hits == 2), "Reverse only at last seal")
			var p = s.players[0]
			p.pos.x = x
			b.after_tick(s)
			check(p.alive == ((x > 640) != b.from_right()), "Hit on lit side only")


func music():
	var m = g.mixer
	var r = g.arcade
	r.hard = false
	r.new_run(g)
	var mix = r.music
	# Headless Godot does not auto-load the soundtrack.
	for title in m.TRACKS:
		var stream = AudioStreamMP3.new()
		stream.data = FileAccess.get_file_as_bytes(m.TRACKS[title])
		check(stream.get_length() > 0.0, title)
		m.tracks[title] = stream
	g.muted = false
	m.play_song("Signal Rush")
	mix.update(g, r, 0.1)
	check(mix.gain > 0 and mix.gain < 1 and m.title == "Signal Rush", "Fade before change")
	var songs = ["Mango Static", "Mango Static", "Midnight Express", "Satellite Fever",
		"Slag Hammer", "Voltage Alley", "Voltage Alley", "Signal Rush", "Lantern Run"]
	for i in songs.size():
		r.stamps = i
		for j in 80:
			mix.update(g, r, 1.0 / 60)
		check(m.title == songs[i] and is_equal_approx(mix.gain, 0.68), "District %d" % i)
	r.page = "ending"
	mix.update(g, r, 0.5)
	check(is_equal_approx(mix.gain, 0.26), "Make space for sunrise")
	r.hard = true
	r.new_run(g)
	mix.update(g, r, 1)
	check(m.title == "Voltage Alley", "Night intro")
	m.play_song("Satellite Fever")
	r.page = "retry"
	mix.update(g, r, 1)
	check(m.title == "Satellite Fever", "Manual skip lasts over retry")
	g.mode = "play"
	g.paused = true
	mix.update(g, r, 1)
	check(is_equal_approx(mix.gain, 0.26), "Pause duck")
	g.paused = false
	mix.update(g, r, 1)
	check(is_equal_approx(m.music.volume_db, m.gain("Music")), "Restore volume")
	g.muted = true
	r.stamps = 2
	mix.update(g, r, 1)
	check(m.music.stream_paused and m.music.volume_db <= -99, "Mute across transitions")


func run():
	Ledger.prefix = "user://test-shifts"
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.roster.home.start_arcade(g)
	branches()
	ranks()
	sweeps()
	music()
	print("Arcade shifts: ", failures, " failures")
	quit(failures)
