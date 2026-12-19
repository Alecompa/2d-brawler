# Phase 1 — movement and training

## Intended work

1. Keep the 120 Hz simulation shared by host, local seats, bots and guest prediction. Add a once-per-airtime horizontal dash, brief outer-wall cling and jump, a low slide with a smaller hurtbox, fast fall, slide-jump momentum and weapon recoil. Preserve short hops, jump buffering, coyote time and platform drops.
2. Build a separate training course with instant respawns, solo entry, local and network seats and bots. Keep it out of competitive rotation. Expose live switches and tuning for movement and its visual feedback. Keep authoritative settings on the host.
3. Render pixel-aligned dash echoes, landing particles and distinct movement poses. Simplify lobby, HUD, pause and tuning screens. Adapt action prompts as controllers connect and disconnect.
4. Exercise transitions, toggles, prediction and respawns in automated tests. Run bot, local input, rendering and multiplayer checks. Update the player guide and record results and limitations here before committing.

## Implementation record

### Movement simulation and course

Implemented dash, slide with an 18-unit hurtbox, wall grip and launch, fast fall, momentum and per-weapon recoil in the shared simulation. Claw Lab has a continuous sprint lane, a central gap and two wall routes. The seven-map competition bag excludes the course. Existing gameplay checks passed, including jump height, drop-through, scoring and map rotation.

### Inputs and replication

Mapped dash to R, the physical semicolon key and LB. Host commands now accept the eighth input bit. Protocol 3 snapshots carry movement state, settings and feature switches. Guest replay applies recoil without spawning duplicate shots. Bots can dash across gaps, dive, jump off walls and slide under approaching fire. The first bot run finished all 96 seeded rounds across the eight layouts.

### Interface and feedback

Added the live movement editor with independent switches, grouped sliders, reset and course entry. Lobby help now reflects the roster and connected pads. Removed empty in-match seats and redundant HUD shortcuts. Added dash echoes, slide, wall and dive poses, marked arena edges and landing dust with adjustable squash. The first network run verified guest dash and host tuning at 50 ms simulated delay and 10% loss per endpoint. The first render preview exposed a test fixture with disconnected virtual pads preventing course entry. The corrected fixture uses keyboard and bot seats and asserts that Claw Lab actually opens. Inspected both lobby layouts, the course, pause overlay and movement editor at the native pixel grid.

### Verification and final decisions

All four planned increments are complete. The [playtesting guide](playtesting.md#claw-lab) covers controls, drills and slider behavior. Movement settings last for the session. A controller opening the editor is reserved for navigation while other seats can play. The dash ends at run speed so it remains predictable near edges. The outer walls support climbing and the ledges remain one-way.

- Gameplay and movement checks passed with simultaneous keyboard dashes, synthetic gamepad input, all 13 tuning rows, reduced slide hurtbox, wall grip expiry, momentum, fast fall, recoil replay and next-tick respawn.
- All 96 seeded bot matches finished. The separate continuous three-bot training check recorded 43 knockouts and 110 bot dash frames without scoring.
- Audio, camera, rendering, CRT and zoom regressions passed. The two lobby captures use the native 320 × 180 viewport. Controller connection and removal were simulated. Physical controller feel still needs a hands-on playtest.
- Localhost multiplayer passed for mixed local, bot and guest seats under delay and loss, then for a host with three guests. The first compression scheme exceeded the packet limit in one run. Zstandard reduced the observed four-player peak payload from 1,350 to 861 bytes. The test now checks for a peak at or below 1,320 bytes to leave room for headers. Separate machines and internet connections were outside this test.
