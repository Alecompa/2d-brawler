extends Node

const Synth = preload("res://code/audio/synth.gd")
const TRACKS = {
	"Voltage Alley": "res://assets/audio/music/voltage_alley.mp3",
	"Midnight Express": "res://assets/audio/music/midnight_express.mp3",
	"Lantern Run": "res://assets/audio/music/lantern_run.mp3",
	"Slag Hammer": "res://assets/audio/music/slag_hammer.mp3",
	"Satellite Fever": "res://assets/audio/music/satellite_fever.mp3",
	"Mango Static": "res://assets/audio/music/mango_static.mp3",
	"Signal Rush": "res://assets/audio/music/signal_rush.mp3"
}
const DEFAULTS = {
	"Master": 85,
	"Music": 42,
	"Weapons": 85,
	"Effects": 85,
	"Voices": 75,
	"Ambience": 48,
	"Menus": 60
}
const BEDS = {
	3: "res://assets/audio/ambience/switchyard.wav",
	5: "res://assets/audio/ambience/sky_market.wav",
	9: "res://assets/audio/ambience/orbit_nine.wav",
}
var ambience = AudioStreamPlayer.new()
var beds = {}
var district = -1
var fade = 0.0
var suspended = false
var levels = DEFAULTS.duplicate()
var settings_path = "user://audio.cfg"
var autoplay = AudioServer.get_driver_name() != "Dummy"
var music = AudioStreamPlayer.new()
var sounds = {}
var coils = []
var tracks = {}
var remaining = []
var title = ""
var muted = false:
	set(value):
		muted = value
		if is_node_ready():
			apply_mix()
var rng = RandomNumberGenerator.new()
var save_timer = Timer.new()


func _ready():
	sounds = Synth.build(self)
	for seat in 4:
		coils.append(Synth.player_for(self, sounds.coil.stream))
	sounds.victory.finished.connect(restore_music)
	add_child(music)
	add_child(ambience)
	add_child(save_timer)
	save_timer.one_shot = true
	save_timer.timeout.connect(save_settings)
	var cfg = ConfigFile.new()
	if cfg.load(settings_path) == OK:
		for key in levels:
			var fallback = levels[key]
			if key in ["Weapons", "Voices", "Menus"]:
				fallback = cfg.get_value("volume", "Effects", fallback)
			var value = cfg.get_value("volume", key, fallback)
			if typeof(value) == TYPE_INT:
				levels[key] = clampi(value, 0, 100)
		muted = cfg.get_value("volume", "muted", false) == true
	apply_mix()
	if not autoplay:
		return
	for id in BEDS:
		var file = BEDS[id]
		var clip = (
			AudioStreamWAV.load_from_file(file) if FileAccess.file_exists(file) else load(file)
		)
		if clip and clip.get_length() > 0:
			clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
			clip.loop_end = roundi(clip.get_length() * clip.mix_rate)
			beds[id] = clip
		else:
			push_warning("Could not load " + file)
	for song in TRACKS:
		var path = TRACKS[song]
		# A freshly unzipped project can run before the editor imports the MP3s.
		var stream: AudioStreamMP3
		if FileAccess.file_exists(path):
			stream = AudioStreamMP3.new()
			stream.data = FileAccess.get_file_as_bytes(path)
		else:
			stream = load(path)
		if stream and stream.get_length() > 0:
			stream.loop = false
			tracks[song] = stream
		else:
			push_warning("Could not load " + path)
	music.finished.connect(next_song)
	next_song()


func next_song():
	if tracks.is_empty():
		return
	if remaining.is_empty():
		remaining = tracks.keys()
	# Don't repeat the final song when a new shuffle begins.
	var pool = remaining.duplicate()
	if pool.size() > 1:
		pool.erase(title)
	play_song(pool[rng.randi_range(0, pool.size() - 1)])


func play_song(song):
	if not tracks.has(song):
		return
	remaining.erase(song)
	title = song
	music.stream = tracks[title]
	music.play()
	apply_mix()


func update_music(sim, mode, paused, adaptive, clock_time, dt):
	var pitch = 1.0
	if adaptive:
		if mode == "ready" and sim.party.glitch:
			pitch = 0.70 if int(clock_time * 9) % 2 else 1.24
		elif sim.slow > 0:
			pitch = 0.76
		elif mode == "play" and not paused and intense(sim):
			pitch = 1.08
		elif mode == "lobby":
			pitch = 0.96
	music.pitch_scale = move_toward(music.pitch_scale, pitch, dt * 0.6)


static func intense(sim):
	if sim.party.glitch:
		return true
	var alive = 0
	for p in sim.players:
		if p.boost > 0:
			return true
		if p.alive:
			alive += 1
	return sim.players.size() > 2 and alive <= 2


func update_ambience(map_id, paused, dt):
	if beds.is_empty():
		return
	var target = map_id if map_id in beds else -1
	if district != target:
		fade = move_toward(fade, 0.0, dt * 5)
		if fade == 0:
			ambience.stop()
			district = target
			if district >= 0:
				ambience.stream = beds[district]
				ambience.volume_db = -100
				ambience.play()
	elif district >= 0 and not paused:
		fade = move_toward(fade, 1.0, dt * 2.5)
	suspended = paused
	apply_ambience()


func apply_ambience():
	ambience.volume_db = maxf(-100, gain("Ambience") + linear_to_db(maxf(0.00001, fade)))
	ambience.stream_paused = suspended or muted or levels.Master == 0 or levels.Ambience == 0


func stop_victory():
	sounds.victory.stop()
	restore_music()


func restore_music():
	music.volume_db = gain("Music")


static func channel(key):
	if key == "victory":
		return "Music"
	if key.begins_with("meow"):
		return "Voices"
	if key.begins_with("ui_"):
		return "Menus"
	if (
		key.begins_with("fire")
		or (
			key
			in [
				"empty",
				"dry",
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
				"plink",
				"rocket",
				"detonate",
				"orb",
				"swap",
				"blade",
				"return",
				"lid",
				"block",
				"slash",
				"swing",
				"hook",
				"bank",
				"bonk",
				"boom",
				"stick",
				"toss",
				"flyby",
				"fuse",
				"urgent"
			]
		)
	):
		return "Weapons"
	return "Effects"


# Follow replicated charge state so a missed packet cannot leave a coil ringing.
func update_coils(s, active):
	for seat in coils.size():
		var p = s.players[seat] if active and seat < s.players.size() else null
		var voice = coils[seat]
		if (
			not p
			or not p.alive
			or p.gun != s.Combat.MAGNET
			or p.wind <= 0
			or muted
			or levels.Master == 0
			or levels.Weapons == 0
		):
			if voice.playing:
				voice.stop()
		elif not voice.playing:
			voice.volume_db = gain("Weapons")
			voice.play(p.wind * s.Combat.Gear.LATCH_TIME)


func play_effect(key):
	if not muted and levels.Master > 0 and levels[channel(key)] > 0:
		if key == "victory":
			music.volume_db = gain("Music") - 18
		sounds[key].play()


func gain(key):
	var level = levels.Master * levels[key] * 0.0001
	return -100.0 if muted or level <= 0 else linear_to_db(level)


func apply_mix():
	music.volume_db = gain("Music") - (18 if sounds.victory.playing else 0)
	music.stream_paused = muted or levels.Master == 0 or levels.Music == 0
	apply_ambience()
	for key in sounds:
		sounds[key].volume_db = gain(channel(key))


func change(key, value):
	levels[key] = clampi(roundi(value), 0, 100)
	apply_mix()
	save_timer.start(0.3)


func toggle_mute():
	muted = not muted
	save_timer.start(0.3)


func save_settings():
	var cfg = ConfigFile.new()
	for key in levels:
		cfg.set_value("volume", key, levels[key])
	cfg.set_value("volume", "muted", muted)
	if cfg.save(settings_path) != OK:
		push_warning("Could not save audio preferences")


func _exit_tree():
	music.stop()
	ambience.stop()
	if save_timer.time_left > 0:
		save_settings()
