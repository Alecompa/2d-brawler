extends RefCounted

const Store = preload("res://code/party_night/presets.gd")
const BACK = Rect2(12, 7, 42, 13)
const NO = Rect2(78, 101, 78, 16)
const YES = Rect2(164, 101, 78, 16)
const DISK = [
	".cccccccc.", "ccwwwwwwcc", "ccwwwwbwcc", "ccbbbbbbcc", "cccccccccc",
	"cccccccccc", "ccbbbbbbcc", "ccbwbbwbcc", "ccbbbbbbcc", ".cccccccc."
]


static func slot_rect(i):
	return Rect2(9, 25 + i * 38, 101, 34)


static func action_rect(i):
	return Rect2(9 + i * 102, 140, 98, 16)


static func key_rect(i):
	return Rect2(26 + i % 10 * 27, 70 + floori(i / 10.0) * 21, 25, 18)


static func button(g, r, title, active, tint):
	var color = g.GOLD if active else tint
	g.plate(r.position.x, r.position.y, r.size.x, r.size.y, color, color if active else g.NAVY)
	g.label(title, r.get_center().x, floori(r.get_center().y) - 2, g.INK if active else color, 1, true)


static func disk(g, x, y, tint, active):
	var lift = roundi(sin(g.clock_time * 5)) if active else 0
	g.box(x + 2, y + 21, 16, 1, g.INK)
	g.stamp(DISK, x, y + lift, {"c": tint, "b": g.INK, "w": g.MILK}, 2)


static func mode_name(g, d):
	return g.roster.home.PARTY[Store.MODES.find(d.mode)]


static func goal(d):
	if d.fixed and d.target == 1:
		return "1 round"
	return ("%d rounds" if d.fixed else "First to %d") % d.target


static func summary(g, d, current):
	var i = Store.MODES.find(d.mode)
	g.roster.home.art.scene(g, 167, 66, [1, 3, 4][i])
	g.label(mode_name(g, d), 261, 49, g.PINK, 1, true)
	g.label(goal(d), 261, 62, g.GOLD, 1, true)
	var gear = "Tag to pass"
	if i == 1:
		gear = "%d cards" % d.cards.size() if d.cards else "Classic only"
	elif i == 2:
		gear = "Sun %d + %d" % [d.sides.find(0) + 1, d.sides.rfind(0) + 1]
	g.label(gear, 261, 75, g.MINT, 1, true)
	var arenas = "Shuffle all arenas" if not d.arenas else "First / " + g.sim.NAMES[d.arenas[0]]
	if d.arenas.size() > 1:
		arenas += " + %d" % (d.arenas.size() - 1)
	g.label(arenas, 214, 96, g.MILK, 1, true)
	var pool = "No weapons" if i == 0 else "%s / %d weapons" % ["Expanded" if d.expanded else "Original", d.weapons.size()]
	g.label(pool, 214, 106, g.MILK, 1, true)
	g.box(125, 116, 178, 1, g.VIOLET)
	g.label("Now / " + mode_name(g, current) + " / " + goal(current), 214, 123, g.DIM, 1, true)


static func rules(g, d):
	var s = g.sim
	var t = g.roster.lineup
	var rows = [["Goal", goal(d), d.target != s.tune.Wins or d.fixed != s.party.fixed_rounds]]
	for k in Store.rules_for(d.mode):
		rows.append([k, g.ui.flag(d.rules[k]), d.rules[k] != s.party.rules[k]])
	if d.mode != Store.MODES[0]:
		rows.append(["Starting kit", "Empty" if d.starter < 0 else s.GUNS[d.starter], d.starter != s.starter])
	if d.mode == Store.MODES[2]:
		rows.append(["Friendly fire", g.ui.flag(d.friendly), d.friendly != t.friendly])
		for side in 2:
			rows.append([["Sun", "Moon"][side], "P%d + P%d" % [d.sides.find(side)+1, d.sides.rfind(side)+1], d.sides != t.sides])
	for i in rows.size():
		var y = 44 + i * 10
		g.label(rows[i][0], 127, y, g.MILK)
		g.label(rows[i][1], 247, y, g.GOLD if rows[i][2] else g.MINT)


static func details(g, p, d):
	match p.pages()[p.page]:
		"Preview":
			summary(g, d, p.current)
		"Rules":
			rules(g, d)
		"Arenas":
			if not d.arenas:
				g.label("Shuffle all arenas", 214, 74, g.MINT, 1, true)
				g.label("Choose an order in Arena", 214, 87, g.DIM, 1, true)
			for i in d.arenas.size():
				var x = 120 if i < 11 else 215
				var y = 44 + (i % 11) * 8
				var changed = i >= p.current.arenas.size() or d.arenas[i] != p.current.arenas[i]
				g.label("%02d" % (i + 1), x, y, g.GOLD if changed else g.MINT)
				g.label(g.sim.NAMES[d.arenas[i]], x + 11, y, g.MILK)
		"Weapons":
			for i in g.sim.GUNS.size():
				var x = 127 if i < 9 else 219
				var y = 44 + (i % 9) * 10
				var on = i in d.weapons
				g.label("+" if on else "-", x, y, g.MINT if on else g.PINK)
				var changed = on != g.sim.combat.available(i)
				g.label(g.sim.GUNS[i], x + 9, y, g.GOLD if changed else g.MILK if on else g.DIM)
		"Cards":
			for i in range(1, g.sim.party.MODES.size()):
				var on = i in d.cards
				var changed = on != (i in g.sim.party.pool)
				g.label(g.sim.party.MODES[i], 133, 38 + i * 13, g.GOLD if changed else g.MILK if on else g.DIM)
				var locked = i == 3 and g.sim.Combat.BLADE not in d.weapons
				g.label("No katana" if locked else g.ui.flag(on), 254, 38 + i * 13, g.MINT if on and not locked else g.DIM)


static func keyboard(g, p, pad):
	button(g, BACK, "Cancel", false, g.PINK)
	g.label("Name slot %d" % (p.slot + 1), 160, 10, g.MINT, 2, true)
	g.plate(73, 28, 174, 24, g.GOLD, g.NAVY)
	g.label(p.draft, 160, 35, g.MILK if p.typing else g.GOLD, 2, true)
	g.label(p.notice if p.notice else "Saving current / " + mode_name(g, p.current), 160, 58, g.MILK, 1, true)
	for i in 40:
		var text = p.KEYS[i] if i < 36 else ["SPACE", "-", "DEL", "SAVE"][i - 36]
		button(g, key_rect(i), text, i == p.cursor, g.MINT if i == 39 else g.PINK if i == 38 else g.MILK)
	g.prompts([["A","TYPE"],["X","DEL"],["START","SAVE"],["B","BACK"]] if pad else [["ENTER","SAVE"],["ESC","CANCEL"]], 160)


static func draw(g, p):
	var pad = g.ui.pad_active(g)
	g.box(0, 0, 320, 180, g.INK)
	if p.state == p.NAME:
		keyboard(g, p, pad)
		return
	g.label("Save a party", 160, 8, g.MINT, 2, true)
	g.label("Local slots", 12, 11, g.DIM)
	if p.page and p.slots[p.slot]:
		g.label("Gold = change", 252, 11, g.GOLD)
	else:
		g.label("B Back" if pad else "Esc Back", 267, 11, g.DIM)
	for i in Store.COUNT:
		var data = p.slots[i]
		var selected = p.slot == i
		var r = slot_rect(i)
		var y = r.position.y
		var tint = [g.PINK, g.MINT, g.GOLD][i]
		g.plate(9, y, r.size.x, r.size.y, g.GOLD if selected else g.VIOLET, g.NAVY if selected else g.INK)
		disk(g, 17, y + 6, tint if data else g.VIOLET, selected)
		g.label("Slot %d" % (i + 1), 45, y + 5, g.GOLD if selected else g.DIM)
		var label = data.name if data else "Empty" if data == null else "Unreadable"
		g.label(label, 45, y + 15, g.MILK)
		if data:
			g.label(mode_name(g, data), 45, y + 24, tint)
	var saved = p.slots[p.slot]
	g.plate(116, 24, 195, 111, g.VIOLET)
	button(g, p.PREV, "<", false, g.MINT)
	button(g, p.NEXT, ">", false, g.MINT)
	var heading = ("Saved" if saved else "Current") + " / " + p.pages()[p.page]
	g.label(heading, 214, 30, g.MINT, 1, true)
	details(g, p, saved if saved else p.current)
	for i in p.ACTIONS.size():
		button(g, action_rect(i), p.ACTIONS[i], i == p.action, g.VIOLET if i == 0 and not saved else g.MILK)
	if p.notice:
		g.label(p.notice, 160, 164, g.GOLD, 1, true)
	else:
		g.prompts([["↑↓","SLOT"],["←→","ACTION"],["LB/RB" if pad else "[ ]","DETAILS"],["A" if pad else "ENTER","OK"]], 161)
	if p.state == p.CONFIRM:
		g.box(0, 0, 320, 180, Color(g.INK, 0.84))
		g.plate(55, 50, 210, 80, g.PINK)
		g.label("Replace slot %d?" % (p.slot + 1), 160, 61, g.PINK, 2, true)
		g.label("%s  →  %s" % [saved.name if saved else "Unreadable", p.draft], 160, 82, g.MILK, 1, true)
		button(g, NO, "Cancel", not p.replace, g.MILK)
		button(g, YES, "Replace", p.replace, g.PINK)
