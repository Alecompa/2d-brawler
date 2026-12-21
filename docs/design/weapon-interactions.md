# Phase 5 weapon matchups

Open [Batch 5](http://127.0.0.1:8745/) and choose **Playtest**. Pick two starters, try **Play duel**, then swap weapons with **⇄**. The first question for human play is whether a Tuna user can bait out a rocket and still get off the platform in time. Try again with four cats, where a trap can affect several opponents.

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

## Reproduce the checks

- Run `./tests/run.sh all` for simulation, graphics and UDP loopback. The snapshot test sends every ordered opening through the encoder and decoder twice for 648 comparisons. It then samples the ten Cat tricks scenarios for a combined 1,480 comparisons. Separate two- and four-player runs exercise live networking, including a steal with three guests. Use the same [protocol](../network.md) on every machine.
- Run `godot --headless --path . --script tools/weapon_sweep.gd` and save the printed `user://weapon-sweep.json` before running another build. Use the same sweep script in a separate Batch 4 checkout for the baseline. Run `python3 tools/weapon_report.py before.json after.json` to refresh the dashboard table.
- Four bots finished all 30 rounds within 30 seconds, one per arena at each of the three difficulties. Use map seed 578 plus arena index and add the seat index for each bot seed.
- For a disputed result record arena, seed, both weapons, seat order, input tick, expected owner, actual ammo and a replay. Repeat timing-sensitive exchanges over LAN on separate machines and check the warning and hit with a physical controller.
