extends RefCounted

const Maps = preload("res://assets/maps/arenas.gd")
const DONE = Rect2(25, 154, 94, 12)
const PREV = Rect2(25, 28, 19, 11)
const NEXT = Rect2(100, 28, 19, 11)
const VISIBLE = 10
const SIZE = Vector2i(160, 90)
const FEATURES = [
	"Lifts",
	"Cable car",
	"Fans",
	"Freight shuttle",
	"Ramen spills",
	"Falling stalls",
	"Twin lifts",
	"Breakable gate",
	"Lava jets",
	"Low gravity",
	"Slide under signs",
	"DJ flame jets",
	"Crane girder",
	"Cracking ice",
	"Live metal",
	"Low G / air",
	"Slow falls",
	"Snow bridge",
	"Lava bombs",
	"Asteroids",
	"Throw boxes"
]


# A separate scene renders one still at the preview's native pixel size.
# No fighters, particles, camera changes or writes to the live match.
class Diorama:
	extends "res://code/rendering/art.gd"
	var game
	var chase = false
	var sample = preload("res://code/gameplay/match.gd").new()
	var sky = preload("res://code/rendering/skyline.gd").new()
	var city = preload("res://code/rendering/districts.gd").new()
	var machines = preload("res://code/rendering/mechanisms.gd").new()
	var props = preload("res://code/rendering/props.gd").new()

	func _ready():
		clock_time = 3.2
		sky.show_behind_parent = true
		add_child(sky)

	func prepare(id, toys, expanded, hot):
		chase = hot
		sample.combat.preview = expanded
		sample.party.rules["Arena toys"] = toys
		sample.start(0, 42, id)
		if id == Maps.DARK and toys:
			# Show the incoming rock and the lit bridge in this still.
			sample.machines.time = 2.76
		scale = Vector2.ONE * (640.0 / sample.bounds.x)
		sky.scale = Vector2.ONE * 0.5 / scale
		sky.index = id
		sky.queue_redraw()
		sky.traffic.queue_redraw()
		queue_redraw()

	func _draw():
		if sample.map < 0:
			return
		if sample.map >= sample.Arenas.SHRINE:
			sky.locations.stage(self, sample)
		else:
			city.paint(self, sample)
		machines.paint(self, sample)
		props.paint(self, sample, false)
		for item in sample.loot:
			if not chase and item.gun == sample.Combat.BOX:
				weapon((item.pos * 0.25).round() - Vector2(0, 3), item.gun)
		if sample.map == Maps.CONCERT:
			sky.locations.Concert.foreground(self, sample)


var view
var scene
var first = 0


func reveal(index, count):
	first = clampi(first, maxi(0, index - VISIBLE + 1), mini(index, maxi(0, count - VISIBLE)))


func scroll(event, point, ui, count):
	var step = 0
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			step = -1
		MOUSE_BUTTON_WHEEL_DOWN:
			step = 1
		MOUSE_BUTTON_LEFT:
			if PREV.has_point(point):
				step = -1
			elif NEXT.has_point(point):
				step = 1
	if not step:
		return false
	first = clampi(first + step, 0, maxi(0, count - VISIBLE))
	ui.index = clampi(ui.index + step, first, mini(count, first + VISIBLE) - 1)
	return true


func update(g, ui):
	if ui.page not in ["Arena", "Lab arena"]:
		return
	var id = ui.index - int(ui.page == "Arena")
	if id < 0:
		id = int(g.clock_time * 0.55) % Maps.TRAINING
	if id >= Maps.TRAINING:
		return
	var toys = g.sim.party.rules["Arena toys"]
	if not view:
		view = SubViewport.new()
		view.size = SIZE
		view.disable_3d = true
		view.gui_disable_input = true
		g.add_child(view)
		scene = Diorama.new()
		scene.game = g
		view.add_child(scene)
	var hot = g.roster.hot(g)
	if (
		id != scene.sample.map or toys != scene.sample.machines.enabled
		or scene.sample.combat.preview != g.sim.combat.preview or scene.chase != hot
	):
		scene.prepare(id, toys, g.sim.combat.preview, hot)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE


func draw(g, ui, rows):
	var lab = ui.page == "Lab arena"
	var guest = g.net.role == "client"
	var rotation = g.roster.rotation
	var id = ui.index - int(not lab)
	var selected = g.GOLD
	reveal(ui.index, rows.size())
	var end = mini(rows.size(), first + VISIBLE)
	g.label("%d-%d / %d" % [first + 1, end, rows.size()], 72, 31, g.DIM, 1, true)
	for button in [PREV, NEXT]:
		var up = button == PREV
		var active = first > 0 if up else end < rows.size()
		g.plate(button.position.x, 28, 19, 11, g.VIOLET, g.NAVY)
		var arrow = ["..x..", ".xxx.", "xxxxx"]
		if not up:
			arrow.reverse()
		g.stamp(arrow, button.position.x + 7, 32, {"x": g.MINT if active else g.DIM})
	# Keep absolute indices for pointer and keyboard selection.
	ui.pointer.resize(rows.size())
	ui.pointer.fill(Rect2())
	for i in range(first, end):
		var rect = Rect2(25, 41 + (i - first) * 11, 94, 10)
		ui.pointer[i] = rect
		var focus = i == ui.index
		var stage = i - int(not lab)
		var y = rect.position.y
		var ink = g.INK if focus else g.MILK
		g.plate(25, y, 94, 10, selected if focus else g.VIOLET, selected if focus else g.NAVY)
		var order = rotation.find(stage) + 1
		if lab:
			g.label("%02d" % (stage + 1), 30, y + 2, g.INK if focus else g.DIM)
		elif stage < 0:
			g.label("?", 33, y + 2, ink)
		elif order:
			g.box(28, y + 1, 13, 8, g.INK if focus else g.MINT)
			g.label(str(order), 35, y + 2, g.GOLD if focus else g.INK, 1, true)
		else:
			g.box(31, y + 2, 6, 6, g.INK if focus else g.DIM)
			g.box(32, y + 3, 4, 4, selected if focus else g.NAVY)
		var name = "Skyhook" if stage == Maps.SKYHOOK else rows[i]
		g.label(name, 45, y + 2, ink)
		if (lab and g.sim.map == stage) or (stage < 0 and rotation.is_empty()):
			g.stamp(
				["....x", "...x.", "x.x..", ".x..."], 108, y + 3, {"x": g.INK if focus else g.MINT}
			)

	g.label(rows[ui.index], 210, 29, g.MILK, 2 if rows[ui.index].length() <= 20 else 1, true)
	g.plate(128, 43, 164, 94, g.MINT)
	if view and (id < 0 or id == scene.sample.map):
		g.draw_texture(view.get_texture(), Vector2(130, 45))
		# Reinforce thin ledges after scaling, including the two larger maps.
		var sample = scene.sample
		var factor = 160.0 / sample.bounds.x
		for i in sample.floors.size():
			var f = sample.floors[i]
			var x = roundi(f[0] * factor)
			var w = roundi(f[2] * factor) - x
			var y = roundi(f[1] * factor)
			var color = g.GOLD if i in sample.machines.movers else g.MILK
			g.box(130 + x, 45 + y, w, 1, Color(color, 0.82))
			g.box(130 + x, 46 + y, w, 1, Color(g.INK, 0.68))
	var caption = "Shuffle all arenas"
	if id >= 0:
		var feature = FEATURES[id] if g.sim.party.rules["Arena toys"] else "Static"
		caption = feature + "  /  " + Maps.THEMES.get(id, "Mixed")
		if g.roster.hot(g):
			caption = "Hot Potato" if id == Maps.FREIGHT else feature + "  /  Hot Potato"
	elif g.roster.hot(g):
		caption = "Compact start  /  Shuffle"
	g.label(caption, 210, 143, g.MINT, 1, true)
	var pad = ui.pad_active(g)
	g.plate(DONE.position.x, DONE.position.y, DONE.size.x, DONE.size.y, g.VIOLET, g.NAVY)
	g.prompts([["B" if pad else "Esc", "Back" if lab else "Done"]], 155, 72)
	if lab:
		g.prompts([["A" if pad else "Enter", "Pick"]], 156, 210)
		return
	var status = (
		"All shuffled"
		if rotation.is_empty()
		else "Rotation %d/%d" % [rotation.size(), Maps.TRAINING]
	)
	if guest:
		g.label("Host  /  " + status, 210, 158, g.GOLD, 1, true)
	else:
		g.label(status, 130, 158, g.GOLD)
		var action = "Shuffle" if id < 0 else "Remove" if id in rotation else "Add"
		g.prompts([["A" if pad else "Enter", action]], 156, 258)
