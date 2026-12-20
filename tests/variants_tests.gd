extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const Rules = preload("res://code/gameplay/variants.gd")
var s = Sim.new()
var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func start(id, x, y):
	s.start(1, 707, id)
	s.players[0].pos = Vector2(x, y)
	return s.players[0]


func step(n, keys = 0):
	for tick in n:
		s.tick([keys], 1.0 / 120)


func _initialize():
	s.practice = true
	var m = s.machines
	for offset in [0, 6]:
		var cat = start(Maps.RAIN, 640, 506)
		m.time = offset + 3.45
		check(Rules.evade(s, cat) == Sim.JUMP, "Bots see approaching surge")
		step(20)
		check(cat.warp > 0 and cat.v.x * (1 if offset == 0 else -1) > 0, "Surge direction")
		cat = start(Maps.RAIN, 640, 506)
		m.time = offset + 3.45
		step(50, Sim.JUMP)
		check(cat.warp <= 0, "Jump clears surge")
	var p = start(Maps.SNOW, 640, 484)
	step(58)
	check(p.pos.y > 490 and p.ground, "Snow sags under rider")
	var snapshot = m.snapshot().duplicate(true)
	var y = p.pos.y
	step(115)
	check(m.missing(5) and p.pos.y == 624, "Falling snow leaves lower route")
	step(440)
	check(not m.missing(5) and s.floors[5][1] == 484, "Bridge reforms")
	m.restore(s, snapshot)
	check(s.floors[5][1] == y, "Restored bridge height")
	p = start(Maps.ERUPTION, 640, 544)
	step(395)
	check(p.ground and p.pos.y == 334, "Raft lifts rider")
	step(300)
	check(p.ground and p.pos.y == 544, "Raft returns")
	p = start(Maps.DARK, 380, 524)
	step(410)
	check(m.missing(9) and not m.missing(10) and p.pos.y == 620, "West outage")
	step(720)
	check(not m.missing(9) and m.missing(10), "East outage")
	s.party.rules["Arena toys"] = false
	for id in Maps.ORIGINAL:
		s.start(1, 707, id)
		step(720)
		check(s.floors == s.MAPS[id] and m.timers.is_empty(), "Static variant %d" % id)
	print("Variant checks: ", failures, " failures")
	quit(failures)
