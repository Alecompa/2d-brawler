extends RefCounted

const Art = preload("res://code/rendering/arcade/ticket_art.gd")
const Ledger = preload("res://code/gameplay/arcade/ledger.gd")
const PAGE_SIZE = 4
var book
var leaders = []


func refresh(g):
	var i = g.devices.find_custom(func(id): return id != g.BOT)
	book = Ledger.new(g.collection.seats[i] if i >= 0 else 0)
	leaders = [book.leaders(false), book.leaders(true)]


func card(g):
	var saved = book.checkpoint
	var name = "The Last Delivery"
	if saved:
		name = "Resume %d/8" % (saved.stamps+1)
		if saved.get("hard",false):
			name = "Night " + name
	g.label(name,228,88,g.GOLD,2,true)
	for j in 2:
		var y = 102+j*20
		var c = g.PALETTE[4] if j else g.MINT
		g.plate(156,y,145,19,c,g.NAVY)
		g.label("NIGHT" if j else "DAY",161,y+7,c)
		if leaders[j]:
			var b = leaders[j][0]
			g.label(b.rank,193,y+5,g.GOLD,2,true)
			g.label(str(b.score),224,y+5,g.MILK,2,true)
			g.label(Art.time_text(b.ticks),277,y+7,c,1,true)
		else:
			var line = "8 stops / 1 delivery"
			if j:
				line = "Hard / 1 retry" if book.unlocked() else "Clear Day to unlock"
			g.label(line,236,y+7,g.MILK,1,true)


static func draw(g,r):
	var rows = r.ledger.leaders(r.board_hard)
	var c = g.PALETTE[4] if r.board_hard else g.MINT
	g.label("Night Shift" if r.board_hard else "Day Shift",160,6,g.GOLD,2,true)
	g.plate(10,23,300,107,c,g.INK)
	var who = "Guest" if r.profile < 0 else "P%d" % (r.profile + 1)
	g.label(who + (" / Session bests" if r.profile < 0 else " / Personal bests"), 20, 29, c)
	g.label("Rank",160,29,c,1,true)
	g.label("Points",203,29,c,1,true)
	g.label("Time",266,29,c,1,true)
	if rows.size() > PAGE_SIZE:
		var page = 1 + r.board_offset / PAGE_SIZE
		g.label("%d / %d" % [page, ceili(float(rows.size()) / PAGE_SIZE)], 287, 8, g.DIM, 1, true)
	if rows.is_empty():
		g.label("No deliveries yet",160,64,g.MILK,2,true)
		g.label("Finish all eight stops",160,82,g.GOLD,2,true)
		return
	for i in mini(PAGE_SIZE,rows.size()-r.board_offset):
		var b = rows[i+r.board_offset]
		var y = 39+i*22
		g.box(14,y,292,20,g.NAVY)
		g.label("%02d" % (r.board_offset+i+1),19,y+5,g.GOLD,2)
		g.label(b.route,41,y+3,g.MILK)
		g.label("No. %04X" % b.seed,41,y+12,g.DIM)
		g.label(b.rank,160,y+5,c,2,true)
		g.label(str(b.score),203,y+5,g.MILK,2,true)
		g.label(Art.time_text(b.ticks),266,y+5,g.MILK,2,true)
