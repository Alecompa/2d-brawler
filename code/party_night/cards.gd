extends RefCounted

const TITLES = ["", "Moon Cats", "Infinite", "Sword Night", "One Shot", "Hyperdrive", "Random Kit"]
const HELP = ["", "Half gravity", "Unlimited ammo", "Katanas only", "One bullet each",
	"30% faster", "Random weapons"]
const MOON = [
	".....aaaaa...", "...aawwwa....", "..awwwwa.....", ".awwwwa......",
	".awwaaa......", "awwaaaa......", "awwaaaa......", "awwaaaaa....a",
	".awwaaaa...aa", ".aaaaaaaaaaa.", "..aaaaaaaaa..", "...aaaaaaa...", ".....aaa....."
]
const ROUND = [
	"....ww...", "...waaa..", "..waaaa..", "..waaaa..", "..waaaa..", "..#####..",
	"..wgggg..", "..wgggg..", "..wgggg..", "..wgggg..", "..#####..", ".wwggggg."
]
const SPEED = ["aaa.....", ".aaa....", "..aaa...", "...aaa..", "....aaa.", ".....aaa",
	"....aaa.", "...aaa..", "..aaa...", ".aaa....", "aaa....."]
const BLADE = ["..........ww", ".........waw", "........waw.", ".......waw..", "......waw...",
	".....waw....", "..g.waw.....", "..ggaw......", "...gg.......", "..a.gg......",
	".a...g......", "g..........."]
const AMMO = ["..aaa.....aaa..", ".awwaa...awwaa.", "aa..aaa.aa...aa", "aa...aaaaa...aa",
	"aa....aaa....aa", "aa...aaaaa...aa", "aa..aa.aaa...aa", ".aaaa...aaaaaa.", "..aaa.....aaa.."]
const KIT = ["..ggggggggg..", ".gwwwwwwwwwg.", "gaaaaaaaaaaag", "gaaa####aaaag",
	"gaa##aa##aaag", "gaaaaa##aaaag", "gaaaa##aaaaag", "gaaaaaaaaaaag", "gaaaa##aaaaag",
	"gaaaaaaaaaaag", ".ggggggggggg."]
var command = 0
var heard = -1
var locked = false


func device(g):
	var seat = g.sim.pick.picker
	if g.net.role == "client":
		return g.net.pad if seat == g.net.own else null
	var id = g.devices[seat]
	return id if id >= -2 else null


func focus(h):
	return (command & ~h.CONFIRM) - 1 if command else h.cursor


func rect(h, slot):
	var x = 160 + (slot * 2 - h.cards.size() + 1) * 49
	var y = 57 if slot == focus(h) else 62
	var age = h.LIMIT - h.ticks - 4 * slot
	if not h.chosen:
		y += roundi(18 * pow(1.0 - clampf(age / 18.0, 0, 1), 3))
	elif slot == focus(h):
		y -= roundi(4 * sin(PI * h.reveal / h.REVEAL))
	return Rect2(x - 45, y, 90, 75)


func handle(g, e):
	var h = g.sim.pick
	var id = device(g)
	if id == null or h.chosen or command & h.CONFIRM:
		return false
	var slot = focus(h)
	var confirm = false
	if e is InputEventMouse:
		if e is InputEventMouseButton and (not e.pressed or e.button_index != MOUSE_BUTTON_LEFT):
			return false
		var point = g.source_point(e.position)
		for i in h.cards.size():
			if rect(h, i).has_point(point):
				command = i + 1
				if e is InputEventMouseButton:
					command |= h.CONFIRM
				return true
		return false
	var dir = 0
	if e is InputEventKey and id < 0 and e.pressed and not e.echo:
		var keys = g.bindings.maps[id + 2]
		var code = e.physical_keycode if e.physical_keycode else e.keycode
		if code == keys[0]:
			dir = -1
		elif code == keys[1]:
			dir = 1
		elif code in [keys[4], KEY_ENTER, KEY_KP_ENTER]:
			confirm = true
	elif id >= 0 and e.device == id and (e is InputEventJoypadButton or e is InputEventJoypadMotion):
		if e is InputEventJoypadMotion and e.axis != JOY_AXIS_LEFT_X:
			return false
		match g.ui.nav(e):
			JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER:
				dir = -1
			JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER:
				dir = 1
			JOY_BUTTON_A:
				confirm = true
	if not dir and not confirm:
		return false
	command = posmod(slot + dir, h.cards.size()) + 1
	if confirm:
		command |= h.CONFIRM
	return true


# Observe the replicated state once. Duplicated snapshots never double the chord.
func update(g):
	var h = g.sim.pick
	if heard < 0:
		g.play("card_deal")
	elif heard != focus(h) and not h.chosen:
		g.play("ui_move")
	heard = focus(h)
	if h.chosen and not locked:
		g.play("card_lock")
		locked = true


static func tint(g, card):
	return [g.MILK, g.PALETTE[4], g.MINT, g.PINK, g.GOLD, g.PALETTE[1], g.PALETTE[5]][card]


static func icon(g, card, x, y, t):
	var color = tint(g, card)
	var ink = {"a":color, "g":g.GOLD, "w":g.MILK, "#":g.INK}
	var bob = roundi(1.5 * sin(t * 5 + card))
	for i in 8:
		var u = posmod(i * 19 - int(t * (36 if card == 5 else 5)), 70)
		g.box(x + u - 35, y - 14 + (i * 13) % 29, 4 if card == 5 else 1, 1, color)
	match card:
		1:
			g.stamp(MOON, x - 18, y - 13 + bob, ink, 2)
			g.stamp(["..w..", "..a..", "wawaw", "..a..", "..w.."], x + 7, y - 11 - bob, ink, 2)
		2:
			g.stamp(AMMO, x - 15, y - 9 + bob, ink, 2)
		3:
			g.stamp(BLADE, x - 12, y - 12 + bob, ink, 2)
		4:
			ink.a = g.PALETTE[5]
			g.stamp(ROUND, x - 10, y - 12 + bob, ink, 2)
			for side in [-1, 1]:
				g.box(x + side * 16 - 2, y + bob, 5, 2, g.GOLD)
		5:
			for i in 3:
				ink.a = g.MILK if int(t * 8) % 3 == i else color
				g.stamp(SPEED, x - 22 + 14 * i + bob, y - 11, ink, 2)
		6:
			g.stamp(KIT, x - 13, y - 11 + bob, ink, 2)


func draw_card(g, h, i):
	var card = h.cards[i]
	var c = tint(g, card)
	var hot = focus(h) == i
	var edge = g.GOLD if hot else g.VIOLET
	var r = rect(h, i)
	var x = int(r.position.x)
	var y = int(r.position.y)
	g.plate(x, y + 3, 90, 75, g.INK)
	g.plate(x, y, 90, 75, edge, g.GOLD if hot else g.NAVY)
	g.plate(x + 3, y + 3, 84, 36, g.INK, g.INK)
	for j in 6:
		g.box(x + 5, y + 6 + j * 5, 80, 5, g.INK.lerp(c, j * 0.035))
	icon(g, card, x + 45, y + 21, g.clock_time)
	g.label(TITLES[card], x + 45, y + 44, g.INK if hot else c, 2, true)
	g.label(HELP[card], x + 45, y + 62, g.NAVY if hot else g.MILK, 1, true)
	if hot:
		g.stamp(["ggggggggg",".ggggggg.","..ggggg..","...ggg...","....g...."],
			x + 41, y - 7, {"g":g.GOLD})
	elif h.chosen:
		g.box(x, y, 90, 75, Color(g.INK, 0.7))


func draw(g):
	var h = g.sim.pick
	var i = h.picker
	var c = g.COLORS[i]
	var who = ("B" if g.devices[i] == g.BOT else "P") + str(i + 1)
	g.box(0, 17, 320, 163, Color(g.INK, 0.87))
	g.cat_icon(Vector2(81, 33), g.sim.party.skins[i], c, g.collection.looks[i])
	g.label(who + (" LOCKED IN!" if h.chosen else " PICKS!"), 98, 26, c, 2)
	g.label("NEXT ROUND ONLY", 98, 40, g.MILK)
	var tenths = ceili(h.ticks / 12.0)
	var time_color = g.PINK if h.ticks <= 240 else g.MINT
	g.label("%d.%d" % [tenths / 10, tenths % 10], 225, 28, time_color, 2, true)
	for slot in h.cards.size():
		draw_card(g, h, slot)
	g.box(18, 147, 284, 3, g.VIOLET)
	g.box(18, 147, ceili(284.0 * h.ticks / h.LIMIT), 3, time_color)
	var id = device(g)
	if h.chosen:
		g.label(TITLES[h.chosen] + "!", 160, 157, g.GOLD, 2, true)
	elif id == null:
		g.label("WAITING FOR " + who, 160, 161, c, 1, true)
	elif id >= 0:
		g.prompts([["←→","CHOOSE"],["A","LOCK IN"]], 159)
	else:
		var layout = id + 2
		var move = g.bindings.title(layout, 0) + "/" + g.bindings.title(layout, 1)
		g.prompts([[move,"CHOOSE"],[g.bindings.title(layout, 4),"LOCK IN"]], 159)
