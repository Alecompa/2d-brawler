extends "res://tests/fixtures/suite.gd"

const Sim = preload("res://code/gameplay/match.gd")
const Wire = preload("res://code/network/snapshot.gd")


func start():
	var s = Sim.new()
	s.pick.active = true
	s.party.variant = s.party.Variant.CHAOS
	s.party.rules.Glitches = 1
	s.start(4, 73, 1)
	return s


func finish(s):
	for i in [2, 1, 0]:
		s.kill(s.players[i])
	s.resolve_round()
	return s.pick.offer(s)


func run():
	var s = start()
	var h = s.pick
	check(s.party.glitch == 0 and finish(s), "Classic opener")
	check(h.picker == 2 and h.cards == [1, 4, 5], "First KO, opening trio")
	var row = h.snapshot()
	check(h.valid(row, 4, "pick"), "Valid sample")
	var state = []
	state.resize(Wire.COUNT)
	state[Wire.PROTOCOL] = Wire.VERSION
	state[Wire.MODE] = "pick"
	state[Wire.MAP] = 0
	state[Wire.PRACTICE] = false
	state[Wire.DEVICES] = [-2, -1, -3, -3]
	check(not Wire.compatible(state), "No deal without the tagged sample")
	state.append([h.TAG, row])
	check(Wire.compatible(state), "Tagged deal")
	state.back()[0] = "unknown"
	check(not Wire.compatible(state), "Reject unknown extension")
	for bad in [[2, [1, 1], 0, 60, 0, 0], [4, [1], 0, 1, 0, 0], [1, [1], -1, 1, 0, 0],
			[0, [0], 0, 600, 0, 0], [0, [3], 0, 1, 1, 20], [0, [1], 0, 601, 0, 0]]:
		check(not h.valid(bad, 4, "pick"), "Bad deal rejected")
	for i in 599:
		check(not h.advance(s, h.CONFIRM | 4, false), "Out of range slot")
	check(h.ticks == 1 and not h.chosen, "Last legal tick")
	h.advance(s, h.CONFIRM | 2, false)
	check(h.chosen == 4 and h.reveal == 36, "Last-tick One Shot")
	for i in 36:
		check(h.advance(s, h.CONFIRM | 1, false) == (i == 35), "Immutable lock")
	s.next()
	check(s.party.glitch == 4 and s.players[0].ammo == 1 and s.loot.is_empty(), "Apply before kits")
	check(h.picker == -1 and h.cards.is_empty() and not h.chosen, "Consume only once")
	check(finish(s) and h.cards.size() == 3, "New deal")
	for i in 600:
		check(h.advance(s, 0, false) == (i == 599), "Exact timeout")
	s.next()
	check(s.party.glitch == 0 and not s.loot.is_empty(), "Clean Classic after timeout")
	s.party.pool = []
	check(not finish(s), "No pool, no delay")
	s.next()
	s.party.pool = [3, 5]
	s.combat.toggle("Katana")
	check(finish(s) and h.cards == [5], "Only compatible cards")
	h.advance(s, h.CONFIRM | 1, false)
	h.departed |= 1 << h.picker
	check(h.advance(s, 0, true) and not h.chosen, "Loss during reveal cancels selection")
	s.next()
	s.tune.Wins = 5
	check(not finish(s) and s.champion() == 3, "Skip match winner")
	s.start(4, 73, 1)
	h.departed = 1 << 2
	check(not finish(s), "Seat lost before the deal")
	s.start(4, 73, 1)
	s.party.variant = s.party.Variant.ARMS_RACE
	s.party.pool = [1]
	check(finish(s), "One eligible card")
	h.advance(s, h.CONFIRM | 1, false)
	s.start(4, 73, 1)
	check(s.players[0].gun == -1 and s.party.glitch == 0 and not h.chosen, "Rematch clears choice")
	s.pick.active = false
	s.start(4, 73, 1)
	check(s.players[0].gun == 0, "Versus Arms Race restored")
	s = start()
	finish(s)
	s.pick.advance(s, s.pick.CONFIRM | 2, false)
	s.next()
	var scores = s.scores.duplicate()
	for p in s.players:
		p.ammo = 0
	s.resolve_round()
	check(not s.done, "Spent pistols can still be thrown")
	for p in s.players:
		s.combat.toss(s, p)
	s.resolve_round()
	check(not s.done and not s.shots.is_empty(), "Wait for the last throw")
	s.shots.clear()
	s.resolve_round()
	check(s.done and s.winner == -1 and scores == s.scores, "No shots or throws left draws")
	check(not s.pick.offer(s), "Nobody out, no deal")
	s.next()
	s.party.glitch = 4
	s.loot.clear()
	s.combat.toggle("Throw")
	for p in s.players:
		p.ammo = 0
	s.pick.active = false
	s.resolve_round()
	check(not s.done, "Versus One Shot untouched")
	s.pick.active = true
	s.resolve_round()
	check(s.done, "No throws when disabled")
	var choices = []
	for n in 2:
		s = start()
		finish(s)
		for i in s.pick.BOT_DELAY + 1:
			s.pick.advance(s, 0, true)
		choices.append(s.pick.chosen)
	check(choices[0] in [1, 4, 5] and choices[0] == choices[1], "Seeded bot choice")
	return failures
