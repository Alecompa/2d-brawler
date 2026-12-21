extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")


# The README cover uses the title art at native resolution, without the menu.
class Cover:
	extends "res://code/rendering/art.gd"

	func _draw():
		logo()
		for side in 2:
			var x = 70 + side * 180
			var c = COLORS[side]
			ledge(x - 46, 119, 92, c)
			hero(x, 119, side, 1 - side * 2)
			for k in 6:
				box(x - 36 + k * 14, 126, 8, 1, c)
			for k in 4:
				box(x - 26 + side * 43, k * 3 + 132, 10 - k * 2, 2, c.darkened(0.35))
			for k in 6:
				var fx = 113 + k * 4 if side == 0 else 204 - k * 4
				box(fx, 101 + k % 3 * 3, 3, 1, c)
		# A live fuse between the duelists.
		for i in 12:
			var x = 160 + roundi(cos(i * TAU / 12) * 18)
			var y = 93 + roundi(sin(i * TAU / 12) * 18)
			box(x, y, 2, 2, GOLD if i % 2 else MILK)
		stamp(
			[
				".....########...",
				"....#wwwwwwww#..",
				"...#ww######ww#.",
				"..#ww#......#w#.",
				".######......#..",
				".#cccc#.........",
				"..####..........",
				".#cccc#.........",
				"#cwwcccc#.......",
				"#cwccccc#.......",
				"#ccccccc#.......",
				"#cccccsc#.......",
				".#cssss#........",
				"..#####........."
			],
			147,
			77,
			{"#": INK, "w": MILK, "s": VIOLET, "c": NAVY},
			2
		)
		stamp(
			["..y..", "oyyyo", "yywyy", ".yyy.", "..o.."],
			169,
			79,
			{"y": GOLD, "w": MILK, "o": PALETTE[5]},
			2
		)


func _initialize():
	run.call_deferred()


func run():
	var art = Cover.new()
	art.clock_time = 3.3
	var sky = preload("res://code/rendering/skyline.gd").new()
	sky.show_behind_parent = true
	art.add_child(sky)
	root.add_child(art)
	await process_frame
	await RenderingServer.frame_post_draw
	var frame = root.get_texture().get_image().get_region(Rect2i(0, 10, 320, 135))
	if frame.is_empty() or frame.get_size() != Vector2i(320, 135):
		push_error("Missing cover frame")
		quit(1)
		return
	if Capture.enabled():
		frame.resize(1280, 540, Image.INTERPOLATE_NEAREST)
	quit(Capture.save(frame, "cover"))
