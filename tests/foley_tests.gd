extends SceneTree

const Synth = preload("res://code/audio/synth.gd")
const WEAPONS = [
	"fire0", "fire1", "fire2", "fire3", "fire4", "fire5", "slash", "swing", "fire8", "hook"
]
var failures = 0


func check(ok, what):
	if not ok:
		push_error(what)
		failures += 1


func _initialize():
	run.call_deferred()


func check_levels(key, stream):
	var pcm = stream.data
	var peak = 0
	var energy = 0.0
	for i in range(0, pcm.size(), 2):
		var value = pcm.decode_s16(i)
		peak = maxi(peak, absi(value))
		energy += value * value
	var rms = sqrt(energy / (pcm.size() / 2)) / 32768.0
	check(peak < 0.36 * 32768, key + " needs headroom for overlapping voices")
	check(rms > 0.04 and rms < 0.13, key + " outside the effects mix range")
	check(pcm.decode_s16(0) == 0 and pcm.decode_s16(pcm.size() - 2) == 0, key + " edge clicks")
	check(pcm == Synth.cue(key).data, key + " preview mismatch")


func run():
	var game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://foley-%d.cfg" % OS.get_process_id()
	game.mixer.settings_path = game.bindings.path
	game.mixer.autoplay = false
	root.add_child(game)
	var sim = game.sim
	var sounds = game.mixer.sounds
	var distinct = []
	for key in Synth.cue_keys():
		var stream = sounds[key].stream
		check_levels(key, stream)
		var fingerprint = hash(stream.data)
		check(fingerprint not in distinct, key + " duplicates another cue")
		distinct.append(fingerprint)
	check(Synth.Performances.CALLS.size() == sim.party.CATS.size() + 4, "Every cat has a voice")
	for skin in sim.party.CATS.size():
		sim.party.skins[0] = skin
		game.effect(["meow", Vector2.ZERO, 0])
		var voice = sounds["meow" + str(skin)]
		check(voice.playing and voice.stream.get_length() <= 0.6, "Voice fits the mouth animation")
	# The last shot and the empty cue share the weapons channel.
	check(
		game.mixer.channel("empty") == "Weapons" and game.mixer.channel("dry") == "Weapons",
		"Ammo mixer"
	)
	for gun in WEAPONS.size():
		sim.start(2, 14, 0)
		var p = sim.players[0]
		p.gun = gun
		p.ammo = 1
		p.aim = Vector2.LEFT
		sim.combat.fire(sim, p)
		for event in sim.events:
			game.effect(event)
		# Melee and the grapple never empty. A thrown bomb leaves the paw.
		var spent = (
			p.gun == gun and p.ammo == 1
			if sim.Combat.endless(sim, gun)
			else p.gun < 0
			if gun == sim.Combat.BOMB
			else p.gun == gun and p.ammo == 0 and sounds.empty.playing
		)
		check(spent and sounds[WEAPONS[gun]].playing, sim.GUNS[gun] + " cue")
	sim.combat.preview = true
	for key in [
		"coil",
		"magnet",
		"snatch",
		"well",
		"burst",
		"sizzle",
		"shock",
		"bubble",
		"trap",
		"blop",
		"plink"
	]:
		check(game.mixer.channel(key) == "Weapons", key + " channel")
		game.effect([key, Vector2.ZERO, 0, Vector2.RIGHT, 0])
		check(sounds[key].playing, key + " cue")
	sim.start(2, 73, 0)
	var thief = sim.players[0]
	thief.gun = sim.Combat.MAGNET
	thief.wind = 0.3
	game.mixer.update_coils(sim, true)
	check(
		game.mixer.coils[0].playing and not game.mixer.coils[1].playing, "Coil follows active seat"
	)
	thief.wind = 0.0
	game.mixer.update_coils(sim, true)
	check(not game.mixer.coils[0].playing, "Broken link cuts off audio")
	for key in ["rocket", "detonate", "orb", "swap"]:
		check(game.mixer.channel(key) == "Weapons", key + " channel")
		game.effect([key, Vector2.ZERO, 0, 152.5 if key == "detonate" else Vector2.RIGHT])
		check(sounds[key].playing, key + " preview cue")
	for key in ["blade", "return", "lid", "block"]:
		check(game.mixer.channel(key) == "Weapons", key + " channel")
		if key in ["blade", "lid"]:
			sim.start(2, 14, 0)
			var thrower = sim.players[0]
			thrower.gun = sim.Combat.BOOMERANG if key == "blade" else sim.Combat.LID
			thrower.ammo = 1
			sim.combat.fire(sim, thrower)
			for event in sim.events:
				game.effect(event)
			check(thrower.gun == -1, "The weapon itself leaves the hand")
		else:
			game.effect([key, Vector2.ZERO, 0, Vector2.RIGHT])
			check(
				game.rings.back().kind == key and game.rings.back().outgoing == Vector2.RIGHT,
				key + " direction"
			)
		check(sounds[key].playing, key + " cue")
	game.mode = "ready"
	game.timer = 0
	game.step_game(1.0 / 120)
	check(sounds.round.playing, "Play round cue at kickoff")
	for key in ["catch", "bank", "ko", "boom", "bonk"]:
		game.effect([key, Vector2.ZERO, 0])
		check(sounds[key].playing, key + " cue")
	for sound in sounds.values():
		sound.stop()
	game.free()
	await create_timer(0.25).timeout
	print("Foley checks: %d cues, %d failures" % [distinct.size(), failures])
	quit(1 if failures else 0)
