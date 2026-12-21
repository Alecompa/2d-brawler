extends RefCounted

const Zip = preload("res://code/rendering/arcade/courier.gd")
const STEEL_SKY = Color("493353")
const NIGHT = Color("20144a")
const DAWN = Color("ff964c")
const LIGHT = Color("fff4b1")


# Unwrap the last parcel on the roof. Windows light up in a wave from
# the landing point. The ticket stays until the player turns the page.
static func draw(g, r):
	var t = 5.0 if r.settings.instant else r.age
	var open = smoothstep(0.85, 1.26, t)
	var rise = smoothstep(1.05, 3.8, t)
	var dawn = smoothstep(1.42, 4.25, t)
	var sun_y = 103 - roundi(51*rise)
	var size = roundi(4 + 24*rise)
	g.box(0, 0, 320, 180, g.INK)
	for j in 17:
		var color = NIGHT.lerp(Color("983262"), j/17.0)
		var gold = Color("82438b").lerp(DAWN, minf(1, j/12.0))
		g.box(0, 5+j*7, 320, 7, color.lerp(gold, dawn))
	for i in 36:
		g.box(i*89%320, 7+i*19%72, 2, 1, Color(g.MILK, 1-dawn))
	for side in [-1, 1]:
		for i in 4:
			var x = 160 + side*(69+i*18+roundi(10*rise))
			g.box(x-21, 41+i*8, 41, 2, Color(LIGHT, 0.1+0.45*dawn))
	if open > 0:
		for j in range(-size, size+1):
			var w = roundi(sqrt(size*size-j*j))
			g.box(160-w, sun_y+j, w*2+1, 1, LIGHT if j < size/2 else g.GOLD)
		for j in 16:
			var angle = j*PI/8 + rise
			var distance = size+8+roundi(15*abs(sin(t*3+j)))
			g.box(159+cos(angle)*distance, sun_y+sin(angle)*distance, 3, 3, g.GOLD)
	for k in range(0,320,8):
		var h = 26 + k*7%29
		g.box(k,109-h,9,h,Color(NIGHT,0.42))
		if k%40 == 0:
			g.box(k+4,98-h,1,16,STEEL_SKY)
	for i in 20:
		var h = 16 + (i*37)%43
		if i in [8, 9, 10, 11]:
			h = 15
		var x = i*16
		g.box(x, 109-h, 15, h, g.NAVY)
		g.box(x+3,105-h,1,5,g.INK)
		g.box(x+1,106-h,8+i%6,4,g.NAVY)
		g.box(x,109-h,15,1,DAWN if dawn > 0.6 else g.VIOLET)
		if i%4 == 0:
			g.box(x+9,96-h,1,13,g.INK)
			g.box(x+8,95-h,3,2,g.PINK)
			g.box(x+12,115-h,2,h-7,g.MINT if dawn>0.6 else g.VIOLET)
		for j in range(0, h-4, 6):
			var lit = dawn > (absf(9.5-i)*0.07 + (i+j)%5*0.055)
			g.box(x+2, 111-h+j, 5, 3, g.GOLD if lit else g.VIOLET)
			g.box(x+9, 111-h+j, 3, 3, LIGHT if lit else g.VIOLET)
	g.ledge(52, 110, 216, g.MINT)
	var walk = roundi(42*smoothstep(0, 0.92, t))
	g.model_cat(g.collection.looks[0],g.sim.party.skins[0],g.COLORS[0],82+walk,110,3)
	if r.ledger.uniform:
		Zip.uniform(g,Vector2(82+walk,110),1,3)
	Zip.portrait(g,238-walk,110,2,-1)
	preload("res://code/rendering/arcade/rooftop.gd").parcel(g,160,101,open)
	if dawn > 0:
		for j in 2:
			g.stamp([".p.p.", "ppppp", "ppppp", ".ppp.", "..p.."], 117+j*78, 45-roundi(3*sin(t*4)), {"p":g.PINK})
	g.box(0, 0, 320, 21, g.INK)
	g.label("The last delivery", 160, 5, g.GOLD, 2, true)
	g.plate(9, 116, 302, 34, g.PINK, g.INK)
	g.label("Zip", 18, 123, g.PINK, 2)
	var lines = r.ticket.Art.speech(r)
	var count = r.ticket.Art.glyph_count(t-1.14)
	g.label(lines[0].left(count), 64, 121, g.MILK, 2)
	g.label(lines[1].left(maxi(0, count-lines[0].length()-4)), 64, 135, g.MILK, 2)
	g.roster.home.art.button(g, Rect2(95, 154, 130, 21), "Continue", true, g.GOLD, 2)
