# Fuse Cats contributor guide

Godot 4.7.2, GDScript, one main scene. Start at [README](README.md) for controls and [the roadmap](docs/roadmap.md) for planned work. Check the current branch and working tree before changing anything. Keep the plan and the relevant playtest notes current as mechanics change.

## Where a change belongs

- `scenes/arena.tscn` loads `code/arena.gd`. This is the composition root for seats, fixed ticks, screen transitions, HUD and local effects. Put new simulation, rendering and menu logic in their own modules.
- `code/gameplay/match.gd` runs the authoritative simulation at 120 Hz. Players and bots send the same ten input bits. Keep visual time, preferences and audio out of simulation math. The game defaults to Expanded. Bare simulations must set `sim.combat.preview = true` for its eight additional weapons and four tricks. Use the seeded simulation RNG for gameplay and separate cosmetic randomness.
- `assets/maps/arenas.gd` stores map IDs, bounds, ledges and weapon pools. The first four ledges are spawn slots. Use `Arenas.EXTRA` for pickup ledges. Its first entry receives the crown. `SPOTLIGHT` in `match.gd` sets its opening weapon and `PRIZES` sets the refill. `parcel.gd` resolves the three box arenas. Look up `sim.stations` by ledge ID. Loot indices change when weapons drop. Keep the 21 competitive IDs stable and Claw Lab last and outside competitive rotation. Prop sockets in `code/gameplay/scenery.gd` use a ledge index and an art-pixel X. Review these indices whenever reordering geometry.
- [Interactive arena guide](docs/playtesting.md#map-lab) covers machinery. Use `sim.machines.surfaces` for collision and bot navigation. `sim.floors` includes stable slot IDs for broken sections. Author data in `assets/maps/mechanisms.gd`, behavior in `code/gameplay/mechanisms.gd` and visuals in `code/rendering/mechanisms.gd`.
- `code/rendering/world.gd` draws the stage, props, loot, fighters and effects. The architecture lives in `districts.gd` and `locations.gd`. `skyline.gd` is parallax scenery. Use simulation coordinates for collision and convert four units to one art pixel at the final drawing step. Sample both camera and actors at the same interpolation fraction. The HUD uses 320 × 180 pixels.
- `code/ui/lobby.gd` owns seats and lobby navigation. `menu.gd` owns other pages. `pad_guide.gd` renders live controller bindings and `bindings.gd` stores local preferences. Exercise keyboard, pointer and controller paths. In network games the host runs bot AI. `series.gd` accumulates results on the host. `podium.gd` and `diagnostics.gd` render the results and optional overlays.
- `code/network/network.gd` owns protocol 25 transport, snapshot encoding, client restore and input replay. Keep the encoder, decoder, version, disconnect cleanup, tests and [network guide](docs/network.md) consistent. A missed effects packet must never leave gameplay state stale.
- `assets/audio/` contains music and effect definitions. `code/audio/` handles synthesis, mixing and settings. Generated builds and screenshots for sharing belong in ignored `dist/`. Curated documentation previews go under `docs/previews/`. See [developer shortcuts](tools/launchers/README.md) for local review servers and tours.

## Verification

Run `./tests/run.sh` for the headless checks. `./tests/run.sh graphics` uses a real display. `./tests/run.sh network` needs UDP 28741 available. `./tests/run.sh all` runs all three. Set `GODOT` to an executable path if needed. On first checkout import the project in Godot or run `godot --headless --import` to populate its cache. Check the logs for script errors as well as exit codes.

The runner uses a temporary home and keeps it on failure. Use `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh graphics` to retain the captures after success. Use a dedicated test directory. Look under Godot’s Fuse Cats user data for `cover.png`, `preview-29.png` (lobby), `preview-30.png` (arena picker), `preview-31.png` (rules), `preview-34.png` (bots), `preview-9.png` (podium) and `lab-gallery.png` (arenas).

New headless tests go in `tests/*_tests.gd` and graphics tests in `tests/rendering/*_tests.gd`. Use isolated preferences in tests that save settings. The network runner launches separate processes over loopback. Simulated pad events and loopback tests leave physical controllers and separate computers for hands-on testing.

Use [Map Lab](docs/playtesting.md#map-lab) for reproducible solo drills. Check full-map and follow cameras, reset, drop-through, hitboxes, bots and multiplayer after geometry changes. Compare a static screenshot and a moving sequence when changing pixel rendering.
