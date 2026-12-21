extends RefCounted

const RATE = 30
const POST = 12
var library = preload("res://code/ui/replay_library.gd").new()
var game_number = 1
var recent = []
var best = []
var finish = []
var score = -1
var time = 0.0
var remaining = 0.0
var last_alive = 0
var map = -1
var post = 0
var last_round = 0
var automatic = false
var presented = false
var showing = false
var view = preload("res://code/ui/replay_view.gd").new()
var progress = 0.0
var best_hit = 0
var final_hit = 0
var finish_post = 0
var best_focus = Vector2.ZERO
var final_focus = Vector2.ZERO


func reset(rematch = false):
	if rematch:
		library.close()
	else:
		library.clear()
	recent.clear()
	best = []
	finish = []
	score = -1
	post = 0
	finish_post = 0
	last_alive = 0
	last_round = 0
	remaining = 0
	automatic = false
	presented = false
	showing = false


func record(g):
	var s = g.sim
	# A departing guest can become a bot before the clip plays. Keep the
	# marker type with the frame, without retaining local or network IDs.
	var bots = 0
	if s.potato.active or s.teams.active:
		for i in g.devices.size():
			if g.devices[i] == g.BOT:
				bots |= 1 << i
	return {
		map = s.map,
		bots = bots,
		potato = s.potato.snapshot(),
		teams = s.teams.snapshot() if s.teams.active else [],
		glitch = s.party.glitch,
		looks = g.collection.looks.duplicate(true),
		skins = s.party.skins.duplicate(),
		clock = g.clock_time,
		elapsed = s.elapsed,
		combat_values = s.combat.values.duplicate(),
		preview = s.combat.preview,
		movement_values = s.movement.values.duplicate(),
		movement_disabled = s.movement.disabled.duplicate(),
		players = s.players.duplicate(true),
		shots = s.shots.duplicate(true),
		loot = s.loot.duplicate(true),
		lifts = g.lifts.duplicate(),
		machines = s.machines.snapshot().duplicate(true),
		broken = s.scenery.broken,
		toy = s.party.toy_ready,
		sparks = g.sparks.slice(-40).duplicate(true),
		rings = g.rings.duplicate(true),
		zoom = g.camera.zoom,
		origin = g.camera.offset
	}


func sample(g, dt):
	var s = g.sim
	if g.mode == "lobby":
		if last_round or not library.clips.is_empty():
			reset()
		return
	if g.mode not in ["play", "result"] or g.paused or s.practice:
		return
	if last_round != s.round_no or map != s.map:
		library.store_round(game_number, last_round, best, best_hit, best_focus)
		game_number = g.series.games + 1
		last_round = s.round_no
		best = []
		score = -1
		recent.clear()
		post = 0
		last_alive = s.players.size()
		map = s.map
		remaining = 0
	remaining -= dt
	if remaining > 0:
		return
	remaining = maxf(0, remaining + 1.0 / RATE)
	var alive = 0
	var power = 0
	var focus = Vector2.ZERO
	for p in s.players:
		if p.alive:
			alive += 1
			power = maxi(power, roundi(p.v.length() / 150) + int(p.swing > 0) * 10)
		elif recent.is_empty() or recent.back().players[p.id].alive:
			focus = (p.pos - Vector2(0, 22)) * 0.25
	for shot in s.shots:
		if shot.thrown:
			power += 4
	if g.mode == "result" and post == 0 and finish_post == 0 and alive == last_alive:
		return
	var frame = record(g)
	recent.append(frame)
	if post > 0:
		best.append(frame)
		post -= 1
	if finish_post > 0:
		finish.append(frame)
		finish_post -= 1
	if recent.size() > 66:
		recent.pop_front()
	if alive < last_alive:
		var rank = power + s.shots.size() + 20 * (last_alive - alive)
		var final = (alive <= 1 or (s.teams.active and g.mode == "result")) and s.champion() >= 0
		if final:
			finish = recent.duplicate()
			final_hit = finish.size() - 1
			final_focus = focus
			finish_post = POST
		if rank > score:
			best = recent.duplicate()
			best_hit = best.size() - 1
			best_focus = focus
			post = POST
			score = rank
	last_alive = alive


func skip(e):
	if e is InputEventKey:
		return (
			e.pressed
			and not e.echo
			and e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_SPACE]
		)
	if e is InputEventJoypadButton:
		return e.pressed and e.button_index in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]
	return e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT


func update(g, dt):
	sample(g, dt)
	if g.ui.page == "Replay" and (g.mode != "over" or best.is_empty()):
		g.ui.open("")
	if g.mode != "over":
		automatic = false
		presented = false
	elif not presented:
		presented = true
		library.store_round(game_number, last_round, best, best_hit, best_focus)
		if (
			g.bindings.auto_replay
			and finish.size() >= 6
			and not g.paused
			and not g.debug
			and not g.audio_panel.opened
			and g.ui.page.is_empty()
		):
			automatic = true
			time = 0
	showing = automatic or (g.ui.page == "Replay" and not best.is_empty())
	if not showing:
		if library.index >= 0 or library.held != "":
			library.close()
		return
	if not automatic:
		if library.index < 0:
			library.select_clip(-1)
		if library.advance(dt):
			g.play("ui_move")
			time = 0
	var frames = finish if automatic else library.frames
	var hit = final_hit if automatic else library.clips[library.index].hit
	var start = maxi(0, hit - 32) if automatic else 0
	var lead = maxi(0, hit - start - 9)
	var duration = lead / 30.0 + (frames.size() - start - lead) / 18.0
	if time >= duration:
		if automatic:
			automatic = false
			showing = false
			return
		time = 0
	var index = start + minf(time * RATE, lead) + maxf(0, time - lead / 30.0) * 18
	progress = time / duration
	var focus = final_focus if automatic else library.clips[library.index].focus
	view.load_frame(
		g, frames[mini(int(index), frames.size() - 1)], focus, smoothstep(hit - 9, hit + 3, index)
	)
	time += dt


func draw(g):
	g.box(0, 0, 320, 13, g.INK)
	g.box(0, 166, 320, 14, g.INK)
	g.box(8, 4, 5, 5, g.PINK)
	g.label("FINAL KO" if automatic else "REPLAY", 17, 4, g.MILK)
	var pad = g.ui.pad_active(g)
	var action = "SKIP" if automatic else "BACK"
	g.prompts(
		[[("A" if automatic else "B") if pad else ("ENTER" if automatic else "ESC"), action]], 168
	)
	if not automatic:
		library.draw(g, pad)
	g.box(0, 178, 320 * progress, 2, g.GOLD)
