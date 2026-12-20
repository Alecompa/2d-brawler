extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
var game
var options = OS.get_cmdline_user_args()
var waiting = "--lobby" not in options


# This brain only lives in the two isolated drills. The normal lobby and
# rematches rebuild the ordinary brains via reset_view().
class Partner:
	var level = 0
	var weapon
	var refill = 0.0
	var clock = 1.0

	func _init(gun):
		weapon = gun

	func controls(sim, p, dt):
		var player = sim.players[0]
		var flying = sim.shots.any(func(s): return s.gun == weapon)
		if player.gun == weapon or flying:
			refill = 0
		else:
			refill += dt
			if refill >= 1.0 and player.alive and sim.combat.available(weapon):
				sim.loot.clear()
				sim.combat.clear_action(player)
				player.gun = weapon
				player.ammo = 1
				refill = 0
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


func _initialize():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://phase5-controls.cfg"
	game.mixer.settings_path = "user://phase5-audio.cfg"
	game.sim.combat.preview = true
	root.add_child.call_deferred(game)
	root.title = "Fuse Cats  /  Return fire"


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
		p.pos = p.home
		p.last_pos = p.home
		p.face = 1 if p.id == 0 else -1
		p.aim = Vector2(p.face, 0)
		p.gun = gun if p.id == 0 else (0 if gun == Sim.Combat.LID else -1)
		p.ammo = Sim.LOAD[p.gun] if p.gun >= 0 else 0
	game.reset_view()
	game.brains[1] = Partner.new(gun)
	game.mode = "play"
	game.paused = false


func _process(_delta):
	if waiting and game.is_node_ready() and not game.roster.title and not game.devices.is_empty():
		waiting = false
		if "--blade" in options or "--lid" in options:
			drill(Sim.Combat.BOOMERANG if "--blade" in options else Sim.Combat.LID)
		else:
			game.roster.rotation = [0, 7, Sim.LARGE]
			for level in 3:
				game.bots(1, level)
			game.sim.tune.Wins = 3
			game.launch()
	return false
