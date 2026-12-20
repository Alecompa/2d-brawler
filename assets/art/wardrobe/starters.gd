extends RefCounted

static func draw(g,id,slot,x,y,c,t):
	var pal = g.palette(c)
	pal.merge({"b":Color("383481"), "a":Color("7875dc"), "r":Color("cf2559"), "p":Color("ff7095"), "g":g.GOLD,"o":Color("df7737")})
	if id == 1:
		match slot:
			"tail":
				var lift = roundi(2*sin(t*6))
				g.stamp([".####...","#wwww#..","#wwwcc#.",".#ccsc#.",".#ssccc#","..##ssc#","....###."],x-14,y-10+lift,pal)
				g.box(x-9,y-5,6,2,c)
			"fur":
				g.stamp(["s.sc.s","..s..s"],x-3,y-13,pal)
				g.box(x-5,y-10,2,1,pal.s)
			"body":
				g.stamp([".###.....###.","#aab#####baa#","#abcbbgbbcba#","#bbcbbgbbcbb#","#w#bbbgbbb#w#",".##ccwwwcc##."],x-6,y-7,pal)
			"slide": g.stamp(["aabbbcw","bbbbbcc"],x-9,y-4,pal)
	else:
		match slot:
			"fur":
				g.stamp(["ooo","ooS","oSS"],x-5,y-14,pal)
				g.stamp(["ww","wo"],x+3,y-13,pal)
			"head":
				g.stamp(["........#g","...##..#g.",".##ww##g#.","#ggwogggg#","#wwwwwwww#",".#rrwrrr#.","..#rrwr#..","...####..."],x-5,y-21,pal)
			"body":
				var wave = roundi(sin(9*t))
				g.stamp(["..ppprr","pprrrrr","rrr..rr"],x-12,y-7+wave,pal)
				g.stamp([".########.","#prrrrrrp#","#rrgwwgrr#",".#bawgcb#.","..#gggg#.."],x-5,y-7,pal)
			"slide": g.stamp(["prrrrgc","rrrgbbc"],x-9,y-4,pal)
