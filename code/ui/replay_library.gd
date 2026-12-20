extends RefCounted

# One highlight per round, including direct rematches. Only expand the selected clip.
const LIMIT = 64
const HOLD = 0.45
const PREVIOUS = Rect2(9, 167, 91, 11)
const NEXT = Rect2(220, 167, 91, 11)
var clips = []
var index = -1
var frames = []
var held = ""
var direction = 0
var elapsed = 0.0


func clear():
	clips.clear()
	close()


func close():
	cancel()
	index = -1
	frames = []


func cancel():
	held = ""
	elapsed = 0.0
	direction = 0


func store_round(game, number, recording, hit, focus):
	if recording.is_empty():
		return
	var raw = var_to_bytes(recording)
	var clip = {
		game = game,
		round_no = number,
		hit = hit,
		focus = focus,
		size = raw.size(),
		packed = raw.compress(FileAccess.COMPRESSION_FASTLZ)
	}
	if not clips.is_empty() and clips.back().game == game and clips.back().round_no == number:
		clips.pop_back()
	clips.append(clip)
	if clips.size() > LIMIT:
		clips.pop_front()


func select_clip(i):
	index = posmod(i, clips.size())
	var clip = clips[index]
	frames = bytes_to_var(clip.packed.decompress(clip.size, FileAccess.COMPRESSION_FASTLZ))


func handle(g, e):
	if clips.size() < 2:
		return false
	var step = 0
	var token = ""
	if e is InputEventKey:
		if e.keycode in [KEY_LEFT, KEY_BRACKETLEFT, KEY_A]:
			step = -1
		elif e.keycode in [KEY_RIGHT, KEY_BRACKETRIGHT, KEY_D]:
			step = 1
		if not step or e.echo:
			return false
		token = "key%d" % e.keycode
	elif e is InputEventJoypadButton:
		if e.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER]:
			step = -1
		elif e.button_index in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER]:
			step = 1
		else:
			return false
		token = "pad%d/%d" % [e.device, e.button_index]
	elif e is InputEventMouseMotion and held == "mouse":
		if not (PREVIOUS if direction < 0 else NEXT).has_point(g.source_point(e.position)):
			cancel()
		return true
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var point = g.source_point(e.position)
		step = -1 if PREVIOUS.has_point(point) else 1 if NEXT.has_point(point) else 0
		if not step and e.pressed:
			return false
		token = "mouse"
	else:
		return false
	if not e.pressed:
		if token == held:
			cancel()
	elif held == "":
		held = token
		direction = step
	return true


func advance(dt):
	if held == "" or elapsed >= HOLD:
		return false
	elapsed += dt
	if elapsed < HOLD:
		return false
	select_clip(index + direction)
	return true


func draw(g, pad):
	if index < 0:
		return
	var clip = clips[index]
	g.label("GAME %d   ROUND %d" % [clip.game, clip.round_no], 160, 4, g.MILK, 1, true)
	g.label("%d / %d" % [index + 1, clips.size()], 284, 4, g.MINT, 1, true)
	if clips.size() < 2:
		return
	for side in [-1, 1]:
		var r = PREVIOUS if side < 0 else NEXT
		var x = r.position.x
		var hot = direction == side
		g.plate(x, 167, r.size.x, 11, g.GOLD if hot else g.VIOLET, g.NAVY)
		if hot:
			g.box(x + 2, 175, roundi((r.size.x - 4) * minf(elapsed / HOLD, 1)), 2, g.GOLD)
		var key = ("LB" if pad else "←") if side < 0 else ("RB" if pad else "→")
		g.label(
			"HOLD " + key + ("  PREV" if side < 0 else "  NEXT"),
			x + 45,
			170,
			g.GOLD if hot else g.MILK,
			1,
			true
		)
