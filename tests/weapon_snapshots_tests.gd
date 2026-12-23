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
		rows.append(
			[
				p.id,
				p.alive,
				p.gun,
				p.ammo,
				p.bubble > 0,
				p.wind > 0,
				p.magnet_target,
				roundi(1000 * p.stun),
				roundi(1000 * p.stomp_guard),
				roundi(1000 * p.flop),
				roundi(1000 * p.rise),
				p.perfect
			]
		)
	for item in s.loot:
		rows.append([item.fixed, item.gun, item.ammo, item.wait > 0])
	for shot in s.shots:
		rows.append([shot.uid, shot.owner, shot.gun, shot.thrown, shot.get("field", -1)])
	return rows


# Exercise the positional settings lists with non-default values. A round
# trip with two freshly created matches cannot catch an omitted assignment.
func check_settings(host, guest):
	var s = host.sim
	s.tune["Wins"] = 11
	s.tune["Speed"] = 630
	s.movement.values["Crush width"] = 56
	s.movement.values["Dash speed"] = 1800
	s.combat.values["Throw speed"] = 1450
	s.combat.values["Float ms"] = 2300
	s.duel.values["Knock"] = 420
	s.duel.values["Hunt %"] = 35
	s.party.rules["Glitches"] = 3
	s.party.rules["Overcharge"] = false
	host.net.clock += 2
	host.net.publish()
	var packet = host.net.outbox.pop_front()[2]
	var raw = bytes_to_var(packet[2].decompress(packet[3], FileAccess.COMPRESSION_ZSTD))
	if (
		raw.size() != 39 or raw[0] != 30 or raw[10] != s.tune.values()
		or raw[16] != s.movement.values.values() or raw[18] != s.combat.values.values()
		or raw[22] != s.party.rules.values() or raw[37] != [s.duel.active, s.duel.values.values(), s.duel.disabled]
	):
		push_error("Protocol 30 settings layout changed")
		failures += 1
	guest.net.snapshot(packet)
	var remote = guest.sim
	if (
		s.tune != remote.tune or s.movement.values != remote.movement.values
		or s.combat.values != remote.combat.values or s.party.rules != remote.party.rules
	):
		push_error("Live settings did not survive snapshot")
		failures += 1


func check_chase(host, guest):
	var s = host.sim
	s.potato.active = true
	s.start(2, 91, 0)
	host.net.generation += 1
	s.players[1].pos = s.players[0].pos
	s.tick([0, 0], 1.0 / 120)
	for i in 2:
		if i:
			s.potato.ticks = 1
			s.tick([0, 0], 1.0 / 120)
			host.mode = "result"
		host.net.clock += 2
		host.net.events.clear()
		host.net.publish()
		var packet = host.net.outbox.pop_front()[2]
		guest.net.snapshot(packet)
		guest.net.snapshot(packet)
		if guest.sim.potato.snapshot() != s.potato.snapshot():
			push_error("Lost Party state without effects")
			failures += 1
		var raw = bytes_to_var(packet[2].decompress(packet[3], FileAccess.COMPRESSION_ZSTD))
		for bad in [[s.potato.TAG, [0]], ["unknown", s.potato.snapshot()]]:
			raw[host.net.Wire.COUNT] = bad
			if host.net.Wire.compatible(raw):
				push_error("Accepted malformed Party state")
				failures += 1
		raw.pop_back()
		raw[0] -= 1
		if host.net.Wire.compatible(raw):
			push_error("Accepted incompatible protocol")
			failures += 1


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
	s.start(2, 73, Sim.Arenas.FREIGHT)
	host.net.generation += 1
	var cat = s.players[0]
	cat.pos = Vector2(640, 460)
	for tick in 95:
		var action = Sim.GRAB if tick == 0 else Sim.THROW if tick == 3 else 0
		s.tick([action, 0], 1.0 / 120)
		host.net.clock += 2
		host.net.publish()
		guest.net.snapshot(host.net.outbox.pop_front()[2])
		if inventory(s) != inventory(guest.sim) or guest.sim.map != Sim.Arenas.FREIGHT:
			push_error("Parcel snapshot mismatch at %d" % tick)
			failures += 1
			break
	if not s.loot.any(func(item): return not item.fixed and item.gun != s.Combat.BOX):
		push_error("No unpacked weapon in snapshots")
		failures += 1
	const Clips = preload("res://tests/fixtures/trick_clips.gd")
	const Final = preload("res://tests/fixtures/final_clips.gd")
	var saw_field = false
	for name in Clips.TICKS.keys() + ["bank-shot"]:
		var source = Final if name == "bank-shot" else Clips
		source.stage(s, name)
		host.net.generation += 1
		for i in source.TICKS[name]:
			s.tick(source.controls(name, i), 1.0 / 120)
			if i % 2 == 0:
				host.net.clock += 2
				host.net.publish()
				guest.net.snapshot(host.net.outbox.pop_front()[2])
				if guest.sim.shots.any(func(shot): return shot.has("field")):
					saw_field = true
				if inventory(s) != inventory(guest.sim):
					push_error("Trick snapshot mismatch %s at %d" % [name, i])
					failures += 1
					break
			if s.done:
				break
	if not saw_field:
		push_error("Missing field on guest")
		failures += 1
	check_settings(host, guest)
	check_chase(host, guest)
	print("Weapon snapshots: ", guest.net.received, " received, ", failures, " failures")
	host.net.role = "local"
	guest.net.role = "local"
	host.free()
	guest.free()
	quit(int(failures > 0))
