extends RefCounted

# All lengths here are native artwork pixels. Physics runs at four units per pixel.
const Presentation = preload("res://code/network/presentation.gd")
const MID = Vector2(160, 90)
const DEFAULTS = {
	"Max zoom %": 125,
	"Margin": 24,
	"Dead zone": 8,
	"Pan speed": 7,
	"Zoom speed": 4,
	"Jump lead": 8,
	"Parallax %": 100
}
# Zoom levels per art pixel. A fixed count keeps the framing independent of
# the display scale. At 4x, 8x and 12x every level lands on whole pixels.
# Other scales round each level down to whole pixels so sprites stay crisp.
const ZOOM_STEPS = 4.0
const RANGES = [
	[100, 175, 5], [8, 48, 2], [0, 28, 1], [1, 16, 1], [1, 12, 1], [0, 24, 1], [0, 150, 5]
]
var tuning = DEFAULTS.duplicate()
var dynamic = true
var center = MID
var last_scale = 0.0
var zoom = 1.0
var goal = 1.0
var fresh = true
var offset = Vector2.ZERO


func update(sim, dt, scale_factor, lobby, alpha = 1.0):
	var size = sim.bounds * 0.25
	var fit = 320.0 / size.x
	if lobby or not dynamic:
		center = size * 0.5
		zoom = fit
		goal = fit
		fresh = true
	else:
		follow(sim, size, fit, dt, scale_factor, alpha)
	# Rounding a moving origin independently of the zoom causes the image
	# to seesaw around the focus point. Snap only at settled integral scales.
	offset = MID - center * zoom
	if (
		is_equal_approx(zoom, goal)
		and is_equal_approx(zoom * scale_factor, round(zoom * scale_factor))
	):
		offset = (offset * scale_factor).round() / scale_factor


# A zoom between whole display pixels gives art pixels uneven widths, so a
# sprite changes shape with the window. Small windows keep every level.
static func crisp(level, fit, scale_factor):
	if scale_factor <= 2 or level <= fit:
		return level
	return maxf(fit, floor(level * scale_factor + 0.001) / scale_factor)


func follow(sim, size, fit, dt, scale_factor, alpha):
	var lo = Vector2.INF
	var hi = -Vector2.INF
	var rising = 0.0
	var travel = 0.0
	var count = 0
	var facing = 0
	var in_range = false
	for p in sim.players:
		if not p.alive:
			continue
		var feet = Presentation.sample(p, alpha) * 0.25
		# Falling below the last ledge should never drag the camera into the void.
		if sim.dojo.active:
			feet.y = minf(feet.y, sim.dojo.Plans.RANGE_FLOOR)
			in_range = in_range or feet.y > sim.dojo.Plans.RANGE_FLOOR - 60
		else:
			feet.y = minf(feet.y, size.y * 0.87)
		lo = lo.min(feet - Vector2(9, 18))
		hi = hi.max(feet + Vector2(9, 1))
		rising += clampf(-p.v.y / 900.0, 0, 1)
		if sim.map == sim.Arenas.TRAIN:
			travel += clampf(p.v.x / sim.tune.Speed, -1.0, 1.0)
		facing = p.face
		count += 1
	if count == 0:
		return
	var span = hi - lo
	var margin = tuning.Margin
	var cap = maxf(fit, tuning["Max zoom %"] * 0.01)
	if sim.dojo.active:
		# Open up below the armory. A full jump from the range floor stays
		# below this threshold so the lens holds steady during drills.
		cap = 0.5 if in_range else 1.0
	var wanted = clampf(minf((320 - 2 * margin) / span.x, (144 - 1.5 * margin) / span.y), fit, cap)
	# Quarter levels frame the same view at every window size. Hysteresis
	# avoids jumping between levels near a boundary.
	var steps = ZOOM_STEPS
	var level = crisp(maxf(fit, floor(wanted * steps + 0.001) / steps), fit, scale_factor)
	# At the zoom cap there is no room for an upward threshold. Hold the
	# current level until the spacing crosses the lower threshold instead.
	var band = 0.16 / steps
	# Hysteresis only applies while the display pixel grid stays the same.
	var resized = not is_equal_approx(last_scale, scale_factor)
	last_scale = scale_factor
	if fresh or resized or goal > cap or wanted < goal - band or level > goal:
		goal = level
	if fresh or resized:
		zoom = goal
	var speed = tuning["Zoom speed"] * (2.5 if goal < zoom else 1.0)
	zoom = lerpf(zoom, goal, 1 - exp(-speed * dt))
	if absf(zoom - goal) < 0.003:
		zoom = goal
	# Force an immediate wider frame if a respawn or fast separation would clip a cat.
	zoom = clampf(zoom, fit, maxf(fit, minf(310.0 / span.x, 138.0 / span.y)))
	var aim = (lo + hi) * 0.5 - Vector2(0, tuning["Jump lead"] * rising / count)
	# Lead a chase by roughly one rider width so the next cab edge is in
	# view. Opposite directions cancel. The safety clamp still protects both.
	aim.x += travel * 16.0 / count
	if in_range and count == 1:
		# Include the far bullseye from either spawn column. Keep the
		# shooter in view while the lens widens or turns around.
		var end = size.x if facing > 0 else 0.0
		var half_lane = MID.x / cap
		var lead = (MID.x - 36) / zoom
		var edge_margin = tuning["Dead zone"] / cap
		aim.x += facing * clampf(absf(end - aim.x) - half_lane + edge_margin, 0, lead)
	var zone = Vector2.ONE * tuning["Dead zone"] / zoom
	if fresh:
		center = aim
	var target = center.clamp(aim - zone, aim + zone)
	var pan = tuning["Pan speed"]
	if in_range and count == 1:
		# Ease a full turn across the range, keeping quick taps readable.
		pan *= 0.5
	center = center.lerp(target, 1 - exp(-pan * dt))
	var safe = Vector2(155, 69) / zoom
	center = center.clamp(hi - safe, lo + safe)
	# Keep the view inside the stage except for a few pixels of side padding.
	var half = MID / zoom
	var pad = Vector2(clampf((size.x * 0.5 - half.x) * 0.25, 0, 10), 0)
	center = center.clamp(half - pad, (size - half + pad).max(half - pad))

	fresh = false
