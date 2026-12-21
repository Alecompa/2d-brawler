extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const DRILLS = {
	"--blade": Sim.Combat.BOOMERANG,
	"--lid": Sim.Combat.LID,
	"--rocket": Sim.Combat.ROCKET,
	"--ball": Sim.Combat.BALL,
	"--magnet": Sim.Combat.MAGNET,
	"--gravity": Sim.Combat.GRAVITY,
	"--tuna": Sim.Combat.TUNA,
	"--bubble": Sim.Combat.BUBBLE
}
var game
var options = OS.get_cmdline_user_args()
var pairing = []
const TRICKS = ["catch", "stomp", "flop", "lift"]
var trick = ""
var waiting = "--lobby" not in options


# This brain only lives in the isolated drills. The normal lobby and
# rematches rebuild the ordinary brains via reset_view().
class Partner:
	var level = 0
	var weapon
	var refill = 0.0
	var clock = 1.0
	var last_id = -1
	var counter = true

	func _init(gun):
		weapon = gun

	func controls(sim, p, dt):
		var player = sim.players[0]
		if (
			not player.alive
			and (
				weapon
				in [Sim.Combat.MAGNET, Sim.Combat.GRAVITY, Sim.Combat.TUNA, Sim.Combat.BUBBLE]
			)
		):
			# Put the drill weapon back in hand on respawn, before the next volley.
			refill = 2.0
			clock = 1.4
			return 0
		var flying = sim.shots.any(func(s): return s.gun == weapon)
		if (player.gun == weapon and player.ammo > 0) or flying:
			refill = 0
		else:
			refill += dt
			if (
				refill >= (2.0 if weapon == Sim.Combat.MAGNET else 1.0)
				and player.alive
				and sim.combat.available(weapon)
			):
				sim.loot.clear()
				sim.combat.clear_action(player)
				player.gun = weapon
				player.ammo = Sim.LOAD[weapon]
				refill = 0
		if weapon == Sim.Combat.TUNA:
			for shot in sim.shots:
				if shot.gun != weapon or shot.thrown or shot.banks == 0:
					continue
				if last_id != shot.uid:
					last_id = shot.uid
					counter = not counter
				if counter and p.ground and shot.life < 0.24:
					return Sim.JUMP
			return 0
		if weapon == Sim.Combat.BUBBLE:
			if p.bubble > 0:
				if last_id != sim.shot_serial:
					last_id = sim.shot_serial
					clock = 0.36
				clock -= dt
				if clock <= 0:
					clock = 0.26
					return Sim.JUMP
				return 0
			clock -= dt
			if clock <= 0 and p.alive and p.ground and sim.combat.available(weapon):
				clock = 2.8
				p.gun = weapon
				p.ammo = Sim.LOAD[weapon]
				return Sim.FIRE
			return 0
		if weapon == Sim.Combat.MAGNET:
			if p.alive and player.gun == weapon:
				if p.gun == -1:
					p.gun = 0
					p.ammo = Sim.LOAD[0]
				clock -= dt
				if clock <= 0:
					clock = 3.2
					p.gun = 2
					p.ammo = Sim.LOAD[2]
					return Sim.FIRE
				if p.gun == 2 and clock < 3.1:
					p.gun = 0
					p.ammo = Sim.LOAD[0]
			return 0
		if weapon == Sim.Combat.GRAVITY:
			clock -= dt
			if clock <= 0 and p.alive:
				clock = 1.45
				p.gun = 0
				p.ammo = Sim.LOAD[0]
				if sim.loot.is_empty():
					sim.combat.loose(sim, Vector2(580, 616), 3, 3)
				return Sim.FIRE
			return 0
		if weapon in [Sim.Combat.ROCKET, Sim.Combat.BALL]:
			# The first shot passes. Bat every other one back if it comes within reach.
			for shot in sim.shots:
				if shot.gun != weapon or shot.thrown or shot.owner != player.id:
					continue
				if last_id != shot.uid:
					last_id = shot.uid
					counter = not counter
				if not counter or not p.alive or not sim.combat.available(Sim.Combat.BAT):
					continue
				p.gun = Sim.Combat.BAT
				p.ammo = Sim.LOAD[p.gun]
				var delta = shot.pos - (p.pos - Vector2(0, 22))
				if delta.length() < 90 and delta.dot(shot.v) < 0:
					return Sim.FIRE | (Sim.LEFT if delta.x < 0 else Sim.RIGHT)
			if not counter:
				p.gun = -1
				p.ammo = 0
			return 0
		if weapon == Sim.Combat.BOOMERANG:
			# Hop over both legs of a horizontal throw, leaving the catch to the player.
			if flying and p.ground:
				for s in sim.shots:
					if (
						s.gun == weapon
						and (p.pos.x - s.pos.x) * s.v.x > 0
						and absf(p.pos.x - s.pos.x) < 128
					):
						return Sim.JUMP
			return 0
		clock -= dt
		if p.alive and clock <= 0 and sim.combat.available(0):
			clock = 0.85
			p.gun = 0
			p.ammo = Sim.LOAD[0]
			return Sim.FIRE
		return 0


# Training partners issue ordinary inputs. Every attempt starts from the
# same positions with the current movement and combat tuning still applied.
class TrickPartner:
	var level = 0
	var trick
	var acted = false

	func _init(name):
		trick = name

	func controls(sim, p, _dt):
		if acted or not p.alive:
			return 0
		match trick:
			"catch", "flop":
				if sim.elapsed >= 0.9:
					acted = true
					return Sim.THROW if trick == "catch" else Sim.FIRE
			"stomp":
				var player = sim.players[0]
				if p.pos.x <= player.pos.x + 10:
					acted = true
				elif not player.ground and player.pos.y < p.pos.y - 65:
					return Sim.LEFT
		return 0


func trick_drill(name):
	game.bots(1, 0)
	trick = name
	reset_trick()


func reset_trick():
	var s = game.sim
	var lift = trick == "lift"
	s.practice = true
	s.start(2, 73, 0 if lift else Sim.TRAINING)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	if lift:
		s.machines.restore(s, [3.4, [3.4, 0.0], 0.0, {}])
		s.machines.operators[0] = 1
	for p in s.players:
		p.gun = -1
		p.pos = Vector2(460 + p.id * 340, 632)
		if lift:
			p.pos = Vector2(120, 366) if p.id == 0 else Vector2(316, 222)
		elif trick == "stomp":
			p.pos = Vector2(590 + p.id * 100, 632)
		elif p.id == 1 or trick == "flop":
			p.gun = 0
		p.ammo = Sim.LOAD[p.gun] if p.gun >= 0 else 0
		p.home = p.pos
		p.last_pos = p.pos
		p.face = 1 - 2 * p.id
		p.aim = Vector2(p.face, 0)
	game.reset_view()
	game.brains[1] = TrickPartner.new(trick)
	game.mode = "play"
	game.paused = false


func _initialize():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://phase5-controls.cfg"
	game.mixer.settings_path = "user://phase5-audio.cfg"
	game.sim.combat.preview = true
	root.add_child.call_deferred(game)
	root.title = "Fuse Cats  /  Weapon playground"


func drill(gun):
	game.bots(1, 0)
	var s = game.sim
	s.practice = true
	s.start(2, 73, Sim.TRAINING)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	for p in s.players:
		p.home = Vector2(486 + p.id * 308, 632)
		if gun == Sim.Combat.TUNA:
			p.home.x = 420 + p.id * 400
		elif gun == Sim.Combat.MAGNET:
			p.home.x = 530 + p.id * 180
		elif gun == Sim.Combat.GRAVITY:
			p.home.x = 368 + p.id * 482
		elif gun == Sim.Combat.ROCKET:
			p.home.x = 390 + p.id * 500
		elif gun == Sim.Combat.BALL:
			p.home.x = 420 + p.id * 240
		p.pos = p.home
		p.last_pos = p.home
		p.face = 1 if p.id == 0 else -1
		p.aim = Vector2(p.face, 0)
		p.gun = (
			gun
			if p.id == 0
			else (0 if gun in [Sim.Combat.LID, Sim.Combat.MAGNET, Sim.Combat.GRAVITY] else -1)
		)
		p.ammo = Sim.LOAD[p.gun] if p.gun >= 0 else 0
	if gun == Sim.Combat.GRAVITY:
		s.combat.loose(s, Vector2(580, 616), 3, 3)
	game.reset_view()
	game.brains[1] = Partner.new(gun)
	game.mode = "play"
	game.paused = false


# A local review drill. A KO resets both inventories and all live
# projectiles together. Neither the lobby nor normal rematches inherit it.
func duel(left, right):
	if not game.sim.combat.available(left) or not game.sim.combat.available(right):
		return
	pairing = [left, right]
	game.bots(1, 1)
	reset_duel()


func reset_duel():
	var s = game.sim
	s.practice = true
	s.start(2, 73, Sim.TRAINING)
	for p in s.players:
		p.gun = pairing[p.id]
		p.ammo = Sim.LOAD[p.gun]
		p.home = Vector2(470 + 340 * p.id, 632)
		p.pos = p.home
		p.last_pos = p.home
	game.reset_view()
	game.brains[1] = game.Brain.new(1075)
	game.mode = "play"
	game.paused = false


func _physics_process(_dt):
	if not trick.is_empty():
		var arena = 0 if trick == "lift" else Sim.TRAINING
		if (
			game.mode != "play"
			or not game.sim.practice
			or game.sim.map != arena
			or not game.brains[1] is TrickPartner
		):
			trick = ""
		elif not game.paused and game.sim.elapsed >= 3.4:
			reset_trick()
	if not pairing.is_empty():
		if game.mode != "play" or not game.sim.practice or game.sim.map != Sim.TRAINING:
			pairing.clear()
		elif not game.paused and game.sim.players.any(func(p): return not p.alive):
			reset_duel()
	return false


func _process(_delta):
	if waiting and game.is_node_ready() and not game.roster.title and not game.devices.is_empty():
		waiting = false
		for name in TRICKS:
			if "--" + name in options:
				trick_drill(name)
				return false
		var idx = options.find("--duel")
		if idx >= 0 and idx + 2 < options.size():
			var a = options[idx + 1].to_int()
			var b = options[idx + 2].to_int()
			if a >= 0 and a < Sim.GUNS.size() and b >= 0 and b < Sim.GUNS.size():
				duel(a, b)
				return false
		for flag in DRILLS:
			if flag in options:
				drill(DRILLS[flag])
				return false
		var tour = "--tour" in options
		# Cover every pickup before overtime, including the Orbit Nine high crown.
		game.roster.rotation = [0, 4, 8, 2, 9, 6, 12, 1, 17, 11, 7, Sim.Arenas.FREIGHT] if tour else [0, 7, Sim.LARGE]
		game.sim.party.fixed_rounds = tour
		for level in 3:
			game.bots(1, level)
		game.sim.tune.Wins = game.roster.rotation.size() if tour else 3
		game.launch()
	return false
