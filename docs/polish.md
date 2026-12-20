# Fuse Cats polish and particle checklist

Checked items are in the game. Open boxes are ideas for future passes, grouped by what the player should notice. The [roadmap](roadmap.md) tracks wider gameplay work.

## Shipped

### First impressions and readability

- [x] Animated title cats with fluttering scarves, blinks and visor shine. The start prompt responds to controller connections.
- [x] Four player cards with bobbing pixel portraits, rising motes, animated accessories, device names, colour names and dimmed occupied swatches.
- [x] A distinct colour per fighter across portraits, tags, scores, bodies, projectiles, sparks, ghosts and results. Numbered player tags give a second way to identify each cat.
- [x] Whole-pixel HUD, zoom filtering, local camera controls, parallax, optional CRT curvature and scanlines, and corrected pointer positions under CRT.
- [x] Controller guide with live action feedback, remapping, saved audio levels and adaptive chiptune playback.

### Movement and expression

- [x] Dash afterimages, fast-fall streaks, slide pose, wall markers and cling pose.
- [x] Landing squash and a dust fan at the impact point. Tune **Dust**, **Squash** and **Trail** in Movement with **G**.
- [x] Ears flatten at speed, tail changes with vertical motion, wide eyes when falling, raised fur near explosives, grooming, catch reactions and victory bounce.
- [x] Overcharge meter, glowing ears, orbiting motes and trailing silhouettes. Eight meow pitches and speech bubbles.
- [x] Floating knockout faces, ghost cats, a short trail and heart emotes.

### Weapons, impacts and round transitions

- [x] Hovering weapons lift away from armed cats. Thrown weapons spin. Fuses blink faster near detonation.
- [x] Muzzle flashes, projectile streaks, melee arcs, visible grapple lines and bouncing shell casings.
- [x] Colour bursts with forward bias on shots, upward sparks on catches, steals and hooks, stronger bounces on banks and larger bursts on knockouts and explosions.
- [x] Particles bounce off ledges. Explosions push nearby debris and draw an expanding ring. **V** opens Combat for spark intensity and round-ending slow motion.
- [x] Glitch stripes and music changes, slow-motion last elimination, podium, awards and a local highlight replay.

### Scenery

- [x] [Interactive arenas](live-arenas.md) with synchronized movers, stoppable fans and jets, warning bars, falling debris, recovery lights and Map Lab tips.

- [x] [Arena remasters](arena-remasters.md) with playable motel floors and torii, cable cars, moving trains, cat commuters, market stalls, fans, spillways, vents and orbital panels.
- [x] Glass shards, wood splinters, noodle fragments, sparks and broken remnants. Power cells can shut down scenery on their side of the arena.

- [x] Layered city skylines with neon signs and distant traffic, animated portals and spring markings.
- [x] Petal Pass has wind-blown petals, stepped roof tiles, glowing lanterns and blossom clusters.
- [x] Cinder Pit has rising embers, hanging chains, a lava lake and basalt platforms.
- [x] Orbit Nine has drifting stars, meteor trails, a ringed planet, rocky debris and animated docking thrusters.

## Still to add

### Highest priority for playtests

- [ ] Add a short flash at the exact contact point for catches and katana cuts. Check visibility with four fighters and CRT on.
- [ ] Give ricochets a brief directional spark fan that points along the outgoing shot.
- [ ] Give each firearm a distinct report. Try a short bass cue at round start and a music filter on the last knockout.
- [ ] Add a reduced-effects option that preserves warnings, tags, projectile trails and weapon visibility.
- [ ] Compare optional 1–3 pixel camera shake and 45–65 ms hit stop in local play. Check input buffering and online timing before enabling either by default.

### Character and world detail

- [ ] Tail lean on acceleration and glances toward nearby opponents.
- [ ] Miso scarf movement during play, Pip's oversized jacket, Ghost's translucent tail and Tank's armour.
- [ ] Falling magazines, floating skulls and material-specific landing dust.
- [ ] Let blasts scatter petals, kick up cinders and disturb orbital dust. Keep scenery cosmetic and independent of simulation randomness.
- [ ] Add a miniature pixel preview for each arena in the picker.

## Quick review

Try a pad and a keyboard sharing the lobby, switch their colours, then launch each themed arena against bots. Use **C** to compare CRT on and off, **G** for movement effects and **V** for combat effects. Watch for tint confusion over bright scenery, player tags covering other fighters, or foreground sparks hiding the last shot.
