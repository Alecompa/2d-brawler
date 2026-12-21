extends "res://tests/fixtures/suite.gd"

const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")


func start(friendly = false):
	var s = Sim.new()
	s.combat.preview = true
	s.teams.active = true
	s.teams.friendly = friendly
	s.party.variant = s.party.Variant.CHAOS
	s.tune.Wins = 2
	s.start(4, 101, 1)
	for i in 4:
		s.players[i].pos = Vector2(220 + [0, 170, 80, 490][i], 250)
		s.players[i].last_pos = s.players[i].pos
	return s


func scoring():
	var s = start()
	check(s.party.glitch == 0, "Suspend automatic glitches")
	for i in 6:
		s.teams.cycle(1)
		s.start(4, 103, 1)
		var pair = s.teams.members(1)
		s.kill(s.players[pair[0]])
		s.resolve_round()
		check(not s.done, "Two live sides continue")
		s.kill(s.players[pair[1]])
		s.resolve_round()
		s.resolve_round()
		check(s.done and s.teams.totals(s) == [1, 0], "One point for two survivors")
		s.next()
		s.kill(s.players[s.teams.members(0)[0]])
		for id in pair:
			s.kill(s.players[id])
		s.resolve_round()
		check(s.champion() == s.teams.members(0)[0], "Both winning seats share the score")
		check(s.scores[s.winner] == 2 and s.scores[s.champion()] == 2, "Mirrored seats")
	s.start(4, 73, 1)
	s.party.fixed_rounds = true
	for side in 2:
		for id in s.teams.members(side):
			s.kill(s.players[id])
		s.resolve_round()
		check(s.champion() < 0, "Fixed rounds and tied overtime")
		s.next()
	for p in s.players:
		s.kill(p)
	s.resolve_round()
	check(s.done and s.winner == -1 and s.champion() < 0 and s.scores == [1,1,1,1], "Wipe draws")
	s.next()
	for i in [1, 3]:
		s.kill(s.players[i])
	s.resolve_round()
	check(s.champion() == 0 and s.teams.totals(s) == [2,1], "Overtime settled")


func shoot(s, gun, thrown = false):
	var p = s.players[0]
	p.gun = gun
	p.ammo = 2
	var shot = s.combat.projectile(s, p, Vector2(700,0), 1.0)
	shot.thrown = thrown
	shot.ammo = 2
	shot.pos = s.players[2].pos - Vector2(0,22)
	return shot


func combat(friendly):
	for gun in [0, Sim.Combat.RICO, Sim.Combat.ROCKET, Sim.Combat.BUBBLE, Sim.Combat.STICKY]:
		var s = start(friendly)
		var shot = shoot(s, gun)
		var ally = s.players[2]
		var hit = s.projectile(shot, DT)
		if gun == Sim.Combat.STICKY:
			check((shot.stuck == 2) == friendly, "Sticky attachment")
		elif gun == Sim.Combat.BUBBLE:
			check((ally.bubble > 0) == friendly, "Bubble trapping")
		else:
			check(hit == friendly and ally.alive != friendly, "Friendly shot %d" % gun)
			if not friendly:
				shot.pos = s.players[1].pos - Vector2(0,22)
				check(s.projectile(shot, DT) and not s.players[1].alive, "Pass through to rival")
	var s = start(friendly)
	var bomb = shoot(s, 2)
	bomb.life = 0.001
	s.projectile(bomb, DT)
	check(s.players[2].alive != friendly and not s.players[1].alive, "Blast checks owner")
	check(not s.players[0].alive, "Self damage preserved")
	s = start(friendly)
	var ally = s.players[2]
	var thrown = shoot(s, 0, true)
	check(s.projectile(thrown, DT) == friendly and ally.alive != friendly, "Uncaught throw")
	s = start(friendly)
	ally = s.players[2]
	ally.catch_time = 0.05
	var pass_shot = shoot(s, 0, true)
	check(s.projectile(pass_shot, DT) and ally.alive and ally.gun == 0 and ally.ammo == 2,
		"Cooperative catch before damage")
	s = start(friendly)
	var p = s.players[0]
	ally = s.players[2]
	ally.pos = p.pos + Vector2(28,0)
	ally.gun = 1
	ally.ammo = 4
	s.combat.grab(s, p)
	check((p.gun == 1) == friendly, "Steal respects friendly fire")
	p.swing = 0.05
	p.swing_dir = Vector2.RIGHT
	p.attack = Sim.Combat.BLADE
	s.combat.melee(s, p)
	check(ally.alive != friendly, "Friendly melee")
	s = start(friendly)
	p = s.players[0]
	p.gun = 0
	p.ammo = 2
	p.pos = Vector2(640, 622)
	s.players[2].pos = Vector2(635, 622)
	s.players[1].pos = Vector2(750, 622)
	s.players[3].pos = Vector2(920, 622)
	var brain = Brain.new(8)
	brain.age = 6
	brain.level = 2
	var keys = brain.plan(s, p)
	check(keys & Sim.RIGHT and keys & Sim.FIRE, "Bot aims at opponent even with friendly fire")


func run():
	scoring()
	combat(false)
	combat(true)
	return failures
