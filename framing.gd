extends RefCounted

# All lengths here are native artwork pixels. Physics runs at four units per pixel.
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
const RANGES = [
	[100, 175, 5], [8, 48, 2], [0, 28, 1], [1, 16, 1], [1, 12, 1], [0, 24, 1], [0, 150, 5]
]
var tuning = DEFAULTS.duplicate()
var dynamic = true
var center = MID
var zoom = 1.0
var goal = 1.0
var fresh = true
var offset = Vector2.ZERO


func update(sim, dt, scale_factor, lobby):
	var size = sim.bounds * 0.25
	var fit = 320.0 / size.x
	if lobby or not dynamic:
		center = size * 0.5
		zoom = fit
		goal = fit
		fresh = true
	else:
		follow(sim, size, fit, dt, scale_factor)
	# Snap the common origin only after smoothing, so all art scrolls together.
	offset = ((MID - center * zoom) * scale_factor).round() / scale_factor


func follow(sim, size, fit, dt, scale_factor):
	var lo = Vector2.INF
	var hi = -Vector2.INF
	var rising = 0.0
	var count = 0
	for p in sim.players:
		if not p.alive:
			continue
		var feet = p.pos * 0.25
		# Falling below the last ledge should never drag the camera into the void.
		feet.y = minf(feet.y, size.y * 0.87)
		lo = lo.min(feet - Vector2(9, 18))
		hi = hi.max(feet + Vector2(9, 1))
		rising += clampf(-p.v.y / 900.0, 0, 1)
		count += 1
	if count == 0:
		return
	var span = hi - lo
	var margin = tuning.Margin
	var cap = maxf(fit, tuning["Max zoom %"] * 0.01)
	var wanted = clampf(minf((320 - 2 * margin) / span.x, (144 - 1.5 * margin) / span.y), fit, cap)
	# Favor whole display pixels. Hysteresis avoids jumping between levels near a boundary.
	var level = maxf(fit, floor(wanted * scale_factor + 0.001) / scale_factor)
	# At small window sizes a full integer step may span the entire zoom range.
	if scale_factor <= 2:
		level = maxf(fit, floor(wanted * 4.0 + 0.001) / 4.0)
	if (
		fresh
		or level < goal
		or wanted > goal + 1.08 / maxf(3, scale_factor)
		or is_equal_approx(wanted, cap)
	):
		goal = level
	if fresh:
		zoom = goal
	var speed = tuning["Zoom speed"] * (2.5 if goal < zoom else 1.0)
	zoom = lerpf(zoom, goal, 1 - exp(-speed * dt))
	if absf(zoom - goal) < 0.003:
		zoom = goal
	# Force an immediate wider frame if a respawn or fast separation would clip a cat.
	zoom = clampf(zoom, fit, maxf(fit, minf(310.0 / span.x, 138.0 / span.y)))
	var aim = (lo + hi) * 0.5 - Vector2(0, tuning["Jump lead"] * rising / count)
	var zone = Vector2.ONE * tuning["Dead zone"] / zoom
	if fresh:
		center = aim
	var target = center.clamp(aim - zone, aim + zone)
	center = center.lerp(target, 1 - exp(-tuning["Pan speed"] * dt))
	var safe = Vector2(155, 69) / zoom
	center = center.clamp(hi - safe, lo + safe)
	# Keep the view inside the stage except for a few pixels of side padding.
	var half = MID / zoom
	var pad = Vector2(clampf((size.x * 0.5 - half.x) * 0.25, 0, 10), 0)
	center = center.clamp(half - pad, (size - half + pad).max(half - pad))

	fresh = false
