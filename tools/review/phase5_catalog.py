"""Return fire. Captures and cues come from tools/capture_phase5.gd."""
from catalog import ROOT

DIST = ROOT / "dist/phase5"
MEDIA = DIST / "media"
CLIPS = [
    ("blade-action", "Boomerang Blade", "Full speed", "Watch the blade turn pink. Cyan jumps both ways. Rose catches the return and throws again."),
    ("blade-counter", "Steal the return", "Slow motion", "Cyan clears the first pass, catches the returning blade and sends it back. Is the grab window clear?"),
    ("blade-risk", "Missed catch", "Slow motion", "Rose stays at the launch point. Does the returning blade give enough warning before the self-KO?"),
    ("lid-action", "Trash Can Lid", "Full speed", "Rose blocks three shots from the front, then gives up cover to throw the lid."),
    ("lid-counter", "Exposed back", "Slow motion", "Rose turns away. The next shot gets through. Check the shield silhouette from both sides."),
    ("lid-risk", "Return to sender", "Slow motion", "Cyan catches the thrown lid and throws it back. Can you tell who owns the lid after the grab?"),
]
CUES = [
    ("blade", "Blade launch", "Boomerang Blade", "The outward pass starts here. Compare with the turn cue."),
    ("return", "Blade reversal", "Boomerang Blade", "Listen for the change in pitch as the blade pauses and turns pink."),
    ("block", "Frontal block", "Trash Can Lid", "A hit against the guard. Does it sound different enough from a hit on a cat?"),
    ("lid", "Lid throw", "Trash Can Lid", "The guard drops as the lid leaves the cat’s paws."),
    ("empty", "Last round", "Live on main", "This double click plays after the last shot. The empty weapon stays in hand."),
    ("dry", "Empty trigger", "Live on main", "A fresh press of Fire on an empty weapon. Holding Fire stays quiet."),
]
ITEMS = {
    key: (MEDIA / f"{key}.gif", "Motion", title, speed, note)
    for key, title, speed, note in CLIPS
}
ITEMS.update({
    key: (MEDIA / f"{key}.wav", "Sound FX", title, sub, note)
    for key, title, sub, note in CUES
})
BATCHES = {1: ITEMS}
FRAMES = {key: 64 for key, *_ in CLIPS}
SHEETS = {key: MEDIA / f"{key}-frames.png" for key in FRAMES}
PAIRINGS = {}
