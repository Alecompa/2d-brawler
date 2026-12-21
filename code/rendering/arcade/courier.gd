extends RefCounted

static func preview(g, x, y):
	g.ledge(x - 42, y + 11, 84, g.PINK)
	for i in 6:
		g.box(x - 40 + i*14, y + 15, 11, 6, g.INK)
		g.box(x - 39 + i*14, y + 16, 9, 3, g.GOLD)
	g.roster.home.art.cat(g, x - 24, y + 11, g.MINT)
	portrait(g, x + 17, y + 11, 1)
	g.weapon(Vector2(x - 3, y + 2), g.Sim.Combat.BOX)


# A split tail with a bright stitched edge. Never part of the hurtbox.
static func scarf(g, p, feet):
	if p.flop > 0:
		return
	var y = -4 if p.slide > 0 else -8
	g.draw_set_transform(feet, 0, Vector2(p.face, 1))
	for i in range(3, 21):
		var wave = roundi(sin(i * 0.41 - g.clock_time * 12) * i * 0.11)
		var top = y + wave - floori(i * 0.17)
		g.box(-i, top - 1, 1, 5, g.INK)
		g.box(-i, top, 1, 3 if i < 16 else 1, g.PINK)
		g.box(-i, top, 1, 1, g.GOLD if i % 8 == 0 else Color("ff8797"))
		if i >= 16 and i < 19:
			g.box(-i, top + 3, 1, 1, g.PINK)
	g.box(-5, y, 9, 2, g.PINK)
	g.box(-5, y, 2, 2, g.GOLD)
	g.draw_set_transform(Vector2.ZERO)


# Sunrise courier. A winged mail cap and a striped sling bag, used only
# in Arcade so no equipment IDs or shared wardrobe saves change.
static func uniform(g, feet, face, scale = 1):
	g.draw_set_transform(feet.round(),0,Vector2(face*scale,scale))
	g.stamp(["..#########....",".#yyyyyyyyy#...",".#ywwyyywwy#...",".#oyywwwyyo#...","##oooooooo####.",
		".##############"],-7,-19,{"#":g.INK,"y":g.GOLD,"o":Color("f56638"),"w":g.MILK})
	g.stamp([".......#y#","......#y#.","######y#..","#ywwwy#...","#yooyo#...","#yyyyy#...","#######..."],
		-8,-8,{"#":g.INK,"y":g.GOLD,"o":g.PINK,"w":g.MILK})
	g.draw_set_transform(Vector2.ZERO)


static func portrait(g, x, y, scale = 2, face = -1):
	g.draw_set_transform(Vector2(x, y), 0, Vector2(face * scale, scale))
	g.stamp(g.Sprites.HERO, -10, -24, g.palette(g.COLORS[1] if g.arcade else g.PALETTE[4]))
	if fmod(g.clock_time, 3.2) > 3.06:
		g.box(-3, -14, 11, 2, g.INK)
		g.box(-2, -13, 2, 1, g.MILK)
		g.box(5, -13, 2, 1, g.MILK)
	# Two ragged ends move independently against the night sky.
	for i in range(7, 21):
		var wave = roundi((i - 7) * 0.18 * sin(g.clock_time * 8 - i * 0.4))
		g.box(-i, -9 + wave, 1, 2, g.PINK)
		if i < 18:
			g.box(-i, -7 + wave, 1, 2, Color("98134e"))
	g.stamp([".ggggppppppppppp", "pppppppppppppppp", "sssssssssssssss."],
		-7, -9, {"p": g.PINK, "s": Color("98134e"), "g": g.GOLD})
	g.draw_set_transform(Vector2.ZERO)


static func glance(g, high):
	var p = (g.camera.offset + g.camera.zoom * g.screen_pos(g.sim.players[1])).round()
	var aim = Vector2(1220, 588) if high else Vector2(1304, 884)
	var target = (g.camera.offset + g.camera.zoom * aim * 0.25).round()
	var delta = -1 if high else 1
	var eye = p + Vector2(-6, -26)
	g.plate(eye.x - 9, eye.y - 5, 19, 10, g.PINK)
	for i in [-1, 1]:
		g.box(eye.x + 4*i - 3, eye.y - 3, 6, 6, g.MILK)
		g.box(eye.x + 4*i - 2, eye.y + delta - 2, 3, 4, g.INK)
	for i in range(1, 6):
		var dot = p.lerp(target, i / 6.0)
		if abs(dot.y - p.y) > 15 and abs(dot.y - eye.y) > 6:
			g.box(dot.x, dot.y, 2, 2, g.PINK)
	g.box(target.x - 9, target.y - 2, 18, 3, g.INK)
	g.box(target.x - 8, target.y - 1, 16, 1, g.PINK)
	g.stamp(["ggggggg", ".ggggg.", "..ggg..", "...g..."], target.x - 3,
		target.y - 9 + roundi(sin(g.clock_time * 12)), {"g": g.GOLD})
