extends RefCounted

const LABELS = {"Button mapping": "Bindings", "Controller guide": "Pad guide"}
const TUNING = ["Tune", "Combat", "Move", "Camera", "Duel"]


static func rect(i, count, compact = false):
	if compact:
		return Rect2(2 + i * 26, 2, 25, 12)
	var w = 248 / count
	return Rect2(161 - w * count / 2 + i * w, 5, w - 2, 17)


static func draw(g, pages, current, pad, compact = false):
	if not compact:
		g.prompts([["LB" if pad else "[", ""]], 10, 29)
		g.prompts([["RB" if pad else "]", ""]], 10, 294)
	for i in pages.size():
		var name = pages[i]
		var active = current == i
		var r = rect(i, pages.size(), compact)
		var x = r.position.x
		var y = r.position.y + (0 if active else 3)
		var w = r.size.x
		var h = r.end.y - y
		var ink = g.INK if active else g.MILK
		var fill = g.MINT if active else g.NAVY
		g.plate(x, y, w, h, g.MINT if active else g.VIOLET, fill)
		if active:
			g.box(x, y + h - 3, w, 4, fill)
		var text = LABELS.get(name, name)
		var icon = not compact and text in g.ICONS
		var left = roundi(x + (w - text.length() * 4 - (7 if icon else 0)) * 0.5)
		var baseline = y + floori((h - 5) * 0.5)
		if icon:
			g.icon(text, left, baseline, g.INK if active else g.PALETTE[g.roster.ACCENTS[text]])
		g.label(text, left + (7 if icon else 0), baseline, ink)
