extends RefCounted

const Book = preload("res://code/ui/collection.gd")
const ROWS = ["Profile","Set","Fur","Head","Face","Body","Tail","Voice","Victory"]
var seat = -1
var profile = -1
var row = 1
var draft = []
var preset = 0
var device = -1
var warning = ""
var preview = preload("res://code/ui/podium.gd").new()

func open(g,i):
	if i < 0 or i >= g.devices.size():
		return false
	var guest = g.net.role == "client"
	if (guest and i != g.net.own) or (not guest and g.devices[i] < -2):
		return false
	seat = i
	device = g.net.pad if guest else g.devices[i]
	profile = g.collection.seats[i]
	row = 1
	load_draft(g.collection.looks[i])
	return true

func load_draft(look):
	draft = look.duplicate()
	warning = ""
	preset = -1
	for id in 9:
		if Book.preset(id).slice(0,5) == draft.slice(0,5):
			preset = id
			break

func voice(g,i,id):
	var index = g.sim.party.skins[i] if not id else 7 + Book.OPTIONS[5].find(id)
	g.play("meow" + str(index))

func select_set(id):
	preset = id
	var parts = Book.preset(id)
	for j in 5:
		draft[j] = parts[j]


func cycle(g,d):
	warning = ""
	if row == 0:
		for step in 5:
			profile = posmod(profile+1+d,5)-1
			if profile < 0 or profile == g.collection.seats[seat] or profile not in g.collection.seats:
				break
		load_draft(Book.EMPTY if profile < 0 else g.collection.profiles[profile].look)
	elif row == 1:
		select_set(posmod(maxi(preset,0)+d,Book.NAMES.size()))
	else:
		var j = row-2
		var ids = Book.OPTIONS[j]
		draft[j] = ids[posmod(ids.find(draft[j])+d,ids.size())]
		if j == 5:
			voice(g,seat,draft[j])
		load_draft(draft)

func apply(g):
	for id in draft:
		if not g.collection.owned(profile,id):
			warning = Book.NAMES[id] + " locked"
			return
	var book = g.collection
	if profile != book.seats[seat]:
		book.bind_seat(g,seat,profile)
	book.looks[seat] = draft.duplicate()
	if g.net.role == "client":
		g.net.dress.rpc_id(1,PackedByteArray(draft),-1,-1)
		if profile >= 0:
			book.profiles[profile].look = draft.duplicate()
			book.save()
	else:
		book.remember(g,seat,false)
	seat = -1
	g.play("ui_pick")

func handle(g,e):
	if g.mode != "lobby" or g.roster.title or g.ui.page or g.net.panel or g.net.editing or g.debug or g.audio_panel.opened:
		seat = -1
		return false
	var pad = e is InputEventJoypadButton or e is InputEventJoypadMotion
	if seat < 0:
		var id = -99
		if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_C,KEY_K]:
			id = -2 if e.keycode == KEY_C else -1
		elif e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_LEFT_STICK:
			id = e.device
		if id == -99:
			return false
		if g.net.role == "client":
			return id == g.net.pad and open(g,g.net.own)
		return open(g,g.devices.find(id))
	if pad and e.device != device:
		return true
	var n = g.ui.nav(e)
	if e is InputEventKey and e.pressed:
		n = g.roster.WASD.get(e.keycode,n)
	if e is InputEventMouseButton and e.pressed:
		var pt = g.source_point(e.position)
		if e.button_index == MOUSE_BUTTON_RIGHT:
			n = g.ui.CANCEL
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if Rect2(147,24,164,117).has_point(pt):
				row = floori((pt.y-24)/13)
				cycle(g,-1 if pt.x < 229 else 1)
			elif Rect2(148,148,75,18).has_point(pt):
				n = g.ui.CANCEL
			elif Rect2(231,148,79,18).has_point(pt):
				n = g.ui.OKAY
	if n == g.ui.CANCEL:
		seat = -1
	elif n == g.ui.OKAY:
		apply(g)
	elif n in [g.ui.UP,g.ui.DOWN]:
		warning = ""
		row = posmod(row + (1 if n == g.ui.DOWN else -1),ROWS.size())
	elif n in [g.ui.LEFT,g.ui.RIGHT]:
		cycle(g,1 if n == g.ui.RIGHT else -1)
	return true

func value(i):
	if i == 0:
		return "Guest" if profile < 0 else "Player %d" % (profile+1)
	if i == 1:
		return Book.NAMES[preset] if preset >= 0 else "Custom"
	return (Book.VOICES if i == 7 else Book.POSES if i == 8 else Book.NAMES)[draft[i-2]]

static func padlock(g, x, y, color):
	g.stamp([".###.", "#...#", "#...#", "#####", "##.##", "#####"], x, y, {"#": color})


func locked_item(book):
	for id in draft:
		if not book.owned(profile, id):
			return id
	return 0


func draw(g):
	if seat < 0 or g.mode != "lobby" or seat >= g.devices.size():
		return
	var b = g.collection
	var c = g.COLORS[seat]
	var cat = g.sim.party.skins[seat]
	if profile >= 0 and profile != b.seats[seat] and b.profiles[profile].cat >= 0:
		cat = b.profiles[profile].cat
	var id = maxi(preset,0) if row < 2 else draft[row-2]
	var blocked = locked_item(b)
	if blocked and b.owned(profile, id):
		id = blocked
	var grey = Color("acacb4")
	g.box(0,0,320,180,g.INK)
	g.label("P%d / WARDROBE" % (seat+1),10,7,c,2)
	g.label("TRY ON ANY LOOK",308-59,10,g.DIM)
	g.plate(9,24,130,117,g.VIOLET,g.NAVY)
	for i in 12:
		g.box(12+i*10,103,7,1,g.VIOLET)
	g.grey_preview = blocked != 0
	if row == 8:
		preview.elapsed = fmod(g.clock_time,preview.LOOP)
		preview.dancer(g,seat,74,102,0,draft)
	else:
		g.model_cat(draft,cat,c,77,102+roundi(sin(4*g.clock_time)),3)
	g.grey_preview = false
	g.label(g.sim.party.CATS[cat],74,30,c,1,true)
	if blocked:
		g.label(Book.NAMES[id],74,110,grey,2,true)
		padlock(g, 50, 127, g.GOLD)
		g.label("LOCKED",78,128,g.GOLD,1,true)
	else:
		g.label(value(row),74,110,g.MILK,2,true)
		g.label("OWNED",74,128,g.MINT,1,true)
	for i in ROWS.size():
		var y = 24+i*13
		var item = draft[i-2] if i >= 2 else maxi(preset,0) if i == 1 else 0
		var locked = not b.owned(profile, item)
		var selected = row == i
		var hot = selected and not locked
		g.box(147,y,164,12,c if selected else g.NAVY)
		if locked:
			g.box(148,y+1,162,10,Color("282831") if selected else g.NAVY)
			padlock(g, 214, y+3, grey)
		g.label(ROWS[i],153,y+4,g.INK if hot else g.DIM)
		g.label("<",201,y+4,g.INK if hot else c)
		g.label(value(i),255,y+4,grey if locked else g.INK if hot else g.MILK,1,true)
		g.label(">",302,y+4,g.INK if hot else c)
	var p = Book.fresh() if profile < 0 else b.profiles[profile]
	var info = "Guest / no saving" if profile < 0 else "%d min played" % (p.ticks/7200)
	if id >= 3:
		info = "%d/%d min + %d/%d %s" % [mini(p.ticks/7200,Book.MINUTES[id]),Book.MINUTES[id],mini(p.counts[id],Book.GOALS[id]),Book.GOALS[id],Book.FEATS[id]]
	g.label(warning if warning else info,74,154,g.PINK if warning else g.GOLD,1,true)
	g.box(148,148,75,18,g.NAVY)
	g.box(231,148,79,18,Color("34343f") if blocked else c)
	g.label("B BACK" if g.ui.pad_input else "ESC BACK",185,154,g.MILK,1,true)
	if blocked:
		padlock(g, 249, 153, grey)
		g.label("LOCKED",274,154,grey,1,true)
	else:
		g.label("A APPLY" if g.ui.pad_input else "ENTER APPLY",270,154,g.INK,1,true)
	g.label("UP/DOWN SLOT   LEFT/RIGHT CHANGE   FINISH MATCHES TO SAVE PROGRESS",160,171,g.DIM,1,true)
