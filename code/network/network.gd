extends Node
# Host owns the simulation. Remote seats are encoded below the local device IDs.
const PORT = 28741
const Presentation = preload("res://code/network/presentation.gd")
const Traffic = preload("res://code/network/traffic.gd")
const Overlay = preload("res://code/ui/connection_panel.gd")
var inbound = Traffic.new()
var peer_stats = PackedInt32Array()
var show_players = false
var pps = 0
var last_count = 0
const Wire = preload("res://code/network/snapshot.gd")
var local_seats = []
var local_looks = []
const STEP = 1.0 / 120
const REMOTE = -10
var game
var steam = preload("res://code/network/steam_session.gd").new()
var role = "local"
var address = ""
var editing = false
var panel = false
var notice = ""
var expires = 0
var addresses = []
var saved = []
var saved_tune = {}
var saved_starter
var saved_rotation
var saved_party
var saved_combat
var saved_movement
var links = {}
var generation = 0
var clock = 0
var last_frame = -1
var last_receive = 0
var own = -1
var pad = null
var joined_seat = -1
var serial = 0
var pending = {}
var events = []
var lag = 0
var loss = 0
var outbox = []
var rtt = 0
var error_px = 0.0
var received = 0
var skipped = 0
var rate = 0
var bytes = 0
var drops = 0
var blends = []
var rng = RandomNumberGenerator.new()
var peak = 0


func _ready():
	game = get_parent()
	multiplayer.peer_connected.connect(connected)
	multiplayer.peer_disconnected.connect(disconnected)
	multiplayer.connection_failed.connect(failed)
	multiplayer.server_disconnected.connect(failed)
	multiplayer.peer_authenticating.connect(steam.authenticating)
	multiplayer.peer_authentication_failed.connect(steam.auth_failed)
	steam.setup(self)


func _exit_tree():
	if steam.active():
		multiplayer.multiplayer_peer.close()
	steam.shutdown()


func now():
	return Time.get_ticks_msec()


func say(msg):
	notice = msg
	expires = now() + 4000


# Values describe each guest's route to the host. A local seat has no RTT.
func reading(seat):
	var unknown = Vector3i(-1, -1, -1)
	if seat < 0 or seat >= game.devices.size() or game.devices[seat] > REMOTE:
		return unknown
	if role == "host":
		var link = links.get(REMOTE - game.devices[seat])
		if not link or not link.has("metrics"):
			return unknown
		var ms = -2 if now() - link.seen > 1200 else link.metrics.ping
		return Vector3i(ms, link.metrics.loss_percent(), link.down_loss)
	if seat * 3 + 2 >= peer_stats.size():
		return unknown
	var stats = Vector3i(peer_stats[3 * seat], peer_stats[3 * seat + 1], peer_stats[3 * seat + 2])
	if seat == own:
		stats.x = inbound.ping
		stats.z = inbound.loss_percent()
	if now() - last_receive > 1200:
		stats.x = -2
	return stats


func connection_table():
	var data = PackedInt32Array()
	for i in game.devices.size():
		var stats = reading(i)
		data.append(stats.x)
		data.append(stats.y)
		data.append(stats.z)
	return data


func jitter_ms():
	var jitter = inbound.jitter
	for link in links.values():
		if link.has("metrics"):
			jitter = maxf(jitter, link.metrics.jitter)
	return roundi(jitter)


func reset_metrics():
	inbound = Traffic.new()
	peer_stats.clear()
	show_players = false
	pps = 0
	last_count = 0
	error_px = 0.0


func open_session(server):
	if role != "local" or game.mode != "lobby" or steam.busy():
		return
	if not server and (not address.is_valid_ip_address() or ":" in address):
		say("ENTER A VALID IPV4 ADDRESS")
		return
	if not server:
		var locals = game.devices.filter(func(d): return d >= -2)
		if locals.is_empty():
			editing = false
			say("JOIN WITH A PAD OR 1 / 2 FIRST")
			return
		pad = locals[0]
	var transport = ENetMultiplayerPeer.new()
	var err = transport.create_server(PORT, 8) if server else transport.create_client(address, PORT)
	if err != OK:
		say("CANNOT OPEN UDP PORT" if server else "JOIN FAILED")
		return
	attach(server, transport, false)
	if not server:
		game.ui.open("Connecting")


func attach(server, transport, online):
	saved = game.devices.duplicate()
	saved_tune = game.sim.tune.duplicate()
	saved_movement = game.sim.movement
	saved_party = game.sim.party
	saved_starter = game.sim.starter
	saved_rotation = game.roster.rotation.duplicate()
	saved_combat = game.sim.combat
	if not server:
		game.wardrobe.clear()
		joined_seat = saved.find(pad)
		local_seats = game.collection.seats.duplicate()
		local_looks = game.collection.looks.duplicate(true)
		game.collection.seats.fill(-1)
		game.collection.looks.fill(game.Closet.EMPTY)
		game.sim.party = preload("res://code/gameplay/party.gd").new()
		game.sim.combat = preload("res://code/gameplay/combat.gd").new()
		game.sim.movement = preload("res://code/gameplay/movement.gd").new()
	role = "host" if server else "client"
	editing = false
	last_receive = now()
	last_frame = -1
	clock = 0
	serial = 0
	generation = 0
	received = 0
	skipped = 0
	drops = 0
	rtt = 0
	bytes = 0
	rate = 0
	peak = 0
	reset_metrics()
	notice = ""
	error_px = 0
	multiplayer.server_relay = false
	multiplayer.auth_callback = steam.authenticate if online else Callable()
	multiplayer.auth_timeout = 8.0 if online else 3.0
	addresses.clear()
	multiplayer.multiplayer_peer = transport
	if server and online:
		game.lobby()
	elif server:
		for ip in IP.get_local_addresses():
			if not ":" in ip and not ip.begins_with("127.") and not ip.begins_with("169.254."):
				if ip.begins_with("100."):
					addresses.push_front(ip)
				else:
					addresses.append(ip)
		game.lobby()
		panel = true
	else:
		game.set_debug(false)
		panel = false
		game.devices = []
		game.lobby()


func leave(reason = "DISCONNECTED"):
	if game.ui.page == "Connecting":
		game.ui.open("")
	if steam.active() or steam.busy() or steam.invitation:
		steam.clear()
		game.ui.open("")
		if role == "local":
			pad = null
			say(reason)
	if role == "local":
		return
	if role == "host":
		for i in range(game.devices.size() - 1, -1, -1):
			if game.devices[i] <= REMOTE:
				game.remove_seat(i)
		saved = game.devices.duplicate()
	else:
		game.wardrobe.clear()
		if own >= 0 and joined_seat >= 0:
			var profile = game.collection.seats[own]
			if profile >= 0 and profile == local_seats[joined_seat]:
				local_looks[joined_seat] = game.collection.profiles[profile].look.duplicate()
		game.collection.seats = local_seats
		game.collection.looks = local_looks
		game.sim.tune = saved_tune
		game.sim.starter = saved_starter
		game.roster.rotation = saved_rotation
	role = "local"
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	multiplayer.auth_callback = Callable()
	multiplayer.auth_timeout = 3.0
	links.clear()
	reset_metrics()
	pending.clear()
	outbox.clear()
	events.clear()
	blends.clear()
	panel = false
	own = -1
	joined_seat = -1
	game.roster.remote_colors = 0
	pad = null
	game.devices = saved.duplicate()
	game.sim.movement = saved_movement
	game.sim.combat = saved_combat
	game.sim.party = saved_party
	game.lobby()
	say(reason)


# Don't replace the active transport inside SceneMultiplayer.poll().
func reject(reason):
	var peer = multiplayer.multiplayer_peer
	var finish = func():
		if role == "client" and multiplayer.multiplayer_peer == peer:
			leave(reason)
	finish.call_deferred()


func failed():
	if role == "client":
		reject("HOST UNREACHABLE OR DISCONNECTED")


func connected(id):
	if steam.active() and not steam.admitted(id):
		multiplayer.disconnect_peer(id)
		return
	if role != "host" or links.has(id):
		return
	if game.mode != "lobby" or game.devices.size() >= 4:
		refuse.rpc_id(id, "LOBBY FULL OR MATCH IN PROGRESS")
		if steam.active():
			multiplayer.disconnect_peer(id)
		return
	links[id] = {ack = 0, latest = 0, queue = {}, held = 0, stamp = 0, seen = now(),
		metrics = Traffic.new(), down_loss = -1}
	game.devices.append(REMOTE - id)
	game.lobby()
	say("PLAYER JOINED")


@rpc("authority", "call_remote", "reliable")
func refuse(reason):
	if role == "client":
		reject(reason)


func disconnected(id):
	steam.identities.erase(id)
	if role != "host" or not links.has(id):
		return
	links.erase(id)
	game.roster.selecting_color.erase(REMOTE - id)
	var i = game.devices.find(REMOTE - id)
	if i < 0:
		return
	if game.mode == "lobby" or game.sim.teams.active:
		game.remove_seat(i)
		game.lobby()
	else:
		if game.sim.pick.active:
			game.sim.pick.departed |= 1 << i
		if game.sim.potato.active and game.mode in ["ready", "play"]:
			game.sim.potato.departed |= 1 << i
		game.devices[i] = game.BOT
		game.collection.looks[i] = game.Closet.EMPTY
		game.brains[i] = game.Brain.new(randi())
	say("PLAYER LEFT")


func reset_round():
	if role != "host":
		return
	generation += 1
	events.clear()
	outbox.clear()
	for link in links.values():
		link.queue.clear()
		link.held = 0
		link.latest = 0
		link.ack = 0


# Test impairment applies to outgoing real-time traffic, never lobby control RPCs.
func send_packet(id, data):
	if loss > 0 and rng.randi_range(0, 99) < loss:
		drops += 1
		return
	if lag > 0:
		outbox.append([now() + lag, id, data])
	else:
		deliver(id, data)


func deliver(id, data):
	if role == "host" and links.has(id):
		snapshot.rpc_id(id, data)
	elif role == "client" and own >= 0:
		command.rpc_id(1, data)


func begin_tick():
	steam.tick()
	if game.mode in ["lobby", "pick", "over"]:
		show_players = false
	if role == "local":
		return
	if role == "host":
		for id in links.keys():
			if now() - links[id].seen > 8000:
				disconnected(id)
				multiplayer.multiplayer_peer.disconnect_peer(id)
	clock += 1
	while not outbox.is_empty() and outbox[0][0] <= now():
		var entry = outbox.pop_front()
		deliver(entry[1], entry[2])
	if clock % 120 == 0:
		rate = bytes
		pps = received - last_count
		last_count = received
		bytes = 0
	if role == "client":
		if not steam.busy() and now() - last_receive > 8000:
			leave("CONNECTION TIMED OUT")
			return
		client_tick()


# Redundant history preserves short input edges through packet loss.
func client_tick():
	if own < 0:
		return
	for i in range(blends.size() - 1, -1, -1):
		if Presentation.advance_remote(blends[i]):
			blends.remove_at(i)
	var keys = 0 if pad == null else game.controls(pad)
	if game.paused or game.mode != "play":
		keys = 0
	if not game.paused and game.mode == "pick" and game.sim.pick.picker == own:
		keys = game.cards.command
	serial += 1
	pending[serial] = keys
	pending.erase(serial - 241)
	if clock % 2 == 0:
		var masks = PackedInt32Array()
		for i in range(maxi(1, serial - 11), serial + 1):
			masks.append(pending.get(i, 0))
		send_packet(1, [generation, serial, now(), masks, rtt, inbound.loss_percent()])
	if game.mode == "play" and not game.paused:
		predict(keys)
		Presentation.advance_local(game.sim.players[own])


func predict(keys):
	var s = game.sim
	var p = s.players[own]
	if p.alive:
		var dt = STEP * 1.3 if s.party.glitch == 5 else STEP
		s.machines.advance(s, dt, true)
		s.move_player(p, keys, dt, true)
		s.events.clear()


@rpc("any_peer", "call_remote", "unreliable")
func command(data: Array):
	var id = multiplayer.get_remote_sender_id()
	if role != "host" or not links.has(id) or data.size() != 6:
		return
	if (
		data[0] != generation
		or typeof(data[1]) != TYPE_INT
		or typeof(data[2]) != TYPE_INT
		or typeof(data[3]) != TYPE_PACKED_INT32_ARRAY
		or typeof(data[4]) != TYPE_INT
		or typeof(data[5]) != TYPE_INT
	):
		return
	var link = links[id]
	var seq = data[1]
	var masks = data[3]
	if seq <= link.latest or seq > 2147483647 or masks.size() > 12 or masks.is_empty():
		return
	var missing = maxi(0, int((seq - link.latest) / 2.0) - 1) if link.latest > 0 else 0
	skipped += missing
	link.down_loss = clampi(data[5], -1, 100)
	link.metrics.record(missing, clampi(data[4], 0, 9999))
	for i in masks.size():
		var n = seq - masks.size() + 1 + i
		if n > link.latest:
			link.queue[n] = masks[i] & 1023
	link.latest = seq
	link.seen = now()
	link.stamp = data[2]
	# A missing packet already cost real ticks playing the held mask. Do
	# not play that same hold a second time when redundant history arrives.
	# Preserve edges within the 12-sample recovery window. When a packet
	# ends with a new action, it can replace the last redundant hold now.
	var keep = 2 if link.queue[seq] == link.held else 1
	if link.queue.size() > keep:
		for n in link.queue.keys():
			if link.queue.size() <= keep:
				break
			if link.queue.size() <= 12 and link.queue[n] != link.held:
				break
			link.queue.erase(n)
	received += 1
	bytes += masks.size() * 4 + 36


func remote_keys(device):
	var link = links[REMOTE - device]
	if not link.queue.is_empty():
		link.ack = link.queue.keys()[0]
		link.held = link.queue[link.ack]
		link.queue.erase(link.ack)
	return link.held if now() - link.seen < 300 else 0


@rpc("any_peer", "call_remote", "reliable")
func cycle_cat(direction: int):
	if role != "host" or game.mode != "lobby" or direction not in [-1, 1]:
		return
	var seat = game.devices.find(REMOTE - multiplayer.get_remote_sender_id())
	if seat >= 0:
		game.roster.selecting_color[game.devices[seat]] = false
		var party = game.sim.party
		party.skins[seat] = posmod(party.skins[seat] + direction, party.CATS.size())
		preference.rpc_id(multiplayer.get_remote_sender_id(),party.skins[seat],-1)


@rpc("any_peer", "call_remote", "reliable")
func cycle_color(direction: int, swatch: int = -1):
	if role != "host" or game.mode != "lobby" or direction not in [-1, 1]:
		return
	var seat = game.devices.find(REMOTE - multiplayer.get_remote_sender_id())
	if seat >= 0:
		game.roster.selecting_color[game.devices[seat]] = true
		if swatch >= 0 and swatch < game.PALETTE.size():
			game.select_color(seat, swatch)
		else:
			game.change_color(seat, direction)
		preference.rpc_id(multiplayer.get_remote_sender_id(),-1,game.sim.party.colors[seat])


@rpc("authority", "call_remote", "reliable")
func preference(cat: int, color: int):
	if role != "client" or own < 0:
		return
	var profile = game.collection.seats[own]
	if profile >= 0:
		var p = game.collection.profiles[profile]
		if cat >= 0 and cat < game.sim.party.CATS.size():
			p.cat = cat
		if color >= 0 and color < game.PALETTE.size():
			p.color = color
		game.collection.save()


@rpc("any_peer", "call_remote", "reliable")
func dress(parts: PackedByteArray, cat: int, color: int):
	if role != "host" or game.mode != "lobby" or parts.size() != 7:
		return
	var i = game.devices.find(REMOTE - multiplayer.get_remote_sender_id())
	if i < 0:
		return
	game.collection.looks[i] = game.Closet.clean(parts)
	if cat >= 0 and cat < game.sim.party.CATS.size():
		game.sim.party.skins[i] = cat
	if color >= 0 and color < game.PALETTE.size():
		game.select_color(i,color)


@rpc("authority", "call_remote", "reliable")
func credit(key: String, ticks: int, gains: Array):
	if role == "client" and gains.all(func(n): return n is int):
		game.collection.credit(own,key,ticks,gains)


func publish():
	if role != "host" or links.is_empty() or clock % 2 != 0:
		return
	var state = Wire.pack(game, generation, clock, events)
	# Serialize once so queued frames never alias live simulation dictionaries.
	var raw = var_to_bytes(state)
	var packet = raw.compress(FileAccess.COMPRESSION_ZSTD)
	peak = maxi(peak, packet.size())
	events = []
	for id in links:
		var link = links[id]
		send_packet(id, [link.ack, link.stamp, packet, raw.size()])


@rpc("authority", "call_remote", "unreliable")
func snapshot(data: Array):
	if role != "client" or data.size() != 4:
		return
	if not (data[2] is PackedByteArray) or typeof(data[3]) != TYPE_INT or data[3] <= 0 or data[3] > 65536:
		return
	var state = bytes_to_var(data[2].decompress(data[3], FileAccess.COMPRESSION_ZSTD))
	if not Wire.compatible(state):
		reject("GAME VERSION MISMATCH")
		return
	var readings = state[Wire.CONNECTIONS]
	if (
		not readings is PackedInt32Array or readings.size() > 12
		or not state[Wire.DEVICES] is Array or readings.size() != state[Wire.DEVICES].size() * 3
	):
		reject("INVALID CONNECTION TABLE")
		return
	if not game.sim.dojo.valid_snapshot(state[Wire.DOJO], state[Wire.MAP] == game.sim.TRAINING):
		reject("INVALID TRAINING STATE")
		return
	if state[Wire.CLOCK] <= last_frame:
		return
	var gap = 2 if last_frame < 0 else state[Wire.CLOCK] - last_frame
	skipped += maxi(0, int(gap / 2.0) - 1)
	received += 1
	bytes += data[2].size()
	last_receive = now()
	if data[1] > 0:
		rtt = maxi(0, last_receive - data[1])
	inbound.record(maxi(0, int(gap / 2.0) - 1), rtt)
	peer_stats = readings
	last_frame = state[Wire.CLOCK]
	var training = not state[Wire.DOJO].is_empty()
	var changed = generation != state[Wire.GENERATION] or game.sim.dojo.active != training
	generation = state[Wire.GENERATION]
	var s = game.sim
	var old_players = s.players
	var old_shots = s.shots
	game.devices = state[Wire.DEVICES]
	var old_seat = own
	own = game.devices.find(REMOTE - multiplayer.get_unique_id())
	if own < 0:
		reject("SEAT LOST")
		return
	if steam.busy() or game.ui.page == "Connecting":
		steam.phase = ""
		game.ui.open("")
	if not state[Wire.LOOKS] is Array or state[Wire.LOOKS].size() != 4:
		reject("INVALID WARDROBE")
		return
	game.collection.looks = state[Wire.LOOKS].map(func(parts): return game.Closet.clean(parts))
	# A controller can change while connecting. Only a joined local seat has a profile to submit.
	if old_seat == -1 and joined_seat >= 0:
		var profile = local_seats[joined_seat]
		game.collection.bind_seat(game, own, profile)
		if profile < 0:
			dress.rpc_id(1, PackedByteArray(local_looks[joined_seat]), -1, -1)
	elif old_seat >= 0 and old_seat != own:
		game.wardrobe.cards[own] = game.wardrobe.cards[old_seat]
		game.wardrobe.cards[old_seat] = null
		game.collection.seats[own] = game.collection.seats[old_seat]
		game.collection.seats[old_seat] = -1
	if state[Wire.MODE] != "lobby":
		game.wardrobe.clear()
	if game.mode == "over" and state[Wire.MODE] != "over":
		game.collection.notice = ""
		game.collection.unlock_pending = false
	# A deal has fresh input history but belongs to the round just recorded.
	var dealing = state[Wire.MODE] == "pick" and s.round_no == state[Wire.ROUND] and s.map == state[Wire.MAP] and s.pick.active
	s.round_no = state[Wire.ROUND]
	s.combat.preview = state[Wire.EXPANDED]
	if changed:
		pending.clear()
		serial = 0
		outbox.clear()
		if not dealing:
			s.map = state[Wire.MAP]
			s.dojo.active = training
			s.dojo.partner = 0
			s.dojo.reset(training)
			s.machines.reset(s)
			s.scenery.reset(s)
			game.reset_view()
	if game.mode == "ready" and state[Wire.MODE] == "play":
		game.play("round")
	game.mode = state[Wire.MODE]
	game.paused = state[Wire.PAUSED]
	Wire.restore_round(game, state)
	blends.clear()
	Wire.restore_bodies(game, state)
	var smooth = not changed and game.mode == "play" and not game.paused
	if smooth:
		for p in s.players:
			if p.id != own and p.alive and old_players[p.id].alive:
				if Presentation.track(p, old_players[p.id], gap, inbound.ping, false):
					blends.append(p)
		if not old_shots.is_empty() and not s.shots.is_empty():
			var previous = {}
			for shot in old_shots:
				previous[shot.uid] = shot
			for shot in s.shots:
				if previous.has(shot.uid) and Presentation.track(shot, previous[shot.uid], gap, 0, true):
					blends.append(shot)
	for e in state[Wire.EVENTS]:
		game.effect(e)
	for n in pending.keys():
		if n <= data[0] or not smooth:
			pending.erase(n)
		elif n > serial - 60:
			predict(pending[n])
	if smooth:
		error_px = s.players[own].pos.distance_to(old_players[own].pos) * 0.25
		Presentation.reconcile(s.players[own], old_players[own])


func handle(e):
	var key = e.keycode if e is InputEventKey and e.pressed else 0
	var btn = e.button_index if e is InputEventJoypadButton and e.pressed else -1
	if editing:
		if key == KEY_ESCAPE:
			editing = false
		elif key == KEY_ENTER or key == KEY_KP_ENTER:
			open_session(false)
		elif key == KEY_BACKSPACE:
			address = address.left(-1)
		elif key == KEY_V and (e.meta_pressed or e.ctrl_pressed):
			address = DisplayServer.clipboard_get().strip_edges().left(15)
		elif (
			key
			and e.unicode in [46, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57]
			and address.length() < 15
		):
			address += String.chr(e.unicode)
		return true
	if (
		(key == KEY_TAB or btn == JOY_BUTTON_BACK)
		and role != "local" and game.mode in ["ready", "play", "result"]
		and not panel and not game.debug and not game.paused
	):
		if not (e is InputEventKey and e.echo):
			show_players = not show_players
		return true
	if key == KEY_N or key == KEY_F2:
		show_players = false
		game.set_debug(false)
		panel = not panel
		return true
	if role == "local" and game.mode == "lobby" and not game.debug:
		if key == KEY_H:
			open_session(true)
			return true
		if key == KEY_J:
			panel = false
			editing = true
			address = ""
			return true
	if panel:
		if btn in [JOY_BUTTON_BACK, JOY_BUTTON_B]:
			panel = false
		match key:
			KEY_ESCAPE:
				panel = false
			KEY_X:
				leave()
			KEY_BRACKETLEFT:
				lag = maxi(0, lag - 25)
			KEY_BRACKETRIGHT:
				lag = mini(300, lag + 25)
			KEY_MINUS:
				loss = maxi(0, loss - 5)
			KEY_EQUAL, KEY_PLUS:
				loss = mini(50, loss + 5)
			KEY_0:
				lag = 0
				loss = 0
		return true
	if role == "client":
		if key == KEY_ESCAPE or key in [KEY_TAB, KEY_F1] or btn == JOY_BUTTON_BACK:
			panel = true
		if btn == JOY_BUTTON_A and pad == null:
			pad = e.device
		if key == KEY_1:
			pad = -2
		if key == KEY_2:
			pad = -1
		return key not in [KEY_M, KEY_C, KEY_F11]
	return false


func overlay():
	if show_players and not panel and not game.debug and not game.paused and not game.ui.page:
		Overlay.draw_players(game, self)
	if editing:
		game.banner("JOIN BY IPV4", address + "-", game.MINT)
	if panel:
		game.plate(45, 19, 230, 142, game.MINT)
		var lines = Overlay.debug_lines(game, self)
		lines.append("TEST   DELAY %d MS   LOSS %d%%   DROPS %d" % [lag, loss, drops])
		if not game.ui.pad_active(game):
			lines.append("N CLOSE" + ("    X DISCONNECT" if role != "local" else ""))
		for i in lines.size():
			game.label(lines[i], 54, 26 + i * 11, game.GOLD if i == 0 else game.MILK)
	if now() < expires and not game.ui.page:
		game.plate(55, 64, 210, 12, game.INK)
		game.label(notice, 160, 67, game.GOLD, 1, true)
