extends "res://code/gameplay/match.gd"

var cause = ""
var crane
var roof
var boss:
	get:
		return roof if roof else crane


func tick(inputs, dt):
	if boss and not done:
		boss.before_tick(self)
	super.tick(inputs, dt)


func resolve_round(dt = 1.0 / 120):
	if not boss:
		super.resolve_round(dt)
		return
	boss.after_tick(self)
	if not players[0].alive:
		done = true
		winner = 1


func projectile(shot, dt):
	if super.projectile(shot, dt):
		return true
	return boss != null and boss.intercept(self, shot)


func refill_delay(item):
	return 1.0 if boss else super.refill_delay(item)


func refill(item):
	if boss:
		item.gun = 0
		item.ammo = LOAD[0]
	else:
		super.refill(item)


func kill(p, source = -1, kind = ""):
	if p.id == 0 and p.alive:
		if source < 0:
			cause = "Caught on the rails" if map == Arenas.TRAIN else "Fell off the stage"
			if map == Arenas.STORM:
				cause = "Caught on the live bridge"
			if p.slam > 0:
				cause = "Slammed into the wall"
			if roof:
				cause = "Fell from the roof"
		elif source == p.id:
			cause = "Your own shot came back"
		elif kind == "melee":
			cause = "Caught in a swing"
		elif kind == "return":
			cause = "Your rival returned fire"
		elif map in [Arenas.TRAIN, 1]:
			cause = "Hit by Zip"
		elif map == Arenas.MEDIUM:
			cause = "Hit by the pursuer"
		elif map in [Arenas.ORBIT, Arenas.STORM]:
			cause = "Hit by the pilot" if map == Arenas.ORBIT else "Hit by the spark"
		elif map == Arenas.FREIGHT:
			cause = "Hit by B%d" % source
		elif map == Arenas.HARBOUR:
			cause = "Hit by the skater"
		elif map == Arenas.SHRINE:
			cause = "Hit by the ronin"
		elif map == Arenas.CONCERT:
			cause = "Hit by the DJ"
		elif map == Arenas.LARGE:
			cause = "Hit by the climber"
		else:
			cause = "Hit by the guard"
	super.kill(p, source, kind)
