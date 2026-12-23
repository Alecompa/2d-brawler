extends RefCounted

# Prop sockets are [ledge index, x in native art pixels, material].
# Bodies stay passable. Only panes absorb a shot. The server owns the mask.
enum Kind { GLASS, CRATE, CELL, LANTERN, NOODLES, GEODE, DRONE, BOLT }
const GLASS = Kind.GLASS
const CRATE = Kind.CRATE
const CELL = Kind.CELL
const LANTERN = Kind.LANTERN
const NOODLES = Kind.NOODLES
const GEODE = Kind.GEODE
const DRONE = Kind.DRONE
const BOLT = Kind.BOLT
const COLORS = [
	Color("68eaff"),
	Color("ffac56"),
	Color("76ff81"),
	Color("ff4764"),
	Color("fff096"),
	Color("fe80db"),
	Color("95abff"),
	Color("ff5245")
]
const SOUNDS = ["shatter", "crack", "zap", "ding", "pop", "shatter", "zap", "crack"]
const SIZES = [
	Vector2(7, 22),
	Vector2(14, 13),
	Vector2(10, 15),
	Vector2(10, 15),
	Vector2(14, 10),
	Vector2(12, 16),
	Vector2(16, 14),
	Vector2(11, 14)
]
const Districts = preload("res://assets/maps/districts.gd")
const SOCKETS = [
	[
		[0, 22, CRATE],
		[1, 298, CRATE],
		[2, 99, GLASS],
		[3, 221, GLASS],
		[4, 178, CELL],
		[6, 82, GLASS],
		[6, 238, GLASS],
		[7, 28, DRONE],
		[8, 292, DRONE]
	],
	[
		[0, 16, CELL],
		[1, 304, CELL],
		[4, 58, GLASS],
		[5, 262, GLASS],
		[6, 181, DRONE],
		[7, 110, CRATE],
		[8, 210, CRATE]
	],
	[
		[0, 31, CELL],
		[1, 289, CELL],
		[2, 29, CELL],
		[3, 291, CELL],
		[4, 125, GLASS],
		[5, 195, GLASS],
		[7, 115, CRATE],
		[7, 205, CRATE]
	],
	[
		[0, 10, CRATE],
		[1, 310, CRATE],
		[2, 98, DRONE],
		[3, 222, DRONE],
		[4, 82, CRATE],
		[5, 238, CRATE],
		[6, 180, CELL],
		[9, 9, CRATE],
		[10, 311, CRATE],
		[7, 11, BOLT],
		[8, 309, BOLT]
	],
	[
		[0, 16, NOODLES],
		[1, 304, NOODLES],
		[2, 86, LANTERN],
		[3, 234, LANTERN],
		[4, 88, NOODLES],
		[5, 232, NOODLES],
		[6, 140, GLASS],
		[7, 202, CRATE]
	],
	[
		[0, 35, NOODLES],
		[1, 445, NOODLES],
		[2, 125, LANTERN],
		[3, 355, LANTERN],
		[4, 15, CRATE],
		[5, 465, CRATE],
		[8, 213, DRONE],
		[12, 155, CRATE],
		[12, 325, CRATE]
	],
	[
		[0, 70, CELL],
		[1, 570, CELL],
		[2, 172, GLASS],
		[3, 468, GLASS],
		[8, 208, CRATE],
		[9, 432, CRATE],
		[13, 298, DRONE],
		[16, 34, GEODE],
		[17, 606, GEODE],
		[24, 340, GEODE]
	],
	[
		[0, 16, LANTERN],
		[1, 304, LANTERN],
		[2, 66, LANTERN],
		[3, 254, LANTERN],
		[4, 91, LANTERN],
		[4, 229, LANTERN],
		[5, 126, NOODLES],
		[6, 85, CRATE],
		[6, 235, CRATE],
		[7, 160, BOLT]
	],
	[
		[0, 34, GEODE],
		[1, 286, GEODE],
		[2, 95, CELL],
		[3, 225, CELL],
		[6, 112, GEODE],
		[6, 208, GEODE],
		[7, 12, CRATE],
		[8, 308, CRATE]
	],
	[
		[0, 18, DRONE],
		[1, 302, DRONE],
		[2, 96, CELL],
		[3, 224, CELL],
		[4, 57, GLASS],
		[5, 263, GLASS],
		[6, 144, DRONE],
		[7, 84, CRATE],
		[8, 236, CRATE]
	],
	preload("res://assets/maps/train.gd").SOCKETS,
	[
		[0, 24, CELL], [1, 296, CELL], [2, 68, DRONE], [3, 252, DRONE],
		[5, 12, LANTERN], [6, 308, LANTERN], [9, 160, CRATE]
	],
	Districts.SOCKETS[0], Districts.SOCKETS[1], Districts.SOCKETS[2], Districts.SOCKETS[3],
	[
		[0, 22, CRATE], [1, 298, CRATE], [2, 99, GLASS], [3, 221, GLASS],
		[6, 82, GLASS], [6, 238, GLASS], [7, 28, DRONE], [8, 292, DRONE]
	],
	[
		[0, 16, LANTERN], [1, 304, LANTERN], [2, 66, LANTERN], [3, 254, LANTERN],
		[4, 91, LANTERN], [4, 229, LANTERN], [6, 85, CRATE], [6, 235, CRATE]
	],
	[
		[0, 34, GEODE], [1, 286, GEODE], [2, 95, CELL], [3, 225, CELL],
		[4, 20, GEODE], [5, 300, GEODE], [7, 12, CRATE], [8, 308, CRATE]
	],
	[
		[0, 18, DRONE], [1, 302, DRONE], [2, 96, CELL], [3, 224, CELL],
		[4, 57, GLASS], [5, 263, GLASS], [7, 84, CRATE], [8, 236, CRATE]
	],
	[[7, 18, LANTERN], [8, 302, LANTERN], [6, 32, LANTERN], [6, 288, LANTERN]]
]
var props = []
var power_cells = {}
var broken = 0


func reset(sim):
	props.clear()
	power_cells.clear()
	broken = 0
	if sim.map >= SOCKETS.size():
		return
	for slot in SOCKETS[sim.map]:
		var foot = Vector2(slot[1] * 4, sim.floors[slot[0]][1])
		var size = SIZES[slot[2]] * 4
		var rect = Rect2(foot - Vector2(size.x / 2, size.y), size)
		if slot[2] == CELL:
			power_cells[slot[0]] = props.size()
		props.append({kind = slot[2], rect = rect, foot = foot, home = foot, ledge = slot[0]})


func powered(sim, ledge):
	return (
		not sim.party.rules["Arena toys"]
		or not power_cells.has(ledge)
		or intact(power_cells[ledge])
	)


func intact(i):
	return (broken & (1 << i)) == 0


func smash(sim, i, owner):
	if not intact(i):
		return
	var prop = props[i]
	broken |= 1 << i
	var point = prop.rect.get_center()
	sim.events.append(["break", point, owner, prop.kind])
	if prop.kind == BOLT:
		sim.machines.collapse(sim, prop.ledge)
	elif prop.kind == CRATE and not sim.potato.active and sim.party.glitch != 4:
		var gun = sim.dispenser(i + sim.round_no)
		sim.combat.loose(sim, point, gun, sim.LOAD[gun])
		sim.loot.back().vy = -480
	elif prop.kind in [CELL, GEODE, DRONE] and owner >= 0 and sim.players[owner].alive:
		sim.party.reward(sim, sim.players[owner], 35)


# Swept point vs. pane. Check both box axes and the segment normal
# so even a fast projectile cannot skip through a thin pane.
func crosses(rect: Rect2, a: Vector2, b: Vector2):
	var half = rect.size * 0.5
	var segment = (b - a) * 0.5
	var delta = a + segment - rect.get_center()
	var extent = segment.abs() + half
	if abs(delta.x) > extent.x or abs(delta.y) > extent.y:
		return false
	return abs(delta.cross(segment)) <= half.dot(segment.orthogonal().abs())


func strike(sim, shot, dest):
	if sim.dojo.active:
		return sim.dojo.strike(sim, shot, dest)
	if not sim.party.rules["Arena toys"]:
		return false
	for i in props.size():
		if intact(i) and crosses(props[i].rect, shot.pos, dest):
			smash(sim, i, shot.owner)
			if props[i].kind == GLASS and not shot.get("thrown", false):
				return true
	return false


func sweep(sim, p):
	if sim.dojo.active and p.alive:
		sim.dojo.sweep(sim, p)
		return
	if not sim.party.rules["Arena toys"] or not p.alive:
		return
	for i in props.size():
		if not intact(i):
			continue
		var target = props[i]
		var contact = sim.rams(p) and sim.hurtbox(p).intersects(target.rect)
		if contact or (p.swing > 0 and sim.combat.in_arc(p, target.rect.get_center(), 104)):
			smash(sim, i, p.id)


func blast(sim, point, owner, radius = -1):
	if radius < 0:
		radius = sim.tune["Blast radius"]
	if sim.dojo.active:
		sim.dojo.blast(sim, point, radius, owner)
		return
	if not sim.party.rules["Arena toys"]:
		return
	for i in props.size():
		var r = props[i].rect
		if intact(i) and point.distance_to(point.clamp(r.position, r.end)) <= radius:
			smash(sim, i, owner)
