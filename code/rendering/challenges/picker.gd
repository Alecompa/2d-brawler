extends RefCounted

const LOCK = ["..xxx..",".x...x.",".x...x.","xxxxxxx","xxx.xxx","xxx.xxx","xxxxxxx"]


static func cell(stage, row):
	return Rect2(68 + stage * 26, 23 + row * 15, 25, 14)


static func row_label(row):
	return Rect2(40, 23 + row * 15, 26, 14)


static func medals(g, s, id):
	var counts = [0, 0, 0]
	for row in s.LEVELS.size():
		var active = row + 1 == s.level
		var label = row_label(row)
		g.plate(label.position.x, label.position.y, 26, 14, g.MINT if active else g.VIOLET)
		g.label("LV " + str(row + 1), 53, label.position.y + 5, g.MINT if active else g.DIM, 1, true)
		for stage in s.Routes.ROOMS.size():
			var selected = active and stage == s.room_index
			var at = cell(stage, row).position
			var rank = s.medal_rank(id, stage, row + 1)
			var open = s.unlocked(id, stage, row + 1)
			var c = g.MINT if selected else g.VIOLET
			g.plate(at.x, at.y, 25, 14, c, g.MINT if selected else g.NAVY)
			g.label(str(stage + 1), at.x + 5, at.y + 5, g.INK if selected else g.MILK if open else g.DIM)
			if rank >= 0:
				s.art.medal(g, at.x + 16, at.y + 5, s.art.METALS[rank])
				counts[rank] += 1
			elif not open:
				g.stamp(LOCK, at.x + 13, at.y + 3, {"x":g.INK if selected else g.DIM})
			elif s.store_for(stage, row + 1).best(id):
				g.stamp(s.art.CHECK, at.x + 13, at.y + 4, {"x":g.INK if selected else g.MINT})
			else:
				g.box(at.x + 14, at.y + 7, 5, 1, g.INK if selected else g.VIOLET)
	for i in 3:
		s.art.medal(g, 14 + i * 26, 9, s.art.METALS[i])
		g.label(str(counts[i]), 21 + i * 26, 8, s.art.METALS[i])


static func draw(g, s):
	var id = s.card_profile(g)
	var open = s.unlocked(id, s.room_index, s.level)
	var best = s.records.best(id)
	var home = g.roster.home
	var room = s.room
	g.box(0, 0, 320, 180, Color(g.INK, 0.84))
	g.label("CHALLENGES", 160, 6, g.GOLD, 2, true)
	g.label("%d / %d" % [s.room_index + 1, s.Routes.ROOMS.size()], 220, 9, g.MINT)
	medals(g, s, id)
	home.art.button(g, s.PREV, "<", false, g.MINT, 2)
	home.art.button(g, s.NEXT, ">", false, g.MINT, 2)
	g.plate(24, 55, 272, 79, g.VIOLET)
	s.art.thumbnail(g, 34, 62)
	g.label(room.TITLE, 216, 61, g.MILK, 2 if room.TITLE.length() <= 18 else 1, true)
	for i in 3:
		var y = 76 + i * 10
		var c = s.art.METALS[i]
		s.art.medal(g, 165, y + 1, c)
		g.label(room.MEDALS[i], 176, y, c)
		g.label(s.Attempt.time_text(room.TARGETS[i]), 243, y, g.MILK)
	g.box(158, 105, 117, 1, g.VIOLET)
	if open:
		g.label(s.records.label_for(id), 160, 110, g.MINT)
		g.label(s.Attempt.time_text(best, room) if best else "--.--", 243, 110, g.MINT)
	else:
		g.stamp(LOCK, 162, 109, {"x":g.GOLD})
		g.label("Gold on Level %d to open" % (s.level - 1), 175, 110, g.GOLD)
	g.label(room.OBJECTIVE, 160, 123, g.MILK, 1, true)
	var buttons = s.card_buttons(g)
	var actions = ["Play" if open else "Go to LV %d" % (s.level - 1), "Ghost off" if s.hidden.get(id, false) else "Ghost on"]
	var focus = mini(home.cursor_index, buttons.size() - 1)
	for i in buttons.size():
		home.art.button(g, buttons[i], actions[i], focus == i, g.VIOLET, 1 if i else 2)
	var pad = g.ui.pad_active(g)
	var prompts = [["LB/RB" if pad else "↑/↓", "Stage"], ["Y" if pad else "Tab", "Level"]]
	if buttons.size() > 1:
		prompts.append(["←/→", "Select"])
	prompts.append(["A" if pad else "Enter", "Ghost" if focus else "Play" if open else "Go"])
	prompts.append(["B" if pad else "Esc", "Back"])
	home.art.foot(g, prompts)
