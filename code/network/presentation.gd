extends RefCounted

# Guest presentation only. The camera and artwork sample the same two ticks.
# Never put extrapolated coordinates into collision, replay or prediction state.
const MAX_CORRECTION = 64.0  # 16 art pixels
const MAX_LEAD = 20.0       # 5 art pixels


static func sample(body, alpha):
	if body.has("display"):
		return body.display_from.lerp(body.display, alpha)
	return body.last_pos.lerp(body.pos, alpha)


static func reconcile(body, prior):
	if not body.alive or not prior.alive:
		return
	var before = prior.get("display", prior.pos)
	if before.distance_to(body.pos) <= MAX_CORRECTION and before != body.pos:
		body.display = before
		body.display_from = before
		body.correction = before - body.pos


static func advance_local(body):
	if not body.has("correction"):
		return
	body.display_from = body.display
	body.correction *= 0.68
	body.display = body.pos + body.correction
	if body.correction.length_squared() < 0.01:
		body.erase("correction")
		body.erase("display_from")
		body.erase("display")


# Project only observed travel, so a stopped player or stuck projectile stays
# put. Cap both distance and time. Two render samples ease into each new path.
static func track(body, prior, gap, ping, shot):
	var before = prior.get("display", prior.pos)
	if gap > 8 or body.pos.distance_to(before) > (120.0 if shot else MAX_CORRECTION):
		return false
	body.display = before
	body.display_from = before
	body.travel = (body.pos - prior.pos) / gap
	# RTT in milliseconds to one-way 120 Hz ticks, less one packet.
	body.lead = 0.0 if shot else clampf(ping * 120.0 / 2000.0 - 2.0, 0.0, 3.0)
	body.age = 0
	return true


static func advance_remote(body):
	body.display_from = body.display
	body.age += 1
	var ahead = minf(body.age + body.lead, 2.0 if body.has("uid") else 6.0)
	var target = body.pos + (body.travel * ahead).limit_length(MAX_LEAD)
	body.display = (body.display + body.travel).lerp(target, 0.5) if body.age == 1 else target
	return body.age > 6
