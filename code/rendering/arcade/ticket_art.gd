extends RefCounted

const Courier = preload("res://code/rendering/arcade/courier.gd")
const PAPER = Color("fff0bc")
const DIALOGUE_START = 0.28
const GLYPHS_PER_SECOND = 34.0


static func sky(g):
	g.box(0, 0, 320, 180, g.INK)
	for j in 17:
		g.box(0, 20 + j * 8, 320, 8, g.NAVY.lerp(Color("9e396d"), j / 19.0))
	# Freight viaduct, water towers, lit windows and passing express lights.
	for i in 23:
		var x = posmod(i*17-int(g.clock_time*5),391)-17
		var h = 32 + posmod(i*37,76)
		g.box(x,160-h,16,h,g.NAVY)
		g.box(x+3,156-h,9,4,g.NAVY)
		g.box(x+6,151-h,1,6,g.INK)
		g.box(x+6,150-h,1,1,g.PINK)
		for j in range(5,h,7):
			for k in 3:
				g.box(x+2+k*5,160-h+j,3,2,g.VIOLET if (i+j+k)%5 else Color("cca163"))
	g.box(0,149,320,11,g.INK)
	for i in 42:
		g.box(i*8,152,5,2,g.VIOLET)
	for j in 4:
		var x = posmod(int(g.clock_time*80)+j*41,520)-160
		g.plate(x,138,40,11,g.INK,Color("622b65"))
		g.box(x+1,139,38,1,g.PINK)
		for k in 6:
			g.box(x+3+k*6,142,4,3,g.GOLD if (k+j)%4 else g.VIOLET)


static func punches(g, r, x, y):
	g.label("Night" if r.hard else "Retries", x, y, g.PALETTE[4] if r.hard else g.MILK, 1, true)
	for i in r.budget():
		var col = g.GOLD if i < r.punches else g.VIOLET
		var dx = -3 if r.hard else -9 + i * 11
		g.plate(x + dx, y + 7, 7, 7, col, col if i < r.punches else g.INK)


static func time_text(ticks):
	var seconds = ticks / 120
	return "%02d:%02d.%02d" % [seconds / 60, seconds % 60, ticks % 120 * 100 / 120]


static func header(g, r, current):
	var title = {
		"saved": "Saved delivery", "discard": "Discard save?", "stale": "Old ticket",
		"boss": "Clamp the Crane", "drill_end": "Roof lab" if r.stop == "roof" else "Crane lab",
		"rematch": "Split Summit", "finale": "Postmaster",
		"report": "Scorecard", "boarding": "Same route",
		"intro": "The Last Delivery", "fork": "Upper City" if r.stamps == 5 else "Power district" if r.stamps == 3 else "Pick a route", "duel": "Midnight Express",
		"retry": "Missed connection", "pause": "Run paused", "leave": "Leave this run?",
		"missing": "Pad unplugged", "results": "Delivered!" if r.stamps == r.Delivery.LENGTH else "Out of retries"
	}
	var warning = current in ["retry", "missing", "leave", "discard", "stale"] or (current == "results" and r.stamps < r.Delivery.LENGTH)
	g.label(title[current], 160, 6, g.PINK if warning else g.GOLD, 2, true)
	# Keep utility text on a still ink band above the moving city.
	g.box(0, 20, 320, 25, g.NAVY)
	if current in ["results", "report"]:
		g.label("Rank " + r.rank_name(), 41, 28, g.GOLD, 2, true)
		g.label("%d pts" % r.score(), 149, 28, g.MINT, 2, true)
		g.label(time_text(r.ticks), 261, 28, g.MILK, 2, true)
		return
	if r.drill:
		g.label("Practice / No records", 126, 28, g.MINT, 2, true)
		punches(g, r, 289, 25)
		return
	var names = ["Yard", r.route if r.route else "Route", "Train",
		r.power if r.power else "Power", "Clamp", r.upper if r.upper else "City", "Zip", "Depot"]
	g.box(16, 27, 224, 3, g.VIOLET)
	g.box(16, 27, mini(7, r.stamps) * 32, 3, g.MINT)
	for i in names.size():
		var x = 16 + 32*i
		var done = i < r.stamps
		var c = g.MINT if done else g.GOLD if i == r.stamps else g.DIM
		g.plate(x - 6, 22, 12, 12, c, c if done else g.INK)
		if done:
			if i == r.stamps - 1 and 0.22 < r.age and r.age < 0.76 and r.page in ["fork", "duel", "boss", "boarding", "rematch", "finale"]:
				var radius = 7 + roundi(r.age * 14)
				for ray in 8:
					var v = (Vector2.RIGHT.rotated(ray * PI / 4) * radius).round()
					if absf(v.y) < 8:
						g.box(x + v.x - 1, 27 + v.y, 2, 2, g.GOLD)
			g.stamp([".....x", "....xx", "x..xx.", "xxxx..", ".xx..."], x - 3, 25, {"x": g.INK})
		else:
			g.label(str(i + 1), x, 26, c, 1, true)
		g.label(names[i], x, 37, c, 1, true)
	g.box(259, 23, 1, 19, g.VIOLET)
	punches(g, r, 289, 25)


static func branch(g, r, i, rect):
	var id = r.fork()[i]
	var data = r.stops[id]
	var x = rect.position.x
	var cx = x + 73
	var hot = r.focus == i
	var y = rect.position.y
	var color = g.GOLD if hot else g.VIOLET
	g.plate(x, y, 147, 91, g.INK, color)
	g.plate(x + 2, y + 2, 143, 87, g.INK, g.NAVY)
	g.label(g.sim.NAMES[data.arena], cx, y + 6, color if hot else g.MILK, 2, true)
	g.box(x + 6, y + 18, 135, 28, g.INK)
	var tint = {"freight":"d95748", "market":"c95798", "orbit":"424caa", "storm":"407682",
		"concert":"9a297a", "canyon":"4134a6","harbour":"54b8d2","petal":"cf646c"}
	for k in 6:
		g.box(x+7,y+19+k*4,133,4,Color("231749").lerp(Color(tint[id]),k/5.0))
	y -= 8
	if id != "orbit":
		for k in 14:
			var hx = x+8+k*9
			var h = 3+(k*7+id.length())%15
			g.box(hx,y+52-h,8,h,g.NAVY)
			g.box(hx+2,y+53-h,4,1,g.VIOLET)
			if k%4 == 1:
				g.box(hx+2,y+50-h,1,3,g.PINK)
	if id == "harbour":
		g.box(x+7,y+46,133,7,Color("295484"))
		for j in 3:
			var h = y+42+(roundi(3*sin(g.clock_time*4)) if j == 1 else 0)
			g.ledge(x+10+43*j,h,39,g.MILK)
			g.box(x+12+43*j,h+2,34,2,g.MINT)
		g.stamp(["w.....w","ww...ww","w.w.w.w","w..w..w"],cx-3,y+42,{"w":g.NAVY})
		g.stamp(["....gg...", "...ggg...", ".bbbbbbb.", "wwwwwwwww", ".rrrrrrr."],cx-9,y+29,
			{"g":g.GOLD,"b":g.NAVY,"w":g.MILK,"r":g.PINK},2)
	elif id == "petal":
		for dx in [-34,34]:
			g.box(cx+dx-3,y+30,6,22,g.INK)
			g.box(cx+dx-1,y+30,2,22,Color("e95442"))
		g.ledge(cx-47,y+30,94,Color("ff745c"))
		g.box(cx-40,y+37,80,2,g.GOLD)
		g.plate(cx-5,y+37,11,11,g.GOLD,g.PINK)
		for k in 17:
			g.box(x+11+posmod(k*23+int(g.clock_time*7),124),y+28+posmod(k*13+int(g.clock_time*9),21),3,2,PAPER)
	elif id == "orbit":
		for j in 35:
			g.box(x + 9 + j * 23 % 127, y + 28 + j * 13 % 22, 1, 1, g.MILK)
		for j in 15:
			var radius = roundi(sqrt(49 - (j-7)*(j-7)))
			g.box(cx - radius, y + 32 + j, 2*radius+1, 1, g.PALETTE[4])
		for j in 32:
			g.box(cx - 16 + j, y + 43 - j / 4, 1, 2, g.GOLD)
		for j in [13, 96]:
			g.ledge(x+j, y+49, 37, g.MINT)
	elif id == "storm":
		g.ledge(x + 11, y + 49, 125, g.PINK)
		for dx in [-35, 0, 35]:
			for j in 20:
				var k = (j / 5 + int(g.clock_time * 5)) % 3
				g.box(cx + dx + k*3 - j % 5, y + 29 + j, 4, 1, g.MINT)
				g.box(cx + dx + k*3 - j % 5, y + 29 + j, 2, 1, g.MILK)
	elif id == "canyon":
		for dx in [-35, 35]:
			var h = y + 43 + roundi(sin(g.clock_time*3)*dx/7)
			for k in [-12, 12]:
				g.box(cx+dx+k, y+28, 2, 25, g.NAVY)
			g.ledge(cx+dx-18, h, 36, g.MINT)
		g.stamp(["..g..",".ggg.","ggggg","..g..","..g.."], cx-2, y+33, {"g":g.GOLD})
	elif id == "concert":
		for j in 17:
			var h = roundi(4 + abs(sin(g.clock_time*4+j*0.68))*17)
			g.box(x+15+j*7, y+52-h, 5, h, g.PINK if j%2 else g.GOLD)
		for j in [-30, 30]:
			g.plate(cx+j-9, y+30, 19, 23, g.INK, g.VIOLET)
			g.plate(cx+j-6, y+36, 13, 14, g.PINK, g.INK)
			g.box(cx+j-2, y+41, 5, 5, g.GOLD)
	elif id == "freight":
		for k in 3:
			var start = x + 8 + k * 44
			g.box(start, y + 27, 3, 25, g.NAVY)
			g.box(start, y + 28, 41, 2, g.NAVY)
			for j in 5:
				g.box(start + 8*j, y + 28, 4, 2, g.GOLD)
		g.ledge(x + 9, y + 50, 127, g.GOLD)
		g.roster.home.art.cat(g, cx - 36, y + 50, g.PALETTE[2])
		g.roster.home.art.cat(g, cx + 36, y + 50, g.PALETTE[0], -1)
		g.weapon(Vector2(cx, y + 40 + roundi(sin(g.clock_time * 4) * 2)), g.Sim.Combat.BOX)
	else:
		for j in 3:
			var h = y + 38 + (roundi(6 * abs(sin(g.clock_time * 3))) if j == 1 else 11)
			var left = x + 13 + 41*j
			g.ledge(left, h, 37, g.MINT)
			for k in 6:
				g.box(left + k*6, h, 6, 4, g.PINK if k % 2 else PAPER)
			g.box(left + 3, h + 4, 2, y + 54 - h - 4, g.NAVY)
		g.roster.home.art.cat(g, cx + 39, y + 49, g.MINT, -1)
		g.stamp(["g..g..g", ".g..g..", "..g..g."], cx - 3, y + 49, {"g": g.GOLD})
	if id in ["canyon","storm","orbit","concert"]:
		var fx = cx-39 if id in ["orbit","canyon"] else cx-14
		var fy = y+49
		if id == "canyon":
			fy = y+43+roundi(sin(g.clock_time*3)*(-35)/7)
		g.stamp(g.Sprites.HEAD,fx-6,fy-11,g.palette(g.PALETTE[0]))
		g.box(fx-4,fy-2,9,2,g.INK)
	g.box(x + 5, y + 54, 137, 7, g.NAVY)
	g.label(data.hazard, cx, y + 56, g.MILK, 2, true)
	var hints = {"freight":"Crate race", "market":"Falling stalls", "orbit":"Float the gap", "storm":"Time the arc",
		"concert":"Watch the beat", "canyon":"Ride across", "harbour":"Leap the gap", "petal":"Break the seal"}
	g.label(hints[id], cx, y + 68, g.MILK, 2, true)
	g.plate(x + 6, y + 80, 135, 16, color, g.GOLD if hot else g.INK)
	g.weapon(Vector2(x + 22, y + 88), data.reward)
	g.label(("Kit " if r.stamps >= 3 else "Duel / ") + g.sim.GUNS[data.reward], cx + 9, y + 83, g.INK if hot else g.MINT, 2, true)
	if hot:
		g.stamp(["x....", "xxx..", "xxxxx", "xxx..", "x...."], x + 8, y + 16, {"x": g.GOLD})


static func speech(r):
	match r.page:
		"intro":
			if r.hard:
				return ["One retry. I get the", "kit you leave behind."]
			if r.route:
				return ["Back for another lap?", "I know a shortcut."]
			return ["I took your delivery!", "Catch me on the roof!"]
		"duel":
			if r.route == "freight":
				return ["Nice bat, slugger.", "Can you hit a fastball?"]
			return ["A bow? From the market?", "I only went for snacks."]
		"rematch":
			return ["The depot took our box!", "Win and I'll help you."]
		"boss":
			return ["No ticket. No freight.", "No exceptions."]
		"finale":
			return ["Sunrise? That's marked", "return to sender."]
		"ending":
			return ["You kept the sunrise", "in a cardboard box?"]
		"results":
			if r.unlocked_now:
				return ["Night Shift unlocked!", "Courier outfit earned."]
			if r.hard:
				return ["Daybreak. Your shift", "ends right on time."]
			return ["Next time we split", "the delivery fee."]
	return []


# The words appear on a fixed baseline. Navigation and instructions never wait.
static func glyph_count(age):
	return maxi(0, floori((age - DIALOGUE_START) * GLYPHS_PER_SECOND))


# One click per pair of letters. Ignore spaces, the line break and hidden text.
static func type_tick(r, before):
	if r.settings.instant or r.confirming or r.page not in ["intro", "duel", "rematch", "boss", "finale", "ending", "results"]:
		return false
	if r.page == "results" and r.stamps != r.Delivery.LENGTH:
		return false
	var delay = 1.14 if r.page == "ending" else 0.0
	var count = glyph_count(r.age-delay)
	if count == glyph_count(before-delay) or count % 2 == 0:
		return false
	var text = "    ".join(speech(r))
	return count <= text.length() and text[count - 1] != " "


static func revealed(r, lines):
	var count = 100 if r.settings.instant else glyph_count(r.age)
	return [lines[0].left(count), lines[1].left(maxi(0, count - lines[0].length() - 4))]


static func dialogue(g, r):
	var lines = speech(r)
	var shown = revealed(r, lines)
	var talking = shown != lines
	g.plate(9, 49, 66, 56, g.VIOLET, g.NAVY)
	for i in 8:
		g.box(12, 52 + 6*i, 60, 5, g.NAVY.lerp(g.VIOLET, 0.10*i))
	var bob = int(talking and int(r.age * 10) % 2 == 1)
	if r.page == "results" and r.unlocked_now:
		g.model_cat(g.collection.looks[0],g.sim.party.skins[0],g.COLORS[0],42,101,2)
		Courier.uniform(g,Vector2(42,101),1,2)
	else:
		Courier.portrait(g, 52, 101 - bob, 2, 1)
	g.plate(83, 49, 228, 56, g.PINK, g.INK)
	g.stamp(["......pp", "....ppii", "..ppiiii", "ppiiiiii", "..ppiiii", "....ppii", "......pp"],
		77, 73, {"p": g.PINK, "i": g.INK})
	g.label("New kit" if r.page == "results" and r.unlocked_now else "Zip", 94, 55, g.PINK, 2)
	if r.page == "results":
		var caption = "New best!" if r.ledger.new_best else "Delivered"
		g.label(caption, 253, 55, g.GOLD, 2, true)
	for i in 2:
		g.label(shown[i], 94, 71 + 14*i, g.MILK, 2)
	if talking:
		var j = int(not shown[1].is_empty())
		g.box(94 + 8*shown[j].length(), 79 + 14*j, 5, 2, g.GOLD)


static func strip(g, text):
	g.plate(10, 109, 300, 20, PAPER, PAPER)
	for side in [18, 301]:
		for i in 4:
			g.box(side, 111 + 5*i, 1, 2, g.VIOLET)
	g.label(text, 160, 114, g.INK, 2, true)


static func report(g, r):
	var name = g.sim.NAMES[r.stops[r.route].arena] if r.route else "Switchyard"
	if r.power:
		name = r.route + "/" + r.power + ("/" + r.upper if r.upper else "")
	var best = r.ledger.best.get(r.record_key())
	g.plate(10, 48, 300, 82, g.VIOLET, g.INK)
	g.label("%s / No.%04X" % [name, r.run_seed], 160, 53, g.GOLD, 2, true)
	var scores = r.breakdown()
	for i in 3:
		var y = 69 + i * 12
		g.label(["Stops", "First try", "Retries"][i], 18, y - 2, g.MILK, 2)
		g.label("%4d" % scores[i], 100, y - 2, g.MINT, 2)
		g.label(["C / 2 stops retried" if r.rank_name() == "C" else "B / 1 stop retried",
			"A / No retries", "S / Flawless 2-0"][i],148,y-2,
			g.GOLD if r.rank_name() in [["B","C"],["A"],["S"]][i] else g.MILK,2)
	g.box(142, 66, 1, 36, g.VIOLET)
	g.box(17, 104, 286, 1, g.VIOLET)
	var note = "No route record yet"
	if best:
		note = "Best %d / %s / %s" % [best.score, time_text(best.ticks), best.rank]
	g.label(note, 160, 111, g.MINT, 2, true)


static func stub(g, r, current):
	if current == "report":
		report(g, r)
		return
	var data = r.stops[r.stop]
	var won = r.stamps == r.Delivery.LENGTH
	var stats = current == "results"
	if current in ["finale", "boss"]:
		var roof = current == "finale"
		var lines = revealed(r, speech(r))
		g.plate(8,49,102,56,g.GOLD,g.NAVY)
		if roof:
			preload("res://code/rendering/arcade/rooftop.gd").face(g,59,80,true,false)
		else:
			preload("res://code/rendering/arcade/crane.gd").magnet(g,59,76,false,true,false)
		g.plate(114,49,198,56,g.GOLD,g.INK)
		g.label("Postmaster" if roof else "Clamp",122,55,g.GOLD,2)
		for j in 2:
			g.label(lines[j],122,71+14*j,g.MILK,2)
		strip(g, "Free the sunrise / 3 seals" if roof else "%s / Break both locks" % g.sim.GUNS[r.stops[r.power].reward])
		return
	if current in ["intro", "duel", "rematch"] or (stats and won):
		dialogue(g, r)
	else:
		var heading = data.goal
		var body = data.tip
		match current:
			"drill_end":
				heading = "Clamp down!" if not r.outcome else "Out of retries"
				body = "Both latches broken" if not r.outcome else g.sim.cause
				if r.stop == "roof" and not r.outcome:
					heading = "The sun is up!"
					body = "Sunrise delivered"
			"saved":
				heading = ["Choose your route", "Face Zip", "Power district", "Face Clamp",
					"Upper City", "Zip rematch", "Postmaster"][r.stamps - 1]
				if r.next_ticket() == "boarding":
					heading = "Board " + g.sim.NAMES[r.stops[r.branch()].arena]
				body = "%d pts / %s" % [r.score(), time_text(r.ticks)]
			"boarding":
				heading = g.sim.NAMES[r.stops[r.branch()].arena]
				body = r.stops[r.branch()].hazard
			"discard":
				heading = "Start over?"
				body = "Saved progress will be lost"
			"stale":
				heading = "Cannot read this ticket"
				body = "Original file kept"
			"retry", "results":
				heading = g.sim.cause
			"missing":
				heading = "Reconnect your pad"
				body = "New pad? Press Start" if r.can_select_device() else "Or leave with the keyboard"
			"leave":
				heading = "Your ticket will expire"
				body = "This run cannot be resumed."
		var positive = current in ["pause", "saved", "boarding"]
		g.plate(10, 49, 300, 55, g.MINT if positive else g.PINK, g.INK)
		var paid = current == "pause" and r.punches and g.mode in ["ready", "play"]
		g.label(heading, 160, 55 if paid else 60, g.MILK, 2, true)
		g.label(body, 160, 71 if paid else 82, g.GOLD, 2, true)
	match current:
		"intro":
			if r.ledger.unlocked():
				return
			var layout = 2 if r.human >= 0 else r.human + 2
			var note = "Grab %s / Fire %s / Jump %s" % [
				g.bindings.title(layout, 5), g.bindings.title(layout, 6), g.bindings.title(layout, 4)
			]
			note = note.replace("SEMICOLON", ";").replace("APOSTROPHE", "'")
			if r.route:
				note = "Replay / " + g.sim.NAMES[r.stops[r.route].arena]
			strip(g, note if note.length() <= 34 else "Switchyard / Beat the guard")
		"saved":
			strip(g, "Guest / This session only" if r.profile < 0 else ("Hard / No.%04X / Stop %d of 8" if r.hard else "No.%04X / Stop %d of 8") % [r.run_seed, r.stamps + 1])
		"discard":
			strip(g, "No.%04X / %d pts" % [r.run_seed, r.score()])
		"boarding":
			strip(g, ("Boss / " if r.stamps == 3 else "Duel / ") + g.sim.GUNS[r.stops[r.branch()].reward])
		"rematch":
			strip(g, "Start with %s / One round" % g.sim.GUNS[r.stops[r.upper].reward])
		"duel":
			var gun = g.sim.GUNS[r.stops[r.route].reward]
			strip(g, "Start with %s / First to 2" % gun)
		"retry":
			strip(g, "Restart this stop / 1 retry")
		"pause":
			if r.punches and g.mode in ["ready", "play"]:
				g.label("Restart uses 1 retry", 160, 87, g.MINT, 2, true)
			else:
				strip(g, "No retries left" if not r.punches else "Round over")


static func wipe(g, t):
	# A pair of striped carriage doors opening in eight-pixel steps.
	if t >= 0.28:
		return
	var w = 8 * roundi(20 * pow(1 - t / 0.28, 2))
	if w == 0:
		return
	for side in 2:
		var x = 320 - w if side else 0
		var edge = x if side else x + w - 5
		g.box(x, 0, w, 180, g.NAVY)
		for k in range(0, w-10, 12):
			g.box(x+k+3,0,2,180,Color("221c46"))
			for py in [33,145]:
				g.box(x+k+3,py,2,2,g.VIOLET)
		g.box(edge, 0, 5, 180, g.INK)
		for j in 16:
			g.box(edge + 1, j * 12, 3, 6, g.GOLD)
