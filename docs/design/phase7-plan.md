# Phase 7 · World expansion

**Review 2 ready on `codex/phase-7-world-expansion`.** [Roadmap](roadmap.md) · [Location ideas](ideas.md#7--places-with-a-single-rule) · [Map Lab](../playtesting.md#map-lab) · [Network guide](../network.md)

Six new locations take the rotation from ten to **sixteen distinct arenas**. Four remixes then bring the picker to **twenty playable layouts**. Keep Claw Lab separate. Every layout is available immediately. Each teaches one rule through a landmark visible in the 160 × 90 preview and a warning that works with sound off.

[Open Review 2](http://127.0.0.1:8747/) · [Launch instructions and drills](../playtesting.md#phase-7-review)

**Review 1 feedback applied.** Midnight Express now spans 1920 × 1080 simulation units. At full width both ends of the train and both exposed rail sections are visible. Crossing the rail line eliminates a cat even with toys off. Neon Concert adds a dancing animal crowd, a DJ who raises both paws for two seconds and two lethal floor jets. The four-pulse speaker rhythm stays independent of the music.

**Review 2 ready.** One ten-round tour visits IDs 10–19 with three bots and a fixed camera. Each layout has a practice shortcut. Four comparisons switch between an original still and a variant clip. One decision covers all ten. Approval is pending.

**Checks.** Godot 4.7.2 passed the headless, graphics and loopback suites. The arena tests exercise four starting positions with toys on and off. Three guests restored all ten layouts, including a girder in transit, a sagging bridge and missing surfaces. The first review and its original clips remain in the local archive. Physical pads, separate computers and opening balance with human players remain for hands-on testing.

## Two reviews for the whole phase

| When | What to play | One decision |
| --- | --- | --- |
| 1 · Direction after the first pair | Two short loops, then one round each on Midnight Express and Neon Concert with three bots. Each loop shows a miss and an escape. | Can you spot the danger and tell when to move at full width? Flag confusing cues or unfair hits together. |
| 2 · Release after all ten layouts | One labelled gallery, four before/after pairs and a ten-round tour with three bots. Open any layout in Map Lab. | Accept the set or name the layouts to revise or hold back. |

Prepare one local review page with a single feedback box per review, isolated preferences, fixed seeds and shortcuts to the tour and individual drills. Show the build and retain earlier captures. Apply feedback and rerun checks internally. Send a short change summary with replacement clips for flagged layouts. No individual asset approvals or scheduled third round.

## Build order

### 1 · Make room in the picker

- [x] Keep original competitive IDs 0–9. Insert new entries before Claw Lab, derive `TRAINING` from the last entry and audit literal limits, theme lookups, lab cycling, gallery captures and tests. Allocate IDs in the order below. Keep all indexed tables aligned. Register entries only when playable.
- [x] In `code/ui/arena_picker.gd` and `menu.gd`, replace the fixed list with a scrolling window, visible range, wheel and clickable arrows. Keep **All arenas** accessible in match selection and **Done** clear of the list. Map visible hit targets to absolute rows. Keep focus visible on keyboard and pad after wrapping. Fit long names and two-digit pick numbers at 320 × 180.
- [x] Exercise focus, wrapping, click targets and renumbering with twenty layouts. Check guest view, ordered repeat, shuffle, lab reset and previews with toys on and off.
- [ ] Begin with standard 1280 × 720 simulation bounds and mixed base weapons. Work from Phase 5 Batch 3. Keep later weapons and wardrobe saves independent. Reconcile shared files and protocol versions with both branches before integration.

### 2 · Prove two contrasting rules, then review once

| ID and landmark | Rule and counter | Repeatable solo check |
| --- | --- | --- |
| 10 · Midnight Express, striped signal gantry | Chevrons count down to a low sign sweeping the train roof. Standing contact knocks the cat back once and can send it onto the rails. Slide under it or drop to the carriage walkway. | Compare standing, sliding and dropping on successive resets. Place clearance between the 18-unit slide and 44-unit standing heights. Check both sweep directions. |
| 11 · Neon Concert, equaliser wall | Four bars fill in sequence. On the fourth pulse the lit speaker rises and its partner descends. Raised DJ paws warn of lethal jets on the bottom floor. | Mute music, ride a full cycle, jump between speakers and drop through on descent. Change track mid-cycle. The fourth pulse must stay on the same simulation tick. Test a jump over the jets. |

Use the train to prove warning, contact and recovery. Use the concert to prove moving surfaces, passenger motion and silent timing. Capture both from the widest camera before Review 1.

### 3 · Complete the six locations without another checkpoint

| ID and landmark | Rule and counter | Repeatable solo check |
| --- | --- | --- |
| 12 · Skyhook Construction, yellow tower crane | A dotted hook path shows where a suspended girder will dock next. Ride across the centre or take the fixed scaffold below. | Board from either end, reverse at each dock and jump off mid-crossing. Check for clipping under the scaffold. |
| 13 · Frozen Harbour, icebreaker bow | Cracks spread under a loaded floe before it breaks. Jump to the stone quay while the gap refreezes. | Trigger the shortest floe, brake at the edge and escape. Return after restoration. Check two cats trigger only one break. |
| 14 · Storm Tower, forked lightning rod | A travelling spark outlines a connected metal run before one shock knocks riders away. Step onto ceramic caps or jump clear. | Stand on metal, then repeat on an adjacent insulator and airborne at discharge. Verify the spark stops at the gap. |
| 15 · Flood District, canal gauge | A rising blue line marks the next submerged tier. Covered grates retract and return as the water recedes. Permanent steps stay dry. | Start at each low corner before high tide. Climb out, cross at peak water and drop back after ebb. Verify a missed climb leaves a recovery shelf. |

Build the girder from the concert mover and the floes from existing brittle sections. Reuse the train warning clock for the storm. Tackle flooding last because several routes change together. Keep the crown and spawn ledges permanent. Skip secondary hazards such as swinging cargo and slippery braking in this pass.

### 4 · Remix familiar silhouettes

Give each variant its own selectable ID, rule caption and route change. Reuse the base architecture. Replace the relevant toy so the player only has one timing problem. Compare the same camera and seed against the original.

| ID and base | Variant | What changes and how to verify it |
| --- | --- | --- |
| 16 · Sunset Relay | Rain Relay | Striped rooftop drains mark a sideways surge across a new lower shortcut. Jump the stream or stay high. Test both downstream landings. |
| 17 · Petal Pass | Snow Pass | A sagging snow bridge spans the lower gap in place of the breakable gate challenge. Cross before it sheds or take the shrine steps. Check recovery from below. |
| 18 · Cinder Pit | Eruption Pit | A swelling crater marks an upward burst that lifts a central raft in place of separate jets. Ride to the rim or use the outer steps. Check headroom at the peak. |
| 19 · Orbit Nine | Dark Orbit | A failing power ring previews which auxiliary walkway will retract in place of gravity cycling. Follow the solid rim. Verify the walkway outline, tags and pickups remain visible in darkness. |

Stop at twenty for Review 2. Keep Ramen Riot, Lucky Paw Casino, Dragon Festival, Cat Food Factory, Sunset Beach and Alien Experiment in the notebook. Revisit up to four after the tour if more layouts would add distinct play.

## Implementation and release checks

Apply these checks to each layout before adding it to the tour.

- [ ] **Geometry and pickups.** Author bounds, ledges, pools, `EXTRA` and `PRIZES` in `assets/maps/arenas.gd`. Reserve ledges 0–3 for spawns. Check the first extra receives the crown, station lookup survives a dropped weapon and scenery sockets still match their ledge and art-pixel X.
- [ ] **Fair routes.** From all four starts, reach the crown and another spawn with basic movement, no weapon or machinery assist and toys off. Repeat with toys on at the worst point in the cycle. Reject a forced opening hit, stranded spawn or inaccessible pickup. Record fastest crown arrival per seat and investigate any uncontested opening.
- [ ] **Simulation and bots.** Author timing and paths in `assets/maps/mechanisms.gd`. Run warning, active and recovery states at 120 Hz in `code/gameplay/mechanisms.gd`. Keep floor IDs stable. Use `sim.machines.surfaces` for collision and bot routes. Test bots waiting, rerouting and recovering with three opponents. Disable toys into a connected static layout.
- [ ] **Presentation.** Share architecture and machinery drawing between the world and picker via `locations.gd`, `districts.gd` and rendering `mechanisms.gd`. Check a still and a moving sequence with fixed and dynamic cameras and CRT. Keep warning shapes legible behind four similarly dressed cats. Compare hitboxes, tags, held gear and replay frames.
- [ ] **Host authority.** Update snapshot encoding, restore, prediction, disconnect cleanup, version and [network notes](../network.md) together. Reject incompatible map tables. Restore mid-warning, mid-contact and mid-recovery with effects packets skipped. Verify host and guest agree on surfaces, riders, hit count and next transition. Restore the guest’s prior picks on leave.
- [ ] **Evidence.** Add gameplay, bot and picker cases under `tests/`, captures under `tests/rendering/` and host plus three guests under `tests/network/`. Run `./tests/run.sh all` with a display and UDP 28741 available. Inspect logs for script errors. In Map Lab cycle with F6/F7, reset with F8, check drop-through and repeat each drill. Record physical pad and separate-machine results separately from simulated input and loopback.
- [ ] **Handoff.** Keep generated review media in ignored `dist/`. Update the README counts, feature inventory, playtest routes and curated previews as layouts ship. Report held layouts separately and count only playable entries.
