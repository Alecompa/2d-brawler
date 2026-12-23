extends Node

# Reads a recorded match as text, one JSON object per line, so a script or an
# agent can follow what a player did. With a display it also saves pictures.
const Tape = preload("res://code/replay/tape.gd")
const Stage = preload("res://code/replay/stage.gd")
const Arenas = preload("res://assets/maps/arenas.gd")
const Combat = preload("res://code/gameplay/combat.gd")
const KEYS = ["left", "right", "up", "down", "jump", "grab", "fire", "dash", "throw", "meow"]
const STATES = ["ground", "crouch", "strafe", "glide", "slide", "dash", "flop", "limp", "clinging", "diving"]
var game
var options
var out


func _init(g, chosen):
	game = g
	options = chosen


func _ready():
	run.call_deferred()


func run():
	var tree = get_tree()
	var path = Tape.find(options.file, options.folder)
	var info = Tape.scan(path, true) if path else null
	if info == null or info.parts.is_empty():
		printerr("No readable recording for ", options.file, " in ", options.folder)
		tree.quit(1)
		return
	if options.out:
		out = FileAccess.open(options.out, FileAccess.WRITE)
		if out == null:
			printerr("Cannot write ", options.out)
			tree.quit(1)
			return
	say({"recording": info.number, "file": info.path, "rounds": info.rounds, "seconds": seconds(info.ticks), "marks": info.marks})
	var picked = []
	for i in info.parts.size():
		if options.round == 0 or info.parts[i].round == options.round:
			picked.append(i)
			# A round longer than two minutes is stored in several parts.
			var row = summary(info.parts[i])
			row.marks = marks(info, i)
			row.part = i + 1
			say(row)
	if options.round and picked.is_empty():
		printerr("This recording has no round ", options.round)
		tree.quit(1)
		return
	if options.round:
		for i in picked:
			follow(info.parts[i], marks(info, i))
			if options.pictures:
				await photograph(path, i, info.parts[i])
	if out:
		out.close()
	tree.quit()


func say(row):
	var text = JSON.stringify(row)
	if out:
		out.store_line(text)
	else:
		print(text)


static func seconds(ticks):
	return snappedf(ticks / Tape.Codec.RATE, 0.01)


static func pressed(bits):
	return Array(KEYS).filter(func(name): return bits & (1 << KEYS.find(name)))


static func gun(id):
	return Combat.NAMES[id] if id >= 0 and id < Combat.NAMES.size() else null


# The marks of one part, with the numbers the viewer shows.
static func marks(info, index):
	var out = []
	for n in info.spots.size():
		if info.spots[n].part == index:
			out.append({"mark": n + 1, "at": info.spots[n].tick / Tape.Codec.RATE})
	return out


static func summary(part):
	var kos = []
	for e in part.events:
		if e[1][0] == "ko":
			kos.append({"at": seconds(e[0]), "seat": e[1][2] + 1})
	return {
		"round": part.round, "game": part.game, "arena": Arenas.NAMES[part.map], "seats": part.seats,
		"seconds": seconds(part.ticks), "kos": kos,
		"duel_rules": part.get("duel", [false])[0], "rules_off": part.duel[2] if part.has("duel") else []
	}


# Positions at the chosen interval. Buttons and events are listed when they
# happen, so nothing falls between two rows.
func follow(part, spots):
	var reader = Tape.Codec.Reader.new(part.frames, part.count)
	var from = roundi(options.from * Tape.Codec.RATE)
	var to = roundi(options.to * Tape.Codec.RATE) if options.to > 0 else part.ticks
	var pace = maxi(part.stride, roundi(options.every * Tape.Codec.RATE))
	var heard = 0
	var held = part.seats.map(func(_seat): return 0)
	for tick in range(0, mini(to, part.ticks - 1) + 1):
		var row = {}
		for i in part.seats.size():
			var bits = Tape.bits_at(part, i, tick)
			if bits != held[i] and tick >= from:
				if not row.has("keys"):
					row.keys = {}
				row.keys[str(i + 1)] = pressed(bits)
			held[i] = bits
		while heard < part.events.size() and part.events[heard][0] <= tick:
			if tick >= from:
				if not row.has("events"):
					row.events = []
				row.events.append(part.events[heard][1].map(plain))
			heard += 1
		for spot in spots:
			if roundi(spot.at * Tape.Codec.RATE) == tick:
				row.mark = spot.mark
		if tick >= from and (tick - from) % pace == 0:
			row.merge(moment(part, reader, tick))
		if not row.is_empty() and tick >= from:
			row.at = seconds(tick)
			say(row)


static func plain(value):
	return [roundi(value.x), roundi(value.y)] if value is Vector2 else value


static func moment(part, reader, tick):
	var frame = reader.value(clampi(tick / part.stride, 0, reader.frames.size() - 1))
	var cats = []
	for p in Stage.dictionaries(frame[14], part.fields):
		if not p.alive:
			cats.append(null)
			continue
		cats.append({
			"pos": plain(p.pos), "v": plain(p.v), "face": p.face, "gun": gun(p.gun), "ammo": p.ammo,
			"state": STATES.filter(func(key): return p.get(key, 0))
		})
	return {
		"mode": Tape.VIEWS[frame[4]],
		"cats": cats,
		"shots": frame[16].map(func(s): return {"owner": s[4] + 1, "gun": gun(s[3]), "pos": plain(s[1]), "v": plain(s[2]), "thrown": bool(s[5])}),
		"loot": frame[15].filter(func(item): return item[1] >= 0 and item[2] <= 0).map(func(item): return {"gun": gun(item[1]), "pos": plain(item[0])})
	}


func photograph(path, index, part):
	if DisplayServer.get_name() == "headless":
		printerr("Pictures need a display. Drop --headless, for example under xvfb-run.")
		return
	DirAccess.make_dir_recursive_absolute(options.pictures)
	game.muted = true
	game.theater.open(game, path)
	game.theater.select(game, index)
	game.theater.playing = false
	var last = options.to if options.to > 0 else part.ticks / Tape.Codec.RATE
	var at = options.from
	while at <= last and at * Tape.Codec.RATE < part.ticks:
		game.theater.seek(game, roundi(at * Tape.Codec.RATE))
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var name = "%s/r%02d-%06.2f.png" % [options.pictures, part.round, at]
		get_viewport().get_texture().get_image().save_png(name)
		say({"picture": name, "at": snappedf(at, 0.01)})
		at += maxf(options.every, 1.0 / 60)
	game.theater.close(game)
