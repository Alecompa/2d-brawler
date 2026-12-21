# Phase 9 · Solo challenges

[Roadmap and parallel work](../roadmap.md#parallel-development) · [Party nights](phase8-plan.md) · [Claw Lab](../playtesting.md#claw-lab) · [Ideas](ideas.md)

**Proposal for review.** Open Solo, pick a room and make your first attempt in a few seconds. After a near miss, one button gets you moving again. After a clear, race the cat that just beat your best time.

Claw Lab stays the place to learn a move. Map Lab stays the place to experiment with an arena. Challenges gives those skills a finish line. Keep Arcade as a preview for Phase 10. Its longer run, rivals and bosses can reuse the room system later.

## 1 · Sunset Sprint

**Cross three gates in order and ring the rooftop bell.** This is the Speedrun room from the backlog and the gate race already shown in the Solo preview.

- **Route.** Start on the lower left of Sunset Relay. Jump through the first gate on the left balcony, dash across the centre roof and descend through the right gate. Put the bell above the right balcony. Try a safe jump back up and a faster slide into a kick off the right wall. Keep the route on one screen. Use the existing ledges and suppress pickups, breakables and hazards for this first trial.
- **Read the course.** The next gate has a solid chevron and a number. Later gates have dotted outlines. Passed gates fold into check marks. A missed gate stays active so the player can double back. The bell opens after gate three. Use a short rising three-note phrase across the gates and a distinct bell at the finish. Check the route muted and in greyscale.
- **Start.** Freeze the room on the start pad. Start the clock on the first movement or action input and apply that same input on tick one. Count active simulation ticks at 120 Hz. Pause freezes the room, timer and ghost together. No countdown on retry.
- **Finish.** Sweep the cat’s movement through the gates so a dash cannot skip one. Resolve crossings in travel order, then by gate order for ties. Falling out of bounds or getting knocked out takes priority over a finish on the same tick. Accept a valid finish exactly on a deadline. Record the result once, before showing any celebration.
- **First tuning pass.** Try gold at 5 seconds, silver at 8 and bronze at 12. A slower finish still counts as a clear. Compare integer ticks inclusively and display hundredths, rounding up. Treat these numbers as hypotheses. Record a clean reference run and several first-time attempts before setting the final thresholds.

**First review** · One playable room through **Solo → Challenges**, with an immediate retry and a session best. Show a cold start, a missed gate, a recovery and a clean run. Share a GIF of both routes, isolated gate and bell cues, and the 320 × 180 room card and result screen. Ask where players looked after the first jump, whether they found Retry unaided and whether they chose another attempt. Hold the remaining rooms until the route and restart feel right.

## 2 · The Solo loop

Keep the four existing Solo entries in place. Replace only the Challenges preview. Show the selected room’s thumbnail, one-line objective, medal targets and best result. Use a single list for eight rooms. Leave every shipped room open from the start. Use small icons for race, survival and combat. Hide unavailable controls such as Ghost before a best exists.

| Screen | Main action | Other actions and return path |
| --- | --- | --- |
| Room list | Play the highlighted room | Toggle a compatible ghost. Back returns to Solo with Challenges focused. |
| Attempt | Use existing movement and combat bindings | Start or Esc pauses. Pause offers Resume, Retry and Rooms. |
| Failed attempt | Retry is focused | Show one reason such as “Missed delivery”. Back returns to the same room card. |
| Clear | Retry is focused beside the time, medal and best difference | Next opens the next card and disappears on the last one. Back returns to the list. |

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
| 1 | **Sunset Sprint** · Sunset Relay | Three gates, then the bell. Recover from missed gates. | Safe jumps versus the wall-kick route. |
| 3 | **Floor Is Lava** · Cinder Pit | Reach the exit across lifts and ledges. Touching the marked lower floor ends the run. | A patient route and a risky shortcut. |
| 3 | **Delivery Cat** · Lucky Freight | Carry a ticking parcel to the chute before its fuse expires. Dropping it costs time. | The long conveyor route versus a gap jump. |
| 4 | **One Arrow** · Petal Pass | Thread one arrow through three moving rings. An arrow lost before the third ring ends the run. | Aim from a standstill or jump into alignment. |
| 4 | **Bullet Ballet** · Neon Concert | Dodge a scripted barrage. Lock attacks and telegraph each lane on the beat. | Survive 8, 12 or 16 seconds for bronze, silver or gold. |
| 4 | **Return to Sender** · Split Summit | Bat the shooter’s own projectile back for the knockout. Direct hits do not count. | Read the warning, then time the return. |
| 5 | **Cat Burglar** · Sky Market | Steal from three marked guards and escape. Any knockout fails the room. | Track unique victims and ignore dropped pickups. |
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
| 5 · Rivals | Add the stealth and three-rival rooms, then balance all eight | Check the first minute with a new player and replay value with an experienced player. |

For every batch provide a playable entry through the standard menu, a short capture of success and failure, any new sound previews, the test results and a short list of decisions for review. Record approved changes here. Decide whether to grow beyond eight rooms after observing voluntary retries, confusing failures, medal spread and ghost use. Daily seeds, survival waves, co-op and the longer Arcade run remain [future ideas](ideas.md).

### Code boundaries

- **Room definitions** in `assets/challenges/` hold a stable ID, revision, seed, base arena, spawn, loadout, enabled mechanics, geometry overrides, triggers, objective, time cap and medal thresholds. Validate unique IDs, ordered gates, bounds and thresholds before loading. Keep the 21 competitive IDs and Claw Lab index unchanged.
- **Attempt state** in `code/gameplay/challenges/` owns the timer, objective progress, scripted opponents and verdict. Reuse the normal fixed tick, movement and combat. A single runner must bypass last-survivor scoring. Reset actors, RNG, props, platforms, projectiles, timers, camera, trails and input edges on retry. Never write into shared arena definitions.
- **Presentation and storage** belong in `code/ui/challenges/` and `code/rendering/challenges/`. Route the Solo selection through [home.gd](../../code/ui/home.gd) while the screen can still borrow the right seat. Keep profile files separate from [wardrobe data](../../code/ui/collection.gd). Use the existing mixer and volume settings for new cues.
- **Parallel work** follows the [shared-file agreement](../roadmap.md#parallel-development). Keep the Arcade entry independent for [Phase 10](phase10-plan.md). Coordinate any shared Solo navigation changes with that worktree. No Party Night dependency, protocol change or new network packet is needed for Solo.

## Release checks

- [ ] Replay seeded inputs for a clear, failure, tie and exact medal boundary in every room. Verify the same verdict and tick at 30, 60 and 120 rendered FPS.
- [ ] Retry 100 times in one scene. Check for retained actors, growth in live objects, stale inputs, duplicate sounds, changed seeds or a drifting ghost.
- [ ] Test keyboard, pointer, D-pad, stick, remaps, controller loss and reconnection. Check CRT, sound off and colour-independent cues on the 320 × 180 grid.
- [ ] Enter from a couch with humans and bots, then switch between Challenges, both labs, Versus and Party Night when available. Check profile identity, saved loadouts, replay history, rotation and scores.
- [ ] Add focused headless and rendering suites, update test selection, run the [release checks](../playtesting.md#automated-checks) and verify that normal match, bot and LAN behaviour is unchanged. Update player docs and the rulebook when the feature ships.
