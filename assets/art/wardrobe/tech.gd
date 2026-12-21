extends RefCounted

# Sprites face right. The origin follows the fighter's feet and breathing offset.
static func draw(g, id, slot, x, y, c, t):
	var p = g.palette(c)
	p["m"] = g.MINT
	p["a"] = Color("ffa34b")
	p["d"] = Color("414269")
	p["l"] = Color("8896b9")
	match id:
		3:
			live_wire(g, slot, x, y, p, t)
		5:
			moonwalk(g, slot, x, y, p, t)
		6:
			foundry(g, slot, x, y, p, t)


static func live_wire(g, slot, x, y, p, t):
	# A stepped circuit connects the temple to an open lens around the near eye.
	p["e"] = g.MINT if int(t * 4) % 6 else g.MILK
	match slot:
		"fur":
			g.stamp(["#m#....", "..#...e", "...###."], x - 5, y - 14, p)
			g.stamp(["##.", ".e#"], x - 5, y - 9, p)
		"face":
			g.stamp([
				"..mmm.",
				".m...e",
				"#m...m",
				"em...m",
				"..mmm."
			], x - 4, y - 12, p)
		"body":
			g.stamp([
				".###......###.",
				"#cm######mmcc#",
				"#cd#ccmecc#dc#",
				".##d##mm##d##.",
				"...#cc##cc#..."
			], x - 7, y - 7, p)
		"tail":
			var sway = roundi(sin(t * 8))
			g.stamp([
				"..#####..",
				".#ewmm#..",
				"#mmc##...",
				"#mc#####.",
				".###mcc#.",
				"...#cm#..",
				"..#cm#...",
				"..#m####.",
				"...#cccc#",
				"....####."
			], x - 16, y - 13 + sway, p)
			g.box(x - 11, y - 5 + sway, 8, 2, p.c)
		"slide":
			g.stamp(["cc#emm#", ".##cc##"], x - 9, y - 4, p)


static func moonwalk(g, slot, x, y, p, t):
	match slot:
		"head":
			# White pressure shell, glass glints and a single amber radio lamp.
			g.stamp([
				".....#######.....",
				"...##wwwwwww##...",
				"..#wwlcccccwww#..",
				".#wl#########lw#.",
				".#l#mww......#l#.",
				"###mw.........###",
				"#al#w.........#l#",
				"#wl#..........#w#",
				"#dl#..........#l#",
				".##l#.........l#.",
				"..#wl#######lw#..",
				"...##wcccccw##..."
			], x - 8, y - 18, p)
		"body":
			g.stamp([
				".###...........",
				"#lw###########.",
				"#da#wwcccccwlw#",
				"#dl#lcw#am#cwl#",
				".###lw#####w##.",
				"....#lcccll#..."
			], x - 8, y - 8, p)
		"tail":
			p["g"] = Color(p.c, 0.53)
			p["h"] = Color(g.MILK, 0.75)
			var sway = roundi(2 * sin(t * 5))
			g.stamp([
				"...##.",
				"..#cw#",
				".#cc#.",
				".hgg..",
				"hgg...",
				"hgg..."
			], x - 14, y - 12 + sway, p)
			g.box(x - 14, y - 6 + sway, 1, 3 - sway, p.h)
			g.box(x - 13, y - 6 + sway, 2, 3 - sway, p.g)
			g.stamp(["...hgggggg", ".hhggggggg", "..ggggggg."], x - 14, y - 5, p)
		"slide":
			g.stamp(["llww#am", "cccl###"], x - 9, y - 4, p)


static func foundry(g, slot, x, y, p, t):
	match slot:
		"head":
			g.stamp([
				"......####......",
				"...###wllw###...",
				"..#wll#dd#lll#..",
				".#lcwc#ww#cwcl#.",
				".#dccclwwlcccd#.",
				"##aa#aa##aa#aaa##",
				"#ld###########dl#",
				"#wd#.........#dw#",
				"#dd#.........#dd#",
				".##...........##."
			], x - 8, y - 18, p)
		"body":
			g.stamp([
				".###........###.",
				"#wll#......#llw#",
				"#cca########acc#",
				"#dwl#lcccccl#lw#",
				".###d#l###l#d##.",
				"....#ddaaadd#..."
			], x - 8, y - 8, p)
		"tail":
			var lift = roundi(sin(t * 7))
			g.stamp([".#..#.", "#a..a#", "#laal#", ".#wd#.", ".#cd#."], x - 16, y - 13 + lift, p)
			g.box(x - 15, y - 8 + lift, 4, 4 - lift, p["#"])
			g.stamp(["lc", "dd", "lc"], x - 14, y - 8 + lift, p)
			g.stamp(["..#########", ".#wl#lc#lc#", ".#dd#dd#dd#", "..#########"], x - 16, y - 6, p)
		"slide":
			g.stamp(["wl#cc#a", "dd#aa#d"], x - 9, y - 4, p)
