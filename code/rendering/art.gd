extends "res://code/rendering/pixels.gd"

const Closet = preload("res://code/ui/collection.gd")
const Starters = preload("res://assets/art/wardrobe/starters.gd")
const Tech = preload("res://assets/art/wardrobe/tech.gd")
const Street = preload("res://assets/art/wardrobe/street.gd")
const Sprites = preload("res://assets/art/sprites.gd")

const ReturnArt = preload("res://code/rendering/return_art.gd")
const Poses = preload("res://code/rendering/cat_poses.gd")
var poses = Poses.new()
var clock_time = 0.0


# Shared by the HUD name tag and the world-space air meter above it.
func tag_height(p, look):
	if p.get("wind", 0) > 0 or p.get("magnet_target", -1) >= 0:
		return 27  # Charge bars and the captured volley sit above hats.
	if p.bubble > 0:
		return 24  # Leave room for the three jump indicators.
	return 22 if look[1] else 17


func palette(c):
	return {"#": INK, "S": Color("392557"), "s": c.darkened(0.37), "w": MILK, "c": c}


func hero(x, y, id, d):
	var c = COLORS[id]
	var pal = palette(c)
	var bob = round(sin(clock_time * 3 + id) * 0.65)
	draw_set_transform(Vector2(x, y), 0, Vector2(d, 1))
	for i in 17:
		var top = -16 + round(2 * sin(i * 0.32 - clock_time * 6)) + bob
		box(-15 - i, top, 1, 6, INK)
		box(-15 - i, top + 1, 1, 3, c)
	stamp(Sprites.HERO, -20, -48 + bob, pal, 2)
	if fmod(clock_time + id * 1.7, 4.3) < 0.12:
		box(-6, -28 + bob, 20, 4, INK)
	# Visor reflection sweeps across the glass in discrete steps.
	var shine = int(fmod(clock_time * 18 + id * 31, 86))
	if shine < 22:
		for i in 3:
			box(-10 + shine - i, -28 + bob + i * 2, 2, 2, Color(c, 0.38))
	box(-20, -25 + bob, 2, 3, c)
	box(-17, -25 + bob, 1, 3, c)
	box(-16, -2, 10, 2, INK)
	box(6, -2, 10, 2, INK)
	stamp(
		Sprites.ARMS[3 if id % 2 == 0 else 0],
		10,
		-18 + bob,
		palette(GOLD if id % 2 == 0 else MINT),
		2
	)
	stamp([".###.", "#wcS#", "#ccS#", ".###."], 9, -12 + bob, pal, 2)
	draw_set_transform(Vector2.ZERO)


func weapon(pos, g, aim = Vector2.RIGHT):
	var d = -1 if aim.x < 0 else 1
	if g == ReturnArt.Combat.BOX:
		draw_set_transform(pos.round(), aim.angle())
		stamp([".###########.", "#wwwwgggwwwg#", "#ggg##p##ggg#", "#oo#ppppp#oo#",
			"#gg#pwwwp#gg#", "#oo#pppwp#oo#", "#oo#ppwpp#oo#", "#oo#ppppp#oo#",
			"#gg#ppwpp#gg#", "#oo##ppp##oo#", ".###########."], -6, -5,
			{"#": INK, "w": MILK, "g": GOLD, "o": Color("e7772a"), "p": Color("ac1953")})
		draw_set_transform(Vector2.ZERO)
		return
	var rows = Sprites.ARMS[g]
	var angle = atan2(aim.y, abs(aim.x))
	draw_set_transform(pos.round(), angle * d, Vector2(d, 1))
	stamp(
		rows,
		-floor(rows[0].length() * 0.5),
		-floor(rows.size() * 0.5),
		palette(
			[
				MINT,
				GOLD,
				PINK,
				Color("ff8640"),
				Color("ff514d"),
				Color("a584ff"),
				MINT,
				GOLD,
				PINK,
				Color("6dff80"),
				GOLD,
				PALETTE[1],
				Color("ff692f"),
				Color("bc76ff"),
				Color("ff508c"),
				Color("85ff77"),
				Color("ffdb42"),
				Color("72eaff")
			][g]
		)
	)
	draw_set_transform(Vector2.ZERO)


func movement_fx(p, pos, m):
	var c = COLORS[p.id]
	if p.dash > 0 and m.enabled("Trail"):
		var count = m.values.Echoes
		for i in range(count, 0, -1):
			var center = pos.lerp(p.dash_start * 0.25, float(i) / count).round()
			var ink = Color(c, 0.65 - 0.45 * i / count)
			stamp(
				Sprites.HEAD,
				center.x - 6,
				center.y - 14,
				{"#": ink, "c": ink, "S": ink, "s": ink, "w": ink}
			)
			box(center.x - 5, center.y - 4, 10, 2, ink)
	if p.land > 0 and m.enabled("Dust"):
		var t = 1.0 - p.land / 0.18
		var point = (p.land_pos * 0.25).round()
		for i in m.values.Dust:
			var dir = 1 if i % 2 else -1
			var x = point.x + dir * (4 + t * (6 + i * 1.6))
			var y = point.y - 1 - 4 * t * (1 - t) * (2 + i % 4)
			box(x, y, 2 if t < 0.6 else 1, 1, Color(c if i % 3 else MILK, 1 - t))
	if p.diving:
		for i in [-5, 0, 5]:
			box(pos.x + i, pos.y - 21 - abs(i), 1, 7, Color(c, 0.8))


func feint(p, pos, pal, debug_boxes, look):
	# A flattened cat keeps one eye open and flicks the tail, unlike the KO ghost.
	draw_set_transform(pos, 0, Vector2(p.face, 1))
	var flick = roundi(1.5 * sin(p.flop * 17))
	var bounce = -2 if p.flop < 0.045 else -1 if p.flop < 0.1 else 0
	box(-13, -3, 8, 2, INK)
	box(-15, -5 + flick, 3, 4 - flick, INK)
	box(-14, -4 + flick, 1, 3 - flick, pal.c)
	box(-13, -3, 6, 1, pal.c)
	stamp(["..##..##...", ".#ww##ww##.", "#cccccccc##", "#ssssssccs#", ".#########."], -10, -5, pal)
	var face = [
		".##.....##.", "#cc#####cc#", "#c#######c#", "#c#ww##ww##", "#s###w####.", ".########.."
	]
	if p.get("limp", false):
		# Knocked out cold: crossed eyes and stars. A faker keeps one eye open.
		face[2] = "#cw#w##w#w#"
		face[3] = "#c#w####w##"
		face[4] = "#sw#w##w#w#"
	elif fmod(p.flop, 0.44) > 0.20:
		face[3] = "#c#ss##ww##"
	layer(look[3], "slide", 0, 0, pal.c)
	stamp(face, -1, -6 + bounce, pal)
	draw_set_transform(Vector2.ZERO)
	if p.get("limp", false):
		for i in 3:
			var turn = p.flop * 5 + i * TAU / 3
			stamp([".c.", "ccc", ".c."], pos.x + 4 * p.face + roundi(cos(turn) * 9) - 1, pos.y - 13 + roundi(sin(turn) * 2), {"c": GOLD if i else MILK})
	if debug_boxes:
		draw_rect(Rect2(pos - Vector2(4, 5), Vector2(9, 5)), Color.RED, false, -1)
	return pos


func fighter(p, pos, debug_boxes, m, danger = false, celebrate = false, look = Closet.EMPTY, expanded = false):
	if p.get("flop", 0) > 0 and not celebrate:
		return feint(p, pos, palette(COLORS[p.id]), debug_boxes, look)
	movement_fx(p, pos, m)
	var c = COLORS[p.id]
	var pal = palette(c)
	var state = poses.update(p, clock_time, danger, celebrate)
	var nap = state.pose == Poses.IDLE and state.age >= Poses.NAP_AFTER
	var acting = state.pose not in [Poses.NORMAL, Poses.IDLE] or nap
	if celebrate:
		pos.y -= Poses.celebration_height(state.age)
	var run = abs(p.v.x) > 45 and not celebrate
	var step = int(p.stride * 2) % 12
	var bob = ([0, 0, 1, 1, 0, 0][step % 6] if run else 0) if p.ground else -1
	if p.land > 0.18 - m.values["Squash ms"] * 0.001 and p.ground and m.enabled("Squash"):
		bob = 2
	if p.dash > 0:
		bob = 2
	if nap:
		bob = 1 if fmod(state.age - Poses.NAP_AFTER, 2.4) < 1.1 else 2
	elif state.pose == Poses.PANIC:
		bob = 1 if fmod(state.age, 0.25) < 0.08 else 0
	elif celebrate:
		bob = 1 if 0.2 < state.age and state.age < 0.3 else 0
	bob = Poses.offset(state, bob)
	var low = p.get("crouch", false) and p.slide <= 0 and not celebrate
	if low:
		bob = 3
	if p.get("stun", 0) > 0:
		bob = 3
	elif p.get("rise", 0) > 0:
		bob = -2 if p.rise < 0.09 else 3
	var d = p.face
	draw_set_transform(pos, 0, Vector2(d, 1))
	if p.slide > 0 and not celebrate:
		box(-15, -3, 14, 2, c)
		box(-10, -5, 18, 5, INK)
		box(-9, -4, 16, 2, c)
		stamp([".#......#.", "#c######c#", "#c##ww##w#", "#c########", ".##ssss##."], -2, -6, pal)
		layer(look[3],"slide",0,0,c)
	else:
		if p.clinging:
			box(1, -12, 4, 10, c)
			box(3, -11, 2, 2, MILK)
			box(3, -5, 2, 2, MILK)
			draw_set_transform(pos + Vector2(-3 * d, 0), 0, Vector2(d, 1))
		if p.dash > 0:
			box(-18, -6, 16, 2, c)
			box(-13, -3, 10, 1, MILK)
		var wave = round(sin(clock_time * 9 + p.id)) + clampi(roundi(p.v.y / 500), -2, 2)
		if look[4]:
			layer(look[4],"tail",0,bob,c)
		elif acting and not celebrate:
			Poses.tail(self, state, c)
		else:
			box(-9, -5, 6, 2, INK)
			box(-10, -8 + wave, 2, 5 - wave, INK)
			box(-9, -7 + wave, 1, 4 - wave, c)
			box(-8, -4, 5, 1, c)
			if run:
				box(-12, -8 + bob + wave, 7, 2, c)
				box(-10, -6 + bob + wave, 3, 1, pal.s)
		for side in [-1, 1]:
			var reach = [4, 3, 2, 1, 2, 3][step % 6] if run else 3
			var lift = 0
			if low:
				reach = 5
			if not p.ground:
				lift = 2 if side == -1 else 1
				if state.pose == Poses.FALL:
					lift = 2 + side * roundi(1.5 * sin(state.age * TAU * 3))
				reach = 4
			elif run and side * (step - 5.5) > 0:
				lift = [0, 1, 1, 2, 1, 1][step % 6]
			box(side * reach - 2, -3 - lift, 4, 3, INK)
			box(side * reach - 1, -2 - lift, 2, 1, c)
		if p.get("glide", 0) > 0 and not celebrate:
			Poses.jet(self, p)
		box(-4, -8 + bob, 8, 6, INK)
		box(-2, -5 + bob, 5, 2, pal.S)
		box(0, -5 + bob, 2, 2, MILK)
		box(-5, -7 + bob, 10, 2, c)
		var rows = Sprites.HEAD.duplicate()
		if abs(p.v.x) > 410:
			rows[0] = "............."
			rows[1] = "###......###."
		if p.get("stun", 0) > 0:
			rows[5] = "#Sc#w#w##w#w#"
			rows[6] = "#Sc##w####w##"
			rows[7] = "#Sc#w#w##w#w#"
		elif acting:
			Poses.head(rows, state)
		elif p.slam > 0:
			rows[5] = "#Sc#www##www#"
			rows[6] = "#Sc#w#w##w#w#"
			rows[7] = "#Sc#www##www#"
			box(-8, -11, 2, 1, c)
			box(-9, -9, 3, 1, c)
			box(-7, -16 + wave, 1, 2, MINT)
		elif p.guard > 0 or p.catch_time > 0:
			rows[6] = "#Sc##w###w###"
			rows[7] = "#Sc#w#w#w#w##"
		elif fmod(clock_time + p.id, 3.8) < 0.09:
			rows[6] = rows[8]
			rows[7] = rows[8]
		stamp(rows, -6, -16 + bob, pal)
		outfit(look,0,bob,c)
		if acting:
			Poses.gesture(self, state, c, p.gun >= 0)
		elif p.guard > 0:
			stamp(["c.c", "ccc", ".c."], -2, -21 + wave, {"c": PINK})
		elif not run and p.ground and p.gun < 0 and fmod(clock_time + p.id, 4.0) > 3.15:
			var paw = round(sin(clock_time * 19))
			box(1, -8, 2, 2, PINK)
			box(1, -7 + paw, 4, 3, c)
			box(2, -7 + paw, 2, 1, MILK)
	draw_set_transform(Vector2.ZERO)
	if celebrate:
		return pos
	var hand = pos + Vector2(0, -2 if p.slide > 0 else -3 if low else -5)
	if p.get("glide", 0) > 0 and p.aim == Vector2.UP:
		hand.x += 4 * d  # Held in front of the face, as in Combat.muzzle.
	if p.hook > 0:
		var end = (p.anchor * 0.25).round()
		draw_line(hand, end, INK, 3)
		draw_line(hand, end, MINT, 1)
		box(end.x - 2, end.y - 2, 4, 4, GOLD)
	if p.swing > 0:
		var duration = (
			ReturnArt.Combat.BLADE_SECONDS if expanded and p.gun == ReturnArt.Combat.BLADE else 0.14
		)
		var angle = (1.0 - p.swing / duration) * 2.8 - 1.4
		var aim = p.swing_dir.rotated(angle * d)
		for j in 7:
			var tip = hand + p.swing_dir.rotated((angle - 0.15 * j) * d) * 20
			box(tip.x, tip.y, 2, 2, Color(MINT if p.attack == 6 else GOLD, 1 - j / 8.0))
		weapon(hand + aim * 11, p.attack, aim)
	elif p.gun in [ReturnArt.Combat.BOOMERANG, ReturnArt.Combat.LID]:
		ReturnArt.held(self, p, pos)
	elif p.gun >= 0:
		weapon(hand + p.aim * (7 - round(p.kick * 18)), p.gun, p.aim)
		if state.pose == Poses.HEFT:
			# One paw re-grips the barrel while the other supports the stock.
			var grip = 8 if fmod(state.age, 1.6) < 0.25 else 10
			for x in [2, grip]:
				var paw = hand + Vector2(x * d, 1 + maxi(0, bob))
				stamp([".##.", "#ww#", "#cc#", ".##."], paw.x - 2, paw.y - 1, pal)
		if p.kick > 0.045 and p.gun in [0, 3, 4, 5]:
			var flash = hand + p.aim * 14
			stamp(
				["..c..", ".cwc.", "cwwwc", ".cwc.", "..c.."],
				flash.x - 2,
				flash.y - 2,
				palette(GOLD)
			)
	if debug_boxes:
		var height = 5 if p.slide > 0 else 8 if low else 11
		draw_rect(Rect2(pos - Vector2(4, height), Vector2(9, height)), Color.RED, false, -1)
	return pos + Vector2(-3 * d if p.clinging else 0, bob)


func ledge(x, y, w, accent, base = false):
	box(x, y, w, 7, INK)
	box(x + 2, y + 7, w - 4, 2, INK)
	box(x + 5, y + 9, w - 10, 1, INK)
	box(x, y, w, 1, MILK)
	box(x, y + 1, w, 1, accent)
	box(x + 1, y + 2, w - 2, 1, accent.darkened(0.5))
	box(x + 2, y + 3, w - 4, 4, Color("302950"))
	for i in range(x + 9, x + w - 9, 6):
		box(i, y + 4, 4, 2, INK)
		box(i + 1, y + 4, 2, 1, VIOLET)
	for i in [x + 1, x + w - 7]:
		box(i, y + 3, 6, 4, INK)
		box(i + 1, y + 4, 4, 1, accent)
		box(i + 1, y + 5, 2, 1, accent)
	box(x + 6, y + 8, w - 12, 1, Color(accent, 0.34))
	box(x + w * 0.5 - 4, y + 8, 8, 1, accent)
	if base:
		box(x, y + 7, w, 16, INK)


func logo():
	for layer in 3:
		for i in 8:
			var x = 74 + i * 21 + (7 if i > 3 else 0)
			var col = MINT if i < 4 else PINK
			var letter = Sprites.LOGO["FUSECATS"[i]]
			for y in 21:
				var tone = [
					INK,
					col.darkened(0.54),
					MILK if y < 9 else col.lightened(0.32) if y < 12 else col
				][layer]
				var b = 2 if layer == 0 else 0
				for k in 6:
					if letter[int(y / 3.0)][k] == "1":
						box(
							x + k * 3 + floor((20 - y) / 4.0) - b,
							29 + y + [2, 3, 0][layer] - b,
							3 + b * 2,
							1 + b * 2,
							tone
						)
	for side in 2:
		draw_set_transform(Vector2(side * 320, 0), 0, Vector2(1 - 2 * side, 1))
		for j in 3:
			box(49 + j * 5, 34 + j * 5, 21 - j * 4, 2, [PINK, MILK, MINT][j])
		draw_set_transform(Vector2.ZERO)


func accessory(pos, skin, c):
	var x = pos.x
	var y = pos.y
	match skin:
		0:
			box(x - 5, y - 2, 11, 1, MINT)
		1:
			box(x - 5, y + 4, 10, 2, PINK)
			box(x - 7, y + 6, 3, 2, PINK)
		2:
			box(x - 4, y - 3, 3, 2, PINK)
			box(x - 3, y - 3, 1, 1, MILK)
		3:
			box(x - 6, y + 3, 12, 2, GOLD)
		4:
			box(x - 3, y - 7, 7, 1, MILK)
			box(x - 4, y - 6, 9, 1, Color(MINT, 0.6))
		5:
			box(x - 6, y - 4, 12, 3, DIM)
			box(x - 2, y - 5, 4, 4, MILK)
		6:
			box(x - 6, y - 3, 12, 2, Color("81ff46"))
			box(x - 9, y - 3, 4, 1, c)
		7:
			for i in 5:
				box(x - 4 + 2 * i, y, 2, 2, PINK if (i + int(clock_time * 5)) % 2 else MINT)


func layer(id, slot, x, y, c):
	if id:
		var art = Starters if id <= 2 else Tech if id in [3,5,6] else Street
		art.draw(self,id,slot,x,y,c,clock_time)


func outfit(look,x,y,c,head_only = false):
	for j in (3 if head_only else 4):
		layer(look[j],Closet.SLOTS[j],x,y,c)


func model_cat(look, skin, c, x, y, scale):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*scale)
	if look[4]:
		layer(look[4],"tail",0,0,c)
	else:
		stamp(["#c#....","#c#....",".#cccc#","..####."],-10,-7,palette(c))
	stamp([".########.","#cccccccc#","#sswwwwss#",".########.","#cc#..#cc#"],-5,-5,palette(c))
	stamp(Sprites.HEAD,-6,-16,palette(c))
	outfit(look,0,0,c)
	if Closet.original(look):
		accessory(Vector2(0,-10),skin,c)
	draw_set_transform(Vector2.ZERO)


func cat_icon(pos, skin, c, look = Closet.EMPTY):
	stamp(Sprites.HEAD, pos.x - 6, pos.y - 6, palette(c))
	if Closet.original(look):
		accessory(pos, skin, c)
	else:
		outfit(look,pos.x,pos.y+10,c,true)
