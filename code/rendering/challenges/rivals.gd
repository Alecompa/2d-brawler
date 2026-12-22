extends RefCounted

const Rivals = preload("res://code/gameplay/challenges/rivals.gd")
const KEY = [
	".xxxx.......",
	"xx..xx......",
	"x....xxxxxxx",
	"x....xxxxxxx",
	"xx..xx..x.xx",
	".xxxx......."
]
const BOLT = ["....xx.", "...xx..", "..xx...", ".xxxxxx", "...xx..", "..xx...", ".xx...."]
const PAW = ["..x.x..", "x.....x", "...x...", "..xxx..", ".xxxxx.", ".xx.xx."]
const TICK = ["......xx", ".....xx.", "x...xx..", ".x.xx...", "..xx...."]


func badge(g, x, y, text, tint):
	var half = text.length() * 2 + 4
	g.plate(x - half, y, half * 2 + 1, 11, tint)
	g.label(text, x, y + 3, tint, 1, true)


func key(g, x, y, tint):
	g.plate(x - 9, y - 2, 18, 10, tint)
	g.stamp(KEY, x - 6, y, {"x":tint})


func thumbnail(g, x, y, room):
	var heist = room in [Rivals.Burglar, Rivals.ALTS[0], Rivals.FINALS[0]]
	var sky = Color("de5c79") if heist else Color("246679")
	if room in Rivals.FINALS:
		sky = Color("ef9747") if heist else Color("3552cd")
	g.draw_set_transform(Vector2(x, y))
	g.box(-1, -1, 106, 56, g.VIOLET)
	for i in 18:
		g.box(0, i * 3, 104, 3, g.NAVY.lerp(sky, (i + 1) / 18.0))
	for i in 13:
		var h = 6 + posmod(i * 19, 21)
		g.box(i * 8, 54 - h, 8, h, Color("252146"))
		for j in range(0, h - 4, 6):
			g.box(8 * i + 2, 56 - h + j, 4, 2, g.VIOLET)
	for f in room.DECKS:
		var px = roundi(f[0] * 0.325)
		var py = roundi(f[1] * 0.325)
		var width = roundi(f[2] * 0.325) - px
		g.box(px, py, width, 5, g.INK)
		g.box(px, py, width, 1, g.GOLD if heist else g.MINT)
		for j in range(px + 1, px + width - 2, 4):
			g.box(j, py + 1, 2, 2, g.PINK if heist else Color("338199"))
	for patrol in room.PATROLS:
		var px = roundi((patrol[0] + patrol[1]) * 0.1625)
		var py = roundi(patrol[2] * 0.325)
		if heist:
			key(g, px, py - 10, g.GOLD)
		else:
			var c = g.MINT if room.SHIELDS else g.PINK
			g.plate(px - 6, py - 13, 13, 12, c)
			g.stamp(BOLT, px - 3, py - 11, {"x":c})
	if heist:
		g.plate(5, 6, 12, 14, g.MINT)
		g.stamp(PAW, 7, 10, {"x":g.MINT})
	if room == Rivals.FINALS[0]:
		g.plate(91, 33, 11, 11, g.GOLD)
		g.label("B", 96, 36, g.GOLD, 1, true)
	elif room == Rivals.FINALS[1]:
		g.plate(42, 7, 24, 13, g.GOLD)
		g.label("2X", 54, 11, g.GOLD, 1, true)
	g.cat_icon(Vector2(9, 39), 0, g.PINK)
	g.draw_set_transform(Vector2.ZERO)


func door(g, pos, open, vault, name_tag = ""):
	var x = pos.x
	var y = pos.y
	var c = g.MINT if open else g.DIM
	g.plate(x - 14, y - 27, 29, 27, c, g.NAVY)
	g.plate(x - 11, y - 24, 23, 24, g.VIOLET)
	if vault:
		g.plate(x - 7, y - 19, 15, 15, c, g.NAVY)
		g.box(x - 5, y - 12, 11, 1, c)
		g.box(x, y - 17, 1, 11, c)
		g.box(x - 1, y - 13, 3, 3, g.GOLD)
		for side in [-10, 9]:
			g.box(x + side, y - 15, 2, 7, c)
	else:
		g.stamp(PAW, x - 3, y - 15, {"x":c})
		if not open:
			for i in 4:
				g.box(x - 8 + i * 5, y - 23, 2, 22, g.VIOLET)
		else:
			g.box(x - 11, y - 1, 23, 2, c)
	var caption = "SAFE" if vault else "EXIT"
	badge(g, x, y - 41, caption + name_tag, c)


func market(g, run):
	var s = g.game.sim
	# Borrow the stalls and lanterns, keeping the smaller awning stage.
	for i in run.room.DECKS.size():
		var f = run.room.DECKS[i]
		if f[1] <= 110 and f[2] - f[0] >= 55:
			g.districts.market(g, f[0], f[1] + 5, f[2] - f[0], g.clock_time, i)
	if run.room == Rivals.FINALS[0]:
		if run.passed <= 3:
			door(g, run.room.VAULT, run.passed == 3, true, " A")
		elif run.passed == 4:
			door(g, run.room.SECOND, true, true, " B")
		else:
			door(g, run.room.EXIT, true, false)
	else:
		var extra = run.room == Rivals.ALTS[0]
		if extra:
			door(g, run.room.VAULT, run.passed == 3, true)
		if not extra or run.passed >= 3:
			door(g, run.room.EXIT, run.passed == run.room.SPLITS.size() - 1, false)
	for i in range(1, 4):
		var q = s.players[i]
		var pos = g.game.screen_pos(q)
		if run.rivals.stolen & (1 << i):
			g.stamp(TICK, pos.x - 4, pos.y - 22, {"x":g.MINT})
			continue
		var p = s.players[0]
		var can_take = p.guard <= 0 and p.pos.distance_to(q.pos) <= s.combat.values["Steal reach"]
		if can_take:
			badge(g, pos.x, pos.y - 30, "GRAB", g.MINT)
		else:
			key(g, pos.x, pos.y - 27 + roundi(sin(i + run.ticks * 0.05)), g.GOLD)


func voltage(g, run):
	var s = g.game.sim
	var room = run.room
	var left = room.LIMIT - run.ticks
	var elapsed = run.ticks - run.rivals.wave_start
	if room == Rivals.FINALS[1]:
		var second = run.rivals.wave_start > 0
		var c = g.GOLD if second else g.MINT
		badge(g, 160, 26, "WAVE 2" if second else "WAVE 1", c)
		for j in 3:
			var lit = run.passed >= (4 if second else 1) + j
			g.box(150 + j * 7, 39, 5, 2, c if lit else g.VIOLET)
	for i in 9:
		var c = g.GOLD if i < 3 else g.MINT
		g.box(3 + 35 * i, 17, 33, 2, g.VIOLET)
		g.box(3 + 35 * i, 17, clampi(roundi((left - room.HZ * i) * 33.0 / room.HZ), 0, 33), 2, c)
	for i in 3:
		var q = s.players[i + 1]
		var pos = g.game.screen_pos(q)
		if not q.alive:
			g.stamp(TICK, pos.x - 4, pos.y - 8, {"x":g.MINT})
			continue
		var wait = Rivals.until_shot(room, i, elapsed)
		var shield = Rivals.shielded(room, i, elapsed)
		var c = g.PINK if wait <= Rivals.WARN else g.MINT if shield else g.GOLD
		if wait <= Rivals.WARN:
			for j in range(15, 320, 8):
				g.box(pos.x + q.face * j, pos.y - 6, 4, 1, Color(c, 0.8))
			g.plate(pos.x - 12, pos.y - 29, 25, 10, c)
			g.label("!", pos.x, pos.y - 26, g.MILK, 1, true)
			g.box(pos.x - 10, pos.y - 21, roundi(wait * 21.0 / Rivals.WARN), 1, g.GOLD)
		elif shield:
			badge(g, pos.x, pos.y - 30, "GUARD", c)
		elif room.SHIELDS:
			badge(g, pos.x, pos.y - 30, "OPEN", c)
		else:
			g.plate(pos.x - 6, pos.y - 30, 13, 12, c)
			g.stamp(BOLT, pos.x - 3, pos.y - 28, {"x":c})
		if shield:
			for j in range(-10, 11):
				g.box(pos.x + q.face * (12 - floori(j * j / 26.0)), pos.y - 7 + j, 2, 1, g.MINT)


func goal(run):
	if run.kind == Rivals.Nine:
		return "KO %d/%d  AMMO %d" % [run.passed, run.room.SPLITS.size(), run.rivals.ammo]
	if run.passed < 3:
		return "KEYS %d / 3" % run.passed
	if run.room == Rivals.FINALS[0]:
		return "← SAFE A" if run.passed == 3 else "SAFE B →" if run.passed == 4 else "← EXIT"
	if run.room == Rivals.ALTS[0]:
		return "← SAFE" if run.passed == 3 else "EXIT →"
	return "← EXIT"


func paint(g, run):
	if run.kind == Rivals.Burglar:
		market(g, run)
	else:
		voltage(g, run)
