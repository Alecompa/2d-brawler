extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const C = Sim.Combat
const DT = 1.0 / 120
var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func game():
	var s = Sim.new()
	s.combat.preview = true
	s.start(2, 73, Sim.Arenas.FREIGHT)
	var a = s.players[0]
	a.pos = Vector2(640, 460)
	a.face = 1
	s.tick([s.GRAB, 0], DT)
	check(a.gun == C.BOX and s.stations[5].wait == 15, "Grab sealed prize")
	return s


func delivery():
	for action in [Sim.THROW, Sim.FIRE, Sim.UP | Sim.THROW]:
		var s = game()
		s.tick([action, 0], DT)
		check(s.shots.size() == 1 and s.players[0].gun == -1, "One flying box")
		var pops = 0
		for i in 200:
			s.tick([0, 0], DT)
			pops += s.events.filter(func(e): return e[0] == "unbox").size()
		check(pops == 1 and s.loot.size() == s.fixed_count + 1, "One opening and one prize")
		var drop = s.loot.back()
		check(
			not drop.fixed and drop.gun in [C.ROCKET, C.GRAVITY, C.BOOMERANG, C.TUNA], "Prize pool"
		)
		check(drop.ammo == Sim.LOAD[drop.gun] and drop.vy == 0, "Lands with full ammo")
		var b = s.players[1]
		b.pos = drop.pos + Vector2(0, 16)
		s.tick([0, Sim.GRAB], DT)
		check(b.gun == drop.gun and not s.loot.has(drop), "Rival can grab the prize")
	var s = game()
	s.players[1].pos = Vector2(745, 460)
	s.tick([Sim.THROW, 0], DT)
	for i in 35:
		s.tick([0, 0], DT)
	check(s.players[1].alive and s.loot.size() == s.fixed_count + 1, "Contact is nonlethal")
	s = game()
	s.players[1].pos = Vector2(735, 460)
	s.tick([Sim.THROW, Sim.GRAB], DT)
	for i in 19:
		s.tick([0, 0], DT)
	check(s.players[1].gun == C.BOX and s.loot.size() == s.fixed_count, "Intercept before opening")
	check(not C.Gear.magnetic(s.combat, C.BOX), "Cardboard is nonmagnetic")
	s.tick([0, Sim.THROW], DT)
	for i in 100:
		s.tick([0, 0], DT)
	check(s.loot.size() == s.fixed_count + 1, "Rethrow opens once")


func rules():
	var s = game()
	for gun in [C.ROCKET, C.GRAVITY, C.BOOMERANG, C.TUNA]:
		s.toggle_combat(Sim.GUNS[gun])
	check(
		s.players[0].gun == C.BOX and C.Parcel.prize(s) == 3, "Disabled prizes fall back to Scatter"
	)
	s.combat.reset()
	for map in Sim.TRAINING:
		for expanded in [false, true]:
			for toys in [false, true]:
				s.combat.preview = expanded
				s.party.rules["Arena toys"] = toys
				s.start(2, 88, map)
				var boxes = s.loot.filter(func(item): return item.gun == C.BOX)
				var want = (
					2 if map == Sim.Arenas.FREIGHT else int(expanded and map in [3, Sim.MEDIUM])
				)
				check(boxes.size() == (want if toys else 0), "Prize platforms %d" % map)
				if not expanded:
					check(C.Parcel.prize(s) < C.BOOMERANG, "Original rewards")
	s.combat.preview = true
	s.party.variant = s.party.Variant.CHAOS
	for glitch in [3, 4]:
		s.party.pool = [glitch]
		s.start(2, 88, Sim.Arenas.FREIGHT)
		check(s.loot.all(func(item): return item.gun == C.BLADE), "Sword Night or empty One Shot")
		check(glitch != 4 or s.loot.is_empty(), "No hidden One Shot gear")


func bot_race():
	for level in 3:
		var s = Sim.new()
		s.combat.preview = true
		s.start(4, 581, Sim.Arenas.FREIGHT)
		var bots = []
		for i in 4:
			bots.append(Brain.new(581 + i))
			bots[i].level = level
		var popped = false
		for i in 480:
			var bits = []
			for p in s.players:
				bits.append(bots[p.id].controls(s, p, DT))
			s.tick(bits, DT)
			if s.events.any(func(e): return e[0] == "unbox"):
				popped = true
				break
		check(popped, "Bots race for parcels before backup weapons at level %d" % level)


func _initialize():
	delivery()
	rules()
	bot_race()
	print("Lucky Freight: ", failures, " failures")
	quit(int(failures > 0))
