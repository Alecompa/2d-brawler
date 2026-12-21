# Phase 7 · World expansion

**Integrated on `codex/phases-5-7-integration` from `codex/phase-7-world-expansion`.** [Roadmap](roadmap.md) · [Location ideas](ideas.md#7--places-with-a-single-rule) · [Map Lab](../playtesting.md#map-lab) · [Network guide](../network.md)

Six new locations take the rotation from ten to **sixteen distinct arenas**. Four remixes then bring the picker to **twenty playable layouts**. Keep Claw Lab separate. Every layout is available immediately. Each teaches one rule through a landmark visible in the 160 × 90 preview and a warning that works with sound off.

[Open the final tour](http://127.0.0.1:8747/) · [Launch instructions and drills](../playtesting.md#phase-7-review)

**Review 1 feedback applied.** Midnight Express now spans 1920 × 1080 simulation units. At full width both ends of the train and both exposed rail sections are visible. Crossing the rail line eliminates a cat even with toys off. Neon Concert adds a dancing animal crowd, a DJ who raises both paws for two seconds and two lethal floor jets. The four-pulse speaker rhythm stays independent of the music.

**Review 2 feedback applied.** All ten layouts remain in the rotation. The tour visits IDs 10–19 with three bots and a dynamic camera. Each layout has a practice shortcut. Four comparisons switch between an original still and a variant clip. Both feedback rounds are complete.

- Midnight Express brings the roof starts closer together and leads the chase left or right. Zoom widens as players split up. Two sleeper coaches trail a diesel locomotive. Catwalk arrows warn of the passing sign.
- Frozen Harbour adds a neon waterfront, an illuminated icebreaker and reflections behind the ice.
- Flood District applies 43% gravity underwater. Surfacing refills the air meter. Continuous submersion for 2.5 seconds causes a knockout.
- Rain Relay pours water from the two inner balconies. Crossing a waterfall cuts horizontal travel to 45% until clear.
- Eruption Pit sends four lethal lava bombs onto marked ledges. Stay in the middle of the rising raft or dodge the arcs and short-lived splashes.
- Dark Orbit brings the planet closer as its rings rotate. Two asteroid strikes destroy the lower bridges, which rebuild after four seconds each.

**Checks.** Godot 4.7.2 passed the headless, graphics and loopback suites. The arena tests exercise four starting positions with toys on and off. Three guests restored all ten layouts, including a girder in transit, a sagging bridge and missing surfaces. Both reviews and their clips remain in the local archive. Physical pads, separate computers and opening balance with human players remain for hands-on testing.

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
- [x] Use 1280 × 720 bounds except on the train. The integration branch combines Phase 5 Batch 5, the Phase 6 wardrobe and the final arena rules on protocol 23. The standard launcher keeps the original weapon pool.

### 2 · Prove two contrasting rules, then review once

| ID and landmark | Rule and counter | Repeatable solo check |
| --- | --- | --- |
| 10 · Midnight Express, overhead sign | Chevrons count down to a low sign sweeping the train roof. Standing contact knocks the cat back once and can send it onto the rails. Slide under it or drop to the carriage walkway. | Compare standing, sliding and dropping on successive resets. Place clearance between the 18-unit slide and 44-unit standing heights. Check both sweep directions. |
| 11 · Neon Concert, equaliser wall | Four bars fill in sequence. On the fourth pulse the lit speaker rises and its partner descends. Raised DJ paws warn of lethal jets on the bottom floor. | Mute music, ride a full cycle, jump between speakers and drop through on descent. Change track mid-cycle. The fourth pulse must stay on the same simulation tick. Test a jump over the jets. |

Use the train to prove warning, contact and recovery. Use the concert to prove moving surfaces, passenger motion and silent timing. Capture both from the widest camera before Review 1.

### 3 · Complete the six locations without another checkpoint

| ID and landmark | Rule and counter | Repeatable solo check |
| --- | --- | --- |
| 12 · Skyhook Construction, yellow tower crane | A dotted hook path shows where a suspended girder will dock next. Ride across the centre or take the fixed scaffold below. | Board from either end, reverse at each dock and jump off mid-crossing. Check for clipping under the scaffold. |
| 13 · Frozen Harbour, icebreaker bow | Cracks spread under a loaded floe before it breaks. Jump to the stone quay while the gap refreezes. | Trigger the shortest floe, brake at the edge and escape. Return after restoration. Check two cats trigger only one break. |
| 14 · Storm Tower, forked lightning rod | A travelling spark outlines a connected metal run before one shock knocks riders away. Step onto ceramic caps or jump clear. | Stand on metal, then repeat on an adjacent insulator and airborne at discharge. Verify the spark stops at the gap. |
| 15 · Flood District, canal gauge | A rising blue line marks the next submerged tier. Covered grates retract and return as the water recedes. Permanent steps stay dry. | Start at each low corner before high tide. Climb out, cross at peak water and drop back after ebb. Compare a jump from the recovery shelf with staying submerged until the air meter empties. |

Build the girder from the concert mover and the floes from existing brittle sections. Reuse the train warning clock for the storm. Tackle flooding last because several routes change together. Keep the crown and spawn ledges permanent. Skip secondary hazards such as swinging cargo and slippery braking in this pass.

### 4 · Remix familiar silhouettes

Give each variant its own selectable ID, rule caption and route change. Reuse the base architecture. Replace the relevant toy so the player only has one timing problem. Compare the same camera and seed against the original.

| ID and base | Variant | What changes and how to verify it |
| --- | --- | --- |
| 16 · Sunset Relay | Rain Relay | Race through both waterfalls against a runner on the lower dry route. Check speed recovers in the gap. |
| 17 · Petal Pass | Snow Pass | A sagging snow bridge spans the lower gap in place of the breakable gate challenge. Cross before it sheds or take the shrine steps. Check recovery from below. |
| 18 · Cinder Pit | Eruption Pit | Ride the middle of the raft while lava arcs out to four marked ledges. Verify each splash cools after 30 ticks. |
| 19 · Orbit Nine | Dark Orbit | Watch the planet approach, dodge the incoming rocks and leave the marked bridge before it shatters. Check that the next pass reverses the order. The outer pads and upper routes stay intact. |

Stop at twenty for Review 2. Keep Ramen Riot, Lucky Paw Casino, Dragon Festival, Cat Food Factory, Sunset Beach and Alien Experiment in the notebook. Revisit up to four after the tour if more layouts would add distinct play.

## Implementation and release checks

- [x] Verify spawn slots, crown routes from all four starts with toys on and off, pickup stations and scenery sockets.
- [x] Run 120 Hz machinery, collision, bot escape and reset tests. Check train tracking, water entry and recovery, slowing in both falls and the flight and cooling of each lava bomb.
- [x] Run the graphics and CRT checks. Inspect the arena gallery and tour clips. Verify all ten practice shortcuts and the four original comparisons.
- [x] Run `./tests/run.sh all` with Godot 4.7.2. Check three loopback guests restore all ten arenas, including a submerged cat and the missing grates. Confirm disconnect cleanup.
- [x] Update the README, roadmap, Map Lab drills, network guide and curated gallery. Keep generated clips and versioned feedback in ignored `dist/phase7/`.

Physical controllers, separate computers and competitive opening times with human players remain unverified. The integrated build keeps the Phase 5 preview weapons available through their own launcher.
