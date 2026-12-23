extends RefCounted

# Bot-only Versus matches on the bare simulation, as fast as the CPU allows.
# A match follows the game's flow: rounds continue until one seat reaches the
# win target. A round that passes the time limit scores nobody.
const Observe = preload("res://code/headless/observe.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
# Party counters in index order, as the podium awards read them.
const STATS = [
	"attacks", "wall_jumps", "steals", "return_kills", "melee_kills",
	"meows", "explosions", "self_kos", "potato_passes"
]
var options
var matches = []


# Records who knocked out whom. Only knockouts that land are counted.
class Recorder extends "res://code/gameplay/match.gd":
	var kos = []

	func kill(p, source = -1, kind = ""):
		var standing = p.alive
		super(p, source, kind)
		if standing and not p.alive:
			var cause = "stage" if source < 0 else "self" if source == p.id else kind if kind else "weapon"
			kos.append({"victim": p.id, "by": source, "cause": cause, "time": snappedf(elapsed, 0.01)})


func _init(settings):
	options = settings


func run():
	var clock = Time.get_ticks_msec()
	var report = play_all()
	var seconds = maxf(0.001, (Time.get_ticks_msec() - clock) * 0.001)
	var path = options.out
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		printerr("Cannot write ", path, ": ", error_string(FileAccess.get_open_error()))
		return 1
	file.store_string(JSON.stringify(report, "  "))
	file.close()
	var simulated = report.summary.simulated_seconds
	print(summary(report))
	print("Simulated %s in %.1f s (%dx). Report: %s" % [
		duration(simulated), seconds, roundi(simulated / seconds), ProjectSettings.globalize_path(path)
	])
	return 0


func play_all():
	matches.clear()
	for n in options.matches:
		var result = play(options.seed + n)
		matches.append(result)
		if not options.quiet:
			print("Match %d/%d · seed %d · %s · scores %s · %d rounds" % [
				n + 1, options.matches, result.seed,
				"B%d wins" % (result.champion + 1) if result.champion >= 0 else "undecided",
				" ".join(result.scores.map(str)), result.rounds.size()
			])
	return {"settings": settings(), "summary": totals(), "matches": matches}


func play(seed_value):
	var sim = Recorder.new()
	sim.combat.preview = not options.classic
	sim.duel.active = not options["old-rules"]
	sim.tune.Wins = options.wins
	var count = options.players
	sim.start(count, seed_value, -1, options.arenas)
	var limit = ceili(options["round-limit"] / DT)
	var rounds = []
	var inputs = []
	inputs.resize(count)
	while true:
		# The game deals fresh bots each round.
		var brains = []
		for i in count:
			var brain = Brain.new(seed_value * 4096 + sim.round_no * 4 + i)
			brain.level = options.levels[i]
			brains.append(brain)
		sim.kos.clear()
		var ticks = 0
		while not sim.done and ticks < limit:
			for p in sim.players:
				inputs[p.id] = brains[p.id].controls(sim, p, DT)
			sim.tick(inputs, DT)
			ticks += 1
		rounds.append(
			{
				"round": sim.round_no,
				"arena": Observe.arena(sim),
				"winner": sim.winner if sim.done else -1,
				"timeout": not sim.done,
				"seconds": snappedf(ticks * DT, 0.01),
				"kos": sim.kos.duplicate()
			}
		)
		if sim.champion() >= 0 or rounds.size() >= options["max-rounds"]:
			break
		sim.next()
	var stats = []
	for row in sim.party.stats:
		var counts = {}
		for i in STATS.size():
			counts[STATS[i]] = row[i]
		stats.append(counts)
	return {
		"seed": seed_value,
		"champion": sim.champion(),
		"scores": sim.scores.duplicate(),
		"rounds": rounds,
		"stats": stats
	}


func settings():
	return {
		"matches": options.matches,
		"players": options.players,
		"levels": options.levels.map(func(n): return Brain.LEVELS[n]),
		"arenas": options.arenas.map(func(n): return Observe.Arenas.NAMES[n]) if options.arenas else "all",
		"wins": options.wins,
		"seed": options.seed,
		"round_limit": options["round-limit"],
		"max_rounds": options["max-rounds"],
		"rules": "Classic" if options.classic else "Expanded"
	}


func totals():
	var seats = []
	for i in options.players:
		seats.append({"seat": "B%d" % (i + 1), "level": Brain.LEVELS[options.levels[i]], "matches": 0, "rounds": 0, "kos": 0, "deaths": 0})
	var draws = 0
	var timeouts = 0
	var undecided = 0
	var rounds = 0
	var simulated = 0.0
	var longest = {}
	var arenas = {}
	for m in matches:
		if m.champion >= 0:
			seats[m.champion].matches += 1
		else:
			undecided += 1
		for r in m.rounds:
			rounds += 1
			simulated += r.seconds
			if r.timeout:
				timeouts += 1
			elif r.winner < 0:
				draws += 1
			else:
				seats[r.winner].rounds += 1
			for ko in r.kos:
				seats[ko.victim].deaths += 1
				if ko.by >= 0 and ko.by != ko.victim:
					seats[ko.by].kos += 1
			if longest.is_empty() or r.seconds > longest.seconds:
				longest = {"seconds": r.seconds, "arena": r.arena.name, "seed": m.seed, "round": r.round}
			var stage = arenas.get_or_add(r.arena.name, {"rounds": 0, "seconds": 0.0, "timeouts": 0})
			stage.rounds += 1
			stage.seconds += r.seconds
			stage.timeouts += int(r.timeout)
	for stage in arenas.values():
		stage.average_seconds = snappedf(stage.seconds / stage.rounds, 0.01)
		stage.erase("seconds")
	return {
		"seats": seats,
		"rounds": rounds,
		"draws": draws,
		"timeouts": timeouts,
		"undecided_matches": undecided,
		"average_round_seconds": snappedf(simulated / maxi(1, rounds), 0.01),
		"longest_round": longest,
		"arenas": arenas,
		"simulated_seconds": snappedf(simulated, 0.01)
	}


func summary(report):
	var s = report.summary
	var lines = [
		"Bot matches: %d × %d bots, %s rules, first to %d" % [
			options.matches, options.players, report.settings.rules, options.wins
		],
		"Seat  Level   Matches  Rounds  KOs  Deaths"
	]
	for seat in s.seats:
		lines.append("%-5s %-7s %7d %7d %4d %7d" % [seat.seat, seat.level, seat.matches, seat.rounds, seat.kos, seat.deaths])
	lines.append("%d rounds averaging %.1f s. Draws %d, timeouts %d, undecided matches %d." % [
		s.rounds, s.average_round_seconds, s.draws, s.timeouts, s.undecided_matches
	])
	if not s.longest_round.is_empty():
		lines.append("Longest round %.1f s on %s (seed %d, round %d)." % [
			s.longest_round.seconds, s.longest_round.arena, s.longest_round.seed, s.longest_round.round
		])
	return "\n".join(lines)


static func duration(seconds):
	var whole = roundi(seconds)
	if whole < 60:
		return "%d s" % whole
	if whole < 3600:
		return "%d min %d s" % [whole / 60, whole % 60]
	return "%d h %d min" % [whole / 3600, whole / 60 % 60]
