# Phase 5 · Weapon playground

**Batch 7 is ready for final review on `codex/phase-5-playground`.** [Roadmap](roadmap.md) · [Weapon ideas](ideas.md#5--weapons-and-universal-tricks) · [Current combat controls](../../README.md#default-controls)

## Final pass · Batch 7

All 18 Batch 6 items were approved without revision notes. The final candidate is on the Phase 5 branch. The [dashboard](http://127.0.0.1:8745/) opens on five new clips. Try **Playtest → Ten arenas** before deciding whether to merge.

- **Expanded** is the branch default. **Original** keeps the ten existing weapons and disables all four tricks. Lobby rules apply to the entire match, including guests.
- On the seven mixed arenas one opposite pair gets a featured weapon and the other gets regular gear. The pair changes with map and round. Refills alternate pools every eight seconds. Spawn dispensers on Petal Pass, Cinder Pit and Orbit Nine retain their themes.
- A high crown can carry Gravity on rounds 2, 5, 8 and so on. Mixed arenas award Rocket on rounds 3, 6, 9 and so on. The 12-second refill restores the arena prize. Starting kits, training and party overrides are separate.
- Compare the [final balance results](weapon-interactions.md#final-balance-pass) and [playtest notes](../playtesting.md#phase-5-weapon-tests). Automated checks cover bots, local inputs, host snapshots and two- and four-player loopback. Physical controllers and separate computers remain hands-on checks.

## Cat tricks · Batch 6 approved

Batch 5 received eight approvals and one revision request. The Magnet now needs 200 ms of uninterrupted proximity to one rival. A rising coil sound and filling bar give away the attempt. Leaving the ring cancels the steal without spending ammo. Free bombs still interrupt immediately.

Batch 6 on the [review dashboard](http://127.0.0.1:8745/) has ten GIFs and eight isolated cues. The [playtest guide](../playtesting.md#phase-5-weapon-tests) covers the four repeatable drills and the Magnet partner. Each trick has its own switch under **G**.

| Trick | Preview default | Counter or trade-off |
| --- | --- | --- |
| Perfect catch | A Grab in the final 45 ms before predicted contact grants one 45% faster throw. Gold sparks mark the caught weapon. | Earlier grabs still catch within the normal 125 ms window. Swapping the weapon loses the bonus. |
| Head stomp | Hold Down while descending onto a head to rebound and stun the other cat for 175 ms. | Step out from under the dive. The victim has 650 ms of extra protection from repeat stomps after the stun. |
| Playing dead | Down + Meow flattens the cat for up to 1.25 seconds. Momentum carries it forward. Release Meow or tap Jump after 160 ms to spring up. | The eye and tail twitch. Low hits and blasts remain dangerous, and recovery locks attacks for 150 ms. |
| Lift crush | Sunset Relay warns for 500 ms before the car descends. Contact with a grounded cat inside the striped area counts as a crush by the operator. | Step outside the stripes. Riding up is safe. Turning off Arena toys also turns off the lift. |

Compare the two catch clips with sound muted. Check whether the Magnet leaves enough time to escape and whether the lift alarm cuts through a four-cat fight.

## Matchups · Batch 5 reviewed

Batch 4 received ten approvals and four change requests. The [dashboard](http://127.0.0.1:8745/) keeps those original clips and notes. Batch 5 shows the revised ledge shock, automatic magnet and lower bubble pop alongside the new counters. Review eight GIFs and one cue, then use **Playtest** to choose any two starting weapons. Compare the [practice drills](../playtesting.md#phase-5-weapon-tests) with a four-cat match.

The [interaction report](weapon-interactions.md) covers 153 different pairs and 18 mirrors. Try Rocket and Katana against Tuna, Bubble and Gravity from both sides. Check whether a human can identify the escape in time and whether control weapons earn their slot in a crowded fight.

## Arena hazards · Batch 4 revisions

| Weapon | Counter and risk | Defaults |
| --- | --- | --- |
| Electric Tuna | A thrown fish slaps a rival and charges the metal it lands on. Jump or move off the lit deck before discharge. A grounded thrower can be knocked out too. | Two fish, 850 ms warning, 1.15 s recovery |
| Bubble Gun | A hit lifts a cat and locks its attacks. Tap Jump three times, wait for the shell to expire or have another cat pop it with a shot. The cat keeps its weapon. | Four shots, 1.6 s maximum lift, 650 ms recovery |

The warning and damage stay on the landing platform, including on a moving lift. A collapse cancels the charge. The wooden gate and walkway on Petal Pass and selected Sky Market stalls insulate.

Review the floor warning at wide zoom and the bubble dots with sound muted. Check whether a rescue shot feels intentional in a crowded fight. Track unresolved pairings in the [weapon interaction checklist](weapon-interactions.md).

## Stolen gear · Batch 3 revisions

Eight approvals and three change requests were saved. The original queue keeps those decisions. Batch 4 shows the revisions in **Over the shoulder**, **Wood stays put** and **One shot at the crown**.

| Weapon | What to look for | Defaults |
| --- | --- | --- |
| Magnet Gun | Stay close for 200 ms to take the nearest eligible weapon and its remaining rounds. Bats, bows, tuna, empty weapons and other magnets stay put. Nearby free bombs and stickies take priority, including thrown gear. Ownership and live fuses stay intact. | Three contacts, radius 112 (28 art pixels), recovery 420 ms |
| Gravity Cannon | Hold Fire to pull rivals and loose gear toward the muzzle and suspend up to six bullets, arrows or pellets. Release to launch the bundle and push nearby rivals. A rear attack or a live bomb gets through. | One charge, maximum range 420, automatic release after 850 ms |
| Teleport Ball revision | Hold Fire or Throw to extend the marker. Release to commit. A tap keeps the original distance. | Range 360–720, full charge in 700 ms |

Check that the magnetic latch is audible on contact, the cannon’s open side is easy to read and the violet marker predicts the destination. The cannon leaves fixed dispensers, teleport balls and returning blades in place. Captured fire changes ownership on release. Losing the cannon restores the original shots. In preview matches the cannon can appear on rounds 2, 5, 8 and so on, only at a crown in the upper 36% of the map. The next refill restores the arena prize. Explicit kits, special modes and training remain available for testing.

## Escapes · Batch 2 approved

Select **Escapes** on the dashboard to revisit the ten approved items. The first shot passes the practice partner. On alternate shots the partner tries to bat the projectile back. Compare the six exchanges and four sounds with the [playable drills](../playtesting.md#phase-5-weapon-tests).

| Weapon | Behaviour to judge | Defaults |
| --- | --- | --- |
| Rocket Launcher | Fire downward in the air to recover. Firing too close to the floor can kill the shooter. The bat transfers ownership and a katana can cut a rocket out of flight. | Three rounds, 100 ms ignition, speed 940, recoil 1100, blast radius 1.25 times the bomb radius |
| Teleport Ball | Fire or throw to swap with the ball. A marker shows the destination. A bat redirects the marker while the original thrower remains linked to it. A katana cancels the swap. | A tap travels 360 units at speed 800, then a 400 ms countdown. One ball drops at the departure point. |

The approved Teleport Ball clip included a request to charge the throw for extra distance. The original tap example remains in Escapes. Batch 3 shows the full charge.

## Return fire · Batch 1 approved

Use the [playtest guide](../playtesting.md#phase-5-weapon-tests) and [local dashboard](http://127.0.0.1:8745/). Use **Original** for the ten-weapon pool and **Expanded** for the new pickups. Both weapons leave the hand on Fire or Throw. Grab transfers the physical weapon to the catcher.

| Weapon | Behaviour to judge | Default settings |
| --- | --- | --- |
| Boomerang Blade | Flies out in amber, pauses and turns pink. The blade retraces its path to the launch point. The owner can move away, catch it or take the hit. | Speed 880, reach 440, turn 100 ms, shared catch window 125 ms |
| Trash Can Lid | Blocks repeated frontal gunfire while held. Try a rear shot, a steep attack, melee or explosives to get past it. Catching the thrown lid gives the defender the shield. | Throw speed 1200 |

The six GIFs use scripted inputs in the game simulation. Each pair of slow-motion clips shows a counter and a risk. Four isolated weapon cues accompany the two empty-weapon sounds from main. The three-bot match lets reviewers hear the mix during play. All 12 items were approved without revision notes. Both weapons are available in Expanded.

## First playtest

Can a player turn an incoming attack against its owner after seeing it once? Start with the **Boomerang Blade** in Claw Lab. A rival can jump over the outward pass, catch the returning blade and throw it back. The owner has to watch both directions. The review should show whether the losing player understood the danger and had a fair chance to react.

Build this first test around the existing Fire, Grab and Throw inputs. Keep the ten current weapons available for comparison. Add prototypes to normal match rotations only after testing them in isolation.

## Review sequence

| Batch | What to try | What the reviewer should see |
| --- | --- | --- |
| 1 · Return fire | Boomerang Blade first, then Trash Can Lid | The blade changes direction and can hit its owner. The lid blocks a frontal shot, leaves the back exposed and costs its protection when thrown. |
| 2 · Escapes | Rocket Launcher and Teleport Ball | Recoil can save a falling cat or cause a self-KO. A rival can bat the ball away before the swap. Show the destination before it commits. |
| 3 · Stolen gear | Magnet Gun and Gravity Cannon | A bomb can intercept a disarm. A charging cannon pulls gear into view and gives another player time to flank. Check ownership after release. |
| 4 · Arena hazards | Electric Tuna and Bubble Gun | A visible charge warns cats to leave the charged platform. A trapped cat can escape a rising bubble, and another player can burst it. |
| 5 · Matchups | Pick both starters, swap them and compare with bot results | Shots rescue trapped cats, redirects preserve the right owner and only the landing platform sparks. |
| 6 · Cat tricks | Perfect catch, head stomp, playing dead and lift crushes, one switch at a time | Compare each with the same encounter disabled. Watch for accidental activation, a misleading death pose, repeated stuns and ambiguous kill credit. |
| 7 · Final review | Play through all ten arenas or swap sides in a custom duel | Check paired openings, power pickups, the cannon counter, Katana recovery and the Tuna slap against the [bot results](weapon-interactions.md#final-balance-pass). |

Eight weapon candidates are enough for the first pass. Keep the Railgun and Decoy Cat in reserve. Drop or rework a candidate if players cannot identify a counter or it duplicates an existing weapon.

## Original implementation brief

1. **Flight.** Give the blade one outward trip and one return. Try a short spin and two different tones at the turn. Use shape and motion so direction stays readable with sound off. Compare a return to the launch point with a return toward the moving owner.
2. **Ownership.** Start with one blade per pickup. A successful grab transfers that blade. A missed catch leaves one recoverable pickup after the return. Test a full inventory, an owner falling off the map, deflection, a simultaneous grab and a round reset. Each outcome must account for exactly one blade.
3. **Counters.** Reuse the normal catch window first. Tune speed, reach and turn delay separately. Keep the tighter perfect catch experiment for the tricks batch. Decide how the bat, katana and broken scenery interact with each leg before opening the weapon to public matches.
4. **Bots and network.** Teach each bot level to recognise the return path without reacting to unseen inputs. The host resolves flight, contact and credit at the existing 120 Hz. Check which fields clients and local replays need for the return. Update protocol compatibility and the network guide if the wire format changes.

## Review and testing

For each candidate, propose a dashboard entry with a normal-speed exchange, a frame-steppable counter, a failure or self-KO, isolated cues and a four-cat mix. Include a repeatable Claw Lab setup with a fixed seed, a quick match with bots and the settings used. Keep revisions and approvals together. Ask which cue gave away the attack, what the defender tried and whether they would fight over the pickup again.

| Check | Evidence to collect before keeping a candidate |
| --- | --- |
| Rules | Repeat the same inputs and seed. Compare scores, ammo, pickups and owner after every contact. Verify disabled weapons stay out of drops, starting kits and Arms Race. |
| Readability | Compare a close duel on Sunset Relay and a wide fight on Neon Canyon, with CRT on and off, muted and with the full mix. Check the replay at the instant ownership changes. |
| Local play | Try two keyboards, remapped pads and four seats. Compare round length, self-KOs, failed grabs and time spent unable to act against the same rotation with the current pool. |
| Bots | Run Chill, Normal and Fierce on every arena. Inspect falls, stalled pursuits, return-path dodges and whether bots monopolise contested pickups. |
| Network | Run a host and three clients, then repeat across two machines with delay and loss. Check the same winner, inventory and arena state after a simultaneous catch, disconnect, replay skip and rematch. |
| Regression | Run `./tests/run.sh all` and inspect the logs. Replay the Phase 4 audio tour and check that new sounds leave the fuse, near miss and final hit audible. |

End each batch with a **keep, revise or shelve** decision per item. Record the chosen counter, approved visuals and sounds, remaining risks and a way to reproduce each issue. Update the playable inventory only for accepted features.
