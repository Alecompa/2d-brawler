extends SceneTree

const Alerts = preload("res://code/audio/alerts.gd")
const Sim = preload("res://code/gameplay/match.gd")
const Poses = preload("res://code/rendering/cat_poses.gd")
var failures = 0
var sim = Sim.new()
var clock_time = 1.0
var world = {poses = Poses.new()}
var cues = []


func play(cue):
	cues.append(cue)


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	var alerts = Alerts.new()
	var player = {id = 0, pos = Vector2(0, 22), slide = 0, alive = true}
	sim.players = [player]
	var box = sim.hurtbox(player)
	check(not Alerts.close_pass(Vector2(-90, 0), Vector2(30, 0), box), "Ignore direct hits")
	check(not Alerts.close_pass(Vector2(-90, 50), Vector2(30, 50), box), "Ignore distant shots")
	var shot = {
		uid = 1,
		gun = 0,
		thrown = false,
		owner = 1,
		last_pos = Vector2(-60, 30),
		pos = Vector2(-6, 30)
	}
	sim.shots = [shot]
	alerts.update(self)
	check(cues.is_empty(), "Wait until the shot passes")
	var next = shot.duplicate()
	next.pos.x = 50
	next.last_pos.x = 44
	sim.shots = [next, next.merged({uid = 2, last_pos = shot.pos}, true)]
	alerts.update(self)
	check(
		cues == ["flyby"] and world.poses.startled.get(0) == 1.0,
		"One reaction per passing volley across snapshot replacements"
	)
	clock_time += 1
	sim.shots = [next.merged({uid = 3, owner = 0, last_pos = shot.pos}, true)]
	alerts.update(self)
	check(
		cues == ["flyby"] and alerts.positions.size() == 1,
		"Ignore own shot and drop stale positions"
	)
	sim.shots = [
		{uid = 4, thrown = false, gun = 2, life = 1.1},
		{uid = 5, thrown = false, gun = Sim.Combat.STICKY, life = 0.8}
	]
	alerts.update(self)
	for t in [0.65, 0.64, 0.42, 0.39, 0.34, 0.01]:
		sim.shots[1].life = t
		alerts.update(self)
	check(
		cues == ["flyby", "fuse", "urgent", "urgent"],
		"Follow the shortest fuse, silencing the last instant"
	)
	sim.shots.clear()
	alerts.update(self)
	check(alerts.fuse_id == -1, "Stop at detonation")
	var bomb = {uid = 6, life = 1.05}
	var sequence = []
	for ms in range(1050, 0, -10):
		bomb.life = ms * 0.001
		if alerts.tick_fuse(bomb):
			sequence.append(1050 - ms)
	check(sequence == [100, 350, 600, 700, 800, 900, 1000], "Default countdown matches dashboard")
	print("Projectile alerts: ", failures, " failures")
	quit(failures)
