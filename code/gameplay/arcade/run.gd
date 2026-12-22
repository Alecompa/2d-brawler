extends RefCounted

const Delivery = preload("res://assets/arcade/delivery.gd")
const Ledger = preload("res://code/gameplay/arcade/ledger.gd")
const Encounter = preload("res://code/gameplay/arcade/encounter.gd")
const Ticket = preload("res://code/ui/arcade/ticket.gd")
const Train = preload("res://code/gameplay/train.gd")
const READY = 1.65
const VERDICT = 1.25

var ticket = Ticket.new()
var music = preload("res://code/gameplay/arcade/music.gd").new()
var settings = preload("res://code/ui/arcade/settings.gd").new()
var couch_looks
var couch_devices
var couch
var profile
var human
var tickets = RandomNumberGenerator.new()
var ledger
var stops
var mixed = true
var hard = false
var unlocked_now = false
var board_from = ""
var board_focus = 0
var board_hard = false
var board_offset = 0
var run_seed:
	set(value):
		run_seed = value
		stops = Delivery.generate(value, mixed)
var first
var retried
var error = ""
var stop
var route
var power = ""
var upper = ""
var zip_loss = false
var drill = false
var punches
var stamps
var ticks
var points
var high_path
var dropping
var outcome
var page
var confirming = false
var focus = 0
var fork_focus = 0
var age = 0.0


func enter(g, device = null):
	var i = g.devices.find_custom(func(id): return id != g.BOT)
	if g.net.role != "local" or i < 0 or g.missing() or g.arcade:
		return
	profile = g.collection.seats[i]
	ledger = Ledger.new(profile)
	human = g.devices[i]
	couch_looks = g.collection.looks
	couch_devices = g.devices
	couch = g.sim
	g.roster.home.borrow_seat(g)
	# Even a single seat needs a private looks array for the opponents.
	var skin = couch.party.skins[0]
	var color = couch.party.colors[0]
	var look = g.collection.looks[0]
	g.arcade = self
	g.sim = Encounter.new()
	g.sim.combat.preview = true
	g.sim.party.rules["Ghost cats"] = false
	g.sim.party.skins[0] = skin
	g.sim.party.colors[0] = color
	g.sim.party.colors[1] = 4 if color != 4 else 0
	g.sim.party.colors[2] = 3 if color != 3 else 2
	g.collection.looks = [look, g.Closet.EMPTY, g.Closet.EMPTY, g.Closet.EMPTY]
	g.sync_colors()
	open_ticket(g)
	if device != null and device >= 0:
		select_device(g, device)


func open_ticket(g):
	new_run(g)
	if ledger.stale:
		show(g, "stale")
	elif ledger.checkpoint:
		var c = ledger.checkpoint
		mixed = c.get("mixed", false)
		hard = c.get("hard", false)
		run_seed = c.seed
		route = c.route
		stamps = c.stamps
		punches = c.punches
		first = c.first
		ticks = c.ticks
		power = c.get("power", "")
		upper = c.get("upper", "")
		zip_loss = c.get("zip_loss", false)
		stop = ["yard", route, "train", power, "crane", upper, "rematch"][stamps - 1]
		show(g, "saved")


# Only the private Arcade seat can change inputs. Never take another
# player's controller when borrowing a seat from a shared couch.
func can_select_device():
	return couch_devices.size() == 1


func select_device(g, device):
	if not can_select_device() or (device >= 0 and device not in g.pads):
		return
	human = device
	g.devices[0] = human


func leave(g):
	g.mixer.restore_music()
	g.sim = couch
	g.collection.looks = couch_looks
	g.devices = couch_devices
	g.roster.home.restore(g)
	for i in range(g.devices.size() - 1, -1, -1):
		if g.devices[i] >= 0 and g.devices[i] not in g.pads:
			g.remove_seat(i)
	g.sync_colors()
	g.mode = "lobby"
	g.paused = false
	g.reset_view()
	g.arcade = null
	g.roster.home.go(g, "solo", 3)
	g.play("ui_back")


func show(g, next):
	error = ""
	fork_focus = 0
	page = next
	age = 0.0
	focus = 0
	confirming = false
	g.paused = false
	g.mode = "ticket"


func new_run(g, repeat_route = false):
	if not repeat_route:
		mixed = true
		var previous = run_seed
		run_seed = tickets.randi() & 0xffff
		if run_seed == previous:
			run_seed ^= 1
		route = ""
		power = ""
		upper = ""
	zip_loss = false
	drill = false
	g.sim.crane = null
	g.sim.roof = null
	g.sim.party.rules["Arena toys"] = true
	stop = "yard"
	punches = budget()
	unlocked_now = false
	first = 0
	retried = false
	ledger.new_best = false
	stamps = 0
	ticks = 0
	points = [0, 0]
	# Give the ticket a valid backdrop even before the first departure.
	g.devices = [human]
	g.sim.start(1, run_seed, Delivery.STOPS.yard.arena)
	g.reset_view()
	show(g, "intro")


func budget():
	return 1 if hard else 2


# Totals follow the stamps. Restoring a ticket never runs the award path.
func breakdown():
	return [1000 * stamps, 250 * first, 500 * punches if stamps == Delivery.LENGTH else 0]


func score():
	var awards = breakdown()
	return awards[0] + awards[1] + awards[2]


func rank_name():
	if stamps != Delivery.LENGTH:
		return "-"
	if punches < budget():
		return "C" if first <= stamps - 2 else "B"
	return "A" if zip_loss else "S"


func record_key():
	return (Ledger.NIGHT if hard else "") + route + "/" + power + "/" + upper


func fork():
	if stamps == 5:
		return stops.crane.exits
	return stops.train.exits if stamps == 3 else stops.yard.exits


func branch():
	if stamps == 5:
		return upper
	return power if stamps == 3 else route


func next_ticket():
	if stamps == 7:
		return "finale"
	if stamps == 6:
		return "rematch"
	if stamps == 5:
		return "boarding" if upper else "fork"
	if stamps == 4:
		return "boss"
	if stamps == 3:
		return "boarding" if power else "fork"
	if stamps == 2:
		return "duel"
	return "boarding" if route else "fork"


func save_and_quit(g):
	var data = {seed = run_seed, route = route, stamps = stamps, punches = punches, hard = hard, mixed = mixed,
		first = first, ticks = ticks, power = power, upper = upper, zip_loss = zip_loss}
	if not ledger.save(data):
		error = "Save failed / Still playing"
		return
	g.play("ui_punch")
	leave(g)


func start_stop(g, id):
	stop = id
	if id in stops.yard.exits:
		route = id
	elif id in stops.train.exits:
		power = id
	elif id in stops.crane.exits:
		upper = id
	points = [0, 0]
	exchange(g)


func exchange(g):
	error = ""
	var data = stops[stop]
	var s = g.sim
	var number = points[0] + points[1]
	var fight_seed = hash([Delivery.REVISION, run_seed, stop, number])
	g.devices = [human]
	for i in data.opponents.size():
		g.devices.append(g.BOT)
		s.party.skins[i + 1] = data.opponents[i][0]
	s.cause = ""
	s.shot_serial = 0
	s.crane = null
	s.roof = null
	s.party.rules["Arena toys"] = stop not in ["crane", "roof"]
	s.start(g.devices.size(), fight_seed, data.arena)
	if mixed and stop in ["orbit", "concert", "petal"]:
		# Break up the opening straight shot with a second, elevated approach.
		var seat = 1 if stop == "petal" else 0
		var f = s.floors[seat + 2]
		var p = s.players[seat]
		p.pos = Vector2((f[0] + f[2]) * 0.5, f[1])
		p.last_pos = p.pos
		p.home = p.pos
	if hard and stop in ["petal", "concert", "rematch"]:
		# Give both cats more room to react to the opening shot on Night Shift.
		var edge = 45 if stop == "petal" else 30
		var left = s.floors[2 if stop == "concert" else 0]
		var right = s.floors[3 if stop == "petal" else 1]
		for i in 2:
			var p = s.players[i]
			p.pos.x = left[0] + edge if i == 0 else right[2] - edge
			p.last_pos = p.pos
			p.home = p.pos
	if stop == "crane":
		s.crane = preload("res://code/gameplay/arcade/crane.gd").new()
		s.crane.hard = hard
		s.crane.setup(s, stops[power].reward)
	if stop == "roof":
		s.roof = preload("res://code/gameplay/arcade/rooftop.gd").new()
		s.roof.hard = hard
		s.roof.setup(s)
	if stop in ["train", "rematch"]:
		var gun = stops[upper if stop == "rematch" else route].reward
		s.players[0].gun = gun
		s.players[0].ammo = s.LOAD[gun]
		if hard:
			# Zip takes the rival ticket, including its guaranteed weapon.
			var offers = stops.crane.exits if stop == "rematch" else stops.yard.exits
			var other = offers[1 - offers.find(upper if stop == "rematch" else route)]
			s.players[1].gun = stops[other].reward
			s.players[1].ammo = s.LOAD[s.players[1].gun]
		dropping = false
		high_path = (hash([run_seed, "Zip"]) + number) % 2 == 0
	g.reset_view()
	for i in data.opponents.size():
		g.brains[i + 1] = g.Brain.new(hash([fight_seed, i]))
		g.brains[i + 1].level = mini(2, data.opponents[i][1] + int(hard))
	page = ""
	g.paused = false
	g.mode = "ready"
	g.timer = 1.0 if (retried or number > 0) and not s.boss else READY
	age = 0.0
	if stop in ["train", "rematch"]:
		g.play("zip_whistle")
	elif stop == "crane":
		g.play("crane_boot")
	elif stop == "roof":
		g.play("roof_entry")


func opponent(g, i, dt):
	var s = g.sim
	var p = s.players[i]
	var input = g.brains[i].controls(s, p, dt)
	# Zip commits to a visible lane before handing back to the normal brain.
	if stop == "train" and p.alive and p.bubble <= 0 and p.stun <= 0:
		if high_path and s.elapsed < 0.48:
			return s.JUMP | (s.LEFT if s.elapsed < 0.21 else 0) | (s.GRAB if s.elapsed == 0 else 0)
		# Stay committed until touchdown. An immediate dash cancels the fall
		# just below the roof, leaving Zip in the path of the sign.
		if dropping:
			dropping = not p.ground and p.warp <= 0
			if dropping:
				return s.DOWN
		if not high_path and s.elapsed < Train.Spec.END and p.pos.y == Train.Spec.ROOF:
			dropping = Train.evade(s, p)
			if dropping or g.brains[i].reaction > 0:
				return input
			return input & (s.GRAB | s.FIRE | s.UP | s.THROW)
	return input


func step(g, dt):
	if g.paused or settings.active(g) or confirming:
		return
	var before = age
	age += dt
	match g.mode:
		"ticket":
			if ticket.Art.type_tick(self, before):
				g.play("ui_type")
		"ready":
			g.timer -= dt
			if g.timer <= 0:
				g.mode = "play"
				g.play("round")
		"play":
			fight(g, g.controls(human), dt)
		"result":
			if g.sim.crane:
				g.sim.crane.age += 1
			if g.sim.roof:
				g.sim.roof.age += 1
			g.sim.finish_frame(dt)
			g.timer -= dt
			if g.timer <= 0:
				advance(g)


func fight(g, input, dt):
	var s = g.sim
	g.bits[0] = input
	for i in range(1, g.devices.size()):
		g.bits[i] = opponent(g, i, dt)
	ticks += 1
	s.tick(g.bits, dt)
	for event in s.events:
		if event[0].begins_with("crane_") or event[0].begins_with("roof_"):
			g.play(event[0])
		else:
			g.effect(event)
	# Resolve after the entire tick. No need to spectate two surviving rivals.
	if not s.done and s.players[0].alive:
		return
	outcome = s.winner if s.done else 1
	if outcome >= 0:
		points[mini(outcome, 1)] += 1
	g.mode = "result"
	g.timer = VERDICT


func advance(g):
	if drill and ((outcome == 0 and stop == "crane") or (outcome > 0 and not punches)):
		show(g, "drill_end")
		return
	if outcome < 0 or (stop == "train" and points.max() < 2):
		exchange(g)
	elif outcome != 0:
		show(g, "retry" if punches else "results")
	else:
		stamps += 1
		if not retried:
			first += 1
		retried = false
		g.play("ui_punch")
		if stop == "train":
			zip_loss = points[1] > 0
		if stop == "roof":
			show(g, "ending")
			g.play("roof_dawn")
			if not drill:
				var was_locked = not ledger.unlocked()
				if not ledger.record(record_key(), score(), ticks, run_seed, rank_name()):
					error = "Record could not be saved"
				unlocked_now = was_locked and ledger.unlocked()
		else:
			show(g, next_ticket())


func pause(g):
	if g.missing():
		settings.close(g)
	g.paused = true
	focus = 0
	confirming = false


func menu(g):
	if confirming:
		return "leave"
	if g.missing():
		return "missing"
	return "pause" if g.paused else page


func scores(g):
	board_from = page
	board_focus = focus
	board_hard = hard
	board_offset = 0
	show(g, "scores")


func close_scores(g):
	show(g, board_from)
	focus = board_focus
	age = 3.0


func choose(g, pad = null):
	var current = menu(g)
	var action = ticket.options(g, self)[focus]
	g.play("ui_pick")
	if current == "scores":
		if action == "Back":
			close_scores(g)
		elif action == "Next":
			board_offset += ticket.Board.PAGE_SIZE
			if board_offset >= ledger.leaders(board_hard).size():
				board_offset = 0
		else:
			board_hard = not board_hard
			board_offset = 0
			focus = 0
		return
	if current == "intro" and focus >= 4:
		if focus == 4:
			hard = not hard
			punches = budget()
			age = 0
		elif not ledger.toggle_uniform():
			error = "Outfit could not be saved"
		return
	if action == "Settings":
		settings.begin(g)
		return
	if pad != null and current not in ["leave", "missing"] and action not in ["Leave run", "Solo"]:
		select_device(g, pad)
	if action in ["Crane lab", "Roof lab"]:
		new_run(g)
		drill = true
		power = "orbit"
		show(g, "boss" if action == "Crane lab" else "finale")
		return
	if action == "Save + quit":
		save_and_quit(g)
		return
	match current:
		"saved":
			if focus == 1:
				show(g, "discard")
			elif ledger.save({}):
				show(g, next_ticket())
			else:
				error = "Resume failed / Save kept"
		"discard":
			if focus == 0:
				show(g, "saved")
			elif ledger.save({}):
				new_run(g)
			else:
				error = "Could not clear save"
		"stale":
			new_run(g)
		"report":
			show(g, "results")
			age = 2.0
			focus = 3
		"boarding":
			start_stop(g, branch())
		"ending":
			var record_error = error
			show(g, "drill_end" if drill else "results")
			error = record_error
		"rematch":
			start_stop(g, "rematch")
		"boss", "finale":
			if focus == 1:
				open_ticket(g)
			else:
				start_stop(g, "roof" if current == "finale" else "crane")
		"drill_end":
			if focus == 0:
				punches = budget()
				start_stop(g, stop)
			else:
				open_ticket(g)
		"leave":
			if focus == 1:
				leave(g)
			else:
				confirming = false
				focus = 0
		"intro":
			start_stop(g, "yard")
		"fork":
			start_stop(g, fork()[focus])
		"duel":
			start_stop(g, stops[route].exits[0])
		"results":
			if focus == 3:
				show(g, "report")
			elif focus == 2:
				leave(g)
			else:
				new_run(g, focus == 0)
		"pause", "retry", "missing":
			if current == "pause" and focus == 0:
				g.paused = false
				focus = 0
			elif punches and ((current == "retry" and focus == 0) or (
				current == "pause" and focus == 1 and g.mode in ["ready", "play"]
			)):
				retried = true
				punches -= 1
				start_stop(g, stop)
			else:
				confirming = true
				focus = 0


func handle(g, e):
	if settings.active(g):
		settings.input(g, e)
		return
	ticket.handle(g, self, e)
