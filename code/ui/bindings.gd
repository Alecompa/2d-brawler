extends RefCounted

const ACTIONS = ["Left", "Right", "Aim up", "Down", "Jump", "Grab", "Fire", "Strafe", "Throw", "Meow"]
# A jumps, X fires (RT too), Y grabs, RB throws, LB strafes and B meows.
const PAD = [
	JOY_BUTTON_DPAD_LEFT,
	JOY_BUTTON_DPAD_RIGHT,
	JOY_BUTTON_DPAD_UP,
	JOY_BUTTON_DPAD_DOWN,
	JOY_BUTTON_A,
	JOY_BUTTON_Y,
	JOY_BUTTON_X,
	JOY_BUTTON_LEFT_SHOULDER,
	JOY_BUTTON_RIGHT_SHOULDER,
	JOY_BUTTON_B
]
# Defaults before the current layout. A saved layout that still matches one
# of these was never customised, so it moves to the new default.
const LEGACY = [
	[KEY_A, KEY_D, KEY_Q, KEY_S, KEY_W, KEY_E, KEY_F, KEY_R, KEY_X, KEY_Z],
	[
		KEY_LEFT, KEY_RIGHT, KEY_SLASH, KEY_DOWN, KEY_UP,
		KEY_COMMA, KEY_PERIOD, KEY_SEMICOLON, KEY_APOSTROPHE, KEY_BRACKETRIGHT
	],
	[
		JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN,
		JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_SHOULDER,
		JOY_BUTTON_B, JOY_BUTTON_Y
	]
]
const BUTTONS = {
	0: "A",
	1: "B",
	2: "X",
	3: "Y",
	7: "LS",
	8: "RS",
	9: "LB",
	10: "RB",
	11: "UP",
	12: "DOWN",
	13: "LEFT",
	14: "RIGHT",
	100: "LT",
	101: "RT"
}
const RESERVED = [
	KEY_ESCAPE,
	KEY_ENTER,
	KEY_TAB,
	KEY_F1,
	KEY_F2,
	KEY_F3,
	KEY_F4,
	KEY_F5,
	KEY_F8,
	KEY_F11,
	KEY_V,
	KEY_M,
	KEY_N,
	KEY_C,
	KEY_F10
]
var path = "user://preferences.cfg"
# Last stick direction per pad: -1 up, 1 down, 0 neither.
var vertical = {}
var maps = []
var defaults = []
var bot_level = 1
var adaptive = true
var fullscreen = false
var crt = false
var dynamic = true
var rt = true
var auto_replay = true
var impacts = true
var rumble = false
const FLAGS = ["adaptive", "crt", "fullscreen", "dynamic", "rt", "auto_replay", "impacts", "rumble"]


func setup(keys):
	defaults = [keys[0].duplicate(), keys[1].duplicate(), PAD.duplicate()]
	maps = defaults.duplicate(true)
	var cfg = ConfigFile.new()
	if cfg.load(path) != OK:
		return
	for prop in FLAGS:
		var flag = cfg.get_value("options", prop, get(prop))
		if typeof(flag) == TYPE_BOOL:
			set(prop, flag)
	var difficulty = cfg.get_value("options", "bot_level", 1)
	if typeof(difficulty) == TYPE_INT and difficulty in [0, 1, 2]:
		bot_level = difficulty
	var saved = cfg.get_value("options", "maps", [])
	if not saved is Array or saved.size() != 3:
		return
	var used = []
	for i in 3:
		if not saved[i] is Array or saved[i].size() != ACTIONS.size():
			return
		if i == 2:
			used.clear()
		for code in saved[i]:
			if typeof(code) != TYPE_INT or code <= -1 or code in used:
				return
			if i == 2 and not BUTTONS.has(code):
				return
			if i != 2 and (code == 0 or (code in RESERVED and code != KEY_F5)):
				return
			used.append(code)
	for i in 3:
		var other = saved[1 - i] if i < 2 else []
		var fresh = defaults[i]
		if saved[i] == LEGACY[i] and not fresh.any(func(code): return code in other):
			saved[i] = fresh.duplicate()
	# F5 used to be bindable. Keep every other action, even when the new
	# default for this action is already in use on the other keyboard.
	for i in 2:
		var action = saved[i].find(KEY_F5)
		if action < 0:
			continue
		for key in [defaults[i][action]] + defaults[i] + defaults[1 - i]:
			if key not in saved[0] and key not in saved[1]:
				saved[i][action] = key
				break
	maps = saved


func save():
	if path.is_empty():
		return
	var cfg = ConfigFile.new()
	for prop in FLAGS + ["maps", "bot_level"]:
		cfg.set_value("options", prop, get(prop))
	if cfg.save(path) != OK:
		push_warning("Unable to save controls")


func reset(layout):
	if layout == 2:
		maps[2] = PAD.duplicate()
		rt = true
	else:
		for i in 2:
			maps[i] = defaults[i].duplicate()
	save()


func bind(layout, action, code):
	if layout == 2:
		if not BUTTONS.has(code):
			return false
		if code == 101 or action == 6 or maps[2][6] == code:
			rt = false
	elif code <= 0 or code in RESERVED:
		return false
	for j in [2] if layout == 2 else [0, 1]:
		var old = maps[j].find(code)
		if old >= 0:
			maps[j][old] = maps[layout][action]
	maps[layout][action] = code
	save()
	return true


func title(layout, i):
	var k = maps[layout][i]
	if layout == 2:
		return BUTTONS[k] + " / RT" if rt and i == 6 and k != 101 else BUTTONS[k]
	return OS.get_keycode_string(k).to_upper()


func mask(id):
	var bits = 0
	var layout = 2 if id >= 0 else id + 2
	for i in ACTIONS.size():
		var k = maps[layout][i]
		var down = false
		if id < 0:
			down = Input.is_physical_key_pressed(k)
		elif k >= 100:
			down = (
				Input.get_joy_axis(
					id, JOY_AXIS_TRIGGER_LEFT if k == 100 else JOY_AXIS_TRIGGER_RIGHT
				)
				> 0.4
			)
		else:
			down = Input.is_joy_button_pressed(id, k)
		if down:
			bits |= 1 << i
	if id >= 0:
		var x = Input.get_joy_axis(id, JOY_AXIS_LEFT_X)
		var y = Input.get_joy_axis(id, JOY_AXIS_LEFT_Y)
		if x < -0.28:
			bits |= 1
		if x > 0.28:
			bits |= 2
		# Hysteresis keeps a stick resting near the threshold from tapping
		# up or down every frame, which would start a fresh slide or aim.
		var held = vertical.get(id, 0)
		if y < -0.55 or (held < 0 and y < -0.35):
			bits |= 4
		if y > 0.55 or (held > 0 and y > 0.35):
			bits |= 8
		vertical[id] = -1 if bits & 4 else 1 if bits & 8 else 0
		if rt and Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT) > 0.3:
			bits |= 64
	return bits
