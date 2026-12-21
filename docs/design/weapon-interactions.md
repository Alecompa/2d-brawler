# Weapon matchups

Choose a pair in the [combat dashboard](../../tools/launchers/README.md) under **Playtest**. Play a duel, swap weapons and repeat. Try baiting a rocket from a charged platform, then add two more cats to the fight.

## Rulings

| Exchange | Result |
| --- | --- |
| Bat or Katana against a projectile | A bat returns the shot, including a bubble or a rocket. Batting a Teleport Ball changes the destination and keeps the original thrower linked. A katana can cut the ball, but leaves bombs and thrown gear alone. |
| Thrown prize box | Grab catches the sealed box. A bat redirects it. A hit releases a shared pickup without damage. |
| Tuna on metal | Only the struck platform sparks and deals damage. The fish rides a lift, loses its charge on collapse and stays live if the thrower dies. Bat it onto another deck to restart the warning or cut it with a katana. |
| Magnet in a scramble | Grabs, catches and throws resolve before automatic attraction. A steal requires 200 ms of continuous contact with one rival. Free bombs and stickies take priority and retain their owner and fuse. Each live fuse can trigger attraction once. A disarm preserves ammo on the stolen weapon and the dropped Magnet. |
| Two Gravity Cannons | Each field holds up to six shots. Release transfers credit. Disarming a charging cat frees its shots with their original owners. Gear carrying a sticky stays attached on the ground. |
| Bubble against direct hits | A shot or melee hit pops the shell. One Scatter or Double volley frees the cat even if later pellets reach it. A second trigger pull can kill. Explosions remain lethal. |
| Bubble against movement | A pending teleport carries the shell along. Gravity cannot pull the trapped cat, but a discharge can pop the shell. An escape over a pit still leaves the cat airborne. |

The focused suite in `tests/weapon_interactions_tests.gd` runs 175 checks including the eight clip scenarios. Additional tests cover returning gear, ownership, insulated surfaces, replay and round resets. Starting two weapons together in a duel does not guarantee their projectiles collided.

## Final balance pass

These results describe the original Phase 5 review, before the charged blade and prize boxes. The final sweep repeats the Batch 6 (`ca6b27f`) schedule. Each ordered pair plays four times with Normal bots on the Claw Lab floor and four times with Fierce bots on Sunset Relay. Every duel finished within 12 seconds. The median rose from 141 to 145 ticks and draws fell from 29 to 28. Each row below counts wins in 272 non-mirror starts. Full results are in **Playtest → Bot balance results**.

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

- Run `./tests/run.sh all` for simulation, graphics and loopback. The soak test runs four bots at three difficulty levels over three rounds on each of 21 layouts. The snapshot test includes 648 ordered opening comparisons, ten trick scenarios a captured Scatter volley and 95 parcel frames for 1,640 comparisons in total.
- Run `godot --headless --path . --script tools/weapon_sweep.gd` for 2,592 duels. Copy `user://weapon-sweep.json` before another run. Compare two runs with `python3 tools/weapon_report.py before.json after.json --final`.
- For a disputed result record arena, seed, both weapons, seat order, input tick, expected owner, actual ammo and a replay. Repeat timing-sensitive exchanges over LAN with physical controllers.
