extends SceneTree
# Deterministic two-way transport. Exercise production packet encoding, input
# sampling, gameplay, reconciliation and interpolation without wall-clock sleeps.
var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


class ScriptedInput extends "res://code/ui/bindings.gd":
	var keys = 0

	func mask(_id):
		return keys


func _initialize():
	run.call_deferred()


func scene():
	var g = load("res://scenes/arena.tscn").instantiate()
	g.bindings = ScriptedInput.new()
	g.bindings.path = "user://latency-test.cfg"
	root.add_child(g)
	g.muted = true
	g.set_process(false)
	g.set_physics_process(false)
	g.roster.home.go(g, "lobby")
	g.toggle_device(-2)
	# Hold packets in the production outbox until schedule() takes them.
	g.net.lag = 100000
	return g


func schedule(net, packets, frame, delay, noisy, rng):
	for entry in net.outbox:
		if noisy and rng.randf() < 0.05:
			continue
		var variation = rng.randi_range(-2, 2) if noisy else 0
		packets.append([frame + delay + variation, entry[2]])
	net.outbox.clear()


func p95(samples):
	samples.sort()
	return samples[int(samples.size() * 0.95)]


func trial(delay, noisy):
	var server = scene()
	var guest = scene()
	var host = server.net
	var client = guest.net
	var rng = RandomNumberGenerator.new()
	rng.seed = 98765
	host.role = "host"
	host.connected(1)
	server.sim.practice = true
	server.sim.start(2, 741, 0)
	server.mode = "play"
	server.reset_view()
	client.role = "client"
	client.pad = -2
	client.last_receive = client.now()
	var uplink = []
	var downlink = []
	var backlog = []
	var errors = []
	var corrections = []
	var cost = []
	var distance = []
	var link = host.links[1]
	var sent = []
	var taps = []
	var prev = 0
	var count = 0
	for tick in 1500:
		var start = Time.get_ticks_usec()
		var s = server.sim
		server.bindings.keys = s.RIGHT if tick % 130 < 65 else s.LEFT
		guest.bindings.keys = s.LEFT if tick % 110 < 55 else s.RIGHT
		if tick % 119 == 20:
			guest.bindings.keys |= s.JUMP
		if tick % 173 == 65:
			guest.bindings.keys |= s.DASH
		if guest.bindings.keys & (s.JUMP | s.DASH):
			sent.append(tick)
		while uplink and uplink.front()[0] <= tick:
			# Direct calls have sender zero. The offline guest has peer ID one.
			host.links[0] = link
			host.command(uplink.pop_front()[1])
			host.links.erase(0)
		server._physics_process(host.STEP)
		if server.bits[1] & ~prev & (s.JUMP | s.DASH):
			check(not sent.is_empty(), "Duplicate tap")
			if sent:
				taps.append(tick - sent.pop_front())
		prev = server.bits[1]
		schedule(host, downlink, tick, delay, noisy, rng)
		while downlink and downlink.front()[0] <= tick:
			var packet = downlink.pop_front()[1]
			packet[1] = 0
			var last_frame = client.last_frame
			client.snapshot(packet)
			if client.last_frame > last_frame:
				client.rtt = roundi(2000.0 * delay / 120)
				client.inbound.ping = client.rtt
				if tick > 100:
					corrections.append(client.error_px)
		guest._physics_process(client.STEP)
		schedule(client, uplink, tick, delay, noisy, rng)
		if tick == 100 and (guest.sim.players.size() != 2 or client.own != 1):
			check(false, "Guest failed to join")
			return
		if tick > 100:
			cost.append(Time.get_ticks_usec() - start)
			backlog.append(link.latest - link.ack)
			var remote = client.Presentation.sample(guest.sim.players[0], 1.0)
			distance.append(remote.distance_to(s.players[0].pos) * 0.25)
			errors.append(guest.sim.players[1].pos.distance_to(s.players[1].pos) * 0.25)
			count += int(s.players[1].alive)
	check(count > 1200, "Training trace stopped")
	check(sent.is_empty() and taps.size() == 22, "One-tick jump or dash lost")
	if taps.is_empty() or corrections.is_empty():
		check(false, "Missing input or snapshot stream")
		return
	check(p95(taps) <= delay + 5, "Taps stuck behind held movement")
	check(p95(backlog) <= 2, "Backlog accumulated")
	check(p95(distance) < 5.0, "Remote display lag")
	check(p95(corrections) < 4.0, "Large prediction corrections")
	print("NET BENCH rtt=", roundi(2000.0 * delay / 120), " noisy=", noisy,
		" tap_p95_ticks=", p95(taps),
		" tap_mean_ms=", snappedf(float(taps.reduce(func(a, b): return a + b, 0)) * 1000 / (120 * taps.size()), 0.1),
		" backlog_p95=", p95(backlog), " correction_p95=", p95(corrections),
		" remote_p95=", p95(distance), " local_lead_p95=", p95(errors),
		" tick_us_p95=", p95(cost), " host_frames_alive=", count)
	host.role = "local"
	client.role = "local"
	server.free()
	guest.free()


func edge_checks():
	var server = scene()
	var net = server.net
	net.role = "host"
	net.connected(0)
	var mask = server.sim.FIRE
	var device = net.REMOTE
	net.command([net.generation, 8, 0, PackedInt32Array([0, 0, 0, 0, mask, 0, mask, 0]), 0, 0])
	for expected in [mask, 0, mask, 0]:
		check(net.remote_keys(device) == expected, "Recovered rapid fire and release in order")
	net.command([net.generation, 6, 0, PackedInt32Array([mask]), 0, 0])
	check(net.remote_keys(device) == 0, "Late duplicate ignored")
	net.command([net.generation, 10, 0, PackedInt32Array([0, mask]), 0, 0])
	check(net.remote_keys(device) == mask, "New press replaces redundant hold")
	net.reset_round()
	check(net.remote_keys(device) == 0, "No held input across rounds")
	net.role = "local"
	server.free()


func visual_checks():
	var motion = preload("res://code/network/presentation.gd")
	var prior = {pos = Vector2.ZERO, alive = true}
	var local = {pos = Vector2(12, 0), alive = true}
	motion.reconcile(local, prior)
	check(motion.sample(local, 1.0) == prior.pos, "Small correction popped")
	local.pos.x += 4.0
	motion.advance_local(local)
	check(local.pos.x == 16 and local.display.x > 4 and local.display.x < 16, "Movement during correction")
	var warp = {pos = Vector2(200, 0), last_pos = Vector2(200, 0), alive = true}
	motion.reconcile(warp, prior)
	check(not warp.has("display"), "Teleport must snap")
	var remote = {pos = Vector2(8, 0), last_pos = Vector2(8, 0)}
	check(motion.track(remote, prior, 2, 100, false), "Remote movement tracked")
	for i in 8:
		motion.advance_remote(remote)
	check(remote.pos.x == 8 and remote.display.x == 28, "Capped lead leaves authority untouched")
	check(remote.display_from == remote.display, "Stall must freeze")
	check(not motion.track(remote, prior, 12, 100, false), "Long gap must snap")
	var shot = {uid = 1, pos = Vector2(4, 0)}
	motion.track(shot, prior, 2, 100, true)
	for i in 5:
		motion.advance_remote(shot)
	check(shot.display.x == 8 and shot.pos.x == 4, "Projectile advances at most two ticks")


func run():
	edge_checks()
	visual_checks()
	for delay in [5, 6]:
		for noisy in [false, true]:
			trial(delay, noisy)
	quit(int(failures > 0))
