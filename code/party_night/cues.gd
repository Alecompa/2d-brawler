extends RefCounted

var passes = 0
var bursts = 0
var fuse = -1
var previous = 0


static func beat(ticks):
	if ticks <= 120:
		return 12
	if ticks <= 240:
		return 24
	return 60


# Read the host's monotonic counters, including when a guest missed the
# effects packet. Reset the high-water marks only with the round view.
func sample(h):
	var sounds = []
	if h.passes > passes:
		passes = h.passes
		sounds.append("handoff")
	if h.bursts > bursts:
		bursts = h.bursts
		sounds.append("potato_pop")
	if h.out.size() > fuse:
		fuse = h.out.size()
		previous = h.FUSE
	if h.ticks > 0 and h.out.size() == fuse and h.ticks < previous:
		var step = beat(h.ticks)
		if h.ticks <= ((previous - 1) / step) * step and h.ticks >= 6:
			sounds.append("last_tick" if h.ticks <= 240 else "wick")
		previous = h.ticks
	return sounds
