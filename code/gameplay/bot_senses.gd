extends RefCounted

# What a bot has noticed under the duel rules. It acts on where a rival was a
# moment ago and changes between two moods. A hunting bot goes to the rival's
# height, stops and aims before it fires. A passing bot runs somewhere else and
# shoots only if it happens to notice a rival in line. Harder bots line up and
# notice sooner, but every level sees with the same delay.
const AIM = [0.3, 0.16, 0.08]
const NOTICE = [0.2, 0.35, 0.5]  # Chance per look. Harder levels look more often.
const RECOVER = [0.7, 0.4, 0.2]
const HUNT = [1.6, 3.4]
const PASS = [1.0, 2.4]
var past = []
var hunting = true
var mood_until = 0.0
var since = -1.0
var shots = {}
var spot = null
var wakes = -1.0


func reset():
	past.clear()
	shots.clear()
	since = -1.0
	mood_until = 0.0
	spot = null


# Called at each decision, about eleven times a second.
func look(sim, p, now, rng):
	var moment = {}
	for other in sim.players:
		if other.id != p.id and other.alive:
			moment[other.id] = other.duplicate()
	past.append([now, moment])
	var delay = sim.duel.seconds("See ms")
	while past.size() > 1 and past[1][0] <= now - delay:
		past.pop_front()
	var live = {}
	for shot in sim.shots:
		live[shot.uid] = shots.get(shot.uid, now)
	shots = live
	if now >= mood_until:
		hunting = rng.randf() * 100 < sim.duel.values["Hunt %"]
		var span = HUNT if hunting else PASS
		mood_until = now + rng.randf_range(span[0], span[1])
		since = -1.0
		spot = null


# The rival as it was "See ms" ago. A rival first seen just now is still a blur,
# so the oldest memory has to do.
func seen(rival):
	if past.is_empty():
		return rival
	return past[0][1].get(rival.id, rival)


# Nobody reacts to a bullet in the moment it leaves the barrel.
func noticed(sim, shot, now):
	return now - shots.get(shot.uid, now) >= sim.duel.seconds("See ms") * 0.6


func fires(aligned, now, level, rng):
	if not aligned:
		since = -1.0
		return false
	if since < 0:
		since = now
	if not hunting:
		return rng.randf() < NOTICE[level]
	return now - since >= AIM[level]


# A passing bot runs to a floor on the far side of the rival, so its way often
# crosses the rival's line.
func destination(sim, p, rival, rng):
	if spot != null and spot.distance_to(p.pos) > 70:
		return spot
	var choices = []
	var side = signf(rival.pos.x - p.pos.x) if absf(rival.pos.x - p.pos.x) > 40 else (1.0 if rng.randf() < 0.5 else -1.0)
	for f in sim.machines.surfaces:
		var x = clampf(rival.pos.x + side * rng.randf_range(140, 320), f[0] + 36, f[2] - 36)
		var point = Vector2(x, f[1])
		if f[2] - f[0] > 90 and point.distance_to(p.pos) > 160 and absf(f[1] - rival.pos.y) < 170:
			choices.append(point)
	spot = choices[rng.randi_range(0, choices.size() - 1)] if not choices.is_empty() else rival.pos
	return spot


# A limp cat gets up after the shortest wait plus a moment to come round.
func rise(sim, p, level):
	return sim.JUMP if p.flop >= sim.duel.seconds("Limp ms") + RECOVER[level] else 0
