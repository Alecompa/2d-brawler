extends RefCounted

# Presentation only. The knockout frame can be held after a verdict, never
# while another player can act. Keep camera offsets on the HUD pixel grid.
const HOLD = 0.055
const LIFE = 0.22
var age = LIFE
var direction = 1
var fresh = false
var hold = false
var kick = Vector2.ZERO


static func controller(g, seat):
	if g.net.role == "client":
		return g.net.pad if seat == g.net.own and g.net.pad != null else -1
	return g.devices[seat] if seat >= 0 and seat < g.devices.size() else -1


func react(g, event):
	var kind = event[0]
	if kind not in ["ko", "bonk", "catch", "block", "stomp"]:
		return
	var seat = event[2]
	if g.bindings.rumble:
		var pad = controller(g, seat)
		if pad >= 0 and pad in Input.get_connected_joypads():
			if kind == "ko":
				Input.start_joy_vibration(pad, 0.38, 0.48, 0.13)
			else:
				Input.start_joy_vibration(pad, 0.24, 0.12, 0.055)
	if kind != "ko" or not g.bindings.impacts:
		return
	age = 0.0
	fresh = true
	direction = 1 if event[1].x >= g.sim.bounds.x / 2 else -1
	g.rings.append({kind = "knockout", p = event[1], life = LIFE, color = g.COLORS[seat]})


func update(g, dt):
	hold = false
	kick = Vector2.ZERO
	if not g.bindings.impacts or g.mode not in ["play", "result"]:
		age = LIFE
		fresh = false
		return
	if age >= LIFE or g.paused:
		return
	if g.mode == "result":
		hold = not fresh and age < HOLD
		kick.x = direction * (2 if age < HOLD else -1 if age < 0.105 else 0)
	fresh = false
	age += dt


static func draw(g, ring):
	var p = (ring.p * 0.25).round()
	var t = clampf(1.0 - ring.life / LIFE, 0, 1)
	if t < 0.35:
		g.stamp(
			["...w...", "..www..", ".wwwww.", "wwwwwww", ".wwwww.", "..www..", "...w..."],
			p.x - 7,
			p.y - 7,
			{"w": g.MILK},
			2
		)
	for i in 12:
		var ray = Vector2.RIGHT.rotated(TAU * i / 12)
		var reach = 25 if i % 2 == 0 else 17
		var tip = p + (ray * (7 + reach * (1 - pow(1 - t, 3)))).round()
		var base = p + (ray * (3 + (reach + 4) * t)).round()
		g.draw_line(base, tip, ring.color, 2 if t < 0.7 else 1)
		g.box(tip.x - 1, tip.y - 1, 2, 2, g.MILK if i % 2 else g.GOLD)
