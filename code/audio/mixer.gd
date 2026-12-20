extends Node

const Synth = preload("res://code/audio/synth.gd")
const TRACKS = {
	"Voltage Alley": "res://assets/audio/music/voltage_alley.mp3",
	"Midnight Express": "res://assets/audio/music/midnight_express.mp3",
	"Lantern Run": "res://assets/audio/music/lantern_run.mp3",
	"Slag Hammer": "res://assets/audio/music/slag_hammer.mp3",
	"Satellite Fever": "res://assets/audio/music/satellite_fever.mp3"
}
const DEFAULTS = {"Master": 85, "Music": 42, "Effects": 85}
var levels = DEFAULTS.duplicate()
var settings_path = "user://audio.cfg"
var autoplay = AudioServer.get_driver_name() != "Dummy"
var music = AudioStreamPlayer.new()
var sounds = {}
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
	add_child(music)
	add_child(save_timer)
	save_timer.one_shot = true
	save_timer.timeout.connect(save_settings)
	var cfg = ConfigFile.new()
	if cfg.load(settings_path) == OK:
		for key in levels:
			var value = cfg.get_value("volume", key, levels[key])
			if typeof(value) == TYPE_INT:
				levels[key] = clampi(value, 0, 100)
		muted = cfg.get_value("volume", "muted", false) == true
	apply_mix()
	if not autoplay:
		return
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


func play_effect(key):
	if not muted and levels.Master > 0 and levels.Effects > 0:
		sounds[key].play()


func gain(key):
	var level = levels.Master * levels[key] * 0.0001
	return -100.0 if muted or level <= 0 else linear_to_db(level)


func apply_mix():
	music.volume_db = gain("Music")
	music.stream_paused = muted or levels.Master == 0 or levels.Music == 0
	for player in sounds.values():
		player.volume_db = gain("Effects")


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
	if save_timer.time_left > 0:
		save_settings()
