extends RefCounted

# Stay with the same cue over retries and between exchanges. A manual skip
# from Audio lasts until the next district. Reuse the game's music player
# so mute, volume, track name and adaptive pitch always describe what plays.
var region = ""
var pending = ""
var gain = 1.0


func theme(r):
	if r.page == "ending" or (r.stamps == r.Delivery.LENGTH and not r.drill):
		return "Lantern Run"
	if r.drill:
		return "Signal Rush" if r.page == "finale" or r.stop == "roof" else "Slag Hammer"
	match r.stamps:
		0, 1:
			return "Voltage Alley" if r.hard else "Mango Static"
		2:
			return "Midnight Express"
		3:
			return "Satellite Fever"
		4:
			return "Slag Hammer"
		5, 6:
			return "Mango Static" if r.hard else "Voltage Alley"
	return "Signal Rush"


func update(g, r, dt):
	var m = g.mixer
	if m.tracks.is_empty():
		return
	var desired = theme(r)
	if desired != region:
		region = desired
		pending = desired if desired != m.title and m.tracks.has(desired) else ""
	if g.audio_panel.opened:
		pending = ""
	var duck = g.paused or r.settings.active(g) or r.page == "ending" and r.age < 1.8
	var target = 0.26 if duck else 0.68 if g.mode == "ticket" else 1.0
	gain = move_toward(gain, 0.0 if pending else target, dt * (2.8 if pending else 1.6))
	if pending and gain == 0:
		m.play_song(pending)
		pending = ""
	m.music.volume_db = maxf(-100.0, m.gain("Music") + linear_to_db(maxf(0.00001, gain)))
