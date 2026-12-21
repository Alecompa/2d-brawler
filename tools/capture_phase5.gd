extends SceneTree

# Staged inputs into the fixed-step simulation. Capture the ordinary arena
# renderer without player tags or the results banner obscuring the exchange.
const Synth = preload("res://code/audio/synth.gd")
const Sim = preload("res://code/gameplay/match.gd")
const DIR = "res://dist/phase5"
const DT = 1.0 / 120.0
const FRAMES = 64
# Simulation ticks per clip. Keep both actions at game speed and give
# catches, the opening behind a guard and self-hits a slower second look.
const TICKS = {
	"blade-action": 307,
	"blade-counter": 216,
	"blade-risk": 202,
	"lid-action": 307,
	"lid-counter": 210,
	"lid-risk": 194
}
const Escapes = preload("res://tools/escape_clips.gd")
const Gear = preload("res://tools/gear_clips.gd")
const Hazards = preload("res://tools/hazard_clips.gd")
const Matchups = preload("res://tools/matchup_clips.gd")
const Tricks = preload("res://tools/trick_clips.gd")
const Final = preload("res://tools/final_clips.gd")
const BATCHES = [null, Escapes, Gear, Hazards, Matchups, Tricks, Final]
const CUES = [
	["blade", "return", "block", "lid", "empty", "dry"],
	["rocket", "detonate", "orb", "swap"],
	["magnet", "snatch", "well", "burst"],
	["sizzle", "shock", "bubble", "trap", "plink"],
	["blop"],
	["coil", "perfect", "riposte", "stomp", "flop", "spring", "alarm", "crush"],
	[]
]
var g


func selected(i):
	var args = Array(OS.get_cmdline_user_args())
	return (
		not args.any(func(arg): return arg.begins_with("--batch")) or "--batch%d" % (i + 1) in args
	)


func _initialize():
	run.call_deferred()


func export_cues():
	for sub in ["frames", "media"]:
		if (
			DirAccess.make_dir_recursive_absolute(
				ProjectSettings.globalize_path(DIR.path_join(sub))
			)
			!= OK
		):
			return false
	var cues = []
	for i in CUES.size():
		if selected(i):
			cues.append_array(CUES[i])
	for key in cues:
		var path = ProjectSettings.globalize_path(DIR.path_join("media/%s.wav" % key))
		if Synth.cue(key).save_to_wav(path) != OK:
			return false
	return true


func stage(s, name):
	var blade = name.begins_with("blade")
	s.combat.preview = true
	s.party.rules["Arena toys"] = false
	s.party.rules["Ghost cats"] = false
	s.party.skins = [0, 2, 1, 3] if blade else [5, 4, 0, 1]
	s.start(2, 73, s.Arenas.SHRINE if blade else 0)
	s.loot.clear()
	s.scenery.broken = 65535
	for p in s.players:
		p.pos = Vector2(416 + 308 * p.id, 224) if blade else Vector2(124 + 280 * p.id, 366)
		p.last_pos = p.pos
		p.face = 1 if p.id == 0 else -1
		p.aim = Vector2(p.face, 0)
		if p.id == 0:
			p.gun = s.Combat.BOOMERANG if blade else s.Combat.LID
			p.ammo = 1
		elif not blade and name != "lid-risk":
			p.gun = 0
			p.ammo = s.LOAD[0]
	seed(72)


func controls(name, t):
	var a = 0
	var b = 0
	match name:
		"blade-action":
			if t in [34, 206]:
				a = Sim.FIRE
			if t == 157:
				a = Sim.GRAB
			if t in [58, 59, 106, 107]:
				b = Sim.JUMP
		"blade-counter":
			if t == 20:
				a = Sim.FIRE
			if t in [44, 45]:
				b = Sim.JUMP
			if t == 104:
				b = Sim.GRAB
			if t == 144:
				b = Sim.FIRE
		"blade-risk":
			if t == 24:
				a = Sim.FIRE
			if t in [48, 49, 96, 97]:
				b = Sim.JUMP
		"lid-action":
			if t in [34, 82, 130]:
				b = Sim.FIRE
			if t == 205:
				a = Sim.FIRE
		"lid-counter":
			if t in [26, 126]:
				b = Sim.FIRE
			if t >= 100 and t < 106:
				a = Sim.LEFT
		"lid-risk":
			if t == 28:
				a = Sim.THROW
			if t == 49:
				b = Sim.GRAB
			if t == 108:
				b = Sim.THROW
	return [a, b]


func expected(name, seen, winner):
	match name:
		"blade-action":
			return (
				winner == 0 and seen.count("blade0") == 2 and "return0" in seen and "catch0" in seen
			)
		"blade-counter":
			return winner == 1 and "return0" in seen and "catch1" in seen and "blade1" in seen
		"blade-risk":
			return winner == 1 and "return0" in seen and seen.count("jump1") == 2
		"lid-action":
			return winner == 0 and seen.count("block0") == 3 and "lid0" in seen
		"lid-counter":
			return winner == 1 and seen.count("block0") == 1
		"lid-risk":
			return winner == 1 and "lid0" in seen and "catch1" in seen and "lid1" in seen
	return false


func record(s, name):
	var batch = null
	for source in BATCHES:
		if source and name in source.TICKS:
			batch = source
			break
	if batch:
		batch.stage(s, name)
	else:
		stage(s, name)
	var duration = batch.TICKS[name] if batch else TICKS[name]
	if g:
		g.reset_view()
		g.clock_time = 3.2
	var seen = []
	var tick = 0
	var view = Rect2i(79, 18, 160, 64) if name.begins_with("blade") else Rect2i(5, 55, 120, 54)
	if batch == Escapes:
		view = Escapes.VIEWS[name]
	elif batch:
		view = batch.view(name)
	for i in FRAMES:
		# A staging window losing focus should not put the Pause panel in the clip.
		if g:
			g.paused = false
		var until = roundi((i + 1) * float(duration) / FRAMES)
		while tick < until:
			if not s.done:
				s.tick(batch.controls(name, tick) if batch else controls(name, tick), DT)
				for event in s.events:
					seen.append(event[0] + str(event[2]))
					if g:
						g.effect(event)
			else:
				s.finish_frame(DT)
			tick += 1
			if g:
				g._process(DT)
		if g:
			await RenderingServer.frame_post_draw
			var image = root.get_texture().get_image()
			image.resize(320, 180, Image.INTERPOLATE_NEAREST)
			var path = DIR.path_join("frames/%s-%02d.png" % [name, i])
			if image.get_region(view).save_png(path) != OK:
				return false
	print(name, "  ", seen, " winner ", s.winner)
	return batch.expected(s, name, seen) if batch else expected(name, seen, s.winner)


func run():
	var check = "--check" in OS.get_cmdline_user_args()
	var s = Sim.new()
	if not check:
		if DisplayServer.get_name() == "headless" or not export_cues():
			push_error("Phase 5 capture requires a display and writable output folder")
			quit(1)
			return
		g = load("res://scenes/arena.tscn").instantiate()
		g.bindings.path = "user://clip-%d.cfg" % OS.get_process_id()
		g.mixer.settings_path = g.bindings.path
		root.add_child(g)
		g.set_process(false)
		g.set_physics_process(false)
		g.set_process_input(false)
		g.muted = true
		root.size = Vector2i(960, 540)
		await process_frame
		g.roster.title = false
		g.devices = [-2]
		g.camera.dynamic = false
		g.mode = "play"
		s = g.sim
	var failures = 0
	var clips = []
	for i in BATCHES.size():
		if selected(i):
			clips.append_array(BATCHES[i].TICKS.keys() if BATCHES[i] else TICKS.keys())
	if clips.is_empty():
		push_error("No such review batch")
		quit(1)
		return
	for name in clips:
		if not await record(s, name):
			push_error("Unexpected outcome or write failure for " + name)
			failures += 1
	if g:
		g.free()
		await create_timer(0.25).timeout
	quit(failures)
