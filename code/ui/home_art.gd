extends RefCounted

# Every interactive region is shared by pointer handling and rendering.
const DESCRIPTIONS = [
	["Touch a cat to pass the bomb.", "7 seconds. Last cat wins."],
	["First cat out picks a card.", "Change the next round!"],
	["Two cats on each side.", "Last team standing wins."]
]
const PRACTICE = [
	["Claw Lab", "Hit targets, ride lifts and", "try every weapon."],
	["Map Lab", "Explore all 21 arenas.", "Reset lifts and traps at will."],
	["Challenges", "Race your best ghost.", "Beat the clock for gold."],
	["Arcade", "Fight through the city.", "Beat the rooftop boss."]
]


func rects(screen):
	match screen:
		"input":
			return [Rect2(46,76,110,30), Rect2(164,76,110,30)]
		"home":
			return [Rect2(10,62,96,72), Rect2(112,62,96,72), Rect2(214,62,96,72),
				Rect2(86,141,83,14), Rect2(176,141,58,14)]
		"solo":
			return [Rect2(13,40,126,21), Rect2(13,64,126,21),
				Rect2(13,102,126,21), Rect2(13,126,126,21)]
		"games":
			return [Rect2(13,40,126,26), Rect2(13,70,126,26), Rect2(13,100,126,26)]
	return [Rect2(105,139,110,15)]


func button(g, r, text, selected, color, size = 1):
	var p = r.position
	var hot = g.GOLD if selected else color
	g.plate(p.x, p.y, r.size.x, r.size.y, hot, hot if selected else g.NAVY)
	g.label(text, r.get_center().x, floori(r.get_center().y - 2.5*size),
		g.INK if selected else g.MILK, size, true)


func cat(g, x, y, color, face = 1, scale = 1):
	var bob = roundi(sin(g.clock_time*4 + x)*0.7)
	g.draw_set_transform(Vector2(x, y), 0, Vector2(face*scale,scale))
	g.stamp(g.Sprites.HERO,-10,-24+bob,g.palette(color))
	if posmod(int(g.clock_time*15)+x,67) < 2:
		g.box(-3,-14+bob,10,2,g.INK)
	g.box(-9,-2,5,2,g.INK)
	g.box(4,-2,5,2,g.INK)
	g.draw_set_transform(Vector2.ZERO)


func bomb(g, x, y, scale = 1):
	var colors = {"#":g.INK, "l":g.DIM, "v":g.VIOLET, "w":g.MILK, "g":g.GOLD, "p":g.PINK}
	g.stamp([".........ggg.", ".......gg....", ".....####....", ".....#vv#....",
		"...########..", "..#llllllvv#.", ".#llwwvvvvvv#", ".#lwvvvvvvv##",
		".#vvvvvvvvv##", ".#vvvvvvvv###", "..#vvvvvv###.", "...########.."],
		x-7*scale,y-6*scale,colors,scale)
	var flash = 1 + int(g.clock_time*10)%2
	g.stamp(["..g..",".gpg.","ggwgg",".gpg.","..g.."],x+5*scale-2*flash,y-6*scale-2*flash,colors,flash)


func scene(g, cx, cy, index, active = true):
	# A 90 x 44 miniature. All art is snapped to the same grid as Cat Select.
	var accent = [g.MINT,g.PINK,g.GOLD,g.PALETTE[4],g.PALETTE[3],g.MINT,g.PALETTE[4],g.PINK][index]
	for j in 11:
		g.box(cx-45,cy-22+j*4,90,4,g.NAVY.lerp(accent,0.038*j))
	for i in 12:
		var w = floori(sqrt(144 - (i-6)*(i-6)*3))
		g.box(cx+17-w,cy-18+i*2,w*2,2 if i<6 else 1,g.GOLD.lerp(g.PINK,i/12.0))
	for i in 9:
		var h = 7+posmod(i*13+index*9,19)
		g.box(cx-45+i*10,cy+22-h,10,h,Color("282040"))
		for j in range(0,h-4,4):
			g.box(cx-43+i*10,cy+23-h+j,4,1,accent.darkened(0.45))
	for j in 9:
		var t = posmod(j*23+int(g.clock_time*6),40)
		g.box(cx-40+j*10,cy+18-t,1,1,g.MILK if j%2 else accent)
	if index == 0:
		for side in 2:
			var x = cx-25+50*side
			g.ledge(x-17,cy+12,34,accent)
			cat(g,x,cy+12,g.PALETTE[side],1-2*side)
		g.stamp(["....xx","...xx.","..xx..",".xxxxx","...xx.","..xx..",".xx...","xx...."],cx-6,cy-10,{"x":g.GOLD},2)
	elif index == 4:
		for side in 2:
			var c = g.TeamArt.tint(g, side)
			g.TeamArt.emblem(g, side, cx-22+44*side, cy-14)
			var x = cx-22+44*side
			g.ledge(x-19,cy+12,38,c)
			cat(g,x+8,cy+12,c,1-2*side)
			cat(g,x-8,cy+12,c,1-2*side)
		g.label("VS",cx,cy-10,g.MILK,1,true)
	elif index == 5:
		g.ledge(cx-41,cy+12,82,accent)
		cat(g,cx-27,cy+12,g.PALETTE[0])
		g.box(cx+24,cy-5,3,17,g.INK)
		g.stamp(["..www..",".wpppw.","wpwwwpw","wpwpwpw","wpwwwpw",".wpppw.","..www.."],cx+19,cy-13,{"w":g.MILK,"p":g.PINK},2)
		var dx = int(g.clock_time*62)%51
		g.box(cx-17+dx,cy-5,6,2,g.GOLD)
	elif index == 6:
		for j in 3:
			g.ledge(cx-41+j*27,cy+12-j*7,26,accent)
		cat(g,cx-29,cy+12,g.PALETTE[3])
		g.plate(cx+24,cy-20,16,16,g.MILK,g.NAVY)
		g.box(cx+31,cy-17,2,6,g.MINT)
		g.box(cx+32,cy-13,4,2,g.MINT)
	elif index == 7:
		g.ledge(cx-40,cy+12,80,g.PINK)
		cat(g,cx-25,cy+12,g.MINT)
		g.draw_set_transform(Vector2(cx+18,cy-3),0,Vector2(-2,2))
		g.cat_icon(Vector2.ZERO,3,g.PALETTE[0])
		g.draw_set_transform(Vector2.ZERO)
		g.box(cx+2,cy-20,32,3,g.INK)
		g.box(cx+3,cy-19,23,1,g.PINK)
	elif index == 1:
		g.ledge(cx-39,cy+12,78,g.PINK)
		cat(g,cx-25,cy+12,g.PALETTE[3])
		cat(g,cx+25,cy+12,g.PALETTE[0],-1)
		bomb(g,cx+roundi(sin(g.clock_time*3)*11),cy-5-roundi(abs(cos(g.clock_time*3))*6))
	elif index == 2:
		g.ledge(cx-40,cy+12,34,g.GOLD)
		g.ledge(cx+9,cy+4,30,g.GOLD)
		cat(g,cx-22,cy+12,g.PALETTE[2])
		g.box(cx+21,cy-16,2,20,g.MILK)
		for j in 5:
			g.box(cx+23,cy-16+2*j,12-2*j,2,g.PINK)
	else:
		for i in 3:
			var x = cx-29+20*i
			g.plate(x,cy-10-4*(i%2),18,25,g.MILK, [g.PINK,g.MINT,g.GOLD][i])
			g.stamp(g.Sprites.HEAD,x+2,cy-3-4*(i%2),g.palette(g.PALETTE[i]))
	if not active:
		g.box(cx-45,cy-22,90,44,Color(g.INK,0.26))


func foot(g, items):
	g.box(0,160,320,20,g.INK)
	g.prompts(items,165)


func home(g, m):
	var bounds = rects("home")
	g.logo()
	for i in 3:
		var r = bounds[i]
		var x = r.get_center().x
		var hot = m.cursor_index == i
		var color = [g.MINT,g.PINK,g.GOLD][i]
		g.plate(r.position.x,62,96,72,g.GOLD if hot else color,g.GOLD if hot else g.INK)
		scene(g,x,87,i,hot)
		g.label(m.CATEGORIES[i],x,116,g.INK if hot else g.MILK,2,true)
		if hot:
			g.stamp(["xxxxxxx",".xxxxx.","..xxx..","...x..."],x-3,56,{"x":g.GOLD})
	button(g,bounds[3],"Settings",m.cursor_index==3,g.VIOLET)
	button(g,bounds[4],"Exit",m.cursor_index==4,g.PINK)
	var pad = g.ui.pad_active(g)
	foot(g,[["A" if pad else "Enter","Select"],["B" if pad else "Esc","Exit"]])


func picker(g, m):
	var solo = m.screen == "solo"
	var bounds = rects(m.screen)
	var i = m.cursor_index
	var c = g.GOLD if solo else g.PINK
	g.box(0,0,320,180,Color(g.INK,0.82))
	g.label("SOLO" if solo else "PARTY NIGHT",160,7,c,2,true)
	g.label("PRACTICE" if solo else "PLAY NOW",14,30,g.MINT)
	if solo:
		g.label("COMING SOON",14,92,g.DIM)
	for row in bounds.size():
		var title = m.SOLO[row] if solo else m.PARTY[row]
		button(g,bounds[row],title,row==i,g.VIOLET,2)
	g.plate(150,29,157,118,c,g.INK)
	scene(g,228,62,[5,2,6,7][i] if solo else [1,3,4][i])
	var name = m.SOLO[i] if solo else m.PARTY[i]
	g.label(name,228,90,c,2,true)
	var desc = PRACTICE[i].slice(1) if solo else DESCRIPTIONS[i]
	for j in 2:
		g.label(desc[j],228,109+9*j,g.MILK,1,true)
	var info = "2 VS 2   /   BOTS FILL IN" if i==2 else "2-4 PLAYERS"
	if solo:
		info = ["FREE PRACTICE","21 ARENAS","TIME TRIALS","CITY RUN"][i]
	g.label(info,228,134,g.DIM,1,true)
	var pad = g.ui.pad_active(g)
	var action = "Select" if not solo else ["Train","Choose map","Preview","Preview"][i]
	var prompts = [["A" if pad else "Enter",action],["B" if pad else "Esc","Back"]]
	foot(g,prompts)


func preview(g, m):
	var p = m.screen == "preview"
	var idx = m.game_type if p else 3 if m.screen=="challenges" else 4
	var titles = ["Hot Potato","Loser's Pick","Teams","Challenges","Arcade"]
	var lines = [
		["Dash into another cat to pass the bomb.","The seven second fuse keeps burning."],
		["First cat out chooses one card.","The twist lasts one round."],
		["Two pairs. One point for the surviving team.","Bring four players or fill seats with bots."],
		["Dash through the gates in Sunset Relay.","Earn medals and chase your best ghost."],
		["Climb from Switchyard to the rooftops.","Beat your rival and face the final boss."]
	]
	g.box(0,0,320,180,Color(g.INK,0.80))
	g.plate(40,23,240,136,g.PINK if p else g.GOLD,g.INK)
	g.label("MODE PREVIEW" if p else "COMING SOON",160,30,g.DIM,1,true)
	g.label(titles[idx],160,42,g.MILK,2,true)
	scene(g,160,80,[1,3,4,6,7][idx])
	for j in 2:
		g.label(lines[idx][j],160,109+j*9,g.MILK,1,true)
	if p:
		g.label("%d / 4   -   %s" % [g.devices.size(),g.roster.rotation_label(g)],160,128,g.MINT,1,true)
	button(g,rects(m.screen)[0],"Back to lobby" if p else "Back to solo",true,g.MINT)


func draw(g, m):
	match m.screen:
		"input":
			g.box(0,0,320,180,Color(g.INK,0.68))
			g.plate(34,40,252,95,g.MINT,g.INK)
			g.label("CHOOSE CONTROLS",160,52,g.MINT,2,true)
			for i in 2:
				button(g,rects("input")[i],["1 WASD","2 ARROWS"][i],m.cursor_index==i,g.VIOLET,2)
			g.label("Or press A on your controller",160,117,g.MILK,1,true)
			button(g,m.RETURN,"Back",false,g.VIOLET)
			return
		"home":
			home(g,m)
		"solo", "games":
			picker(g,m)
		_:
			preview(g,m)
	if m.screen != "home":
		button(g,m.RETURN,"Back",false,g.VIOLET)
