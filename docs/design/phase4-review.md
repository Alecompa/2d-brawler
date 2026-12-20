# Phase 4 · Playtest and review archive

[Roadmap](roadmap.md) · [Idea notebook](ideas.md) · [Game controls](../../README.md#default-controls)

**Complete.** All 64 current versions were approved. The selected controller guide is [Controller A](../previews/controller-guide.png). The [revised lobby](../previews/lobby.png) gives cat and colour changes their own prompts. Review history stays on the computer where feedback was saved. A fresh checkout starts with an empty local review record.

## Batch 4 · Final review

Batch 4 added 15 previews. The initial Batch 4 review returned 13 approvals and two requests. Both revisions were accepted. Cat Select now has separate cat and colour hints and more space below the cards. The controller guide highlights physical buttons and follows remaps. The local and guest captures share the new lobby layout. **All assets** lists 64 distinct items. Heavy Lifting keeps one review history across Batches 2, 3 and 4.

- **Motion** has three clips. Pause Heavy Lifting and step from frame 7 to 8. Both eyes should move one pixel together after the regrip. Check the knockout flash and the slow replay at normal speed. The shooter and the hit should stay in view.
- **UI** has twelve screens captured in Godot. Click a screenshot to enlarge it. Compare the four local seats using two keyboard layouts and two simulated pads with the staged guest view. Look for each player’s marker on their cat, colour or the shared menu. Bots have no cursor.
- **Playtest → Lobby** starts at the title for normal joining. **One round** puts you on Petal Pass against three bots. Start either with a keyboard or controller. The game uses separate review preferences.
- **Settings → Display** has local switches for Final replay and Hit effects (both on) and Rumble (off). The brief hold and camera kick occur after the round is decided. Rumble targets the affected player’s pad on a knockout, bat hit or catch.

The final replay runs before the podium. Skip with a click, Enter, Space, Esc or controller A, B or Start. The podium’s **Replay** can show a different highlight from the match. Turning off Final replay leaves that option available.

## Batch 3 · One revision and ten new previews

The first two batches received 39 approvals and one change request. Earlier notes appear under **Previous versions**.

- **Heavy Lifting** keeps both eye rows together and clear of the barrel. Pause the animation and focus its slider. Press End, then Right to compare frame 40 with frame 1. The GIF link opens the looping file.
- **Curtain Call** shows the winner tossing the crown, second place clapping, third place wiping away tears and fourth place hiding behind its paws. Check the faces at the size you normally play.
- **Nine Lives** plays the short victory theme alongside the same animation. Check the crown landing on beat three. Finish a match to hear the arena music dip and return. A rematch should cut the theme short.
- **Voices** has one call per cat. Compare the eight in quick succession, then use **Z**, **]** or gamepad **Y** with default controls. **F4 → Voices** changes the calls. **Music** controls both the shuffle and the fanfare.

## Using the dashboard

Open [the local review queue](http://127.0.0.1:8744/). If the server has stopped, run [Review Phase 4.command](../../Review%20Phase%204.command) and leave its terminal open. Only this computer can access it. Stop it with Ctrl+C.

Use the category tabs, arrows or queue to move between items. Play the whole track or click its waveform to seek. Volume on the page is independent of the game. Compare similar effects in pairs, especially Scatter versus Double and Ricochet versus its bounce.

- **Save note** keeps the current decision. A note you have only typed is a draft in that tab.
- **Approve** records acceptance of this version. **Request changes** requires a description. Include a time in the song or name the part of the motion that looks wrong.
- **Reopen** returns an item to pending. A new file version starts pending and retains the old decision under Previous versions.
- **Export feedback** downloads the record. The local source is `dist/phase4/feedback.json`, excluded from Git. Back it up before clearing generated files. No comments are sent automatically. Ask for a review pass in chat when ready and the local notes can be read directly.

## Play the mix

Choose **Playtest → Five rounds**, or run [Play Phase 4.command](../../Play%20Phase%204.command). Press **Space**, **2** or **A** at the title for WASD, arrows or a gamepad. That seat faces one Chill, one Normal and one Fierce bot. The launcher uses separate input and audio preferences. Five rounds follow the order below. A tied score goes to overtime. Press **F4** for levels and track skip. **Esc** pauses. The usual game launcher still starts with an empty lobby and a shuffled soundtrack.

| Map | Track | Listen for |
| --- | --- | --- |
| Sky Market | Mango Static · 116 BPM | Chopped keys and a chime break at 0:33 above crowd noise and wind bells |
| Switchyard | Signal Rush · 144 BPM | The signal call at 0:13 against a passing motor, distant horn and receding rails |
| Orbit Nine | Satellite Fever · 120 BPM | Bell answers over turbine noise, a vent release and echoed telemetry |
| Cinder Pit | Slag Hammer · 148 BPM | The faster urgent ticks as the shortest fuse runs down under the industrial beat |
| Petal Pass | Lantern Run · 136 BPM | Plucked strings, flute, bow releases and steel after the katana cut |

## Batch 2 · Arena sounds and reactions

**Ambience** loops every 16 seconds. Tick the song checkbox to add the matching score at the default music-to-ambience ratio. Toggle it mid-play to check masking. In the game, compare the seven F4 sliders for master, music, weapons, effects, voices, ambience and menus. Check mute and pause, then return to the lobby and listen for the environment to fade away.

**Motion in Batch 2** shows the ear flinch as a shot passes, the paws and mouth during a meow, and the regrip while standing still with the Double. Look for an accurate muzzle position even when the cat strains.

**Sound FX in Batch 2** includes the near-miss whistle, two fuse ticks and three menu cues. On either tick select **Full countdown + explosion** to hear the 1.05-second default fuse through detonation. Try a four-player volley to check whether the flyby stays distinct from a hit. Try Move, Confirm and Back while navigating Settings.

## Batch 1 · Approved previews

**Motion** includes four staged close-ups using the game’s cat renderer. Check alarm near a bomb, the high-speed fall, a nap after four idle unarmed seconds and the winner’s startled pause and hops. The other three GIFs are half-speed crops of simulated contacts. Follow the reflected shot, the bat return and the collapsing catch diamond. Toggle **Sparks** in combat tuning for a comparison.

**Sound FX** includes ten weapon cues, round start, catch, bank, knockout, explosion and bat hit. Compare the isolated previews to a four-cat volley. Check that the knockout remains audible and the brief visual flashes leave the projectile readable.

## Rebuild and verify

- Run `./Review\ Phase\ 4.command --rebuild` with the server stopped to generate the WAVs and GIFs from current game code. The launcher builds missing files automatically. Rebuilding needs Python 3 with Pillow, Godot 4.7.2 and a display. The source MP3s are in `assets/audio/music/`. Recompose Batch 1 with `python3 -B tools/render_phase4.py` and Batch 2 with `python3 -B tools/render_districts.py` using NumPy, SciPy and FFmpeg. Regenerate the ambience WAVs with `python3 -B tools/render_ambience.py` using NumPy.
- The portable launch commands are `godot --path . --script tools/phase4_match.gd` and `python3 -B tools/review/server.py` after generating media. Set `GODOT` to a custom executable if needed. The dashboard serves only listed previews, its own files and local review data on loopback.
- Run `python3 -B tools/review/test_review.py` with generated media. It exercises each preview, approvals, change requests, stale edits and invalid origins using temporary storage. Run `./tests/run.sh all` for the game tests. The launcher test steps the five rounds and checks the music, seats and effect toggles. Headless audio checks inspect samples and playback state. Physical listening, pad feel and separate-machine play remain hands-on checks.

## Scope of this pass

The five review songs join the two existing tracks in a no-repeat shuffle. Map pairing is specific to the review match. Effects are synthesised once on startup. A firing event remembers the weapon even after the last round. Bank events carry the outgoing direction. The extra event fields are cosmetic and the round-start cue follows the existing match state. Pose timers and flashes are local. Collision, damage and input rules are unchanged.

Each viewport derives near misses and fuse timing from visible shots. Multiple pellets share a reaction, and only the shortest fuse ticks. Each computer records its own replay at up to 30 frames per second. Skipping it leaves the score and simulation untouched.
