extends RefCounted

# Both the host and guests derive warnings from the projectiles they can see.
# No extra packets or simulation inputs. A volley produces one short cue.
var positions = {}
var startled_until = {}
var next_flyby = 0.0
var fuse_id = -1
var fuse_step = -1


static func close_pass(a, b, rect):
	var travel = b - a
	var center = rect.get_center()
	if (center - a).dot(travel) <= 0 or (center - b).dot(travel) > 0:
		return false
	# Project the hitbox onto the normal to exclude even diagonal corner hits.
	var normal = travel.orthogonal().normalized()
	var clearance = absf((center - a).dot(normal)) - 0.5 * rect.size.dot(normal.abs())
	return clearance > 0 and clearance <= 22


# Follow the shortest live fuse. Match the slow and urgent flash rates.
func tick_fuse(shot):
	if shot == null:
		fuse_id = -1
		return ""
	var ms = roundi(shot.life * 1000)
	var urgent = ms <= 450
	# Give the first urgent tick a full beat before the next tick.
	var phase = ceili((ms - 50) / 100.0) if urgent else 5 + ceili((ms - 450) / 250.0)
	var tick = fuse_id == shot.uid and phase < fuse_step and ms > 35
	fuse_id = shot.uid
	fuse_step = phase
	return ("urgent" if urgent else "fuse") if tick else ""


func update(game):
	var earliest = null
	var live = {}
	var now = game.clock_time
	for shot in game.sim.shots:
		if shot.thrown:
			continue
		if shot.gun in [2, game.Sim.Combat.STICKY]:
			if earliest == null or shot.life < earliest.life:
				earliest = shot
			continue
		var prev = positions.get(shot.uid, shot.last_pos)
		live[shot.uid] = shot.pos
		if prev == shot.pos:
			continue
		for p in game.sim.players:
			if p.id == shot.owner or not p.alive or now < startled_until.get(p.id, 0.0):
				continue
			if close_pass(prev, shot.pos, game.sim.hurtbox(p)):
				game.world.poses.startle(p.id, now)
				startled_until[p.id] = now + 0.34
				if now >= next_flyby:
					game.play("flyby")
					next_flyby = now + 0.16
	positions = live
	var cue = tick_fuse(earliest)
	if cue:
		game.play(cue)
