# Fuse Cats design notebook

[Development order](roadmap.md) · [Existing experiments and playable features](../roadmap.md)

These are candidates. Start with one strong example, play it with friends and expand only when the cause of a win or loss is readable. Preserve the chunky grid. Keep optional flourishes out of collision and network authority.

## 4 · Sound and character

The [feature list](../roadmap.md) records the first seven songs, victory theme, voices, arena ambience, combat cues, reactions and replay. The targets below describe the wider sound and animation ideas.

### Original score

Aim for 12–16 pieces. Give each a memorable hook and leave room around shots and countdowns. The seven existing tracks establish the palette. Keep random listening available while testing location-based cues.

| Situation | Musical brief |
| --- | --- |
| Title and character select | A short synthwave signature, then a playful funk bass and arcade percussion while friends join |
| Neon skyline | Fast broken chords over a driving electronic beat |
| Petal Pass | Plucked chip lead and answering flute shapes, with space for bow releases |
| Cinder Pit | Industrial percussion and distorted low pulses |
| Orbit Nine | Space disco with floating delayed harmonies |
| Sky Market | Bright, syncopated future funk |
| Last two, match point and knockout | Layer percussion, intensify the current motif, then leave a short gap or filter sweep on the final hit |
| Podium | An absurdly triumphant variation of the title hook |

Give each weapon a recognisable attack, empty sound and pickup cue. Test bullet flybys, ricochets, escalating fuse ticks, crunchy impacts, metal, glass and wood footsteps, UI acknowledgement, an opening three-note call and bass hit. Mix rain, trains and traffic below danger cues. Separate music, weapons, voices, ambience and UI under master volume. Offer light synchronised rumble. Compare rapid volleys with headphones and laptop speakers.

### Acting on the grid

Flatten ears on a near miss, raise fur around a live bomb, look toward threats, let tails follow acceleration, widen eyes during long falls and struggle with oversized weapons. Shake off soot after a blast, groom, chase a tail or nap during idle time, and let a shocked winner realise they survived. Give ghosts expressions. Build on existing ear, tail, grooming and ghost poses. Keep hand, muzzle, facing and feet anchors fixed when a pose changes. Check idle, mirrored movement, four colours, accessories and the furthest camera.

Expand meows with held pitch bends, movement expressions and overlapping choruses. Give jump, fall, theft and surprise their own short voices. Check that a stolen pickup still reads under four simultaneous meows.

### Contacts and presentation

Test directional sparks, trails, shell and magazine drops, material debris, shockwaves, catch and parry flashes. Prototype 45–65 ms hit stop and 1–3 art pixels of directional shake in isolation. Keep hazard tells visible in reduced-effects mode. Frame the final knockout in slow motion and cut a short automatic replay with an immediate skip. A replay should explain who caused the reversal.

Try a live title fight, quick menu transitions, cats entering seat cards, looping arena previews, a short skippable establishing shot, surprised podium poses and reactions between winners and losers. Awards could include Most Dangerous to Themselves, Professional Thief and Certified Coward. Keep lobby actions visible throughout.

## 5 · Weapons and universal tricks

The [Phase 5 plan](phase5-plan.md) covers the eight weapons in the Expanded set and describes their counters, drills and tests. Decoy Cat, Railgun, Banana Peel and Mystery Box remain ideas. The longer-term target is 25–30 distinct silhouettes. Use the existing throw, catch and steal rules wherever possible. Begin with readable projectiles, then tackle linked objects and unusual status effects.

| Prototype | Payoff and counterplay |
| --- | --- |
| Electric Tuna | Slap a cat or electrify the landing platform. Jump or cross to the next ledge during the charge. |
| Gravity Cannon | Spend a rare high pickup’s single charge to gather loose objects, shots and cats, then release them. Flank during the wind-up. |
| Magnet Gun | Stay close through a 200 ms charge to steal a loaded metal weapon. Nearby free bombs take priority and keep their fuses. |
| Boomerang Blade | Hold Fire or Throw for up to double reach. Outbound and return paths both threaten. Catch it or dodge your own throw. |
| Bubble Gun | Trap a cat in a rising bubble. Struggle to burst it or have another player shoot it. |
| Rocket Launcher | Huge blast and recoil invite rocket escapes and self-eliminations. Telegraph the launch. |
| Teleport Ball | Swap places with the ball. Rivals can redirect it before the swap. |
| Decoy Cat | A convincing double explodes when shot. Give it a subtle repeated gesture. |
| Trash Can Lid | Block in one direction or throw away the protection. Attack from above. |
| Railgun | A visible line crosses scenery during charge. Move out of line before the beam fires. |
| Banana Peel | Skid in the direction of travel. Owners can trip too. Jump the peel. |
| Mystery Box | Clearly signal a random prize or catastrophe. Make the opening delay long enough to flee. |

[Expanded](phase5-plan.md) adds a **perfect catch** inside the existing catch window to empower one throw. A **head stomp** bounces the attacker and briefly stuns the target. **Playing dead** lets a live cat flop, slide and spring back up, with a tell and recovery time. The returning Sunset Relay lift can crush a grounded rival. Each trick has its own switch. Future experiments include juggling airborne weapons and rewarding a last-second wall kick.

## 6 · Wardrobe and identity

The [wardrobe](phase6-plan.md) implements eight presets, five mixable visual slots, voices and celebrations. The following list includes further options. Local profiles remember tabby, calico, tuxedo, orange, hairless or cybernetic fur. Try a samurai helmet, cardboard crown, ramen bowl, space helmet, glasses, eyepatch, moustache or cyber-eye. Layer bomber jackets, hoodies, kimono or space suits over the body. Add fluffy, robot, lightning or flaming tails. Preserve player colour in every outfit.

Let players pick deep, tiny, robotic or dramatic voices and breakdance, nap, groom or flex on the podium. Try pixel bursts, feathers, smoke and ascending ghosts on elimination. Store personal bests, mastery badges, portraits, music, costume achievements, secret feats and trophies locally. Keep all competitive maps, weapons and mechanics immediately playable.

## 7 · Places with a single rule

[The arena guide](../playtesting.md#map-lab) describes the live mechanics. This list also includes ideas for future locations and variations.

| Location | Landmark and drill |
| --- | --- |
| Midnight Express | Duck on a speeding train roof under approaching signs. Test the warning at full camera width. |
| Ramen Riot | Bounce between giant pots over moving kitchen belts. Avoid flying noodles. |
| Flood District | Rising water removes low routes. Always leave a climbable exit. |
| Lucky Paw Casino | Slot reels determine drops and events. Show the result before it activates. |
| Frozen Harbour | Swinging cargo crosses cracking ice. Check braking on the shortest floe. |
| Skyhook Construction | Cranes rearrange the skyline. Trace the hook path before a lift. |
| Dragon Festival | Ride a mechanical dragon through lanterns and timed fireworks. |
| Cat Food Factory | Conveyors feed giant presses. Let a player reverse the belt. |
| Storm Tower | Warn before lightning conducts through connected metal platforms. |
| Sunset Beach | Break sandcastles, bounce off umbrellas and time incoming waves. |
| Neon Concert | Ride beat-driven platforms. Light bars communicate the rhythm when muted. |
| Alien Experiment | Escape tractor beams through portals and timed gravity reversals. |

Rain Relay, Snow Pass, Eruption Pit and Dark Orbit are playable. Future variants could add city blackouts or failing space station lights. Preserve contrast and preview the active rule.

## 8 · Party nights

| Mode | Match rule |
| --- | --- |
| Nine Lives | Spend a shared run of nine lives per cat across arenas. |
| Gun Ladder | An elimination advances the killer to the next weapon. |
| Hot Potato | Transfer a ticking bomb before it explodes. |
| King of the Rooftop | Hold a moving zone to score. |
| Juggernaut | One heavily armed cat faces the rest. Rotate the role. |
| 2v2 | Team points, obvious colours and optional friendly fire. |
| Golden Fish | Survive with the fish while everyone hunts you. |
| Assassins | Score for a secret target. Design private assignment for shared screens first. |
| Random Roulette | Draw another compatible ruleset every round. |

Test loser’s choice between three glitch cards. Candidates include giant heads, one bullet, endless banks, exploding ghosts, hidden weapons until fired, explosive jumps, position swaps, collapsing floors, grenade starts and meow knockback. Exclude incompatible combinations. Let hosts save a pool, rotation and rules preset.

## 9–10 · Solo, arcade and co-op

A room stores a seed, spawn, loadout, geometry, trigger sequence, objective and medal thresholds. Use instant retries and record inputs for local best ghosts tied to the room version. Build eight examples before scaling toward 50–100.

| Room | Objective |
| --- | --- |
| Nine Seconds | Eliminate three enemies within nine seconds. |
| Bullet Ballet | Survive a projectile pattern without attacking. |
| Delivery Cat | Carry a live bomb across the course before the fuse ends. |
| One Arrow | Line up three targets with one shot. |
| Return to Sender | Win using only reflected projectiles. |
| Floor Is Lava | Finish without touching the ground. |
| Cat Burglar | Steal every weapon without killing anyone. |
| Speedrun | Chain dashes, slides and wall jumps through a timed course. |

Reuse those systems for daily seeds, time trials, weapon mastery, escalating survival waves and boss rush. A 20–30 minute arcade run introduces rivals, special conditions and mini-bosses every few rooms, ending against a giant corporate robot cat atop a collapsing skyscraper. Record time, score and rank. Design two-player cooperative versions around shared rescues and complementary routes.

## 11 · Release checks

Instant rematch, favourites and presets, inactive-seat handling, controller reconnect without losing a seat, redundant player symbols, colour accessibility, effect and shake sliders, reliable online play and independent macOS, Windows and Linux launches. Test a new player’s first minute, a full couch session, separate network hosts and a clean install.
