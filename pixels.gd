extends Node2D

const INK = Color("08071b")
const NAVY = Color("191537")
const VIOLET = Color("514283")
const DIM = Color("a097cf")
const MILK = Color("f4ffff")
const GOLD = Color("ffdd51")
const MINT = Color("35ffe2")
const PINK = Color("ff359c")
const COLORS = [Color("ff507e"), Color("3eeaff"), Color("ffcb43"), Color("afff5b")]

# Each octal digit is one row of three pixels.
const FONT = {
	"A": "25755",
	"B": "65656",
	"C": "34443",
	"D": "65556",
	"E": "74647",
	"F": "74644",
	"G": "34553",
	"H": "55755",
	"I": "72227",
	"J": "11152",
	"K": "55655",
	"L": "44447",
	"M": "57755",
	"N": "57555",
	"O": "25552",
	"P": "65644",
	"Q": "25573",
	"R": "65655",
	"S": "34216",
	"T": "72222",
	"U": "55557",
	"V": "55552",
	"W": "55775",
	"X": "55255",
	"Y": "55222",
	"Z": "71247",
	"0": "75557",
	"1": "26227",
	"2": "71247",
	"3": "71317",
	"4": "55711",
	"5": "74617",
	"6": "64757",
	"7": "71122",
	"8": "75757",
	"9": "75713",
	"+": "02720",
	"-": "00700",
	"/": "11244",
	".": "00002",
	",": "00024",
	":": "02020",
	"!": "22202",
	">": "42124",
	"<": "12421",
	"=": "07070",
	"^": "25000",
	"?": "71202",
	"[": "64446",
	"]": "31113",
	"%": "51245"
}
var letters = {}


func _init():
	for ch in FONT:
		var im = Image.create(3, 5, false, Image.FORMAT_RGBA8)
		for y in 5:
			for x in 3:
				if int(FONT[ch][y]) & (4 >> x):
					im.set_pixel(x, y, Color.WHITE)
		letters[ch] = ImageTexture.create_from_image(im)


func box(x, y, w, h, c):
	if w > 0 and h > 0:
		draw_rect(Rect2(round(x), round(y), round(w), round(h)), c)


func label(s, x, y, c = MILK, z = 1, center = false):
	var cursor = round(x - (s.length() * 4 - 1) * z * 0.5) if center else round(x)
	for ch in s.to_upper():
		if letters.has(ch):
			draw_texture_rect(letters[ch], Rect2(cursor, round(y), 3 * z, 5 * z), false, c)
		cursor += 4 * z


func plate(x, y, w, h, edge, fill = INK):
	for i in 2:
		var col = edge if i == 0 else fill
		box(x + 2, y + i, w - 4, h - i * 2, col)
		box(x + i, y + 2, w - i * 2, h - 4, col)
		box(x + 1, y + 1 + i, w - 2, h - 2 - i * 2, col)


func stamp(rows, x, y, palette, z = 1):
	for j in rows.size():
		var row = rows[j]
		var i = 0
		while i < row.length():
			var end = i + 1
			while end < row.length() and row[end] == row[i]:
				end += 1
			if row[i] != ".":
				box(x + i * z, y + j * z, (end - i) * z, z, palette[row[i]])
			i = end
