extends RefCounted

var recent = []
var best = []
var score = -1
var time = 0.0
var remaining = 0.0
var last_alive = 0
var map = -1
var stage = -1
var post = 0
var last_round = 0


func reset():
	recent.clear()
	best.clear()
	score = -1
	post = 0
	last_alive = 0
	last_round = 0


# Capture visual samples locally. Replay never rewinds the simulation.
func sample(g, dt):
	var s = g.sim
	if g.mode == "lobby" or (g.mode == "ready" and s.round_no == 1 and last_round > 0):
		reset()
	if g.mode not in ["play", "result"] or g.paused or s.practice:
		return
	if last_round != s.round_no or map != s.map:
		last_round = s.round_no
		recent.clear()
		post = 0
		last_alive = s.players.size()
		map = s.map
	remaining -= dt
	if remaining > 0:
		return
	remaining = maxf(0, remaining + 1.0 / 30)
	var cats = []
	var shots = []
	var alive = 0
	var power = 0
	for p in s.players:
		if p.alive:
			alive += 1
			cats.append([p.id, p.pos, p.gun, p.aim])
			power = maxi(power, roundi(p.v.length() / 150) + int(p.swing > 0) * 10)
	for shot in s.shots:
		shots.append([shot.pos, shot.owner])
		if shot.thrown:
			power += 4
	var debris = []
	for spark in g.sparks.slice(-32):
		debris.append([spark.p, spark.c])
	recent.append([cats, shots, debris, s.machines.surfaces.duplicate(true)])
	if post > 0:
		best.append(recent.back())
		post -= 1
	if recent.size() > 66:
		recent.pop_front()
	if alive < last_alive:
		var rank = power + shots.size() + 20 * (last_alive - alive)
		if rank > score:
			best = recent.duplicate()
			stage = map
			post = 12
			score = rank
	last_alive = alive


func draw(g):
	if best.is_empty():
		return
	var frame = best[int(time * 18) % best.size()]
	var scale = 320.0 / g.sim.Arenas.SIZES[stage].x
	g.box(0, 0, 320, 180, g.INK)
	for f in frame[3]:
		g.box(f[0] * scale, f[1] * scale, (f[2] - f[0]) * scale, 4, g.VIOLET)
		g.box(f[0] * scale, f[1] * scale, (f[2] - f[0]) * scale, 1, g.MINT)
	for actor in frame[0]:
		var pos = (actor[1] * scale).round()
		g.cat_icon(pos - Vector2(0, 6), g.sim.party.skins[actor[0]], g.COLORS[actor[0]])
		if actor[2] >= 0:
			g.weapon(pos - Vector2(0, 4) + actor[3] * 7, actor[2], actor[3])
	for shot in frame[1]:
		var p = shot[0] * scale
		g.box(p.x, p.y, 3, 2, g.COLORS[shot[1]])
	for spark in frame[2]:
		var pixel = spark[0] * scale
		g.box(pixel.x, pixel.y, 1, 1, spark[1])
	g.label("REPLAY", 10, 7, g.PINK)
	g.label("B BACK" if g.has_pad() else "ESC BACK", 270, 7, g.MILK)
	g.box(0, 178, 320 * (int(time * 18) % best.size() + 1) / float(best.size()), 2, g.GOLD)
