extends "res://code/rendering/art.gd"

const Contacts = preload("res://code/rendering/contacts.gd")
const HazardArt = preload("res://code/rendering/hazard_art.gd")
const GearArt = preload("res://code/rendering/gear_art.gd")
const EscapeArt = preload("res://code/rendering/escape_art.gd")
var bunker = preload("res://code/rendering/claw_lab.gd").new()
var game
var machines = preload("res://code/rendering/mechanisms.gd").new()
var districts = preload("res://code/rendering/districts.gd").new()
var props = preload("res://code/rendering/props.gd").new()


func _ready():
	bunker.show_behind_parent = true
	add_child(bunker)


func _draw():
	var sim = game.sim
	var lifts = game.lifts
	var hitboxes = game.hitboxes
	clock_time = game.clock_time
	if sim.movement.enabled("Cling") or sim.movement.enabled("Wall jump"):
		for x in [0, roundi(sim.bounds.x * 0.25) - 2]:
			for y in range(roundi(sim.bounds.y * 0.04), roundi(sim.bounds.y * 0.25), 12):
				box(x, y, 2, 8, Color(MINT, 0.42))
				box(x, y, 2, 2, MINT)
	if sim.dojo.active:
		bunker.paint(self, sim, game.render_fraction(), hitboxes)
	elif sim.map == sim.TRAINING:
		for x in range(8, 320, 8):
			box(x, 168, 1, 3 if x % 32 else 5, MINT)
		for x in [126, 182]:
			stamp(["c..c..", "cc.cc.", ".cc.cc", "cc.cc.", "c..c.."], x, 90, {"c": MINT})
		for f in sim.floors:
			var x = roundi(f[0] * 0.25)
			ledge(
				x, roundi(f[1] * 0.25), roundi(f[2] * 0.25) - x, MINT, f[1] >= sim.bounds.y * 0.85
			)
	elif game is Node and game.arcade and sim.roof:
		preload("res://code/rendering/arcade/rooftop.gd").paint(self, sim.roof)
	elif game is Node and game.arcade and sim.crane:
		preload("res://code/rendering/arcade/crane.gd").paint(self, sim)
	elif sim.map >= sim.Arenas.SHRINE:
		game.sky.locations.stage(self, sim)
	else:
		districts.paint(self, sim)
	machines.paint(self, sim)
	props.paint(self, sim, hitboxes)
	if game.mode == "sprint":
		game.sprint.art.course(self, game.sprint.run)
	for spot in sim.party.toys(sim):
		var x = roundi(spot.x * 0.25)
		var y = roundi(spot.y * 0.25)
		match sim.map:
			0:
				plate(x - 9, y - 4, 18, 5, MINT, NAVY)
				for k in 3:
					label("^", x - 6 + k * 5, y - 9 - roundi(sin(clock_time * 9)), GOLD)
			1:
				for k in 3:
					var shift = roundi(sin(clock_time * 5 + k) * 2)
					draw_arc(
						Vector2(x, y - 8),
						6 + k + shift,
						clock_time + k,
						clock_time + k + 4,
						18,
						MINT if k == 1 else PINK,
						1
					)
			2:
				if not sim.party.toy_ready:
					box(x - 9, y - 4, 18, 4, DIM)
					box(x - 6, y - 7, 5, 3, VIOLET)
					continue
				plate(x - 9, y - 16, 18, 16, PINK, NAVY)
				box(x - 6, y - 5, 12, 2, INK)
				label("KIT" if sim.party.toy_ready else "---", x, y - 12, GOLD, 1, true)
	for i in sim.loot.size():
		var item = sim.loot[i]
		var correction = Vector2.ZERO
		var ledge = item.get("ledge", -1)
		if ledge in sim.machines.movers:
			correction = sim.machines.displacement(sim, ledge) * (1.0 - game.render_fraction())
		var pos = ((item.pos - correction) * 0.25).round()
		# Dropped gear rests on the floor. Only dispensers float on a gold pad,
		# and an empty pad stays dim until it refills.
		if not item.fixed:
			box(pos.x - 4, pos.y + 3, 9, 1, Color(INK, 0.6))
			weapon(pos + Vector2(0, 1), item.gun)
			if hitboxes:
				draw_circle(pos, 20, MINT, false, -1)
			continue
		if item.wait > 0:
			for k in range(-5, 6, 2):
				box(pos.x + k, pos.y + 3, 1, 1, DIM)
			continue
		var lift = round(lifts[i]) if i < lifts.size() else 3
		var center = pos + Vector2(0, -lift + round(sin(clock_time * 4 + i * 1.7)))
		box(pos.x - 5, pos.y + 3, 11, 1, GOLD)
		box(pos.x - 3, pos.y + 2, 7, 1, Color(GOLD, 0.5))
		if lift > 3:
			box(pos.x - 2, center.y + 4, 5, 9, Color(GOLD, 0.15))
		box(center.x - 6, center.y - 4, 13, 8, Color(GOLD, 0.15))
		if item.get("gold", false):
			var shine = roundi(2 * sin(clock_time * 4))
			box(pos.x - 8, pos.y + 3, 17, 1, GOLD)
			stamp(["g..g..g", "ggggggg", ".ggggg."], center.x - 3, center.y - 9, {"g": GOLD})
			for side in [-1, 1]:
				box(center.x + side * 8, center.y + shine * side, 1, 2, GOLD)
				box(center.x + side * 8 - 1, center.y + shine * side, 3, 1, MILK)
		weapon(center, item.gun)
		if hitboxes:
			draw_circle(pos, 20, MINT, false, -1)
	for p in sim.players:
		var head = game.screen_pos(p)
		var c = COLORS[p.id]
		if p.voice > 0:
			plate(head.x + 5, head.y - 23, 21, 9, c, INK)
			label("MEOW", head.x + 8, head.y - 21, MILK)
		if (
			not p.alive
			and not sim.practice
			and sim.party.rules["Ghost cats"]
			and game.mode == "play"
		):
			var ghost = head + Vector2(0, roundi(sin(clock_time * 7) * 2))
			stamp(
				["c.....c", "ccccccc", "cwcccwc", "ccccccc", "cc.c.cc"],
				ghost.x - 3,
				ghost.y - 6,
				{"c": Color(c, 0.65), "w": MILK}
			)
			for k in 3:
				box(
					ghost.x - 4 - k * 2,
					ghost.y - 3 + roundi(sin(clock_time * 11 + k) * 2),
					1,
					1,
					Color(c, 0.7 - 0.18 * k)
				)
		if p.alive:
			if p.boost > 0:
				for side in [-1, 1]:
					box(head.x + side * 5, head.y - 18, 2, 3, GOLD)
				for i in 6:
					var a = clock_time * 7 + i * TAU / 6
					box(head.x + cos(a) * 10, head.y - 8 + sin(a) * 10, 2, 2, GOLD if i % 2 else c)
				for i in range(1, 4):
					var echo = head - Vector2(p.v.x, p.v.y) * 0.004 * i
					stamp(
						["c.....c", "ccccccc", "ccccccc", "cc...cc"],
						echo.x - 3,
						echo.y - 10,
						{"c": Color(c, 0.5 - i * 0.12)}
					)
			var danger = false
			for bomb in sim.shots:
				if bomb.gun in [2, 8] and not bomb.thrown and bomb.pos.distance_to(p.pos) < 150:
					danger = true
					break
			var face = fighter(
				p,
				head,
				hitboxes,
				sim.movement,
				danger,
				(sim.winner == p.id or sim.teams.allies(p.id, sim.winner)) and sim.slow <= 0 and game.mode in ["result", "over"],
				game.collection.looks[p.id],
				sim.combat.preview
			)
			if game is Node and game.arcade and game.arcade.ledger.uniform and p.id == 0 and p.flop <= 0 and p.slide <= 0:
				preload("res://code/rendering/arcade/courier.gd").uniform(self, face, p.face)
			if game is Node and game.arcade and game.arcade.stop in ["train", "rematch"] and p.id == 1:
				preload("res://code/rendering/arcade/courier.gd").scarf(self, p, head)
			if p.get("stun", 0) > 0:
				for k in 3:
					var spin = p.stun * 22 + k * TAU / 3
					var star = head + Vector2(roundi(9 * cos(spin)), -20 + roundi(3 * sin(spin)))
					stamp([".c.", "cwc", ".c."], star.x - 1, star.y - 1, palette(GOLD))
			if p.get("perfect", false):
				var hand = head + Vector2(9 * p.face, -6)
				for k in 2:
					var spin = clock_time * 7 + k * PI
					var gem = hand + Vector2(roundi(7 * cos(spin)), roundi(6 * sin(spin)))
					stamp(
						["..c..", "..w..", "cwwwc", "..w..", "..c.."],
						gem.x - 2,
						gem.y - 2,
						palette(GOLD)
					)
			if p.get("bubble", 0) > 0:
				HazardArt.shell(self, head - Vector2(0, 6), p)
			if (
				p.gun == sim.Combat.MAGNET
				and p.ammo > 0
				and p.cd <= 0
				and p.guard <= 0
				and p.bubble <= 0
				and p.flop <= 0
				and p.stun <= 0
				and p.rise <= 0
			):
				GearArt.passive(
					self,
					head - Vector2(0, 3 if p.slide > 0 else 6),
					sim.combat.values["Magnet dist"]
				)
			if p.magnet_target >= 0 and p.magnet_target < sim.players.size():
				GearArt.link(
					self,
					head - Vector2(0, 6),
					game.screen_pos(sim.players[p.magnet_target]) - Vector2(0, 6),
					p.wind
				)
			if p.get("wind", 0) > 0.06 and p.gun in [sim.Combat.GRAVITY, sim.Combat.BALL, sim.Combat.BOOMERANG]:
				GearArt.charging(self, sim, p, head)
			if (
				p.slide <= 0
				and p.get("flop", 0) <= 0
				and game.mode == "play"
				and Closet.original(game.collection.looks[p.id])
			):
				accessory(face + Vector2(0, -10), sim.party.skins[p.id], c)
	for s in sim.shots:
		var pos = game.screen_pos(s)
		if s.has("field"):
			var spark = (Vector2.RIGHT.rotated(clock_time * 7 + s.uid) * 3).round()
			box(pos.x + spark.x, pos.y + spark.y, 1, 1, GearArt.FIELD)
			box(pos.x - spark.x, pos.y - spark.y, 1, 1, MINT)
		if s.gun == ReturnArt.Combat.BOOMERANG:
			ReturnArt.blade(self, s, pos)
		elif s.gun == ReturnArt.Combat.LID:
			ReturnArt.disc(self, s, pos)
		elif s.thrown:
			weapon(pos, s.gun, Vector2.RIGHT.rotated(round(clock_time * 22) * PI / 4))
		elif s.gun == sim.Combat.TUNA:
			HazardArt.fish(self, sim, s, pos)
		elif s.gun == sim.Combat.BUBBLE:
			HazardArt.bead(self, pos, s)
		elif s.gun == sim.Combat.ROCKET:
			EscapeArt.missile(self, s, pos)
		elif s.gun == sim.Combat.BALL:
			EscapeArt.orb(self, s, pos, sim.combat.values["Swap ms"])
		elif s.gun in [2, 8]:
			weapon(pos - Vector2(0, 4), s.gun)
			if fmod(s.life, 0.10 if s.life < 0.45 else 0.25) < 0.06:
				box(pos.x - 1, pos.y - 10, 3, 3, MILK)
				box(pos.x - 2, pos.y - 9, 5, 1, GOLD)
			if hitboxes:
				draw_circle(pos, round(sim.tune["Blast radius"] * 0.25), GOLD, false, -1)
		else:
			var tail = pos - (s.v.normalized() * (9 if s.gun == 1 else 6)).round()
			draw_line(tail, pos, COLORS[s.owner], 3)
			draw_line(tail, pos, MILK, 1)
			box(pos.x - 1, pos.y - 1, 3, 3, MILK)
	if sim.map == sim.Arenas.CONCERT:
		game.sky.locations.Concert.foreground(self, sim)
	elif sim.map == sim.Arenas.FLOOD:
		game.sky.locations.NewDistricts.foreground(self, sim)
	for s in game.rings:
		if s.has("kind"):
			Contacts.draw(self, s)
			continue
		var radius = round(s.get("radius", sim.tune["Blast radius"]) * 0.25)
		draw_circle((s.p * 0.25).round(), radius, Color(1, 0.35, 0.16, s.life * 2))
		draw_circle((s.p * 0.25).round(), round(radius * (1 - s.life * 3)), MILK, false, 2)
	for s in game.sparks:
		var pt = (s.p * 0.25).round()
		if s.kind == "debris":
			props.fragment(self, pt, s)
		elif s.kind == "heart":
			stamp(["c.c", "ccc", ".c."], pt.x - 1, pt.y - 2, {"c": PINK})
		elif s.kind == "ghost" and s.life > 0.59:
			stamp(
				["c.....c", "ccccccc", "cwcccwc", "ccwwwcc", "ccccccc"],
				pt.x - 3,
				pt.y - 5,
				{"c": s.c, "w": MILK}
			)
		elif s.kind == "ghost":
			stamp(
				["#.....#", "#######", "#w###w#", "#######", "##.#.##"],
				pt.x - 3,
				pt.y - 5,
				{"#": Color(s.c, clampf(s.life * 2, 0, 1)), "w": INK}
			)
		elif s.kind == "shell":
			box(pt.x, pt.y, 2, 1, GOLD)
		else:
			var length = clampi(roundi(s.life * 8), 1, 3)
			var tail = pt - (s.v.normalized() * length).round()
			draw_line(tail, pt, s.c, 1)
			box(pt.x, pt.y, 1, 1, s.c)
