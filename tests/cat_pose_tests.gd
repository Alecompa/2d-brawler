extends SceneTree

const Poses = preload("res://code/rendering/cat_poses.gd")
const Match = preload("res://code/gameplay/match.gd")
var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	var poses = Poses.new()
	var sim = Match.new()
	sim.start(2, 123, 0)
	var cat = sim.players[0]
	var before = cat.duplicate(true)
	for i in 17:
		poses.update(cat.duplicate(true), i * 0.25, false, false)
	check(poses.seats[0].age == Poses.NAP_AFTER, "Guest snapshots preserve continuous rest")
	check(poses.update(sim.players[1], 4, false, false).age == 0, "Independent seat clock")
	check(poses.update(cat, 4, true, false).pose == Poses.PANIC, "Bomb wakes the cat")
	check(poses.update(cat, 4, false, false).age == 0, "Residual sleep cleared")
	check(cat == before, "Presentation leaves the fighter untouched")
	cat.ground = false
	cat.v.y = 950
	check(poses.update(cat, 5, false, false).pose == Poses.FALL, "Free fall")
	cat.clinging = true
	check(poses.update(cat, 5, false, false).pose == Poses.NORMAL, "Cling has priority")
	check(poses.update(cat, 5, true, true).pose == Poses.WIN, "Round won")
	cat.clinging = false
	cat.ground = true
	cat.v = Vector2.ZERO
	poses.startle(0, 6)
	poses.startle(0, 6.1)
	check(
		poses.update(cat.duplicate(true), 6.15, false, false).pose == Poses.FLINCH,
		"Flinch survives snapshots"
	)
	check(poses.update(cat, 6.15, true, false).pose == Poses.PANIC, "Bomb takes priority")
	check(poses.update(cat, 6.33, false, false).pose == Poses.IDLE, "Volley cannot extend flinch")
	cat.gun = Match.Combat.DOUBLE
	check(poses.update(cat, 7, false, false).pose == Poses.HEFT, "Brace for heavy gun")
	for frame in 41:
		var rows = preload("res://assets/art/sprites.gd").HEAD.duplicate()
		Poses.head(rows, {pose = Poses.HEFT, age = frame / 25.0})
		var left_eye = 5 if frame % 40 < 7 else 6
		check(
			rows[5].find("ww") == left_eye and rows[5].rfind("ww") == left_eye + 4,
			"Both eyes shift one pixel after the regrip"
		)
		check(
			rows[5] == rows[6] and rows[6].count("ww") == 2 and not "w" in rows[7],
			"Both eye rows follow the lift"
		)
	cat.v.x = 200
	check(poses.update(cat, 7, false, false).pose == Poses.NORMAL, "Running releases brace")
	cat.voice = 0.4
	check(poses.update(cat, 7.1, false, false).pose == Poses.MEOW, "Animate existing voice timer")
	check(is_equal_approx(poses.seats[0].age, 0.2), "Voice timing stays aligned")
	print("Cat reactions: ", failures, " failures")
	quit(failures)
