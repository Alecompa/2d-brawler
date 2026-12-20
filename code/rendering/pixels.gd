extends Node2D

const INK = Color("08071b")
const NAVY = Color("191537")
const VIOLET = Color("514283")
const DIM = Color("a097cf")
const MILK = Color("f4ffff")
const GOLD = Color("ffdd51")
const MINT = Color("35ffe2")
const PINK = Color("ff359c")
const PALETTE = [
	Color("ff507e"),
	Color("3eeaff"),
	Color("ffcb43"),
	Color("afff5b"),
	Color("c095ff"),
	Color("ff8943"),
	Color("43ffb0"),
	MILK
]
var COLORS = PALETTE.slice(0, 4)

const FONT = preload("res://assets/art/font.gd").FONT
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
