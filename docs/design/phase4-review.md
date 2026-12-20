# Phase 4 · First review

[Roadmap](roadmap.md) · [Idea notebook](ideas.md) · [Game controls](../../README.md#default-controls)

## Review the 26 candidates

Open [the local review queue](http://127.0.0.1:8744/). If the server has stopped, run [Review Phase 4.command](../../Review%20Phase%204.command) and leave its terminal open. Only this computer can access it. Stop it with Ctrl+C.

Use the three tabs, arrows or queue to move between items. Play the whole track or click its waveform to seek. Volume on the page is independent of the game. Compare similar effects in pairs, especially Scatter versus Double and Ricochet versus its bounce.

- **Save note** keeps the current decision. A note you have only typed is a draft in that tab.
- **Approve** records acceptance of this version. **Request changes** requires a description. Include a time in the song or name the part of the motion that looks wrong.
- **Reopen** returns an item to pending. A new file version starts pending and retains the old decision under Previous versions.
- **Export feedback** downloads the record. The local source is `dist/phase4/feedback.json`, excluded from Git. Back it up before clearing generated files. No comments are sent automatically. Ask for a review pass in chat when ready and the local notes can be read directly.

## Play the mix

Choose **Playtest → Launch in Godot**, or run [Play Phase 4.command](../../Play%20Phase%204.command). Press **Space**, **2** or **A** at the title for WASD, arrows or a gamepad. That seat faces one Chill, one Normal and one Fierce bot. The launcher uses separate input and audio preferences. Six rounds cycle through Petal Pass, Cinder Pit and Orbit Nine twice. A tied score goes to overtime. Press **F4** for levels and track skip. **Esc** pauses. The usual game launcher still starts with an empty lobby and a shuffled soundtrack.

| Map | Track | Listen for |
| --- | --- | --- |
| Petal Pass | Lantern Run · 136 BPM | Plucked strings, flute, the bow release and steel after the katana cut |
| Cinder Pit | Slag Hammer · 148 BPM | Bass gating, metallic hits, two different bomb throws and explosion tails |
| Orbit Nine | Satellite Fever · 120 BPM | Octave bass and bell answers, launch versus reflected shot, cable ratchet |

**Motion** includes four staged close-ups using the game’s cat renderer. Check alarm near a bomb, the high-speed fall, a nap after four idle unarmed seconds and the winner’s startled pause and hops. The other three GIFs are half-speed crops of simulated contacts. Follow the reflected shot, the bat return and the collapsing catch diamond. Toggle **Sparks** in combat tuning for a comparison.

**Sound FX** includes ten weapon cues, round start, catch, bank, knockout, explosion and bat hit. Compare the isolated previews to a four-cat volley. Check that the knockout remains audible and the brief visual flashes leave the projectile readable.

## Rebuild and verify

- Run `./Review\ Phase\ 4.command --rebuild` with the server stopped to generate the WAVs and GIFs from current game code. The launcher builds missing files automatically. Rebuilding needs Python 3 with Pillow, Godot 4.7.2 and a display. The source MP3s are in `assets/audio/music/`. Recompose with `python3 -B tools/render_phase4.py` using NumPy, SciPy and FFmpeg.
- The portable launch commands are `godot --path . --script tools/phase4_match.gd` and `python3 -B tools/review/server.py` after generating media. Set `GODOT` to a custom executable if needed. The dashboard serves only listed previews, its own files and local review data on loopback.
- Run `python3 -B tools/review/test_review.py` with generated media. It exercises each preview, approvals, change requests, stale edits and invalid origins using temporary storage. Run `./tests/run.sh all` for the game tests. The launcher test steps the six rounds and checks the music, seats and effect toggles. Headless audio checks inspect samples and playback state. Physical listening, pad feel and separate-machine play remain hands-on checks.

## Scope of this pass

The three songs join the two existing tracks in a no-repeat shuffle. Map pairing is specific to the review match. Effects are synthesised once on startup. A firing event remembers the weapon even after the last round. Bank events carry the outgoing direction. The extra event fields are cosmetic and the round-start cue follows the existing match state. Pose timers and flashes are local. Collision, damage and input rules are unchanged.

Awaiting review before more work on ambience, voices, separate mix channels, hit stop, rumble, replay direction and new movement tricks. No asset is pre-approved.
