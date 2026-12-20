extends RefCounted

# Three adjoining carriage roofs form a continuous sprint lane. The two
# catenary catwalks and lower running board stay clear of passing signs.
const ROOF = 448
const MAP = [
	[0, ROOF, 392], [888, ROOF, 1280],
	[224, 300, 464], [816, 300, 1056],
	[392, ROOF, 888], [0, 596, 1280]
]
const EXTRA = [4]
const PRIZES = [3, 6]
const PERIOD = 6.0
const WARNING = 1.5
const START = 3.0
const END = 5.0
const SPEED = 720.0
const HALF_WIDTH = 40
const CLEARANCE = 28
const HEIGHT = 56
