extends SceneTree

# Two fixed openings, both seat orders, every legal starting pair. Each side
# gets the same opponents and seeds. Pickups stay enabled after first contact.
const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
const LIMIT = 1440
var rows = []
var failures = 0


func duel(left, right, stage, level, trial):
	var s = Sim.new()
	s.combat.preview = true
	# Keep the original Claw Lab trials identical as the map list grows.
	var seed_stage = 10 if stage == Sim.TRAINING else stage
	var seed_value = 73 + seed_stage * 100 + level + 19 * (trial >> 1)
	s.start(2, seed_value, stage)
	var brains = [Brain.new(seed_value + trial % 2), Brain.new(seed_value + 1 - trial % 2)]
	var weapons = [left, right]
	for p in s.players:
		p.gun = weapons[p.id]
		p.ammo = s.LOAD[p.gun]
		brains[p.id].level = level
		if stage == s.TRAINING:
			p.pos = Vector2(470 + 340 * p.id, 632)
			p.last_pos = p.pos
			p.home = p.pos
	var tick = 0
	while tick < LIMIT and not s.done:
		s.tick(
			[brains[0].controls(s, s.players[0], DT), brains[1].controls(s, s.players[1], DT)], DT
		)
		tick += 1
		if tick % 30 == 0 or s.done:
			for p in s.players:
				if (
					not p.pos.is_finite()
					or not p.v.is_finite()
					or p.ammo < 0
					or (p.gun < 0 and p.ammo > 0)
					or (p.gun >= 0 and p.ammo > s.LOAD[p.gun])
				):
					push_error("Bad player state %d %d %d tick %d" % [left, right, stage, tick])
					failures += 1
					return
			for shot in s.shots:
				if (
					not shot.pos.is_finite()
					or shot.owner not in [0, 1]
					or not s.combat.available(shot.gun)
				):
					push_error("Invalid projectile")
					failures += 1
					return
	rows.append([stage, level, left, right, s.winner if s.done else -2, tick, trial])


func _initialize():
	for setup in [[Sim.TRAINING, 1], [0, 2]]:
		for left in Sim.GUNS.size():
			for right in Sim.GUNS.size():
				for trial in 4:
					duel(left, right, setup[0], setup[1], trial)
	var report = {"weapons": Sim.GUNS, "rows": rows, "limit": LIMIT}
	var out = FileAccess.open("user://weapon-sweep.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(report))
	out.close()
	print(
		"Sweep: ",
		rows.size(),
		" duels, ",
		failures,
		" failures. ",
		ProjectSettings.globalize_path("user://weapon-sweep.json")
	)
	quit(failures)
