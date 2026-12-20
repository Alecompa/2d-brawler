extends RefCounted

const Props = preload("res://code/gameplay/scenery.gd")


func paint(g, s, hitboxes):
	if not s.party.rules["Arena toys"]:
		return
	for i in s.scenery.props.size():
		var prop = s.scenery.props[i]
		if s.machines.missing(prop.ledge):
			continue
		var shift = s.machines.displacement(s, prop.ledge) * (1.0 - g.game.render_fraction())
		var x = roundi((prop.foot.x - shift.x) * 0.25)
		var y = roundi(prop.foot.y * 0.25)
		var c = Props.COLORS[prop.kind]
		var t = g.clock_time
		if not s.scenery.intact(i):
			g.box(x - 5, y - 2, 10, 2, g.INK)
			g.box(x - 4, y - 2, 3, 1, c.darkened(0.35))
			g.box(x + 3, y - 3, 1, 2, c)
			if prop.kind == Props.NOODLES and s.map == 4:
				g.box(x - 13, y - 1, 27, 2, Color("dd652f"))
				for k in range(-12, 13, 4):
					g.box(x + k, y - 1, 3, 1, g.GOLD)
					g.box(x + k + 1, y + 1, 1, 1 + posmod(k, 3), Color("ff922e"))
			if prop.kind == Props.GLASS:
				g.box(x - 3, y - 5, 1, 3, c)
				g.box(x - 2, y - 4, 1, 2, g.MILK)
			continue
		var glint = posmod(int(t * 10) + int(prop.home.x / 4), 28)
		g.box(x - 6, y - 2, 12, 2, Color(g.INK, 0.7))
		match prop.kind:
			Props.BOLT:
				if s.map == s.Arenas.SHRINE:
					for side in [-3, 3]:
						g.box(x + side, y - 20, 1, 7, g.GOLD)
					g.plate(x - 6, y - 16, 13, 16, g.GOLD if glint < 8 else c, Color("9e2136"))
					g.stamp(
						["c.c.c", "ccccc", "..c..", "ccccc", "c.c.c", "ccccc"],
						x - 5,
						y - 14,
						{"c": g.GOLD},
						2
					)
					if hitboxes:
						g.draw_rect(
							Rect2(prop.rect.position * 0.25, prop.rect.size * 0.25),
							g.GOLD,
							false,
							1
						)
					continue
				g.plate(x - 5, y - 14, 11, 14, g.GOLD if glint < 8 else c, g.INK)
				g.stamp(
					["..rrr..", ".rwwwr.", "rwrrrwr", "rwrwrwr", "rwrrrwr", ".rwwwr.", "..rrr.."],
					x - 3,
					y - 11,
					{"r": c, "w": g.MILK}
				)
				g.box(x - 2, y - 2, 5, 1, c)
			Props.GLASS:
				g.box(x - 3, y - 22, 7, 22, Color("3ad8ff6e"))
				g.box(x - 3, y - 22, 1, 22, c)
				g.box(x + 3, y - 22, 1, 22, c)
				for k in 5:
					g.box(x - 2 + k, y - 10 - k, 1, 3, Color("beffffab"))
					g.box(x - 2 + k, y - 5 - k, 1, 1, g.MILK)
				for h in [y - 22, y - 2]:
					g.box(x - 4, h, 9, 2, g.INK)
					g.box(x - 3, h, 7, 1, g.MINT)
				if glint < 18:
					g.box(x - 2, y - 20 + glint, 5, 1, g.MILK)
			Props.CRATE:
				g.stamp(
					[
						"##############",
						"#llllllllllll#",
						"#wssssssssssl#",
						"#lsw######wsl#",
						"#ls#w####w#sl#",
						"#ls##wllw##sl#",
						"#ls###ww###sl#",
						"#ls##wllw##sl#",
						"#ls#w####w#sl#",
						"#lsw######wsl#",
						"#lssssssssssl#",
						"#llllllllllll#",
						"##############"
					],
					x - 7,
					y - 13,
					{"#": g.INK, "l": c, "s": Color("a44d36"), "w": Color("ffd69a")}
				)
			Props.CELL:
				g.plate(x - 5, y - 15, 10, 15, g.INK, Color("2b3a57"))
				g.box(x - 3, y - 13, 6, 11, g.INK)
				for j in 3:
					g.box(x - 2, y - 5 - j * 3, 4, 2, g.MILK if glint % 4 == j else c)
				g.box(x - 2, y - 16, 4, 2, c)
				g.box(x - 3, y - 1, 6, 1, c)
			Props.LANTERN:
				g.box(x - 1, y - 14, 3, 14, g.INK)
				g.box(x - 4, y - 2, 9, 2, g.INK)
				g.plate(x - 5, y - 15, 11, 12, g.INK, c)
				g.box(x - 2, y - 14, 5, 10, Color("ff993c"))
				for j in 3:
					g.box(x - 3, y - 12 + j * 3, 7, 1, Color("fff087") if glint > 6 else g.GOLD)
				g.box(x - 3, y - 16, 7, 2, g.INK)
			Props.NOODLES:
				g.stamp(
					[
						".......#..#...",
						"......#..#....",
						".....#..#.....",
						"..yyywwyyyww..",
						"##############",
						"#cccccccccccc#",
						".#wwwwwwwwww#.",
						"..#wwccccww#..",
						"...########...",
						".....####....."
					],
					x - 7,
					y - 10,
					{"#": g.INK, "w": c, "c": g.PINK, "y": g.GOLD}
				)
				for j in 3:
					var h = posmod(int(t * 10) + j * 4, 11)
					g.box(
						x - 4 + j * 3 + sin(t * 3 + h), y - 10 - h, 2, 2, Color(c, 0.65 - h * 0.04)
					)
			Props.GEODE:
				g.stamp(
					[
						".....##.....",
						"....#cw#....",
						"....#cw#....",
						"...#ccww#...",
						"...#ccww#...",
						"...#ccww#.#.",
						"..##ccww##c#",
						"#c##ccss#cw#",
						"#ww#ccss#cw#",
						"#sw#ccss#cs#",
						".#s#ccs#ccs#",
						".#ssccs#cs#.",
						"..#sscs#ss#.",
						"..#sscsss#..",
						"...#ssss#...",
						"..########.."
					],
					x - 6,
					y - 16,
					g.palette(c)
				)
				if glint < 6:
					g.box(x - 2, y - 12, 5, 1, g.MILK)
					g.box(x, y - 14, 1, 5, g.MILK)
			Props.DRONE:
				var h = y - 11 + roundi(sin(t * 4 + i))
				g.box(x - 7, h - 3, 15, 2, g.INK)
				g.plate(x - 5, h - 2, 11, 9, g.INK, c)
				g.box(x - 4, h, 9, 4, g.INK)
				g.box(x - 1 + roundi(2 * sin(t * 3)), h + 1, 3, 2, g.PINK)
				for dx in [-7, 6]:
					g.box(x + dx, h, 2, 6, g.MINT)
					g.box(x + dx, h + 6, 1, 2 + glint % 3, g.PINK)
		if hitboxes:
			g.draw_rect(Rect2(prop.rect.position * 0.25, prop.rect.size * 0.25), g.GOLD, false, 1)


func fragment(g, pt, s):
	var k = int(s.life * 20) % 4
	var c = s.c
	if s.life < 0.16:
		c = Color(c, s.life * 6)
	var x = pt.x
	var y = pt.y
	match s.material:
		Props.GLASS, Props.GEODE:
			g.box(x, y, 2, 1, c)
			g.box(x + k % 2, y - 1, 1, 1, c)
			if k == 1:
				g.box(x, y - 2, 1, 1, g.MILK)
		Props.CRATE, Props.DRONE:
			g.box(x, y, 1 if k % 2 else 4, 3 if k % 2 else 1, c)
		Props.NOODLES:
			g.box(x, y, 3, 1, c)
			g.box(x + k % 2, y + 1, 1, 1, g.GOLD)
		_:
			g.box(x, y, 2, 2, c)
			if k == 0:
				g.box(x - 1, y, 4, 1, g.MILK)
				g.box(x, y - 1, 1, 4, g.MILK)
