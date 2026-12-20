extends SceneTree
const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
var s = Sim.new()
var failures = 0


func check(ok, msg):
	if not ok:
		failures += 1
		push_error(msg)


func stage(id, pos):
	s.start(1, 734, id)
	var p = s.players[0]
	p.pos = pos
	p.last_pos = pos
	return p


func step(n, keys = 0):
	for tick in n:
		s.tick([keys], DT)


func _initialize():
	s.lab = true
	s.practice = true
	var m = s.machines
	var p = stage(0, Vector2(120, 506))
	for frame in 215:
		step(1)
		if frame > 165:
			for alpha in [0.0, 0.25, 0.5, 0.75, 1.0]:
				var feet = roundi(p.last_pos.lerp(p.pos, alpha).y * 0.25)
				var deck = roundi(m.drawn_floor(s, 9, alpha)[1] * 0.25)
				check(feet == deck, "Sub-tick lift alignment")
	check(p.ground and p.pos.y < 506 and p.pos.y > 366, "Elevator collects a hallway rider")
	step(202)
	check(p.pos.y == 222 and p.ground, "Elevator reaches roof")
	step(350)
	check(
		p.pos.y == 222 and m.lifts[0] == 0 and m.lifts[1] == 0,
		"Elevator retracts without dragging rider"
	)
	for map in [1, 3]:
		var f = s.MAPS[map][6]
		p = stage(map, Vector2(640, f[1]))
		var home = s.scenery.props[4 if map == 1 else 6].foot
		s.combat.loose(s, Vector2(660, f[1] - 16), 0, 1)
		s.loot.back().vy = 0
		var sticky = s.combat.projectile(s, p, Vector2.ZERO, 3)
		sticky.gun = s.combat.STICKY
		sticky.stuck = s.combat.SURFACE
		sticky.pos = p.pos
		step(120)
		var dx = s.floors[6][0] - f[0]
		check(dx > 100 and abs(p.pos.x - 640 - dx) < 0.05 and p.ground, "Moving deck carries rider")
		check(
			(
				abs(s.stations[6].pos.x - p.pos.x) < 0.05
				and abs(s.loot.back().pos.x - p.pos.x - 20) < 0.05
			),
			"Fixed and loose gear follow deck"
		)
		check(
			abs(s.scenery.props[4 if map == 1 else 6].foot.x - home.x - dx) < 0.05,
			"Prop follows collision"
		)
		check(sticky.pos.distance_to(p.pos) < 0.1, "Sticky rides platform")
		step(1, s.DOWN | s.JUMP)
		step(12)
		check(p.pos.y > f[1], "Drop through moving deck")
		s.next(map)
		check(s.floors == s.MAPS[map] and s.floors[6][0] == 520, "Clean map reset")
	p = stage(2, Vector2(228, 552))
	step(1, s.JUMP)
	var jump = p.v.y
	p = stage(2, Vector2(228, 552))
	s.scenery.smash(s, 0, 0)
	step(1, s.JUMP)
	check(jump < p.v.y - 200, "Fan jump depends on power")
	p = stage(3, Vector2(135, 210))
	s.scenery.blast(s, Vector2(44, 190), 0)
	step(12)
	check(m.missing(7) and p.pos.y > 210 and s.stations[7].wait > 0, "Blast drops cargo and rider")
	p = stage(4, Vector2(98, 544))
	s.scenery.smash(s, 0, 0)
	step(2, s.LEFT)
	check(p.slide > 0 and p.v.x < -800, "Slick on broken bowl")
	p = stage(5, Vector2(720, 784))
	step(40)
	check(m.timers.get(9, 0) < 0 and p.ground, "Stall warns before collapse")
	step(55)
	check(m.missing(9) and not p.ground, "Stall gives way")
	step(490)
	check(
		not m.missing(9) and s.land_y(Vector2(720, 780), Vector2(720, 790)) == 784,
		"Stall regenerates"
	)
	p = stage(6, Vector2(964, 920))
	step(125)
	check(p.ground and p.pos.y == 1052 and s.floors[12][1] == 788, "Paired counterweights")
	step(1, s.JUMP)
	step(20, s.JUMP)
	check(s.floors[11][1] < 1052 and p.pos.y < 1000, "Counterweight released")
	p = stage(7, Vector2(536, 344))
	step(20, s.FIRE)
	check(
		m.missing(7) and not p.ground and s.land_y(Vector2(640, 342), Vector2(640, 348)) > 344,
		"Arrow lane opens through beam"
	)
	var copy = Sim.new()
	copy.start(1, 3, 7)
	copy.scenery.broken = s.scenery.broken
	copy.machines.restore(copy, m.snapshot())
	check(
		copy.machines.missing(7) and copy.machines.surfaces.size() == 7,
		"Recover destroyed section from snapshot"
	)
	step(490)
	check(
		not m.missing(7) and s.scenery.intact(s.scenery.props.size() - 1) and s.stations[7].wait <= 0,
		"Seal and gun regenerate"
	)
	p = stage(8, Vector2(344, 530))
	m.time = 2.6
	step(1)
	check(p.v.y < -1200, "Vent blast")
	p = stage(8, Vector2(344, 530))
	m.time = 2.6
	s.scenery.smash(s, 2, 0)
	step(1)
	check(p.v.y >= 0, "Cut vent power")
	p = stage(9, Vector2(640, 310))
	p.ground = false
	var bomb = s.combat.projectile(s, p, Vector2.ZERO, 1)
	bomb.gun = 2
	step(12)
	check(p.v.y < 110 and bomb.v.y < 75, "Orbital gravity affects players and projectiles")
	s.party.rules["Arena toys"] = false
	for i in s.TRAINING:
		s.next(i)
		step(20)
		check(
			s.floors == s.MAPS[i] and not m.enabled and m.surfaces.size() == s.floors.size(),
			"Static variant %d" % i
		)
	s.party.rules["Arena toys"] = true
	step(1)
	check(m.enabled, "Live switch")
	# Match the shared difficulty selector for all three levels.
	s.lab = false
	for level in 3:
		var total = 0
		for map in s.TRAINING:
			s.start(3, 180 + map, map)
			var brains = []
			for id in 3:
				var brain = Brain.new(31 + id)
				brain.level = level
				brains.append(brain)
			for frame in 15 * 120:
				var controls = []
				for player in s.players:
					controls.append(brains[player.id].controls(s, player, DT))
				s.tick(controls, DT)
			var attacks = 0
			for player in s.players:
				check(player.pos.is_finite(), "Invalid movement state")
				attacks += s.party.stats[player.id][0]
			check(attacks > 0, "Level %d no combat in %d" % [level, map])
			total += attacks
		print(Brain.LEVELS[level], " attacks over ten 15s practice runs: ", total)
	print("Interactive arenas: ", failures, " failures")
	quit(failures)
