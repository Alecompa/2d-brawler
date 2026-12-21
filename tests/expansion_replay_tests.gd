extends SceneTree

const Arena = preload("res://scenes/arena.tscn")
const Maps = preload("res://assets/maps/arenas.gd")
const STEP = 1.0 / 120
var failures = 0


func _initialize():
	run.call_deferred()


func check_replay(game):
	var frame = game.highlights.record(game)
	var view = game.highlights.view
	view.load_frame(game, frame, Vector2.ZERO, 0)
	var s = game.sim
	if (
		view.sim.machines.surfaces != s.machines.surfaces
		or view.collection.looks != game.collection.looks
	):
		return false
	for p in view.sim.players:
		var live = s.players[p.id]
		if not p.pos.is_finite() or not p.v.is_finite():
			return false
		if p.gun != live.gun or p.bubble != live.bubble or p.submerged != live.submerged:
			return false
		if p.flop != live.flop or p.stun != live.stun or p.perfect != live.perfect:
			return false
	return view.sim.combat.preview == s.combat.preview and view.sim.shots == s.shots


func run():
	var game = Arena.instantiate()
	game.bindings.path = "user://integration-%d.cfg" % OS.get_process_id()
	game.mixer.settings_path = game.bindings.path
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.muted = true
	game.mode = "play"
	game.devices = [-2, -3, -3, -3]
	var s = game.sim
	s.combat.preview = true
	s.practice = true
	var frames = 0
	var looks = game.Closet.NAMES.size() - 1
	# Rotate all weapons and outfits through each map. Keep playing after
	# knockouts so even the longest hazards have time to complete a cycle.
	for stage in Maps.TRAINING:
		for batch in ceili(maxi(looks, s.GUNS.size()) / 4.0):
			s.start(4, 707 + batch, stage)
			game.reset_view()
			var bots = []
			for p in s.players:
				var k = batch * 4 + p.id
				game.collection.looks[p.id] = game.Closet.preset(1 + k % looks)
				p.gun = k % s.GUNS.size()
				p.ammo = s.LOAD[p.gun]
				var bot = game.Brain.new(231 + k)
				bot.level = 1 + p.id % 2
				bots.append(bot)
			for tick in 9 * 120:
				var bits = []
				for p in s.players:
					bits.append(bots[p.id].controls(s, p, STEP))
				s.tick(bits, STEP)
				if tick % 30 == 29:
					frames += 1
					if not check_replay(game):
						push_error(
							"Replay mismatch on %s batch %d tick %d" % [s.NAMES[stage], batch, tick]
						)
						failures += 1
						break
	game.free()
	print("Expansion replays: ", frames, " frames, ", failures, " failures")
	quit(int(failures > 0))
