extends "res://tests/fixtures/suite.gd"

const Headless = preload("res://code/headless/headless.gd")
const BotMatches = preload("res://code/headless/bot_matches.gd")


func run():
	options()
	matches()
	timeouts()
	report()
	return failures


func options():
	var o = Headless.parse(
		"bot-matches",
		["--bot-matches", "--players", "3", "--levels=chill,fierce", "--arenas", "Sunset Relay, 3,neon-canyon", "--classic"]
	)
	check(o is Dictionary, "Parse bot match options")
	if o is Dictionary:
		check(o.levels == [0, 2, 2], "Repeat the last bot level")
		check(o.arenas == [0, 3, 6], "Read arena names and numbers")
		check(o.classic and o.players == 3 and o.matches == 10, "Keep flags and defaults")
	for bad in [
		["--players", "5"], ["--arenas", "Claw Lab"], ["--levels", "brutal"], ["--wins", "x"],
		["--colour", "red"], ["stray"], ["--levels", "0,1,2"], ["--wins"], ["--quiet=maybe"]
	]:
		check(Headless.parse("bot-matches", bad) is String, "Reject " + " ".join(bad))
	check(Headless.parse("agent", ["--help"]) == "help", "Offer help")
	var a = Headless.parse("agent", ["--agent", "--opponents", "3", "--port", "0"])
	check(a is Dictionary and a.levels == [1, 1, 1] and a.arenas.is_empty(), "Default agent bots to Normal in a shuffle")
	check(Headless.parse("agent", ["--opponents", "0"]) is String, "Keep at least one opponent")
	check(Headless.requested(["--agent"]) == "agent" and Headless.requested(["--x"]) == "", "Detect the requested mode")


func matches():
	var o = Headless.parse(
		"bot-matches",
		["--matches", "2", "--wins", "2", "--arenas", "Sunset Relay,Switchyard", "--seed", "11", "--levels", "fierce,chill", "--quiet"]
	)
	var first = BotMatches.new(o).play_all()
	var second = BotMatches.new(o).play_all()
	check(JSON.stringify(first) == JSON.stringify(second), "Replay bot matches from the same seed")
	check(first.matches.size() == 2 and first.matches[1].seed == 12, "Seed match k from seed + k")
	check(first.settings.levels == ["Fierce", "Chill"], "Report bot levels by name")
	var rounds = 0
	for m in first.matches:
		check(m.champion >= 0 and m.scores[m.champion] == 2, "End each match at the win target")
		var decided = m.rounds.filter(func(r): return r.winner >= 0).size()
		check(m.scores.reduce(func(a, b): return a + b) == decided, "Score each decided round once")
		check(m.stats.size() == 2 and m.stats[0].has("attacks"), "Name the party counters")
		for i in m.rounds.size():
			var r = m.rounds[i]
			rounds += 1
			check(r.arena.name == ["Sunset Relay", "Switchyard"][i % 2], "Follow the arena rotation")
			for ko in r.kos:
				check(
					ko.cause in ["stage", "self", "weapon", "melee", "return", "crush"]
					and (ko.cause == "self") == (ko.by == ko.victim)
					and (ko.cause == "stage") == (ko.by < 0),
					"Classify each knockout"
				)
	check(first.summary.rounds == rounds, "Count every round in the summary")


func timeouts():
	var o = Headless.parse("bot-matches", ["--matches", "1", "--round-limit", "0.25", "--max-rounds", "3", "--quiet"])
	var result = BotMatches.new(o).play_all()
	var m = result.matches[0]
	check(m.champion == -1 and m.rounds.size() == 3, "Stop an undecided match at the round cap")
	check(m.rounds.all(func(r): return r.timeout and r.winner == -1), "Score nobody after a timeout")
	check(result.summary.timeouts == 3 and result.summary.undecided_matches == 1, "Summarise timeouts")


func report():
	var path = "user://bot-matches-%d.json" % OS.get_process_id()
	var o = Headless.parse("bot-matches", ["--matches", "1", "--wins", "1", "--classic", "--quiet", "--out", path])
	check(BotMatches.new(o).run() == 0, "Write a report")
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(data is Dictionary and data.settings.rules == "Classic" and data.matches.size() == 1, "Read the written report")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
