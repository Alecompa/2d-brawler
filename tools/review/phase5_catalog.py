"""Phase 5 review. Captures and cues come from tools/capture_phase5.gd."""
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
RETURN_FIRE = {key for key, *_ in CLIPS + CUES}
CLIPS += [
    ("rocket-action", "Rocket rescue", "Full speed", "Rose fires down while falling, lands back on the ledge and takes a second shot. Watch how far the recoil pushes Rose."),
    ("rocket-counter", "Bat the rocket", "Slow motion", "Cyan swings into the missile. The returning rocket can now hit Rose. Does the exhaust make the reversal easy to see?"),
    ("rocket-risk", "Too close", "Slow motion", "Rose fires into the platform underfoot. The blast still reaches Rose on the way up. Compare with the airborne shot in Rocket rescue."),
    ("ball-action", "Teleport Ball", "Full speed", "Follow the violet brackets. Rose swaps behind Cyan just before the volley. The ball drops where Rose stood."),
    ("ball-counter", "Move the target", "Slow motion", "Cyan bats the ball away. Rose still teleports, but the destination shifts to the left edge of the ledge. Watch the brackets change sides."),
    ("ball-risk", "Ambush", "Slow motion", "Cyan waits by the marker with a katana. Can you tell when Rose will arrive from the shrinking bar?"),
]
CUES += [
    ("rocket", "Rocket ignition", "Rocket Launcher", "A short thump leads into a rising motor as the rocket accelerates."),
    ("detonate", "Impact blast", "Rocket Launcher", "Listen for the sharp crack and low rumble. Is it distinct from a regular bomb?"),
    ("orb", "Ball launch", "Teleport Ball", "A rising sequence marks the throw. Compare it with the arrival sound."),
    ("swap", "Position swap", "Teleport Ball", "A pitch drop and a bright chord mark the instant the cat changes places."),
]
ESCAPES = {key for key, *_ in CLIPS + CUES} - RETURN_FIRE
CLIPS += [
    ("magnet-action", "Magnet Gun", "Full speed", "Rose pulls the blaster from Cyan’s paws and fires it back. The magnet drops at the shooter’s feet."),
    ("magnet-counter", "Jump the beam", "Slow motion", "Cyan clears the pulse and keeps the blaster. Is the miss easy to distinguish from a successful steal?"),
    ("magnet-risk", "Live delivery", "Slow motion", "A bomb crosses the beam. The magnet reels it in with the fuse still ticking. Cyan keeps the weapon."),
    ("gravity-action", "Gravity Cannon", "Full speed", "Rose gathers two shots and a loose weapon, then fires the bundle back. Watch the green field and the orbiting shots."),
    ("gravity-counter", "Behind the field", "Slow motion", "Cyan jumps and dashes past the open side. A shot from behind gets through the field."),
    ("gravity-risk", "Bomb through the field", "Slow motion", "The field can stop blaster fire. A live bomb passes through and detonates during the charge."),
    ("ball-charge", "Charged throw", "Teleport Ball revision", "Hold Fire or Throw to move the target from 360 to 720 units. Rose releases at full charge and swaps across the entire lane."),
]
CUES += [
    ("magnet", "Magnetic pulse", "Magnet Gun", "Two tones sweep past each other. Compare the pulse with the latch on a successful steal."),
    ("snatch", "Weapon latch", "Magnet Gun", "A metal snap and rising chime confirm the gun changed paws. Can you pick it out over the pulse?"),
    ("well", "Gravity wind-up", "Gravity Cannon", "A low hum and a rising pulse build toward full charge. Listen for the warning before release."),
    ("burst", "Gravity discharge", "Gravity Cannon", "A sharp crack drops into a low thump when the field releases its contents."),
]
STOLEN_GEAR = {key for key, *_ in CLIPS + CUES} - RETURN_FIRE - ESCAPES
CLIPS += [
    ("tuna-action", "Electric Tuna", "Full speed", "Watch which decks light up across the gap in Switchyard. Rose jumps before the last pulse and Cyan stays grounded."),
    ("tuna-counter", "Break contact", "Slow motion", "Both cats leave the metal before the countdown runs out. Is the warning clear enough with sound off?"),
    ("tuna-risk", "Short circuit", "Slow motion", "Cyan jumps. Rose stays on the charged floor and takes the hit from their own fish."),
    ("bubble-action", "Bubble Gun", "Full speed", "Cyan floats until the shell bursts on its own. Watch how long the trap takes and where Cyan lands."),
    ("bubble-counter", "Three taps", "Slow motion", "Cyan taps Jump three times. Watch the dots above the shrinking bubble and compare the escape height with the full ride."),
    ("bubble-risk", "Friendly fire", "Slow motion", "A third cat shoots the bubble and frees Cyan. The first shot breaks the shell and leaves the cat unharmed."),
    ("magnet-radius", "Over the shoulder", "Magnet Gun revision", "Rose faces away and still takes the blaster. The pulse now checks a short radius in every direction."),
    ("magnet-wood", "Wood stays put", "Magnet Gun revision", "The bat stays in Cyan’s paws. A live bomb pulls in from behind Rose. Its fuse keeps ticking."),
    ("gravity-crown", "One shot at the crown", "Gravity Cannon revision", "Rose takes the cannon from the top of Petal Pass. One discharge empties it. The next refill brings back the usual prize."),
]
CUES += [
    ("sizzle", "Live wire", "Electric Tuna", "A rising buzz and quickening pulses warn you to jump before the floor fires."),
    ("shock", "Discharge", "Electric Tuna", "Listen for the crack and low thud when the countdown ends."),
    ("bubble", "Bubble launch", "Bubble Gun", "A pair of rising droplets marks the shot leaving the barrel."),
    ("trap", "Lift off", "Bubble Gun", "Two sliding notes play when the shell closes around a cat."),
    ("plink", "Bubble pop", "Bubble Gun", "The glassy pop signals that the cat can move and fire again."),
]
HAZARDS = {key for key, *_ in CLIPS + CUES} - RETURN_FIRE - ESCAPES - STOLEN_GEAR
CLIPS += [
    ("single-deck", "One live platform", "Electric Tuna revision", "Rose stays on the left deck. Only the metal under the fish lights up and shocks Cyan. Is the safe side clear?"),
    ("passive-steal", "Walk into range", "Magnet revision", "Cyan walks into the dotted ring behind Rose. The magnet steals automatically. Rose only presses Fire to use the new blaster."),
    ("passive-bomb", "Bat safe, bomb live", "Magnet revision", "The wooden bat stays put inside the ring. A bomb from behind snaps to Rose without a trigger press and keeps ticking."),
    ("fish-return", "Return to sender", "Bat × Electric Tuna", "Cyan bats a charged fish off the floor. The next landing starts a fresh warning. Cyan jumps before the shock."),
    ("bubble-return", "Bubble reversal", "Bat × Bubble Gun", "Cyan sends the bubble back. Watch for the change of direction and the three escape dots above Rose."),
    ("shell-scatter", "One blast, one rescue", "Bubble × Scatter", "A third cat bursts the shell. Pellets from that same blast cannot take Cyan out, but a second shot can."),
    ("field-theft", "Steal the field", "Magnet × Gravity", "The third cat approaches from behind and steals the cannon. The suspended bullet resumes its original flight."),
    ("guard-return", "Block, grab, return", "Lid × Boomerang", "Cyan blocks the blade, picks it up and sends it back. Look for the dropped lid."),
]
CUES += [
    ("blop", "Bubble blop", "Bubble Gun revision", "A low, hollow drop replaces the bright click. Compare with Bubble pop in Batch 4."),
]
MATCHUPS = {key for key, *_ in CLIPS + CUES} - RETURN_FIRE - ESCAPES - STOLEN_GEAR - HAZARDS
CLIPS += [
    ("coil-lock", "Hold the link", "Magnet revision", "Cyan stays inside the ring for 200 ms. Watch the pink bar fill before Rose gets the gun. Compare the attraction sound in Sound FX."),
    ("coil-break", "Break contact", "Magnet counter", "Cyan backs out before the bar fills. Both cats keep their weapons and Rose keeps all three charges."),
    ("late-catch", "Gold paws", "Perfect catch", "Rose presses Grab just before impact. Gold sparks stay on the weapon until the 45% faster return. Watch the throw on the second pass."),
    ("early-catch", "Safe hands", "Ordinary catch", "Same throw, earlier Grab. The catch still works, but the return travels at normal speed. Compare the two catches frame by frame."),
    ("head-stomp", "Trampoline", "Head stomp", "Hold Down while descending. Rose bounces off Cyan and leaves a brief opening. Do the spinning stars read as a stun?"),
    ("step-aside", "Missed by a whisker", "Stomp counter", "Cyan walks out from under the dive. Rose lands without the bounce."),
    ("fake-out", "Playing dead", "Low dodge", "Rose slides into a flop. The tail twitches while the shot passes overhead. Release Meow to spring back up and return fire."),
    ("early-rise", "Too soon", "Flop counter", "Rose stands up too early. The shot hits during the recovery. Check whether the eye and tail give the trick away."),
    ("lift-press", "Going down", "Lift crush", "The Sunset Relay lift flashes a warning before it descends. Rose stays under the car on the striped floor."),
    ("lift-escape", "Mind the stripes", "Lift escape", "Same lift, same timing. Rose steps right off the stripes and the car passes safely."),
]
CUES += [
    ("coil", "Coil winding", "Magnet revision", "The tone rises during attraction and cuts off if the link breaks. Check it against the latch in Magnet practice."),
    ("perfect", "Gold paws", "Perfect catch", "A three-note chime marks a late catch. Is it distinct from the ordinary grab?"),
    ("riposte", "Express return", "Perfect catch", "A falling whistle follows the faster throw."),
    ("stomp", "Bounce", "Head stomp", "A soft thump under a rising spring note marks the hit and rebound."),
    ("flop", "Pancake", "Playing dead", "A descending squeak and a soft landing. Does it sound different enough from a knockout?"),
    ("spring", "Back on my feet", "Playing dead", "Two rising notes signal the short recovery."),
    ("alarm", "Shaft warning", "Lift crush", "Two descending tones start half a second before the car comes down."),
    ("crush", "Heavy metal", "Lift crush", "A short metal impact over a low thud. Listen for it with the knockout sound in Lift practice."),
]
TRICKS = {key for key, *_ in CLIPS + CUES} - RETURN_FIRE - ESCAPES - STOLEN_GEAR - HAZARDS - MATCHUPS
CLIPS += [
    ("opening-bell", "Two pairs, one rooftop", "Expanded set", "Both lower cats grab Electric Tuna while the upper pair get bows. Try Ten arenas in Playtest. Do both sides get a fair opening?"),
    ("crown-race", "Claim the crown", "Rocket Launcher", "Rose takes the gold pickup on Twin Peaks and fires straight down in midair. Check the blast radius and the height of the jump."),
    ("bank-shot", "Return to sender", "Gravity Cannon", "Each white pip is a captured pellet. Watch the green sparks on suspended shots, then the release. Can you read the count before the volley comes back?"),
    ("short-swing", "A whisker short", "Katana", "Cyan holds just outside the lunge and punishes the miss. Try swapping sides in Playtest to judge the shorter window."),
    ("live-wire", "Last cat grounded", "Electric Tuna", "The slap knocks Cyan back. Rose jumps before the floor discharges. Is there enough warning to escape after landing?"),
]
ITEMS = {
    key: (MEDIA / f"{key}.gif", "Motion", title, speed, note)
    for key, title, speed, note in CLIPS
}
ITEMS.update({
    key: (MEDIA / f"{key}.wav", "Sound FX", title, sub, note)
    for key, title, sub, note in CUES
})
BATCHES = {1: RETURN_FIRE, 2: ESCAPES, 3: STOLEN_GEAR,
           4: HAZARDS, 5: MATCHUPS,
           6: TRICKS, 7: ITEMS.keys() - TRICKS - RETURN_FIRE - ESCAPES - STOLEN_GEAR - HAZARDS - MATCHUPS}
FRAMES = {key: 64 for key, *_ in CLIPS}
SHEETS = {key: MEDIA / f"{key}-frames.png" for key in FRAMES}
PAIRINGS = {}
