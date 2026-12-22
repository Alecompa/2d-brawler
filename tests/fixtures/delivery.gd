extends RefCounted

const DT = 1.0 / 120
const FREIGHT = 20
const MARKET = 11


static func enter(g):
	g.roster.home.go(g, "solo", 3)
	g.roster.home.select(g, -2)


static func key(g, code):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = code
	g._input(e)


static func pad(g, code, id = 6):
	var e = InputEventJoypadButton.new()
	e.device = id
	e.pressed = true
	e.button_index = code
	g._input(e)


static func stick(g, id):
	settle(g)
	var x = g.sim.players[0].pos.x
	for value in [0.9, 0.0]:
		var event = InputEventJoypadMotion.new()
		event.device = id
		event.axis = JOY_AXIS_LEFT_X
		event.axis_value = value
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		if value:
			for i in 12:
				g.step_game(DT)
	return g.arcade.human == id and g.devices[0] == id and g.bits[0] & g.Sim.RIGHT and g.sim.players[0].pos.x > x


static func click(g, pt):
	var e = InputEventMouseButton.new()
	e.pressed = true
	e.position = pt
	e.button_index = MOUSE_BUTTON_LEFT
	g._input(e)


static func settle(g):
	for i in 240:
		if g.mode not in ["ready", "result"]:
			break
		g.step_game(DT)


# Read the telegraph, make a jump dash onto one arm, then shoot from below.
static func crane_keys(s):
	var b = s.crane
	var p = s.players[0]
	var dx = b.x - p.pos.x
	var inward = s.LEFT if dx < 0 else s.RIGHT
	if b.phase == "warn":
		if absf(dx) < (306 if not b.broken else 179):
			return s.LEFT if b.x >= 640 else s.RIGHT
	if b.phase != "open":
		return 0
	if not b.broken:
		if b.age < 26:
			return s.JUMP
		if b.age == 26:
			return inward | s.DASH
		if b.age >= 200 and p.ground and p.pos.y == b.y:
			return s.FIRE if dx * p.face > 0 else inward
	elif absf(dx) > 19:
		return inward
	elif b.age > 99:
		return s.UP | s.FIRE
	return 0


static func beat_crane(g):
	settle(g)
	for i in 2000:
		if g.mode != "play":
			break
		g.arcade.fight(g, crane_keys(g.sim), DT)
	settle(g)


static func roof_keys(s):
	var b = s.roof
	var p = s.players[0]
	if b.phase == "lock" and absf(p.pos.x-b.target) < 164:
		return s.RIGHT if b.target <= 640 else s.LEFT
	if b.phase == "charge":
		if p.pos.y == b.SIGN_Y and absf(p.pos.x-640) < 92:
			return s.LEFT if p.pos.x < 640 else s.RIGHT
		if absf(p.pos.x-640) > 160:
			return s.LEFT if p.pos.x > 640 else s.RIGHT
		if p.pos.y > b.SIGN_Y or p.v.y < 0:
			return s.JUMP
	if b.phase == "open" and b.age >= 90:
		var dx = 640-p.pos.x
		var inward = s.LEFT if dx < 0 else s.RIGHT
		if p.pos.y == b.SIGN_Y:
			return inward if dx*p.face < 0 else s.FIRE
		if absf(dx) > 24:
			return inward
		if absf(p.v.x) < 5:
			return s.UP | s.FIRE
	return 0


static func beat_roof(g):
	settle(g)
	for i in 4200:
		if g.mode != "play":
			break
		g.arcade.fight(g, roof_keys(g.sim), DT)
	settle(g)
