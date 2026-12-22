# Phase 9 · Solo challenges

[Roadmap and parallel work](../roadmap.md#parallel-development) · [Party nights](phase8-plan.md) · [Claw Lab](../playtesting.md#claw-lab) · [Ideas](ideas.md)

**Complete in source · 24 levels.** Batch 5 is approved. Choose **Solo → Challenges**. All eight stages start open at Level 1. Gold unlocks the next level in the same column for that profile. Click the medal grid or use Tab or controller Y to change levels. Use the arrows on the card, Up / Down, W / S, brackets or LB / RB to change rooms. Left / Right selects Ghost once a best is available. Results open on Splits. Click My times or use Left / Right or LB / RB to switch tabs.

Claw Lab stays the place to learn a move. Map Lab stays the place to experiment with an arena. Challenges gives those skills a finish line. Arcade opens The Last Delivery from its own Solo card.

### Level 3 benchmarks

[Play Challenges.command](../../Play%20Challenges.command) launches from source. Click a numbered cell or cycle rows with Tab or Y. Previewing a lock gives a direct route to the preceding level. Each level keeps a separate ID and recording. Existing gold times on Level 2 already unlock Level 3. The 24-cell grid counts the best medal per cell.

Times below are seconds. The final column repeats the ±4 tick input variation test described in the balance pass. The [63 scripted runs](../../tests/fixtures/pilot.gd) include successes and failures for every level. The [roadmap](../roadmap.md#phase-9-playtest-todo) tracks human difficulty and device checks.

| Stage | New route | Gold / silver / bronze | Scripted gold | Gold after timing change |
| --- | --- | --- | --- | --- |
| Sunset Sprint | Nine gates, drop after eight, rooftop bell on the right | 9 / 13 / 19 | 8.60 | 50/56 |
| Floor Is Lava | Three switches and a return to the left exit | 7.50 / 11.50 / 17 | 7.15 | 29/46 |
| Delivery Cat | East scan, west scan and a rooftop delivery | 6 / 7.75 / 8.75 | 5.62 | 30/30 |
| One Arrow | Climb two steps and thread seven rings | 2.55 / 4.35 / 7.50 | 2.41 | 13/14 |
| Bullet Ballet | Seven bars with tighter gaps and twin sweeps | 28 / 24 / 20 | 28.00 | 84/90 |
| Return to Sender | Break two shields, then finish the low-high-low sequence | 4.90 / 5.70 / 7.40 | 4.75 | 8/14 |
| Cat Burglar | Steal three keys, visit two safes in order and escape | 10.50 / 14 / 21 | 10.06 | 36/42 |
| Nine Seconds | Clear two squads with nine shots on one timer | 5.65 / 7.30 / 8.75 | 5.18 | 11/20 |

The timing sweep kept gold in 261 of 312 single-input changes. The narrowest margins were Return to Sender and Nine Seconds. Start hands-on tuning with those two. This measures the tolerance of one scripted route per course. It does not estimate player success rates.

### Batch 5 playtest notes

The picker shows the best medal on each of 16 levels and counts gold, silver and bronze across both rows. A check marks a clear below bronze. A lock opens a preview with the previous level as its action. The first qualifying result announces the unlock on both result tabs. Each level keeps its own top five, splits and ghost. Existing Level 1 saves still count. Guest keeps progress until quit. The third row was added after this review.

- **Cat Burglar** uses the market stalls on a compact Twin Peaks skyline to fit all three patrols on the native screen. Tap Grab near each marked guard. The normal steal must disarm a different guard for every key. Picking up a loose weapon earns nothing. Keep everyone alive and leave through the paw door. The second market adds a safe between the last steal and the exit.
- **Nine Seconds** gives the runner nine blaster rounds. Watch the aim lines. Only the runner's shots count. Defeat three rivals within 1,080 ticks, including a last-tick clear. A trade, stray kill or empty weapon with no round in flight ends the attempt. Level 2 narrows the towers and gives each rival a shield that drops for 94 ticks from each shot. The blaster and steal checks run inside Solo.
- **Controls** · Grab with G, the semicolon key or Y. Fire with H, apostrophe or X / RT. In play the only shortcut hint is Restart. R or controller Back retries. Esc or Start pauses. On results, confirm retries and Back returns to the selected level.

#### Balance pass

Targets are gold / silver / bronze in seconds. Bullet Ballet rewards longer survival. All other rooms reward lower times. Each proof is a full input sequence at 120 Hz, with no position edits. The last column gives the number of variations that still earned gold, Level 1 then Level 2.

| Stage | Level 1 targets | Proof | Level 2 targets | Proof | Second level | Gold after timing change |
| --- | --- | --- | --- | --- | --- | --- |
| Sunset Sprint | 4 / 8 / 12 | 3.64 | 7.30 / 10 / 16 | 6.91 | Seven gates and a second reversal | 11/28 · 38/44 |
| Floor Is Lava | 4 / 6 / 10 | 3.69 | 5.50 / 9 / 14 | 5.20 | Three faster lifts, two switches and an upper return | 19/20 · 17/34 |
| Delivery Cat | 2.60 / 4 / 6.50 | 2.45 | 4.50 / 6.50 / 8.50 | 4.28 | Scan right and deliver high left on the same fuse | 12/12 · 12/20 |
| One Arrow | 1.50 / 3 / 6 | 1.35 | 1.90 / 3.75 / 7 | 1.72 | Climb to the perch and thread five rings | 4/4 · 6/6 |
| Bullet Ballet | 16 / 12 / 8 | 16.00 | 20 / 16 / 12 | 20.00 | Five bars with twin sweeps | 46/46 · 47/64 |
| Return to Sender | 1.70 / 2.20 / 3 | 1.60 | 3.40 / 4.25 / 5.80 | 3.24 | Break the shield and reflect again at a new height | 7/8 · 5/12 |
| Cat Burglar | 4.05 / 7 / 12 | 3.90 | 8.40 / 11 / 17 | 8.05 | Steal on three tiers, open the safe and escape | 13/20 · 27/34 |
| Nine Seconds | 1.60 / 4 / 8 | 1.45 | 3.90 / 6.40 / 8.50 | 3.67 | Lead shots into three short shield openings | 8/8 · 9/12 |

For each [gold recording](../../tests/fixtures/pilot.gd), vary one nonfinal input duration longer than four ticks by ±4 ticks if the following mask differs. Keep subsequent durations fixed and allow 90 idle ticks at the end. 281 of 372 variations still earned gold. This measures sensitivity around one known path, not first-player success. The original Sprint target stays at 4.00 s. The longer Sprint allows 47 ticks beyond the reference run. Sender now allows 12 and 20 ticks for the two returns. No existing gold becomes locked. Check whether players can find the upper turn in Lava and time the second reflection. Compare actual retries before tightening a target further.

Use the source shortcut for the latest routes. `dist/Review Challenges.command` runs the focused checks, captures and audio export with a separate profile. Open `dist/challenges/Challenges.html` to compare levels, clips, medals and 1920 × 1080 frames. No app export is required.

**Batch 5 verification on Godot 4.7.2** · All 10 quick suites, 10 focused suites and 60 affected suites passed in the Phase 9 worktree. This included the runner, native rendering, Arcade entry, both labs, restored couch seats and ENet loopback. The [pilot checks](../../tests/pilot_tests.gd) made 862 assertions. The 47 input sequences replayed in groups of one, two and four ticks with matching verdicts and tracks. Sprint also ran at simulated 30, 60 and 120 rendered FPS. Live collision checks covered simultaneous KOs, trades, the last allowed tick, invalid sources and the shield window. The [picker captures](../../tests/rendering/pilot_tests.gd) show locks, unlocks, both results tabs and the full gold grid. The play shortcuts reloaded records across processes. The offline review contains 47 clips and 294 stills. Browser checks included keyboard and pointer navigation, audio, downloads and layouts from 320 to 1920 pixels wide. Physical controller feel, live speaker levels and human medal difficulty still need hands-on review.

### Batch 4 playtest notes

The first fresh input starts the clock. Restart uses R on keyboard (F8 if R is bound to gameplay) and Back on a pad. The bow and bat use the existing Fire binding (H, apostrophe or X / RT by default). Use the same shortcuts to retry from results. Each room has a separate board and ghost. Existing race times and tracks retain their original format.

- **One Arrow** uses Petal Pass. Tap Down to start without moving off the ledge. Each ring tests the same arrow when it crosses the ring plane. The rims turn mint and the plaque reads FIRE when a level shot from your current stance will line up. Jump into the early window or wait on the ledge. An arrow that misses, flies the wrong way or disappears ends the attempt. The time limit is 15 seconds.
- **Bullet Ballet** uses Neon Concert. Jump the low sweeps and move between the dashed lines for falling notes. The arrows appear 84 ticks (0.70 s) before each attack. Watch the countdown line shrink. The 14 waves leave progressively narrower gaps. Attacks are disabled. The run ends on contact, a fall or the last beat. Eight seconds earns a place on the board. The four split rows show completed four-second bars and the last partial bar. Longer times rank higher. Survival times round down to keep a near miss below the medal threshold.
- **Return to Sender** uses Split Summit. The shooter fires at tick 138. Use the dashed line to pick a platform or jump from the starting ledge. Face right and tap Fire before impact. Holding Fire gives one swing. The same projectile must change owner, carry the return flag and knock out its shooter. A direct hit, a substituted projectile or a shot that leaves the arena cannot score.

| Room | Gold | Silver | Bronze | Scripted results at 120 Hz |
| --- | --- | --- | --- | --- |
| One Arrow | 1.50 s | 3.00 s | 6.00 s | Jump 161 ticks (1.35 s), standing 312 (2.60 s), early miss 35 (0.30 s) |
| Bullet Ballet | 16 s | 12 s | 8 s | Full routine 1,920 ticks (16.00 s), bronze 1,106 (9.21 s), first sweep 135 (1.12 s) |
| Return to Sender | 1.65 s | 2.20 s | 3.00 s | Forward dash 192 ticks (1.60 s), middle platform 240 (2.00 s), jump return 334 (2.79 s) |

**Review focus** · Can players read the early arrow window? Is the next safe lane clear with the sound off? Does the forward platform feel worth the risk for six ticks of gold margin? Keep the timed targets provisional until hands-on review.

[Recorded inputs](../../tests/fixtures/precision.gd) · [Simulation and controls](../../tests/precision_tests.gd) · [Graphics](../../tests/rendering/precision_tests.gd). Use `./tests/run.sh only precision rendering/precision --capture` with `FUSE_PRECISION_FILM=1` for motion captures. The source shortcuts and dashboard stay under ignored `dist/`.

### Batch 3 playtest notes

- **Floor Is Lava** uses Cinder Pit with a challenge-only set of ledges. The lower orange line is lethal from the first tick. Ride the striped lifts or dash over the shafts. Touch the switch on the right, then climb back to the paw door at the upper left. The lifts move in opposite phases on a 300-tick cycle, stop during pause and reset on every restart. The four splits mark the outbound crossing, switch, return crossing and exit.
- **Delivery Cat** uses Lucky Freight. Jump to the parcel on the left. Touch it to collect, then take the lower conveyor or jump and dash across the gap to the teal bay. Touch the upper-right chute while carrying the box. The nine-second fuse starts on the first input. Fire or Throw drops the parcel, which can fall onto the belt. Stay near it to collect again after 90 ticks (0.75 s). The fuse keeps running. The last three seconds have warning tones. The four splits mark pickup, crossing the belt, the sorting bay and the chute. A delivery on tick 1,080 counts.
- Both rooms reuse Restart, Splits, My times, the personal ghost and Guest rules. Room identity separates boards and recordings. Existing Sunset Sprint saves retain their file names and format. The original Cinder Pit and Lucky Freight map data are unchanged.

| Room | Gold | Silver | Bronze | Scripted results at 120 Hz |
| --- | --- | --- | --- | --- |
| Floor Is Lava | 4.00 s | 6.00 s | 10.00 s | Lift 615 ticks (5.13 s), double skip 442 (3.69 s), lava contact 68 (0.57 s) |
| Delivery Cat | 2.60 s | 4.00 s | 6.50 s | Belt 336 ticks (2.80 s), gap 294 (2.45 s), dropped and recovered 387 (3.23 s) |

**Review focus** · Are the lift arrows readable and the switch easy to find? Can players discover both routes? Does the gap jump feel worth its 42-tick advantage? The two gold margins are 38 and 18 ticks. Keep the targets provisional until hands-on review.

[Recorded inputs](../../tests/fixtures/routes.gd) · [Simulation and controls](../../tests/challenge_routes_tests.gd) · [Graphics](../../tests/rendering/challenge_routes_tests.gd). Use `./tests/run.sh only challenge_routes rendering/challenge_routes sprint sprint_records rendering/sprint foley --capture` with `FUSE_ROUTES_FILM=1` and `FUSE_SPRINT_FILM=1` for motion captures. The source shortcuts and dashboard stay under ignored `dist/`.

**Batch 3 verification on Godot 4.7.2** · The 110 route checks cover seven input sequences, pause and restart during lift travel and the fuse, a last-tick delivery, ghost reloads and seat restoration. The six focused suites passed with native captures. After correcting the viewport, 54 of 56 affected suites passed directly, including Arcade, both labs and ENet loopback. The general renderer timed out and Sprint playback diverged at 120 FPS during a display stall. Both passed on capture retries. A later Sprint display run timed out again and passed with `--disable-vsync --fixed-fps 60`. Check on a live display before integration. The room shortcut reloaded both boards in a separate process. The offline dashboard played 11 clips and 15 cue buttons, switched results tabs and exported 1920 × 1080 frames. Controller inputs were simulated. Physical pad feel and speaker balance still need review.

### Batch 2 playtest notes

The race now shows just one button hint, **Restart**. The dash meter still reports readiness. The pause button remains clickable.

1. Clear the course once, then restart. Your best run returns as a silent mint cat. When the routes overlap, only its checkered flag remains. A split appears beside the clock for 0.60 s after each gate. Minus means ahead, plus means behind and **Even** means tied.
2. **Splits** opens automatically on every result. Each row gives the leg time, total time, previous personal best at that gate and signed difference. A first clear shows your own times. A fall keeps the rows you reached. A new best still compares with the old run. This table works even with the ghost off.
3. Click **My times** or use Left / Right, A / D, brackets, Tab or LB / RB. Your five fastest distinct clears appear in tick order with medals and the gap to first place. A pointer marks this run when it ranks. Ties share one row. Up / Down selects Restart or Rooms on either tab. Enter / A still restarts immediately by default.
4. Return to Rooms. Play stays centered. Click the small **Ghost on / off** button beside it or move right and confirm. It appears once there is a compatible recording. This choice hides the rival and live comparisons for the session. The upper Back button returns to Solo with Challenges focused. Esc / B and controller Back also work on the card.
5. Relaunch with the same profile to race the best again. Guest keeps a session best. A damaged track can leave a time without a ghost. A faster clean clear replaces it. **Not saved** means the new best is available in memory only.

The [recorder](../../code/gameplay/challenges/recording.gd) uses 11 bytes per active tick, at most 79,200 bytes. The [Solo store](../../code/ui/challenges/records.gd) keeps the clear result, crossings including the bell, input masks and visual track under `user://solo/`. File names separate format, room, course revision, simulation revision, seed and profile. Bump the course revision for geometry changes and the simulation revision for movement or rules changes. The store verifies a temporary file before replacing the best and keeps a backup. Earlier generations stay separate. The compact `.times` file holds up to five ranked tick counts. An existing best seeds the list. Losing the list leaves the ghost and its time intact. Guest saves neither file.

**Batch 2 verification on Godot 4.7.2** · All 54 affected suites passed, including display and ENet loopback. The [room checks](../../tests/sprint_tests.gd) cover 250 assertions including 100 restarts, pause, controls, Guest, Arcade, both labs and restoring four seats. The [record checks](../../tests/sprint_records_tests.gd) cover 62 assertions including two profiles, interrupted saves, corrupt data and practice runs. The [graphics checks](../../tests/rendering/sprint_tests.gd) send pointer events through the viewport to Back, Ghost, Play and My times, compare overlapping cats and reproduce identical wall-run tracks at simulated 30, 60 and 120 FPS. The isolated play shortcut reloaded the gold ghost across processes. Controllers were simulated. Physical pad feel and speaker balance still need a hands-on check.

**Review focus** · A second interface review led to the same tabs as Settings, a fixed Play target and a smaller ghost toggle. Check whether the cumulative times are clear and whether the leaderboard makes another restart inviting. The course and sound cues are unchanged.

### Batch 1 playtest notes

The first review found gold too easy on the three-gate course. Revision 2 adds a drop and a return across the lower roofs, moves the last gate to fifth place and tightens gold from 5.00 to 4.00 seconds. The map, movement and bell stay the same.

The checkerboard marks the start. Hold Jump and move right. The first fresh action starts the clock. Cross the numbered arches in order, then touch the bell above the right balcony. If you miss a gate, turn back toward the solid arch. Reach the bell by 60 seconds. The final ten seconds show the remaining time beside the clock.

- Use the first local human's bindings. **Esc / Start** pauses. Pick **Resume**, **Restart** or **Rooms**. A missing pad pauses the race until you reconnect or leave.
- During a run, on pause or at the result, **R** or controller **Back** resets immediately. If R is bound to gameplay, use **F8**. After a clear or fall, press **Enter / A** once to retry or **Esc / B** to return to the card. Release held inputs before starting again.
- Each local profile saves its best across launches. Guest keeps a separate best until the game closes. Only faster clears replace it. The comparison uses the previous best in ticks. Each displayed time or difference rounds up separately.
- The race uses default movement on the original Sunset Relay ledges with a fixed camera, no equipment, lifts or destructible props. It leaves Versus tuning, scores and wardrobe progress alone.

| [Scripted route](../../tests/fixtures/sprint.gd) | Gates at ticks | Finish | Display |
| --- | --- | --- | --- |
| Drop through the right balcony, jump back to the middle and climb to five | 51, 133, 245, 360, 493 | 556 | 4.64 s · Silver |
| Dash back under the balcony, slide through five and kick off the right wall | 51, 118, 216, 287, 380 | 436 | 3.64 s · Gold |
| Jump late, double back for gate one, then finish | 137, 253, 364, 478, 613 | 675 | 5.63 s · Silver |

The scripted wall run has 44 ticks of margin at the approved 480-tick gold cutoff. The safe run takes exactly one second longer. The former straight route reaches only two gates. Check whether players spot the drop to three and read the change of direction at four without hearing the cues. Record first attempts and voluntary restarts during the pilot.

Run `./tests/run.sh only sprint sprint_records rendering/sprint foley` for focused checks. Set `FUSE_SPRINT_FILM=1` and add `--capture` for the four 30 FPS sequences. The review files stay in ignored `dist/`. Update the shared player guides at integration.

**Batch 1 verification on Godot 4.7.2** · All 53 affected suites passed, including display and ENet loopback. The [headless suite](../../tests/sprint_tests.gd) covers 219 checks including 100 retries, medal and timeout boundaries, ties, misses, profile separation, held inputs, remaps, simulated controller disconnects, both labs, Arcade navigation and a four-seat Versus start. The [graphics suite](../../tests/rendering/sprint_tests.gd) reproduced the 436-tick wall finish at 30, 60 and 120 simulated frames per second. Checked the native grid, greyscale, CRT and muted cues. Physical controller feel, live speaker balance and first-time attempts still need review.

## 1 · Sunset Sprint

**Cross five gates in order and ring the rooftop bell.** This is the Speedrun room from the backlog and the gate race already shown in the Solo preview.

- **Route.** Start on the lower left of Sunset Relay. Jump through the left balcony gate and cross the centre roof. Use Down + Jump to drop through the right balcony to gate three. Turn left to reach four on the centre platform, then jump back right through five. Jump left to the bell or slide into a kick off the right wall. Keep the route on one screen with the original ledges, no pickups, breakables or hazards.
- **Read the course.** Neon cat ears frame each gate. The active arch lights its whiskers and gold rails. The chevrons under its number point toward the following target. Later gates have dotted rails. Passed gates fold into check marks. A missed gate stays active so the player can double back. Each gate sounds a higher note. The bell opens after gate five and rings on contact.
- **Start.** Freeze the room on the start pad. Start the clock on the first movement or action input and apply that same input on tick one. Count active simulation ticks at 120 Hz. Pause freezes the room, timer and ghost together. No countdown on retry.
- **Finish.** Sweep the cat’s movement through the gates so a dash cannot skip one. Resolve crossings in travel order, then by gate order for ties. Falling out of bounds or getting knocked out takes priority over a finish on the same tick. Accept a valid finish exactly on a deadline. Record the result once, before showing any celebration.
- **Revision 2 targets.** Gold at 4 seconds, silver at 8 and bronze at 12. A slower finish still counts as a clear. Compare integer ticks inclusively and display hundredths, rounding up. Keep gold at 4.00 s during Batch 2. Compare more first attempts during the eight-room pilot.

**First review** · One playable room through **Solo → Challenges**, with an immediate retry and a session best. Show a cold start, a missed gate, a recovery and a clean run. Share a GIF of both routes, isolated gate and bell cues, and the 320 × 180 room card and result screen. Ask where players looked after the first jump, whether they found Restart unaided and whether they chose another attempt. Hold the remaining rooms until the route and restart feel right.

## 2 · The Solo loop

Keep the four existing Solo entries in place. Replace only the Challenges preview. Show the selected room’s thumbnail, one-line objective, medal targets and best result. Show eight stages across three rows. All first levels are open. Award access to the next level for a gold on the preceding one. Hide unavailable controls such as Ghost before a best exists.

| Screen | Main action | Other actions and return path |
| --- | --- | --- |
| Room list | Play the highlighted room | Toggle a compatible ghost. Back returns to Solo with Challenges focused. |
| Attempt | Use existing movement and combat bindings | Start or Esc pauses. Pause offers Resume, Restart and Rooms. |
| Failed attempt | Restart is focused | Show the reason and any completed splits. Back returns to the same room card. |
| Clear | Restart is focused beside the time, medal and best difference. Switch between Splits and My times. | Rooms returns to the same selection and shows new medals. |

Use the same focus order, pointer areas and live button prompts as the current menus. Ignore a held confirm, jump or fire until it is released after a transition. A single fresh confirm on either result screen resets the room by the next simulation tick. Avoid a replay, podium, reload or mandatory results delay.

Borrow the first local human as the labs do. Capture their profile **before** moving them to seat zero. Keep the full couch roster, bots, colours, looks, rotation, camera and rules available to restore on every exit. Pause if the active pad disconnects. Offer reconnect or return to Rooms without switching profiles. Keep this mode local. A host or guest must leave their network session explicitly before entering.

## 3 · Medals and a personal-best ghost

- **Record.** Store the seed, room ID and revision, simulation revision, elapsed ticks, objective result and the ten-bit input mask for each active tick. Record a compact position, facing and pose track for visual playback. Cap recording length per room and stop a stalled attempt with a visible timeout. Start with a generous 60-second limit on Sunset Sprint. Show a warning for the last ten seconds.
- **Race.** Draw a translucent, outlined cat with a small pennant. Use the same camera interpolation and pixel grid as the runner. Show the time difference briefly at each gate. The ghost never becomes a player, camera target, projectile target or source of sound. Hide it on request. Keep the competitive knockout ghosts and the 30 Hz highlight library independent.
- **Save.** Keep one best per profile, room and compatible revision in a separate versioned Solo save. Replace it only on a strictly better valid result. Preserve the previous file if writing fails. Guest keeps session results only. Ignore malformed tracks safely. Retain a valid time if only its visual track is corrupt. Archive incompatible records separately and never play an obsolete ghost against a changed route.
- **Fair retries.** Use fixed room settings and the same seed every attempt. Changing gameplay tuning, skipping a gate with debug controls or changing the room rules marks that attempt as practice. Never award competitive wins, wardrobe match credit or equipment for a challenge. Cosmetic choices and remapped controls remain available.

**Review** · Beat a saved run, tie it, lose to it and reload the game. Compare ghost on and off with identical inputs. Try Guest, two profiles on one machine, a missing save and a stale recording. Check that the runner stays visible when both cats overlap.

## 4 · Eight-room pilot

Each room teaches one idea. The eight include Sunset Sprint. The locations below are proposed backdrops, with room-specific objects kept separate from competitive maps.

| Batch | Room and setting | Objective and failure | What to compare |
| --- | --- | --- | --- |
| 1 | **Sunset Sprint** · Sunset Relay | Five gates, then the bell. Recover from missed gates. | Safe jumps versus the wall-kick route. |
| 3 | **Floor Is Lava** · Cinder Pit | Flip the switch, then cross back to the exit. Touching the marked lower floor ends the run. | A patient route and a risky shortcut. |
| 3 | **Delivery Cat** · Lucky Freight | Carry a ticking parcel to the chute before its fuse expires. Dropping it costs time. | The long conveyor route versus a gap jump. |
| 4 | **One Arrow** · Petal Pass | Thread one arrow through three moving rings. An arrow lost before the third ring ends the run. | Aim from a standstill or jump into alignment. |
| 4 | **Bullet Ballet** · Neon Concert | Dodge a scripted barrage. Lock attacks and telegraph each lane on the beat. | Survive 8, 12 or 16 seconds for bronze, silver or gold. |
| 4 | **Return to Sender** · Split Summit | Bat the shooter’s own projectile back for the knockout. Direct hits do not count. | Read the warning, then time the return. |
| 5 | **Cat Burglar** · Rooftop market | Steal from three marked guards and escape. Any knockout fails the room. | Track unique victims and ignore dropped pickups. |
| 5 | **Nine Seconds** · High Voltage | Defeat three rivals within 1,080 ticks. A trade that kills the runner fails. | Seeded rival openings, ammo choices and last-tick finishes. |

For timed rooms, faster clears win. For Bullet Ballet, keep the longest survival up to the final beat and show the next medal threshold. Bronze counts as a clear. For the other rooms, set provisional thresholds from recorded routes before their review. Keep strict deadlines visible alongside the clock.

Delivery Cat uses a challenge parcel and a fuse. An ordinary bomb leaves the paw when fired. One Arrow uses pass-through rings because [Claw Lab plates stop arrows](../field-guide.md#claw-lab). Check the reflected shot’s ownership and return flag for Return to Sender. Count successful steals by source seat for Cat Burglar. These rules stay inside their rooms.

## 5 · Implementation and review order

| Batch | Work to deliver | Review before expanding |
| --- | --- | --- |
| 1 · First lap | Sunset Sprint, single room card, timer, medal, fail and retry, session best | Follow the route without instructions. Return to a populated lobby with all seats intact. |
| 2 · Rival | Profile saves, personal ghost, gate splits and ghost toggle | Compare matching inputs at different render rates. Test an interrupted save and a changed room. |
| 3 · Routes | Add the lift and delivery rooms. Expand the picker to three entries. | Reset mid-lift and mid-fuse. Check both route choices and repeated retries. |
| 4 · Precision | Add the arrow, dodge and reflection rooms | Check moving sensors, muted warnings, medal boundaries and invalid sources of damage. |
| 5 · Rivals | Add the stealth and three-rival rooms, balance all eight and add eight gold-gated second levels | Check the first minute with a new player and replay value with an experienced player. |

For every batch provide a playable entry through the standard menu, a short capture of success and failure, any new sound previews, the test results and a short list of decisions for review. Record approved changes here. Decide whether to grow beyond eight rooms after observing voluntary retries, confusing failures, medal spread and ghost use. Daily seeds, survival waves and co-op remain [future ideas](ideas.md).

### Code boundaries

- **Room definitions** in `assets/challenges/` hold a stable ID, revision, seed, base arena, spawn, loadout, enabled mechanics, geometry overrides, triggers, objective, time cap and medal thresholds. Validate unique IDs, ordered gates, bounds and thresholds before loading. Keep the 21 competitive IDs and Claw Lab index unchanged.
- **Attempt state** in `code/gameplay/challenges/` owns the timer, objective progress, scripted opponents and verdict. Reuse the normal fixed tick, movement and combat. A single runner must bypass last-survivor scoring. Reset actors, RNG, props, platforms, projectiles, timers, camera, trails and input edges on retry. Never write into shared arena definitions.
- **Presentation and storage** belong in `code/ui/challenges/` and `code/rendering/challenges/`. Route the Solo selection through [home.gd](../../code/ui/home.gd) while the screen can still borrow the right seat. Keep profile files separate from [wardrobe data](../../code/ui/collection.gd). Use the existing mixer and volume settings for new cues.
- **Parallel work** follows the [shared-file agreement](../roadmap.md#parallel-development). Keep the Arcade entry independent for [Phase 10](phase10-plan.md). Coordinate any shared Solo navigation changes with that worktree. No Party Night dependency, protocol change or new network packet is needed for Solo.

## Closing checks

Godot 4.7.2 passed all 58 headless suites and the 10 focused review suites on the combined Challenges, Arcade and Party Night source. The pilot made 1,271 checks, Sprint made 251 and the audio suite checked 126 cues. The play shortcut reloaded 24 personal bests in a second process. All seven soak suites passed, including 2,592 bot duels.

The local review dashboard contains 63 recordings, 430 stills and 35 distinct sounds. Pages 12–15 of the [booklet](../manual/Fuse-Cats.pdf) use native Godot captures. Physical controllers, speaker levels and human difficulty remain on the [roadmap](../roadmap.md#phase-9-playtest-todo).

- The pilot checks finishes, failures, retries, medal boundaries and ghost recordings across 24 levels in one-, two- and four-tick input groups. Sprint separately tests playback at simulated 30, 60 and 120 FPS and 100 restarts.
- Exercise keyboard, pointer, simulated controller, remaps, pause, disconnect and return to the previous level. Check the three-row medal grid and ten-split table at native size.
- The combined test starts Hot Potato, retries Challenges, leaves an Arcade fight, visits Claw Lab and Map Lab and launches four-seat Classic. It checks the restored seats, profiles, equipment, rotation and challenge progress. The Sprint suite also checks rules and scores.
- See the [field guide](../field-guide.md#solo-challenges), [booklet](../manual/README.md) and [playtest notes](../playtesting.md#solo-challenges). Record hands-on feedback in the roadmap.
