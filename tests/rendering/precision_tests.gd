extends "res://tests/rendering/challenge_routes_tests.gd"


func prefix():
	return "precision-"


func frame(name, dt = 0.0, pause = false):
	var image = await super.frame(name, dt, pause)
	if name == "arrow-start":
		var arrow = preload("res://assets/challenges/one_arrow.gd")
		for i in 3:
			var p = Vector2i(arrow.center(i, 0).round())
			var rim = image.get_pixel(p.x + 6, p.y - 3)
			check(rim.r > 0.85 and rim.g > 0.65 and rim.b < 0.55, "Golden rim " + str(i))
			check(image.get_pixel(p.x, p.y - 3) != rim, "Open centre " + str(i))
	return image


func run():
	var cases = preload("res://tests/fixtures/precision.gd").CASES
	await capture_rooms(3, ["arrow", "ballet", "sender"], cases, "FUSE_PRECISION_FILM")
