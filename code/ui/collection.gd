extends RefCounted

# A future platform adapter can subscribe without parsing the podium text.
signal outfit_unlocked(profile_index: int, outfit_id: int)

# Stable indices in the save file and protocol. Append new entries.
const NAMES = ["Original", "Big Break", "Night Market", "Live Wire", "Paper Ronin", "Moonwalk", "Foundry", "Hot Streak", "Box Royalty"]
const SLOTS = ["fur", "head", "face", "body", "tail", "voice", "victory"]
const OPTIONS = [
	[0,1,2,3,4,7], [0,2,4,5,6,8], [0,3,8], [0,1,2,3,4,5,6,7,8],
	[0,1,3,5,6,7], [0,3,4,6,8], [0,3,4,6,8]
]
# Each part shares its unlock ID with the outfit it came from.
const PARTS = [
	{1: "Tabby", 2: "Calico", 3: "Circuit", 4: "Tuxedo", 7: "Tiger"},
	{2: "Ramen bowl", 4: "Paper helm", 5: "Space visor", 6: "Steel helm", 8: "Box crown"},
	{3: "Cyber eye", 8: "Glasses"},
	{1: "Bomber", 2: "Kimono", 3: "Tech suit", 4: "Ronin sash", 5: "Space suit",
	 6: "Armour", 7: "Hoodie", 8: "Box tunic"},
	{1: "Fluffy", 3: "Lightning", 5: "Ghost", 6: "Robot", 7: "Flame"}
]
const VOICES = ["Original","","","Deep","Tiny","","Robotic","","Dramatic"]
const POSES = ["Original","","","Nap","Groom","","Flex","","Breakdance"]
const MINUTES = [0,0,0,10,25,45,60,90,120]
const GOALS = [0,0,0,50,3,10,10,5,15]
const FEATS = ["","","","attacks","melee KOs","wall jumps","steals","match wins","matches"]
const EMPTY = [0,0,0,0,0,0,0]
var profiles = []
var seats = [-1,-1,-1,-1]
var looks = [EMPTY,EMPTY,EMPTY,EMPTY]
var path = "user://wardrobe.cfg"
var writable = true
var ticks = 0
var token = ""
var notice = ""
var unlock_pending = false

static func original(look):
	return not (look[0] or look[1] or look[2] or look[3] or look[4])

static func preset(id):
	var parts = EMPTY.duplicate()
	for j in 5:
		if id in OPTIONS[j]:
			parts[j] = id
	return parts

static func clean(parts):
	var out = EMPTY.duplicate()
	if parts is Array or parts is PackedByteArray:
		for j in mini(parts.size(), SLOTS.size()):
			if parts[j] is int and parts[j] in OPTIONS[j]:
				out[j] = parts[j]
	return out

static func fresh():
	return {"look":EMPTY.duplicate(), "cat":-1, "color":-1, "ticks":0, "last":"", "counts":[0,0,0,0,0,0,0,0,0]}

func _init():
	for i in 4:
		profiles.append(fresh())

func owned(profile, id):
	if id < 3:
		return true
	if profile < 0:
		return false
	var p = profiles[profile]
	return p.ticks >= MINUTES[id] * 7200 and p.counts[id] >= GOALS[id]

func restore():
	if path.is_empty():
		return
	var cfg = ConfigFile.new()
	var found = false
	for file in [path, path + ".bak"]:
		if not FileAccess.file_exists(file):
			continue
		if cfg.load(file) != OK:
			writable = false
			continue
		if cfg.get_value("format", "version", 0) != 1:
			writable = false
			return
		found = true
		break
	if not found:
		return
	for i in 4:
		var data = cfg.get_value("players", str(i), {})
		if not data is Dictionary:
			continue
		var p = profiles[i]
		for key in ["cat","color","ticks"]:
			var n = data.get(key)
			if n is int and n >= 0 and (key == "ticks" or n < 8):
				p[key] = n
		if data.get("last") is String:
			p.last = data.last
		if data.get("counts") is Array:
			for j in mini(9, data.counts.size()):
				if data.counts[j] is int:
					p.counts[j] = maxi(0, data.counts[j])
		p.look = clean(data.get("look"))
		for j in SLOTS.size():
			if not owned(i,p.look[j]):
				p.look[j] = 0

func save():
	if path.is_empty():
		return
	if not writable:
		notice = "Save protected - session only"
		return
	var cfg = ConfigFile.new()
	cfg.set_value("format","version",1)
	for i in 4:
		cfg.set_value("players",str(i),profiles[i])
	var file = ProjectSettings.globalize_path(path)
	if cfg.save(file + ".tmp") != OK:
		notice = "Wardrobe save failed"
		return
	if FileAccess.file_exists(file) and DirAccess.rename_absolute(file,file + ".bak") != OK:
		notice = "Wardrobe backup failed"
		return
	if DirAccess.rename_absolute(file + ".tmp",file) != OK:
		notice = "Wardrobe save failed"

func remove(i):
	seats.remove_at(i)
	seats.append(-1)
	looks.remove_at(i)
	looks.append(EMPTY)

func bind_seat(g,i,profile):
	seats[i] = profile
	looks[i] = EMPTY if profile < 0 else profiles[profile].look.duplicate()
	if profile >= 0:
		var p = profiles[profile]
		if g.net.role == "client":
			g.net.dress.rpc_id(1,PackedByteArray(looks[i]),p.cat,p.color)
		else:
			if p.cat >= 0:
				g.sim.party.skins[i] = p.cat
			if p.color >= 0:
				g.select_color(i,p.color)

func join(g,i):
	for j in 4:
		if j not in seats:
			bind_seat(g,i,j)
			return

func remember(g,i,save_color = true):
	if seats[i] < 0:
		return
	var p = profiles[seats[i]]
	p.cat = g.sim.party.skins[i]
	if save_color or p.color < 0:
		p.color = g.sim.party.colors[i]
	p.look = looks[i].duplicate()
	save()

func begin():
	unlock_pending = false
	notice = ""
	ticks = 0
	token = Crypto.new().generate_random_bytes(12).hex_encode()

func finish(g):
	if token.is_empty() or g.sim.practice or g.sim.lab or g.devices.size() < 2:
		return
	var winner = g.sim.champion()
	for i in g.devices.size():
		var a = g.sim.party.stats[i]
		var won = winner == i or g.sim.teams.allies(i, winner)
		var gains = [0,0,0,a[0],a[4],a[1],a[2],int(won),1]
		if g.devices[i] <= g.net.REMOTE:
			g.net.credit.rpc_id(g.net.REMOTE - g.devices[i],token,ticks,gains)
		elif g.devices[i] != g.BOT:
			credit(i,token,ticks,gains)
	token = ""

func credit(i,key,played,gains):
	if i < 0 or i >= 4 or seats[i] < 0 or gains.size() != 9 or played < 0:
		return
	var who = seats[i]
	var p = profiles[who]
	if p.last == key:
		return
	var before = range(9).filter(func(id): return owned(who,id))
	p.last = key
	p.ticks += played
	for id in range(3,9):
		p.counts[id] += maxi(0,gains[id])
		if id not in before and owned(who,id):
			notice += "P%d +%s  " % [i+1,NAMES[id]]
			unlock_pending = true
			outfit_unlocked.emit(who, id)
	save()
