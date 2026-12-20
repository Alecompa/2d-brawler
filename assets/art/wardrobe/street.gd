extends RefCounted

# Every layer uses the same local origin as the fighter, facing right.
const RONIN = 4
const HOT_STREAK = 7
const BOX_ROYALTY = 8


static func draw(g, id, slot, x, y, c, t):
	var p = g.palette(c)
	match id:
		RONIN:
			p["r"] = Color("ed435f")
			p["b"] = Color("99324d")
			p["a"] = Color("ffca88")
			match slot:
				"fur":
					g.stamp([".SS.........", ".S..........", "....wwwwww..", ".....wwww..."], x - 5, y - 10, p)
				"head":
					# Folded paper peaks and a lacquer-red cord below the brim.
					g.stamp([
						"..##.........##..",
						"..#w#..###..#a#..",
						"..#ww##waw##aa#..",
						"...#waawwwaaa#...",
						"..#c#waawaaa#c#..",
						".#ccc#waaab#ccc#.",
						"#sssss#rrr#sssss#",
						"#######bbb#######",
						".#rb#.......#br#.",
						".#ar#.......#ra#.",
						".###.........###.",
					], x - 8, y - 19, p)
				"body":
					g.stamp([
						".###.......###.",
						"#rrr#wwwaw#rrr#",
						"#bbb#swwascbbb#",
						".###rrrarrb###.",
						"...#bbbrrbb#...",
					], x - 7, y - 7, p)
				"slide":
					g.stamp(["rrraabb", "bbrrbbb"], x - 9, y - 4, p)
		HOT_STREAK:
			p["o"] = Color("ff923c")
			p["r"] = Color("ed3742")
			p["v"] = Color("533087")
			p["a"] = Color("ffec94")
			match slot:
				"fur":
					g.stamp([".oo.oo.oo.", "..o.oo.o.."], x - 5, y - 13, p)
					g.stamp(["oo", ".o", "oo"], x - 5, y - 11, p)
				"body":
					g.stamp([
						".##...........##.",
						"#vv#.........#vv#",
						"#ccv#########vcc#",
						".#ssvcccvcccvss#.",
						"..#vvvwwwvwvvv#..",
						"..#ccvvwvvwvvv#..",
						"...###########...",
					], x - 8, y - 9, p)
				"tail":
					# Hold the root still as the tip flickers between two silhouettes.
					var high = int(t * 7) % 2 == 0
					g.stamp([
						"..#......" if high else "......#..",
						".#r#..#.." if high else ".##..#r#.",
						".#or##r#." if high else ".#r##ro#.",
						"#rooror#.",
						"#roaoor#.",
						".#raaoo##",
						"..##roocc",
						"....####c",
					], x - 13, y - 11, p)
				"slide":
					g.stamp(["vvwvwwv", "ccvvvvv"], x - 9, y - 4, p)
		BOX_ROYALTY:
			p["k"] = Color("cd8545")
			p["b"] = Color("874637")
			p["a"] = Color("ffcc91")
			p["l"] = Color("86e6f4")
			match slot:
				"head":
					g.stamp([
						".##....#....##.",
						".#a#..#a#..#a#.",
						".#ak##akk##ak#.",
						".#kkk#ccc#kkk#.",
						".#bkk#cwc#kkb#.",
						"#abbkb###bkbbk#",
						".#############.",
					], x - 7, y - 19, p)
				"face":
					# Open lenses preserve the blink, panic and catch poses.
					g.stamp([
						"....wll..wll.",
						"lllL...ll...l",
						"...L...LL...L",
						"....LLL..LLL.",
					], x - 6, y - 11, {"w": g.MILK, "l": p.l, "L": g.VIOLET})
				"body":
					g.stamp([
						"###############",
						"#akkkkkaaakkkk#",
						"#bbkkkkwawkkkb#",
						".#bkkkcacckkb#.",
						".#bbbbcccbbb#..",
					], x - 7, y - 7, p)
				"slide":
					g.stamp(["kkkaakk", "bbbwabb"], x - 9, y - 4, p)
