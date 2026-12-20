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
