extends RefCounted

const Crane = preload("res://code/rendering/arcade/crane.gd")
const RED = Color("ff485e")
const RUBY = Color("9b2448")
const BRASS = Color("b45728")
const CREAM = Color("fff3b7")
const STEEL = Color("443565")
const TEAL = Color("097789")


const BLUE = Color("226488")
const LIGHT = Color("7fdbe1")
const ORANGE = Color("ff843c")


static func parcel(g, x, y, opened = 0.0):
	# A paper shipping label and the same pink tape from dock to delivery.
	g.plate(x-12, y-8, 25, 17, g.INK, BRASS)
	g.box(x-10, y-7, 21, 12, ORANGE)
	g.box(x-8, y+1, 6, 4, CREAM)
	g.box(x-7, y+2, 4, 1, BRASS)
	g.box(x-2, y-7, 5, 14, RUBY)
	g.box(x-2, y-7, 4, 13, g.PINK)
	var lid = x - roundi(23*opened)
	var top = y-12 - roundi(19*sin(opened*PI)) + roundi(14*opened)
	g.plate(lid-13, top, 27, 7, g.INK, g.GOLD)
	g.box(lid-11, top+1, 23, 1, CREAM)
	g.box(lid-2, top+1, 5, 5, g.PINK)


static func face(g, x, y, angry, stunned):
	# Steel ears, a peaked postal cap and a winged envelope pin.
	for d in [-1, 1]:
		var ex = x + d*32
		for i in 22:
			g.box(ex-i/2, y-28+i, 2+i, 1, g.INK)
			if i > 3:
				g.box(ex+2-i/2, y-28+i, i-2, 1, LIGHT)
			if i > 7:
				g.box(ex+4-i/2, y-28+i, i-6, 1, BLUE)
	g.plate(x-40, y-16, 81, 35, g.INK, STEEL)
	g.plate(x-38, y-17, 77, 32, BLUE, LIGHT)
	g.plate(x-34, y-12, 69, 25, g.NAVY, g.INK)
	g.box(x-28, y+12, 57, 2, BLUE)
	for d in [-1, 1]:
		var ex = x + d*18
		var c = RED if angry else g.PINK
		if stunned:
			g.stamp(["xx...xx", ".xx.xx.", "..xxx..", ".xx.xx.", "xx...xx"],
				ex-7, y-4, {"x":g.MILK},2)
		else:
			for i in 17:
				var sy = y-2 - d*(i-8)/3
				g.box(ex-8+i, sy, 1, 7, c)
				g.box(ex-8+i, sy+6, 1, 1, RUBY)
			g.box(ex-2, y-4, 4, 8, CREAM if angry else g.INK)
			g.box(ex-5, y-2, 3, 2, g.MILK)
		g.plate(x+d*39-4, y-9, 9, 20, g.INK, BLUE)
		for j in 3:
			g.box(x+d*40-3, y-5+j*5, 7, 2, LIGHT)
		for j in 2:
			g.box(x+d*32-6, y+4+j*4, 13, 1, CREAM)
	g.stamp(["ggggggg", ".ggggg.", "..ggg..", "...g...", "..w.w..", "ww...ww"], x-3, y+3, {"g":ORANGE,"w":g.MILK})
	g.plate(x-25,y-27,51,17,g.INK,BLUE)
	g.box(x-21,y-25,43,3,LIGHT)
	g.box(x-24,y-18,49,5,RUBY)
	g.plate(x-30,y-14,61,6,g.INK,g.NAVY)
	g.box(x-26,y-11,53,1,g.GOLD)
	for d in [-1,1]:
		for j in 3:
			g.box(x+d*(13-j)-4,y-22+j*3,9-j*2,2,g.GOLD)
	g.stamp(["kkkkkkkkkkkkk","kwwwwwwwwwwwk","kgkwwwwwwwkgk","kggkkwwwkkggk","kggggkkkggggk",
		"kgggggggggggk","kgggggggggggk","kkkkkkkkkkkkk"],x-6,y-23,{"k":g.INK,"g":g.GOLD,"w":CREAM})


static func sorter(g, b, x, y):
	var spin = int(g.clock_time*12)
	for d in [-1, 1]:
		var dx = x+d*51
		# Twin sorting bays with moving packages, roller bearings and status lamps.
		g.plate(dx-25,y+1,51,43,g.INK,BLUE)
		g.plate(dx-22,y+5,45,33,g.NAVY,STEEL)
		g.box(dx-20,y+8,41,20,g.INK)
		for j in 2:
			var u = (spin + j*20)%40
			var w = mini(12, 40-u)
			g.box(dx-20+u,y+16,w,10,BRASS)
			g.box(dx-20+u,y+15,w,4,ORANGE)
			if w >= 8:
				g.box(dx-15+u,y+15,3,11,g.GOLD)
		for j in 6:
			var rx = dx-17+7*j
			g.plate(rx-3,y+28,7,7,g.INK,BLUE)
			g.box(rx-1+spin%2,y+29,2,3,LIGHT)
		for j in 3:
			g.box(dx-18+12*j,y+39,9,2,ORANGE if j < b.hits else LIGHT)
		for dy in [8,17,26]:
			g.box(dx+23*d-1, y+dy, 2, 5, LIGHT)
	g.plate(x-28,y+4,57,47,g.INK,STEEL)
	g.plate(x-22,y+10,45,34,g.INK,g.NAVY)
	for i in 5:
		g.box(x-19,y+15+5*i,39,3,BLUE)
		g.box(x-18,y+15+5*i,37,1,LIGHT)
	Crane.stripes(g,x-20,y+44,41,5,ORANGE)
	for d in [-1,1]:
		for j in [17,38]:
			Crane.bolt(g,x+25*d,y+j)
	face(g,x,y,b.phase in ["charge","sweep"],b.phase == "down" or b.phase == "crack" and b.age < 40)


static func hatch(g, b):
	# Reticle, claw and roof all use the same mint target language.
	var x = 160
	var y = roundi(b.CARGO.y/4)
	g.plate(x-17,74,35,43,g.INK,g.NAVY)
	for j in 5:
		g.box(x-14,77+j*6,29,3,STEEL)
	for j in 3:
		g.stamp(["mm.....mm","..mm.mm..","....m...."],156,76+j*5,{"m":g.MINT})
	parcel(g,x,y)
	g.plate(x-6,y-7,13,13,g.INK,TEAL)
	g.box(x-4,y-2,9,3,g.MILK)
	g.box(x-1,y-5,3,9,g.MILK)
	for d in [-1,1]:
		for e in [-1,1]:
			var px = x+d*(16+b.age/12%2)
			var py = y+e*10-2
			g.box(px-1,py-2,2,6,g.MINT)
			g.box(px-5 if d > 0 else px-1,py,6,2,g.MINT)
	g.box(140,90,40,3,g.INK)
	g.box(141,91,roundi(38*(1-b.fraction())),1,g.MINT)


static func paw(g, x, y, closed):
	g.plate(x-20, y-105, 41, 79, g.INK, STEEL)
	for dx in [-15,10]:
		g.box(x+dx,y-98,6,59,BLUE)
		g.box(x+dx,y-98,2,59,LIGHT)
	for j in 6:
		g.box(x-19, y-33-j*12, 39, 3, g.INK)
	g.plate(x-24, y-42, 49, 25, g.INK, BRASS)
	g.box(x-22, y-39, 45, 10, g.GOLD)
	g.plate(x-30, y-31, 60, 29, g.INK, BRASS)
	Crane.stripes(g,x-28,y-29,56,6,ORANGE)
	for i in 4:
		var dx = x-30+15*i
		g.plate(dx, y-23, 15, 23, g.INK, g.GOLD)
		g.box(dx+2, y-20, 10, 3, CREAM)
		g.plate(dx+3, y-10, 9, 8, BRASS, RED if closed else RUBY)
		g.box(dx+5, y-9, 4, 2, g.PINK)


static func roof(g, b):
	# Deck rails show the surviving route even while the wings break away.
	for i in 2:
		var x = 252 * i
		var mark = b.phase == "crack" and b.hits == i+1
		var falling = b.phase == "fall" and b.fallen == i+1
		if b.fallen > i and not falling:
			continue
		var t = b.fraction()
		var y = 154 + (roundi(45*t*t) if falling else 0)
		var c = RED if mark else g.DIM
		g.ledge(x, y, 68, c)
		for k in 6:
			g.box(x+2+k*11, y+7+k%2, 9, 7, STEEL)
		if mark:
			g.box(x, 109, 68, 45, Color(RED, 0.3))
			Crane.stripes(g, x, 148, 68, 6, RED)
			for k in 3:
				for j in 8:
					var ax = x + 12 + k*18 + (j if not i else -j)
					g.box(ax,122+j,3,3,g.GOLD)
					g.box(ax,136-j,3,3,g.GOLD)
			g.box(x+33,140,2,9,g.INK)
			g.box(x, 155, roundi(68*(1-t)), 3, g.GOLD)
			for j in 3:
				for k in 6:
					g.box(x+11+22*j+k%3-2, 154+2*k, 3, 2, g.INK)
		if falling:
			for k in 14:
				g.box(x+k*5, y-((k*7)%19), 3, 4, BRASS if k%2 else g.GOLD)
	g.ledge(68, 154, 184, g.MINT)
	for x in [91, 229]:
		g.box(x-11,154,22,2,g.GOLD)
		g.box(x-10,157,20,2,TEAL)
	for x in [106, 208]:
		g.box(x, 118, 6, 35, g.INK)
		g.box(x+2, 118, 2, 35, STEEL)
	g.ledge(102, 117, 116, g.MINT)
	g.box(104, 119, 112, 6, TEAL)
	for j in 14:
		g.box(105+8*j, 120, 5, 3, g.INK)


static func danger(g, b):
	var t = b.fraction()
	var x = roundi(b.target/4.0)
	if b.phase in ["lock", "strike", "dent"]:
		var drop = 0.0 if b.phase == "lock" else t*t if b.phase == "strike" else 1.0-smoothstep(0.35, 1.0, t)
		if b.phase != "dent":
			g.box(x-30, 36, 60, 118, Color(RED, 0.32))
			for j in range(40, 154, 7):
				for d in [-1, 1]:
					g.box(x+30*d-1, j, 3, 5, g.INK)
					g.box(x+30*d, j, 1, 5, g.GOLD)
			for k in 2:
				var y = 84 + k*14 + b.age/4%9
				for i in 8:
					g.box(x-8+i, y+i, 3, 3, g.GOLD)
					g.box(x+6-i, y+i, 3, 3, g.GOLD)
			Crane.stripes(g, x-30, 148, 60, 6, g.GOLD)
		if b.phase == "dent":
			g.box(x-28, 154, 56, 4, g.INK)
			g.box(x-20, 158, 40, 2, RUBY)
			for side in [-1, 1]:
				for i in 4:
					g.box(x+(20+i*2)*side, 158-i, 3, 1, g.GOLD)
		paw(g, x, 63+roundi(91*drop), b.phase != "lock")
		if b.phase == "dent":
			for i in 18:
				g.box(x+(i%2*2-1)*(24+i+roundi(20*t)), 151-roundi(sin(PI*t)*(i+13)), 3, 3, g.GOLD)
	if b.phase in ["charge", "sweep"]:
		var right = b.from_right()
		var edge = 312 if right else 8
		# A side mirror bends the eye beam across the low deck.
		var eye = 178 if right else 142
		for i in 67:
			var dx = eye + (2 if right else -2)*i
			g.box(dx, 54+i, 3, 2, RED if b.phase == "sweep" else Color(RED, 0.45))
		g.plate(edge-6, 116, 13, 36, RED, g.INK)
		g.box(0, 134, 320, 20, Color(RED, 0.23))
		for j in range(0, 320, 8):
			g.box(j, 134, 5, 2, RED)
		var w = b.sweep_x()/4 if b.phase == "sweep" else 0
		var start = 320-w if right else 0
		g.box(start, 134, w, 20, RED)
		for j in [136, 142, 149]:
			g.box(start, j, w, 3, CREAM)
		if w:
			g.box(start, 142, w, 4, g.MILK)
		for j in [117, 195]:
			g.plate(j, 97, 10, 16, g.INK, TEAL)
			g.stamp(["....x....","...xxx...","..xxxxx..",".xxxxxxx.","...xxx...","...xxx...","...xxx..."], j+1, 101, {"x":g.MILK})
		for j in 3:
			g.stamp(["....m....","...mmm...","..mm.mm..",".mm...mm.","mm.....mm"],
				156,94+j*7-b.age/5%5,{"m":g.MINT})
		g.box(102,117,116,2,g.MILK if b.age/16%2 else g.MINT)
	if b.phase in ["lock", "charge", "crack", "open"]:
		g.box(0, 160, 320, 3, g.INK)
		g.box(0, 160, roundi(320*(1-t)), 3, g.MINT if b.phase == "open" else g.GOLD)


static func paint(g, b):
	var t = b.fraction()
	var down = b.phase == "down"
	var shaken = b.phase == "crack" and b.age < 40
	var x = 160 + (roundi(sin(b.age*0.65)*3) if shaken and g.game.bindings.impacts else 0)
	var y = 52 + (roundi(132*t*t) if down else 0)
	g.box(0, 18, 320, 162, Color(g.INK, 0.48))
	# Sorting tower, rails and the illuminated dispatch bay.
	g.plate(105,18,110,162,g.INK,g.NAVY)
	for j in 9:
		g.box(109,23+j*17,102,2,STEEL)
	for dx in [102,210]:
		g.box(dx,18,8,144,g.INK)
		g.box(dx+2,18,2,144,BLUE)
		for j in 12:
			g.box(dx,23+j*12,7,2,STEEL)
	sorter(g,b,x,y)
	roof(g,b)
	if b.phase == "open":
		hatch(g,b)
	if (shaken or down) and g.game.bindings.impacts:
		for i in 20:
			var a = i * TAU / 20
			var radius = (b.age % 48)*2
			g.box(159+roundi(cos(a)*radius),108+roundi(sin(a)*radius),4,4,g.GOLD if i%2 else g.MILK)
	if down:
		var py = 110 - roundi(53*sin(t*PI))
		for d in [-1,1]:
			for i in 3:
				g.box(160+d*(19+i*4),py-4+i*3,2,3,g.GOLD)
		parcel(g,160,py)
	danger(g,b)
