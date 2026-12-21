# Phase 7 · World expansion

Seven locations and four variants join the original ten for **21 playable layouts**. All are available immediately. Claw Lab remains a separate course. The picker scrolls through ten rows at a time and shows a 160 × 90 preview. Each map has a landmark, a rule and a warning that works with sound off.

[All arena drills](../playtesting.md#map-lab) · [Arena Tour](../../tools/launchers/Arena%20Tour.command) · [Network guide](../network.md)

![Four fighters on Midnight Express](../previews/train.png)

## Arena rules

- Midnight Express brings the roof starts closer together and leads the chase left or right. Zoom widens as players split up. Two sleeper coaches trail a diesel locomotive. Catwalk arrows warn of the passing sign.
- Frozen Harbour adds a neon waterfront, an illuminated icebreaker and reflections behind the ice.
- Flood District applies 43% gravity underwater. Surfacing refills the air meter. Continuous submersion for 2.5 seconds causes a knockout.
- Rain Relay pours water from the two inner balconies. Crossing a waterfall cuts horizontal travel to 45% until clear.
- Eruption Pit sends four lethal lava bombs onto marked ledges. Stay in the middle of the rising raft or dodge the arcs and short-lived splashes.
- Dark Orbit brings the planet closer as its rings rotate. Two asteroid strikes destroy the lower bridges, which rebuild after four seconds each.

Neon Concert keeps its four-pulse speaker rhythm independent of the music. The DJ raises both paws two seconds before the floor jets ignite. Skyhook Construction moves a girder between platforms. Storm Tower warns before its metal platforms conduct. Snow Pass gives riders 0.9 seconds to get off the sagging bridge.

**Lucky Freight** adds a sorting hall with two [prize boxes](phase5-plan.md#prize-boxes). One is on a low central shelf and one on the high gantry. The mail belt and overhead claws are decorative. The reward race is the only special mechanic.

## Integration

IDs 0–9 remain stable. The first six new locations occupy 10–15 and the variants use 16–19. Lucky Freight is 20 and Claw Lab is 21. Add competitive arenas before Claw Lab and derive the picker limit from `TRAINING`. The host resolves impacts and sends the arena clock, surface timers, machinery cooldowns and each player’s time underwater. The guest reconstructs moving hazards from this state. Missing a cosmetic cue cannot change a route.

Both reviews are complete. [Combined checks](../playtesting.md#combined-checks) exercise the four starting positions, enabled and disabled machinery, replays and LAN state.
