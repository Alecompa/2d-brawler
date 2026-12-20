extends RefCounted

const Spec = preload("res://assets/maps/train.gd")


static func direction(t):
	return 1 if floori(t / Spec.PERIOD) % 2 == 0 else -1


static func phase(t):
	return fposmod(t, Spec.PERIOD)


static func center(t):
	var distance = (phase(t) - Spec.START) * Spec.SPEED + 160
	return distance if direction(t) == 1 else Spec.SIZE.x - distance


# Moving bots drop through the train roof in advance of the leading edge.
static func evade(s, p):
	if not s.machines.enabled or not p.ground or p.pos.y != Spec.ROOF or p.warp > 0 or p.slide > 0:
		return false
	var t = s.machines.time
	var gap = (p.pos.x - center(t)) * direction(t) - Spec.HALF_WIDTH - 17
	return gap > 0 and gap < (Spec.SPEED - direction(t) * p.v.x) * 0.30


static func interact(s, p, predict):
	var t = s.machines.time
	if phase(t) < Spec.START or phase(t) >= Spec.END:
		return
	var sign_box = Rect2(
		center(t) - Spec.HALF_WIDTH, Spec.ROOF - Spec.CLEARANCE - Spec.HEIGHT,
		Spec.HALF_WIDTH * 2, Spec.HEIGHT
	)
	if not sign_box.intersects(s.hurtbox(p)):
		return
	s.combat.launch(p, Vector2(direction(t) * 880, -490), 0.18)
	p.launch_time = 0.18
	# The per-player machinery cooldown travels in snapshots. A second
	# crossing of this same sign cannot knock the rider back again.
	p.warp = Spec.END - phase(t)
	if not predict:
		s.emit("bank", p.pos, p.id)
