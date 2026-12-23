extends RefCounted

# Both ends of a session use these field positions. Keep the order stable.
# Bump VERSION for any incompatible wire change.
const VERSION = 30
const Arenas = preload("res://assets/maps/arenas.gd")
const Teams = preload("res://code/party_night/teams.gd")
const Pick = preload("res://code/party_night/losers_pick.gd")
const Potato = preload("res://code/party_night/hot_potato.gd")
enum {
	PROTOCOL, GENERATION, CLOCK, MODE, PAUSED, MAP, ROUND, SCORES, WINNER, PRACTICE,
	TUNE, DEVICES, PLAYERS, ITEMS, SHOTS, EVENTS, MOVEMENT, MOVEMENT_OFF, COMBAT,
	COMBAT_OFF, SLOW, SKINS, RULES, GLITCH, TOY_READY, STATS, COLORS, PARTY, BROKEN,
	MACHINES, BOT_LEVELS, SERIES, ELAPSED, EXPANDED, LOOKS, DOJO, CONNECTIONS, DUEL, FUSE, COUNT
}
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
	"rise",
	"glide",
	"crouch",
	"strafe",
	"limp",
	"climb",
	"queue"
]


static func pack(game, generation, clock, events):
	var s = game.sim
	var players = []
	for p in s.players:
		var row = []
		for k in PLAYER_FIELDS:
			row.append(p[k])
		players.append(row)
	var items = []
	for item in s.loot:
		# Rack pickups have no ledge. Reserve -1 for loose gear.
		items.append([
			item.pos, item.gun, item.wait > 0, item.get("ledge", -2 if item.fixed else -1),
			item.get("gold", false), item.ammo
		])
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
	var state = []
	state.resize(COUNT)
	state[PROTOCOL] = VERSION
	state[GENERATION] = generation
	state[CLOCK] = clock
	state[MODE] = game.mode
	state[PAUSED] = game.paused
	state[MAP] = s.map
	state[ROUND] = s.round_no
	state[SCORES] = s.scores
	state[WINNER] = s.winner
	state[PRACTICE] = s.practice
	state[TUNE] = s.tune.values()
	state[DEVICES] = game.devices
	state[PLAYERS] = players
	state[ITEMS] = items
	state[SHOTS] = shots
	state[EVENTS] = events
	state[MOVEMENT] = s.movement.values.values()
	state[MOVEMENT_OFF] = s.movement.disabled
	state[COMBAT] = s.combat.values.values()
	state[COMBAT_OFF] = s.combat.disabled
	state[SLOW] = s.slow
	state[SKINS] = s.party.skins
	state[RULES] = s.party.rules.values()
	state[GLITCH] = s.party.glitch
	state[TOY_READY] = s.party.toy_ready
	state[STATS] = s.party.stats if game.mode == "over" else []
	state[COLORS] = s.party.colors
	state[PARTY] = [
		s.party.variant,
		s.party.fixed_rounds,
		s.starter,
		PackedByteArray(game.roster.rotation),
		s.party.pool
	]
	state[BROKEN] = s.scenery.broken
	state[MACHINES] = s.machines.snapshot()
	state[BOT_LEVELS] = s.party.bot_levels.map(func(v): return game.bindings.bot_level if v < 0 else v)
	state[SERIES] = game.series.snapshot() if game.mode == "over" else []
	state[ELAPSED] = s.elapsed
	state[EXPANDED] = s.combat.preview
	state[LOOKS] = game.collection.looks.map(func(parts): return PackedByteArray(parts))
	state[DOJO] = s.dojo.snapshot()
	state[CONNECTIONS] = game.net.connection_table()
	state[DUEL] = [s.duel.active, s.duel.values.values(), s.duel.disabled]
	state[FUSE] = s.fuse
	# Only the lobby sends the colours reserved by other seats.
	if game.mode == "lobby":
		state[PARTY].append(game.roster.color_mask(game.devices))
	# Keep the entire Classic wire unchanged. An older reader rejects
	# the extra slot on length before it enters a Party Night session.
	if s.potato.active or (game.mode == "lobby" and game.roster.hot(game)):
		state.append([Potato.TAG, s.potato.snapshot()])
	elif s.pick.active or (game.mode == "lobby" and game.roster.picking(game)):
		state.append([Pick.TAG, s.pick.snapshot()])
	elif s.teams.active:
		state.append([Teams.TAG, s.teams.snapshot()])
	elif game.mode == "lobby" and game.roster.teams(game):
		state.append([Teams.TAG, game.roster.setup(game).snapshot()])
	return state


static func compatible(state):
	if not state is Array or state.size() not in [COUNT, COUNT + 1] or state[PROTOCOL] != VERSION:
		return false
	if state.size() == COUNT:
		return state[MODE] != "pick"
	var tail = state[COUNT]
	if not tail is Array or tail.size() != 2 or not state[DEVICES] is Array:
		return false
	if state[MAP] == Arenas.TRAINING or state[PRACTICE]:
		return false
	var count = state[DEVICES].size()
	if tail[0] == Teams.TAG:
		return Teams.valid(tail[1], state[DEVICES], state[MODE], state[SCORES])
	if tail[0] == Pick.TAG:
		return Pick.valid(tail[1], count, state[MODE])
	return tail[0] == Potato.TAG and state[MODE] != "pick" and Potato.valid(
		tail[1], count, state[MODE] == "lobby"
	)


# Match the host's values() order without creating a keys array per setting.
static func restore_values(target, values):
	var i = 0
	for key in target:
		target[key] = values[i]
		i += 1


static func restore_round(game, state):
	var s = game.sim
	var teams = state[COUNT][1] if state.size() > COUNT and state[COUNT][0] == Teams.TAG else []
	game.roster.remote_lineup.restore(teams)
	s.teams.restore(teams if state[MODE] != "lobby" else [])
	game.roster.remote_hot = state.size() > COUNT and state[COUNT][0] == Potato.TAG
	game.roster.remote_pick = state.size() > COUNT and state[COUNT][0] == Pick.TAG
	s.pick.restore(state[COUNT][1] if game.roster.remote_pick else [])
	s.potato.restore(state[COUNT][1] if game.roster.remote_hot else [])
	s.scores = state[SCORES]
	s.winner = state[WINNER]
	s.practice = state[PRACTICE]
	restore_values(s.movement.values, state[MOVEMENT])
	s.movement.disabled = state[MOVEMENT_OFF]
	restore_values(s.combat.values, state[COMBAT])
	s.combat.disabled = state[COMBAT_OFF]
	s.duel.active = state[DUEL][0]
	restore_values(s.duel.values, state[DUEL][1])
	s.duel.disabled = state[DUEL][2]
	s.duel.asleep = s.potato.active
	s.fuse = state[FUSE]
	s.slow = state[SLOW]
	s.elapsed = state[ELAPSED]
	s.party.bot_levels = state[BOT_LEVELS]
	if not state[SERIES].is_empty():
		game.series.restore(state[SERIES])
	elif game.mode == "lobby":
		game.series.reset()
	s.party.skins = state[SKINS]
	s.party.colors = state[COLORS]
	s.party.variant = state[PARTY][0]
	s.party.fixed_rounds = state[PARTY][1]
	s.starter = state[PARTY][2]
	game.roster.rotation = Array(state[PARTY][3])
	s.party.pool = state[PARTY][4]
	game.roster.remote_colors = state[PARTY][5] if state[PARTY].size() > 5 else 0
	s.scenery.broken = state[BROKEN]
	game.sync_colors()
	restore_values(s.party.rules, state[RULES])
	s.machines.restore(s, state[MACHINES])
	s.dojo.restore(state[DOJO], s.machines.time)
	s.party.glitch = state[GLITCH]
	s.party.toy_ready = state[TOY_READY]
	if not state[STATS].is_empty():
		s.party.stats = state[STATS]
	restore_values(s.tune, state[TUNE])


static func restore_bodies(game, state):
	var s = game.sim
	s.players = []
	s.shots = []
	s.loot = []
	for row in state[PLAYERS]:
		var p = {}
		for i in PLAYER_FIELDS.size():
			p[PLAYER_FIELDS[i]] = row[i]
		p.last_pos = p.pos
		game.bits[p.id] = p.prev
		s.players.append(p)
	s.stations.clear()
	s.fixed_count = 0
	for row in state[ITEMS]:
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
	for row in state[SHOTS]:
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
