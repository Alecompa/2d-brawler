extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Arena = preload("res://scenes/arena.tscn")
var failures = 0


func _initialize():
	run.call_deferred()


func view():
	var game = Arena.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.muted = true
	game.roster.title = false
	game.mode = "play"
	return game


func inventory(s):
	var rows = [s.combat.preview, s.winner, s.scores, s.fixed_count, s.stations.keys()]
	for p in s.players:
		rows.append([p.id, p.alive, p.gun, p.ammo, p.bubble > 0, p.wind > 0])
	for item in s.loot:
		rows.append([item.fixed, item.gun, item.ammo, item.wait > 0])
	for shot in s.shots:
		rows.append([shot.uid, shot.owner, shot.gun, shot.thrown])
	return rows


func run():
	var host = view()
	var guest = view()
	var id = guest.multiplayer.get_unique_id()
	host.devices = [-2, host.net.REMOTE - id]
	host.collection.looks[0] = host.Closet.preset(6)
	host.collection.looks[1] = [2, 0, 0, 1, 1, 0, 0]
	host.net.role = "host"
	guest.net.role = "client"
	# Route the real compressed wire payload directly to the decoder.
	host.net.lag = 50
	host.net.links[id] = {ack = 0, stamp = 0}
	var s = host.sim
	s.combat.preview = true
	for left in Sim.GUNS.size():
		for right in Sim.GUNS.size():
			s.start(2, 73, Sim.TRAINING)
			host.net.generation += 1
			for p in s.players:
				p.pos = Vector2(470 + 100 * p.id, 632)
				p.last_pos = p.pos
				p.gun = left if p.id == 0 else right
				p.ammo = s.LOAD[p.gun]
			for tick in 25:
				var bits = Sim.FIRE if tick == 0 else 0
				s.tick([bits, bits], 1.0 / 120)
				if tick in [0, 24]:
					host.net.clock += 2
					host.net.publish()
					guest.net.snapshot(host.net.outbox.pop_front()[2])
					if inventory(s) != inventory(guest.sim) or host.collection.looks != guest.collection.looks:
						push_error("Snapshot mismatch %d vs %d at %d" % [left, right, tick])
						failures += 1
	print("Weapon snapshots: ", guest.net.received, " received, ", failures, " failures")
	host.net.role = "local"
	guest.net.role = "local"
	host.free()
	guest.free()
	quit(int(failures > 0))
