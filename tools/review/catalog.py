"""Ordered review queue. Paths are explicit so only published previews are served."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIST = ROOT / "dist/phase4"
MEDIA = DIST / "media"
MUSIC = ROOT / "assets/audio/music"

CLIPS = [
    ("cat-panic", "Bomb panic", "A lit bomb or sticky charge gets close. Watch the fur and ears as the threat passes."),
    ("cat-fall", "Free fall", "A long drop above 620 units per second. Check the face and paws against the scrolling background."),
    ("cat-nap", "Catnap", "Four seconds idle and unarmed. The clip skips the wait. Does the resting pose still read as a live player?"),
    ("cat-win", "Surprise win", "After the last knockout, the surviving cat realises it won. Check the transition into celebration."),
    ("impact-bonk", "Bat return", "Half speed · A pink burst marks the instant a bat sends a shot back."),
    ("impact-catch", "Midair catch", "Half speed · A mint diamond closes around a successfully caught weapon."),
    ("impact-bank", "Bank shot", "Half speed · Sparks fan in the direction of the ricochet. Follow the bullet after it hits the floor."),
]
TRACKS = [
    ("lantern_run", "Lantern Run", "Petal Pass · 136 BPM", "Plucked strings trade phrases with a breathy flute. Listen for room around the bow and katana."),
    ("slag_hammer", "Slag Hammer", "Cinder Pit · 148 BPM", "Gated bass and half-time hammer blows. Check that the metallic rhythm leaves room for bombs."),
    ("satellite_fever", "Satellite Fever", "Orbit Nine · 120 BPM", "Octave bass, syncopated chords and a floating stereo bell line. Try the hook on headphones."),
]
CUES = [
    ("fire0", "Blaster", "A quick falling pulse leaves room for the next shot."),
    ("fire1", "Bow", "Two detuned strings release into a rush of air."),
    ("fire2", "Bomb", "A pin click and a short launch whistle."),
    ("fire3", "Scatter", "A broad blast followed by a pump click."),
    ("fire4", "Double", "Two cracks, 31 milliseconds apart. Compare with Scatter."),
    ("fire5", "Ricochet", "A rising chirp at launch contrasts with the descending bank ping."),
    ("slash", "Katana", "A cut through the air with a ringing steel tail."),
    ("swing", "Bat swing", "A low whoosh before contact. Compare with Bat hit."),
    ("fire8", "Sticky", "Two wet, bubbling pops distinguish the sticky charge."),
    ("hook", "Grapple", "A cable flick followed by a slowing ratchet."),
    ("round", "Round start", "A three-note C–G–C call with a bass hit at the start of play."),
    ("catch", "Catch", "A pair of bright notes confirms a successful catch."),
    ("bank", "Ricochet bounce", "A descending metallic ping on reflection."),
    ("ko", "Knockout", "A falling arcade triplet closes an elimination."),
    ("boom", "Explosion", "A half-second rumble under the blast."),
    ("bonk", "Bat hit", "A hollow impact when a bat connects or a blade cuts a shot."),
]
ITEMS = {}
for key, name, note in CLIPS:
    ITEMS[key] = (MEDIA / (key + ".gif"), "Motion", name, "Cat animation" if key.startswith("cat") else "Combat effect", note)
for key, name, sub, note in TRACKS:
    ITEMS[key] = (MUSIC / (key + ".mp3"), "Music", name, sub, note)
for i, (key, name, note) in enumerate(CUES):
    ITEMS[key] = (MEDIA / (key + ".wav"), "Sound FX", name, "Weapon" if i < 10 else "Match cue", note)

AMBIENCE = ROOT / "assets/audio/ambience"
BATCH_TWO = {
    "cat-flinch": (MEDIA / "cat-flinch.gif", "Motion", "Close shave", "Cat animation",
                   "A bullet just misses. Can you spot the ears flatten and spring back without losing sight of the shot?"),
    "cat-meow": (MEDIA / "cat-meow.gif", "Motion", "Speak up", "Cat animation",
                 "Watch the paws lift and mouth open with the meow. Try the same pose in the match with voice volume up."),
    "cat-heft": (MEDIA / "cat-heft.gif", "Motion", "Heavy lifting", "Revised · Nori",
                 "Both eyes now shift one pixel right after the regrip. Step between frames 7 and 8, then compare 40 with 1."),
    "mango_static": (MUSIC / "mango_static.mp3", "Music", "Mango Static", "Sky Market · 116 BPM",
                     "Offbeat keys weave through the melody. Skip to 0:33 for the chime break and compare it with the market wind bells."),
    "signal_rush": (MUSIC / "signal_rush.mp3", "Music", "Signal Rush", "Switchyard · 144 BPM",
                    "Listen for the paired wheel clacks and the signal call answering the square lead at 0:13."),
    "sky_market": (AMBIENCE / "sky_market.wav", "Ambience", "Wind bells", "Sky Market",
                   "Glass chimes swing above the crowd at 0:01 and 0:10. Check whether they compete with the track."),
    "switchyard": (AMBIENCE / "switchyard.wav", "Ambience", "Last train", "Switchyard",
                   "A distant horn at 0:03, a passing motor and a receding rail squeal. Does the train stay in the background?"),
    "orbit_nine": (AMBIENCE / "orbit_nine.wav", "Ambience", "Airlock", "Orbit Nine",
                   "A turbine circles beneath the telemetry. Listen for the vent at 0:06 and the seam as the loop repeats."),
    "flyby": (MEDIA / "flyby.wav", "Sound FX", "Near miss", "Weapon warning",
              "A short whistle accompanies the flinch. A passing volley triggers one cue."),
    "fuse": (MEDIA / "fuse.wav", "Sound FX", "Fuse tick", "Weapon warning",
             "The shortest live fuse ticks four times per second. Compare this single tick with the urgent version."),
    "urgent": (MEDIA / "urgent.wav", "Sound FX", "Final ticks", "Weapon warning",
               "One octave higher for the last 0.45 seconds. In the match this repeats ten times per second."),
    "ui_move": (MEDIA / "ui_move.wav", "Sound FX", "Move", "Menu",
                "A tiny click follows the cursor. Try moving quickly through the lobby to check for fatigue."),
    "ui_pick": (MEDIA / "ui_pick.wav", "Sound FX", "Confirm", "Menu",
                "Listen for a clear confirmation when you select an option."),
    "ui_back": (MEDIA / "ui_back.wav", "Sound FX", "Back", "Menu",
                "Compare this exit sound with Confirm. Can you tell them apart with your eyes closed?"),
}
PAIRINGS = {"sky_market": "mango_static", "switchyard": "signal_rush", "orbit_nine": "satellite_fever"}
FRAMES = {"cat-heft": 40, "podium": 80, "finish": 48, "replay": 48}
SHEETS = {key: MEDIA / (key + "-frames.png") for key in FRAMES}
BATCH_THREE = {
    # Carry the original key so the prior request stays attached to the revised asset.
    "cat-heft": BATCH_TWO["cat-heft"],
    "podium": (MEDIA / "podium.gif", "Motion", "Curtain call", "Podium",
               "The winner tosses the crown, second place claps and the bronze cat wipes away a tear. Check the crown landing at 0.8 seconds."),
    "victory": (MEDIA / "victory.wav", "Music", "Nine lives", "Podium · 150 BPM",
                "A two-bar victory theme. In the game the arena track dips for the fanfare and comes back when the last bell fades."),
}
CALLS = [
    ("Byte", "Two quick digital syllables with a downward answer."),
    ("Miso", "One soft arch that settles into a low purr."),
    ("Vex", "A sharp pickup and a raspy upward call."),
    ("Pip", "Two tiny chirps, each higher than the last."),
    ("Ghost", "A wavering call with a quieter echo."),
    ("Tank", "A low, grainy growl. Check it on small speakers."),
    ("Nori", "A warm two-part call that dips at the end."),
    ("Pixel", "Three staccato notes climbing like an arcade pickup."),
]
for index, (name, note) in enumerate(CALLS):
    key = f"meow{index}"
    BATCH_THREE[key] = (MEDIA / (key + ".wav"), "Voices", name, "Meow", note)

BATCH_FOUR = {
    "cat-heft": BATCH_THREE["cat-heft"],
    "finish": (MEDIA / "finish.gif", "Motion", "Knockout", "Petal Pass · Live",
               "Watch the final shot land. The burst takes the victim’s colour. The short hold and two-pixel kick affect presentation only."),
    "replay": (MEDIA / "replay.gif", "Motion", "Final replay", "Petal Pass · Playback",
               "The same hit from the replay camera. Check that you can follow the shot and still see both cats as the camera moves in."),
}
SCREENS = [
    ("lobby", "Four local players", "Lobby", "Two pads and two keyboards. P1 owns the menu, P2 and P3 are picking colours, and P4 is choosing a cat."),
    ("guest", "Guest view", "Lobby", "Staged guest view from P3. Only your card has arrows. The other markers show which row each friend last edited."),
    ("arena", "Arena rotation", "Lobby", "Numbered picks show play order. Gold marks the row you are browsing."),
    ("rules", "Match rules", "Lobby", "Check the selected rule, its value and the tabs. Click the left or right arrow on a value to adjust it."),
    ("bots", "Bot seats", "Lobby", "Choose a level before adding a bot. Each occupied bot seat has its own level and remove action."),
    ("settings", "Settings", "Menu", "Audio and display come first. The shoulder hints change with the active input."),
    ("display", "Finish options", "Settings", "Final replay and hit effects start on. Rumble starts off. Try each separately in a one-round match."),
    ("controller-guide", "Controller guide", "Settings", "Check the button diagram and action list. Move left or right between the two actions below."),
    ("button-mapping", "Remap controls", "Settings", "Choose the layout, then an action. A cancel button appears while waiting for input."),
    ("mixer", "Audio mixer", "Settings", "The mixer keeps the lobby dimmed. Use the sliders, pad directions or arrow keys."),
    ("join", "Join by address", "Network", "The keypad takes clicks, keyboard input and pad directions. The displayed address is an example."),
    ("pause", "Pause", "Match", "Resume is the default. Settings and Tuning return to the paused match."),
]
for key, title, sub, note in SCREENS:
    BATCH_FOUR["ui-" + key] = (DIST / "finale" / (key + ".png"), "UI", title, sub, note)

BATCHES = {2: BATCH_TWO, 3: BATCH_THREE, 4: BATCH_FOUR}
ITEMS = {**BATCH_FOUR, **BATCH_THREE, **BATCH_TWO, **ITEMS}
