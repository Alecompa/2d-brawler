# Phase 5 weapon matchups

Open [Batch 7](http://127.0.0.1:8745/) and choose **Playtest**. Pick two starters, try **Play duel**, then swap weapons with **⇄**. The first question for human play is whether a Tuna user can bait out a rocket and still get off the platform in time. Try again with four cats, where a trap can affect several opponents.

## Rulings

| Exchange | Result |
| --- | --- |
| Bat or Katana against a projectile | A bat returns the shot, including a bubble or a rocket. Batting a Teleport Ball changes the destination and keeps the original thrower linked. A katana can cut the ball, but leaves bombs and thrown gear alone. |
| Tuna on metal | Only the struck platform sparks and deals damage. The fish rides a lift, loses its charge on collapse and stays live if the thrower dies. Bat it onto another deck to restart the warning or cut it with a katana. |
| Magnet in a scramble | Grabs, catches and throws resolve before automatic attraction. Batch 6 requires 200 ms of continuous contact with one rival. Free bombs and stickies take priority and retain their owner and fuse. Each live fuse can trigger attraction once. A disarm preserves ammo on the stolen weapon and the dropped Magnet. |
| Two Gravity Cannons | Each field holds up to six shots. Release transfers credit. Disarming a charging cat frees its shots with their original owners. Gear carrying a sticky stays attached on the ground. |
| Bubble against direct hits | A shot or melee hit pops the shell. One Scatter or Double volley frees the cat even if later pellets reach it. A second trigger pull can kill. Explosions remain lethal. |
| Bubble against movement | A pending teleport carries the shell along. Gravity cannot pull the trapped cat, but a discharge can pop the shell. An escape over a pit still leaves the cat airborne. |

The focused suite in `tests/weapon_interactions_tests.gd` runs 175 checks including the eight clip scenarios. Additional tests cover returning gear, ownership, insulated surfaces, replay and round resets. Starting two weapons together in a duel does not guarantee their projectiles collided.

## Bot balance

The same 2,592 duels ran on Batch 4 (`59f7d78`) and Batch 5. Each ordered pair played four trials with Normal bots on the Claw Lab floor and four with Fierce bots on Sunset Relay. This gives 16 trials per distinct pair across both seat orders and eight per mirror. Pickups, steals and throws stayed on. The counts measure wins by starting kit, including later swaps. Each starter has 272 trials against other weapons.

| Starter | Before | Now |
| --- | ---: | ---: |
| Rocket | 175 | 178 |
| Katana | 201 | 174 |
| Magnet | 126 | 132 |
| Ball | 92 | 118 |
| Bubble | 68 | 102 |
| Gravity | 116 | 102 |
| Sticky | 72 | 95 |
| Bomb | 68 | 93 |
| Tuna | 63 | 77 |

In preview play, Katana reach against cats fell from 92 to 80 units and its swing from 140 to 115 ms. Bubble speed rose from 740 to 850. Bots try steals against trapped opponents and use throws to break standoffs or avoid close blasts. The median round fell from 150 to 137 ticks at 120 Hz. Five rounds reached the 12-second limit before tuning and none did afterward. The tuned run had 24 draws.

Rocket and Katana still win more openings than Tuna. The two fixed openings favour immediate attacks. Human play and fights with several rivals are the next checks before changing damage or pickup frequency. The [playtest guide](../playtesting.md#phase-5-weapon-tests) covers the drills.

## Batch 6 follow-up

With the Magnet delay, new tricks and bot behaviour enabled, all 2,592 seeded duels finished within 12 seconds. There were 29 draws and the median was 141 ticks. Magnet openings won 118 of 272 non-mirror trials, down from 132 in Batch 5. Katana rose to 193 wins. Multiple changes landed together, so test these matchups by hand before attributing the differences to any one change. The dashboard's Batch 5 table retains its original comparison.

## Final balance pass

Batch 7 repeats the same opening schedule against Batch 6 (`ca6b27f`). Every duel finished within 12 seconds. The median rose from 141 to 145 ticks and draws fell from 29 to 28. Each row below counts wins in 272 non-mirror starts. Full results are in **Playtest → Bot balance results**.

| Starter | Batch 6 | Final |
| --- | ---: | ---: |
| Katana | 193 | 179 |
| Rocket | 176 | 175 |
| Tuna | 81 | 105 |
| Gravity | 87 | 91 |
| Bomb | 81 | 85 |
| Sticky | 84 | 86 |
| Ball | 117 | 102 |

Expanded shortens the Katana swing to 90 ms, its lunge lock to 85 ms and its reach to 72 units against cats and 76 against shots. Gravity starts at 70% range, pushes harder on release and displays a pip for each held shot. Tuna slaps launch rivals harder. Bots can intercept incoming fire with Gravity, return a volley early and throw gear to avoid close blasts or a slow floor charge.

The strongest and weakest starting totals are now 94 wins apart, down from 112. These two openings still favour immediate attacks. Compare Bomb, Sticky and Gravity in crowded fights and try the Ball on a map with pits. The sweep counts swaps and tests several changes together. It cannot isolate a single weapon change or predict human win rates.

## Reproduce the checks

- Run `./tests/run.sh all` for simulation, graphics and UDP loopback. The snapshot test sends every ordered opening through the encoder and decoder twice for 648 comparisons. It then samples the ten Cat tricks scenarios and a captured Scatter volley for a combined 1,545 comparisons. Separate two- and four-player runs exercise live networking, including a steal with three guests. Use the same [protocol](../network.md) on every machine.
- Run `godot --headless --path . --script tools/weapon_sweep.gd` and save the printed `user://weapon-sweep.json` before running another build. Compare the Batch 6 and final files with `python3 tools/weapon_report.py before.json after.json --final`. Omitting the flag targets the archived Batch 5 report.
- `tests/phase5_soak_tests.gd` runs four bots at each difficulty on all ten arenas at round numbers 1, 2 and 3. All 90 finished. The longest took 12.8 seconds. The base seed is 578 plus arena index plus 100 per round offset. Bot seeds add the seat index.
- For a disputed result record arena, seed, both weapons, seat order, input tick, expected owner, actual ammo and a replay. Repeat timing-sensitive exchanges over LAN on separate machines and check the warning and hit with a physical controller.
