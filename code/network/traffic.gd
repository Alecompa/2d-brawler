extends RefCounted

# One stream in one direction. Sequence numbers advance by two per message.
# Late duplicates are discarded by the receiver and count as unusable delivery.
const WINDOW = 120
var samples = PackedInt32Array()
var cursor = 0
var gaps = 0
var ping = -1
var jitter = 0.0
var previous = -1
var average = 0.0


func record(missing, rtt):
	missing = clampi(missing, 0, 100000)
	if samples.size() == WINDOW:
		gaps -= samples[cursor]
		samples[cursor] = missing
	else:
		samples.append(missing)
	cursor = (cursor + 1) % WINDOW
	gaps += missing
	if rtt <= 0:
		return
	if previous < 0:
		average = rtt
	else:
		average = lerpf(average, float(rtt), 0.15)
		jitter = lerpf(jitter, absf(float(rtt - previous)), 0.125)
	previous = rtt
	ping = roundi(average)


func loss_percent():
	if samples.size() < 12:
		return -1
	return roundi(100.0 * gaps / (samples.size() + gaps))


# Bars reflect gameplay delivery to the host, independent of Wi-Fi hardware.
static func bars(stats):
	if stats.x < 0:
		return 0
	var loss = maxi(stats.y, stats.z)
	if stats.x > 200 or loss > 7:
		return 1
	if stats.x > 120 or loss > 3:
		return 2
	if stats.x > 70 or loss > 1:
		return 3
	return 4
