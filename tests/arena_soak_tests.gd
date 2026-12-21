extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
const LIMIT = 5400


func trial(level, map, offset):
	var s = Sim.new()
	s.combat.preview = true
	var base = 578 + map + offset * 100
	s.start(4, base, map)
	for n in offset:
		s.next(map)
	var bots = []
	for i in 4:
		bots.append(Brain.new(base + i))
		bots[i].level = level
	for i in LIMIT:
		var bits = []
		for p in s.players:
			bits.append(bots[p.id].controls(s, p, DT))
		s.tick(bits, DT)
		if s.done:
			return i + 1
	push_error(
		(
			"Unfinished %d, level %d, round %d, survivors %s"
			% [
				map,
				level,
				offset + 1,
				s.players.filter(func(p): return p.alive).map(func(p): return [p.gun, p.pos])
			]
		)
	)
	return 0


func _initialize():
	var failed = 0
	for level in 3:
		var longest = 0
		for map in Sim.TRAINING:
			for offset in 3:
				var ticks = trial(level, map, offset)
				if ticks == 0:
					failed += 1
				longest = maxi(longest, ticks)
		print(
			"Four bots · ",
			Brain.LEVELS[level],
			" · ",
			Sim.TRAINING * 3,
			" rounds, longest ",
			longest * DT,
			" s"
		)
	print("Arena soak: ", Sim.TRAINING * 9, " rounds, ", failed, " failures")
	quit(int(failed > 0))
