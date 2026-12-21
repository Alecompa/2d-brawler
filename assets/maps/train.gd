extends RefCounted

# A continuous sprint lane between a lamp-lit tail and the locomotive.
# The running board ends at both bumpers. Beyond them only the rails remain.
const SIZE = Vector2(1920, 1080)
const ROOF = 736
const RAIL = 948
const MAP = [
	[520, ROOF, 712], [1208, ROOF, 1400],
	[544, 588, 784], [1136, 588, 1376],
	[712, ROOF, 1208], [248, 884, 1672],
	# Keep spawns and dispensers together near the centre, with room to
	# chase beyond them all the way to the tail and the cab.
	[248, ROOF, 520], [1400, ROOF, 1672]
]
# Luggage, hanging lamps and batteries along the running board.
const SOCKETS = [
	[6, 81, 1], [7, 396, 1], [2, 144, 3], [3, 336, 3],
	[5, 92, 2], [5, 240, 1], [5, 388, 2]
]
const EXTRA = [4]
const PRIZES = [3, 6]
const PERIOD = 6.0
const WARNING = 1.5
const START = 3.0
const END = 5.0
const SPEED = 800.0
const HALF_WIDTH = 40
const CLEARANCE = 28
const HEIGHT = 56
