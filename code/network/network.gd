extends Node
# Host owns the simulation. Remote seats are encoded below the local device IDs.
const PORT = 28741
const VERSION = 27
var local_seats = []
var local_looks = []
const STEP = 1.0 / 120
const REMOTE = -10
const PLAYER_FIELDS = [
	"id",
	"home",
	"pos",
	"v",
	"face",
	"alive",
	"ground",
	"coyote",
	"buffer",
	"drop",
	"cd",
	"gun",
	"ammo",
	"prev",
	"aim",
	"respawn",
	"kick",
	"land",
	"land_pos",
	"stride",
	"dash",
	"dash_start",
	"spent",
	"slide",
	"lock",
	"cling",
	"clinging",
	"diving",
	"guard",
	"catch_time",
	"slam",
	"swing",
	"swing_dir",
	"attack",
	"hook",
	"anchor",
	"pulling",
	"charge",
	"boost",
	"warp",
	"submerged",
	"voice",
	"watch",
	"launch_time",
	"wind",
	"bubble",
	"wiggles",
	"magnet_target",
	"perfect",
	"stun",
	"stomp_guard",
	"flop",
	"rise"
]
var game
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


func now():
	return Time.get_ticks_msec()


func say(msg):
	notice = msg
	expires = now() + 4000


func open_session(server):
	if role != "local" or game.mode != "lobby":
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
	notice = ""
	error_px = 0
	multiplayer.server_relay = false
	multiplayer.multiplayer_peer = transport
	if server:
		addresses = []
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
	links.clear()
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


func failed():
	if role == "client":
		leave("HOST UNREACHABLE OR DISCONNECTED")


func connected(id):
	if role != "host":
		return
	if game.mode != "lobby" or game.devices.size() >= 4:
		refuse.rpc_id(id, "LOBBY FULL OR MATCH IN PROGRESS")
		return
	links[id] = {ack = 0, latest = 0, queue = {}, held = 0, stamp = 0, seen = now(), ping = 0}
	game.devices.append(REMOTE - id)
	game.lobby()
	say("PLAYER JOINED")


@rpc("authority", "call_remote", "reliable")
func refuse(reason):
	if role == "client":
		leave(reason)


func disconnected(id):
	if role != "host" or not links.has(id):
		return
	links.erase(id)
	game.roster.selecting_color.erase(REMOTE - id)
	var i = game.devices.find(REMOTE - id)
	if i < 0:
		return
	if game.mode == "lobby":
		game.remove_seat(i)
		game.lobby()
	else:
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
		bytes = 0
	if role == "client":
		if now() - last_receive > 8000:
			leave("CONNECTION TIMED OUT")
			return
		client_tick()


# Redundant history preserves short input edges through packet loss.
func client_tick():
	if own < 0:
		return
	for b in blends:
		var body = b[0]
		body.last_pos = body.pos
		body.pos = body.pos.lerp(b[1], 1.0 / b[2])
		b[2] -= 1
	blends = blends.filter(func(b): return b[2] > 0)
	var keys = 0 if pad == null else game.controls(pad)
	if game.paused or game.mode != "play":
		keys = 0
	serial += 1
	pending[serial] = keys
	pending.erase(serial - 241)
	if clock % 2 == 0:
		var masks = PackedInt32Array()
		for i in range(maxi(1, serial - 11), serial + 1):
			masks.append(pending.get(i, 0))
		send_packet(1, [generation, serial, now(), masks, rtt])
	if game.mode == "play" and not game.paused:
		predict(keys)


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
	if role != "host" or not links.has(id) or data.size() != 5:
		return
	if (
		data[0] != generation
		or typeof(data[1]) != TYPE_INT
		or typeof(data[2]) != TYPE_INT
		or typeof(data[3]) != TYPE_PACKED_INT32_ARRAY
		or typeof(data[4]) != TYPE_INT
	):
		return
	var link = links[id]
	var seq = data[1]
	var masks = data[3]
	if seq <= link.latest or seq > 2147483647 or masks.size() > 12 or masks.is_empty():
		return
	if link.latest > 0:
		skipped += maxi(0, int((seq - link.latest) / 2.0) - 1)
	for i in masks.size():
		var n = seq - masks.size() + 1 + i
		if n > link.latest:
			link.queue[n] = masks[i] & 1023
	link.latest = seq
	link.seen = now()
	link.stamp = data[2]
	link.ping = clampi(data[4], 0, 9999)
	if link.queue.size() > 12:
		for n in link.queue.keys():
			if n < seq - 5:
				link.queue.erase(n)
	received += 1
	bytes += masks.size() * 4 + 32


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
	var s = game.sim
	var players = []
	for p in s.players:
		var row = []
		for k in PLAYER_FIELDS:
			row.append(p[k])
		players.append(row)
	var items = []
	for item in s.loot:
		(
			items
			. append(
				[
					item.pos,
					item.gun,
					item.wait > 0,
					# Claw Lab racks (-2) are fixed but have no ledge. Loose gear uses -1.
					item.get("ledge", -2 if item.fixed else -1),
					item.get("gold", false),
					item.ammo
				]
			)
		)
	var shots = []
	for shot in s.shots:
		shots.append(
			[
				shot.uid,
				shot.pos,
				shot.v,
				shot.gun,
				shot.owner,
				shot.thrown,
				(
					roundi(shot.life * 100)
					if shot.gun in [2, 8, s.Combat.BALL, s.Combat.ROCKET, s.Combat.TUNA]
					else 0
				),
				shot.target if shot.gun == s.Combat.BALL else shot.banks,
				shot.get("field", -1)
			]
		)
	var state = [
		VERSION,
		generation,
		clock,
		game.mode,
		game.paused,
		s.map,
		s.round_no,
		s.scores,
		s.winner,
		s.practice,
		s.tune.values(),
		game.devices,
		players,
		items,
		shots,
		events,
		s.movement.values.values(),
		s.movement.disabled,
		s.combat.values.values(),
		s.combat.disabled,
		s.slow,
		s.party.skins,
		s.party.rules.values(),
		s.party.glitch,
		s.party.toy_ready,
		s.party.stats if game.mode == "over" else [],
		s.party.colors,
		[
			s.party.variant,
			s.party.fixed_rounds,
			s.starter,
			PackedByteArray(game.roster.rotation),
			s.party.pool
		],
		s.scenery.broken,
		s.machines.snapshot(),
		s.party.bot_levels.map(func(v): return game.bindings.bot_level if v < 0 else v),
		game.series.snapshot() if game.mode == "over" else [],
		s.elapsed,
		s.combat.preview,
		game.collection.looks.map(func(parts): return PackedByteArray(parts)),
		s.dojo.snapshot()
	]
	# Protocol 11 permits extra lobby metadata after the party settings.
	if game.mode == "lobby":
		state[27].append(game.roster.color_mask(game.devices))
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
	if typeof(data[3]) != TYPE_INT or data[3] <= 0 or data[3] > 65536:
		return
	var state = bytes_to_var(data[2].decompress(data[3], FileAccess.COMPRESSION_ZSTD))
	if not state is Array or state.size() != 36 or state[0] != VERSION:
		leave("GAME VERSION MISMATCH")
		return
	if not game.sim.dojo.valid_snapshot(state[35], state[5] == game.sim.TRAINING):
		leave("INVALID TRAINING STATE")
		return
	if state[2] <= last_frame:
		return
	var gap = 2 if last_frame < 0 else state[2] - last_frame
	skipped += maxi(0, int(gap / 2.0) - 1)
	received += 1
	bytes += data[2].size()
	last_receive = now()
	if data[1] > 0:
		rtt = maxi(0, last_receive - data[1])
	last_frame = state[2]
	var training = not state[35].is_empty()
	var changed = generation != state[1] or game.sim.dojo.active != training
	generation = state[1]
	var s = game.sim
	var old_players = s.players
	var old_shots = s.shots
	game.devices = state[11]
	var old_seat = own
	own = game.devices.find(REMOTE - multiplayer.get_unique_id())
	if own < 0:
		leave("SEAT LOST")
		return
	if not state[34] is Array or state[34].size() != 4:
		leave("INVALID WARDROBE")
		return
	game.collection.looks = state[34].map(func(parts): return game.Closet.clean(parts))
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
	if state[3] != "lobby":
		game.wardrobe.clear()
	if game.mode == "over" and state[3] != "over":
		game.collection.notice = ""
		game.collection.unlock_pending = false
	s.round_no = state[6]
	s.combat.preview = state[33]
	if changed:
		pending.clear()
		serial = 0
		outbox.clear()
		s.map = state[5]
		s.dojo.active = training
		s.dojo.partner = 0
		s.dojo.reset(training)
		s.machines.reset(s)
		s.scenery.reset(s)
		game.reset_view()
	if game.mode == "ready" and state[3] == "play":
		game.play("round")
	game.mode = state[3]
	game.paused = state[4]
	s.scores = state[7]
	s.winner = state[8]
	s.practice = state[9]
	for i in state[16].size():
		s.movement.values[s.movement.values.keys()[i]] = state[16][i]
	s.movement.disabled = state[17]
	for i in state[18].size():
		s.combat.values[s.combat.values.keys()[i]] = state[18][i]
	s.combat.disabled = state[19]
	s.slow = state[20]
	s.elapsed = state[32]
	s.party.bot_levels = state[30]
	if not state[31].is_empty():
		game.series.restore(state[31])
	elif game.mode == "lobby":
		game.series.reset()
	s.party.skins = state[21]
	s.party.colors = state[26]
	s.party.variant = state[27][0]
	s.party.fixed_rounds = state[27][1]
	s.starter = state[27][2]
	game.roster.rotation = Array(state[27][3])
	s.party.pool = state[27][4]
	game.roster.remote_colors = state[27][5] if state[27].size() > 5 else 0
	s.scenery.broken = state[28]
	game.sync_colors()
	for i in state[22].size():
		s.party.rules[s.party.rules.keys()[i]] = state[22][i]
	s.machines.restore(s, state[29])
	s.dojo.restore(state[35], s.machines.time)
	s.party.glitch = state[23]
	s.party.toy_ready = state[24]
	if not state[25].is_empty():
		s.party.stats = state[25]
	for i in state[10].size():
		s.tune[s.tune.keys()[i]] = state[10][i]
	s.players = []
	s.shots = []
	s.loot = []
	blends.clear()
	var smooth = not changed and game.mode == "play" and not game.paused
	for row in state[12]:
		var p = {}
		for i in PLAYER_FIELDS.size():
			p[PLAYER_FIELDS[i]] = row[i]
		p.last_pos = p.pos
		game.bits[p.id] = p.prev
		s.players.append(p)
		if smooth and p.id != own and p.alive and old_players[p.id].alive:
			interpolate(p, old_players[p.id], gap)
	s.stations.clear()
	s.fixed_count = 0
	for row in state[13]:
		var item = {
			pos = row[0],
			gun = row[1],
			wait = 1 if row[2] else 0,
			ledge = row[3],
			gold = row[4],
			ammo = row[5],
			fixed = row[3] != -1
		}
		s.loot.append(item)
		if item.fixed:
			s.fixed_count += 1
		if item.ledge >= 0:
			s.stations[item.ledge] = item
	var previous = {}
	for shot in old_shots:
		previous[shot.uid] = shot
	for row in state[14]:
		var shot = {
			uid = row[0],
			pos = row[1],
			last_pos = row[1],
			v = row[2],
			gun = row[3],
			owner = row[4],
			thrown = row[5],
			life = row[6] * 0.01,
			banks = 0 if row[3] == s.Combat.BALL else row[7]
		}
		if row[8] >= 0:
			shot.field = row[8]
		if shot.gun == s.Combat.BALL:
			shot.target = row[7]
		s.shots.append(shot)
		if smooth and previous.has(shot.uid):
			interpolate(shot, previous[shot.uid], gap)
	for e in state[15]:
		game.effect(e)
	for n in pending.keys():
		if n <= data[0] or not smooth:
			pending.erase(n)
		elif n > serial - 60:
			predict(pending[n])
	if smooth:
		error_px = s.players[own].pos.distance_to(old_players[own].pos) * 0.25


func interpolate(body, prior, gap):
	if body.pos.distance_to(prior.pos) > 120:
		return
	blends.append([body, body.pos, mini(gap, 4)])
	body.pos = prior.pos
	body.last_pos = prior.pos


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
	if key == KEY_N or key == KEY_F2:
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
	if editing:
		game.banner("JOIN BY IPV4", address + "-", game.MINT)
	if panel:
		game.plate(45, 19, 230, 142, game.MINT)
		var lines = ["NETWORK   /   " + role.to_upper() + "   /   UDP " + str(PORT)]
		if role == "host":
			for ip in addresses.slice(0, 3):
				lines.append("HOST IP   " + ip)
			for id in links:
				lines.append(
					"P%d   %d MS RTT" % [game.devices.find(REMOTE - id) + 1, links[id].ping]
				)
		elif role == "client":
			lines.append("HOST " + address + "   RTT %d MS" % rtt)
			lines.append("REPLAY %d   CORRECTION %.2f PX" % [pending.size(), error_px])

		lines.append("RX %d B/S   FRAMES %d   GAPS %d" % [rate, received, skipped])
		lines.append("DELAY %d MS    LOSS %d%%    DROPPED %d" % [lag, loss, drops])
		if not game.ui.pad_active(game):
			lines.append("N CLOSE" + ("    X DISCONNECT" if role != "local" else ""))
		for i in lines.size():
			game.label(lines[i], 54, 26 + i * 11, game.GOLD if i == 0 else game.MILK)
	if now() < expires:
		game.plate(55, 64, 210, 12, game.INK)
		game.label(notice, 160, 67, game.GOLD, 1, true)
