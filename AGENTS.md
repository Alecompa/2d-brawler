# Fuse Cats contributor guide

Godot 4.7.2, GDScript, one main scene. Start at [README](README.md) for controls and [the roadmap](docs/roadmap.md) for planned work. Check the current branch and working tree before changing anything. Follow the [parallel development plan](docs/roadmap.md#parallel-development) when working on [Party Night](docs/design/phase8-plan.md), [Solo challenges](docs/design/phase9-plan.md), [Arcade](docs/design/phase10-plan.md) or [builds and online play](docs/design/phase11-plan.md). Keep the relevant plan, [field guide](docs/field-guide.md) and playtest notes current as mechanics change.

### Parallel development

Phases 8–11 can run in parallel. Use the linked worktree for your phase and keep the primary checkout on `main`. Bring reviewed changes forward from `main` before integration tests. Only fast-forward a worktree after checking its branch, clean status and ancestry. Preserve independent commits and edits, coordinate conflicts with the owning chat and leave older worktrees alone.

Every new [GitHub release](docs/design/phase11-plan.md#publish-a-release) includes six public archives and `SHA256SUMS.txt`. Build both Portable and experimental Steam 480 for Windows x86-64, Linux x86-64 and universal macOS from one commit. Use Desktop builds on `main` with **Publish a GitHub pre-release** enabled for a requested playtest. For an existing release wait for the automated upload. Verify all six downloads and their digests before sharing. Leave publication off for routine branch tests and keep generated archives in ignored `dist/`.

Portable builds run without Steam. The [Steam test guide](docs/design/steam-playtest.md) covers the optional extension, disposable staging and invite-only lobbies. Never upload SDK archives, account data, keys or logs. Live host checks use a signed-in account and can show Spacewar presence. Use offline and loopback tests by default.

## Where a change belongs

[arena.tscn](scenes/arena.tscn) loads [arena.gd](code/arena.gd). Start there to trace a frame. The scene coordinates seats, fixed ticks, screen transitions and the HUD. Put feature logic in the owning module.

| Task | Entry point | What to keep together |
| --- | --- | --- |
| Simulate a round | [match.gd](code/gameplay/match.gd) | `tick` advances machinery, loot, fighters and shots at 120 Hz. `resolve_round` decides the winner after all hits. |
| Add a movement or combat option | [movement.gd](code/gameplay/movement.gd), [combat.gd](code/gameplay/combat.gd) | Define the default, limits, step and switch in `ROWS`. [Feature settings](code/gameplay/feature_settings.gd) owns reset and toggles. Row order is part of the network format. |
| Edit tuning controls | [tuning.gd](code/ui/tuning.gd), [movement_panel.gd](code/ui/movement_panel.gd) | General and camera controls share `visible_buttons` for drawing, clicks and navigation. The movement and combat sheets use the model's ordered rows. |
| Send game state | [network.gd](code/network/network.gd), [snapshot.gd](code/network/snapshot.gd) | Transport, prediction and input replay belong in the former. The latter defines protocol 28 fields, packing and restoration. |
| Play a hit effect | [effects.gd](code/rendering/effects.gd), [contacts.gd](code/rendering/contacts.gd), [mixer.gd](code/audio/mixer.gd) | The scene routes events to particles, contact art and sound. [World](code/rendering/world.gd) draws live and replay frames. The mixer controls adaptive music. |

Players and bots send the same ten input bits. The host runs bot AI. Keep visual time, preferences and audio out of simulation math. Use the seeded simulation RNG for gameplay and separate cosmetic randomness. The game defaults to Expanded. Bare simulations must set `sim.combat.preview = true` for its eight additional weapons and four tricks.

Phase 8 owns Party Night snapshot fields. Phase 11 owns Steam integration, session transport and builds. Coordinate version changes across both branches. Keep the encoder, decoder, version, disconnect cleanup, [snapshot checks](tests/weapon_snapshots_tests.gd) and [network guide](docs/network.md) consistent. A missed effects packet must never leave gameplay state stale.

### Arenas and rendering

- `assets/maps/arenas.gd` stores map IDs, bounds, ledges and weapon pools. The first four ledges are spawn slots. Use `Arenas.EXTRA` for pickup ledges. Its first entry receives the crown. `SPOTLIGHT` in `match.gd` sets its opening weapon and `PRIZES` sets the refill. `parcel.gd` resolves the three box arenas. Look up `sim.stations` by ledge ID. Loot indices change when weapons drop. Keep the 21 competitive IDs stable and Claw Lab last and outside competitive rotation.
- The playable lab uses `assets/maps/claw_lab.gd` for art-pixel geometry, `code/gameplay/claw_lab.gd` for training state and `code/rendering/claw_lab.gd` for artwork. Use `game.train()` or enable `sim.dojo.active` before starting it. Bare simulations retain the small training fixture for combat tests.
- Prop sockets in `code/gameplay/scenery.gd` use a ledge index and an art-pixel X. Review these indices whenever reordering geometry.
- [Interactive arena guide](docs/playtesting.md#map-lab) covers machinery. Use `sim.machines.surfaces` for collision and bot navigation. `sim.floors` includes stable slot IDs for broken sections. Author data in `assets/maps/mechanisms.gd`, behavior in `code/gameplay/mechanisms.gd` and visuals in `code/rendering/mechanisms.gd`.
- `code/rendering/world.gd` draws the stage, props, loot, fighters and effects. The architecture lives in `districts.gd` and `locations.gd`. `skyline.gd` is parallax scenery. Use simulation coordinates for collision and convert four units to one art pixel at the final drawing step. Sample both camera and actors at the same interpolation fraction. The HUD uses 320 × 180 pixels.

### Menus and profiles

- `code/ui/home.gd` handles mode selection and borrowing a local seat for Solo. `home_art.gd` draws the home screen and previews. `code/ui/lobby.gd` owns seats and lobby navigation. `menu.gd` owns other pages.
- `pad_guide.gd` renders live controller bindings and `bindings.gd` stores local preferences. Exercise keyboard, pointer and controller paths.
- Keep saved equipment IDs stable in `code/ui/collection.gd`. The host replicates equipped looks and each machine credits its own profiles once per completed match.
- `code/gameplay/series.gd` accumulates results on the host. `podium.gd` and `diagnostics.gd` render the results and optional overlays.

### Assets and tools

`assets/audio/` contains music and effect definitions. `code/audio/` handles synthesis, mixing and settings. Generated builds and screenshots for sharing belong in ignored `dist/`. Curated documentation previews go under `docs/previews/`. Keep reusable gameplay scenarios in `tests/fixtures/`. The audio generators and weapon sweep live in `tools/`. The [rulebook](docs/manual/README.md) includes its source and gameplay frames.

## Verification

Use Python 3 and Godot 4.7.2. Set `GODOT` to an executable path if needed. Import a fresh checkout in Godot or run `godot --headless --import` first. The [test guide](docs/playtesting.md#automated-checks) covers the commands and selection rules.

- During edits run `./tests/run.sh` (quick). For a feature run `./tests/run.sh affected --list` to inspect the selection and `./tests/run.sh affected` to run it. On main, use `--base HEAD~1` to include the last commit. Shared or unknown changes can select the full suite.
- Before merging or pushing main run `./tests/run.sh all`. This includes the runner checks, full headless coverage, graphics on a real display and separate processes on UDP 28741. Use `./tests/run.sh soak` for major releases and balancing, including the 2,592-duel sweep. Check exit status and investigate failures in the retained logs.
- Use `./tests/run.sh only claw_lab rendering/claw_lab --capture` for a focused run with PNGs. For all previews use `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh graphics --capture` with a dedicated directory. Normal successful runs discard their temporary profile. Failed graphics checks retry with captures and still fail the run.

Put new headless suites in `tests/*_tests.gd` and graphics suites in `tests/rendering/*_tests.gd`. For pure checks extend [suite.gd](tests/fixtures/suite.gd), call `check(condition, label)` and return `failures` from `run()`. Each suite gets its own instance in one shared Godot process. Use `SceneTree` for scene, timing, input and rendering tests. Keep preferences isolated, use [seeded scenarios](tests/fixtures/scenario.gd) for repeated bot runs and [Capture.save](tests/rendering/capture.gd) for optional screenshots. Add relevant paths to [plan.py](tests/plan.py) and verify with `./tests/run.sh only runner`. Simulated pads and loopback leave physical controllers and separate computers for hands-on testing.

Use [Map Lab](docs/playtesting.md#map-lab) for reproducible solo drills. Check full-map and follow cameras, reset, drop-through, hitboxes, bots and multiplayer after geometry changes. Compare a static screenshot and a moving sequence when changing pixel rendering.
