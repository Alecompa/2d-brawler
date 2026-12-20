# Phase 3 development plan

1. Audit navigation. Add shared controller and arrow navigation, a settings hub, saved per-layout action remapping and an illustrated live controller guide. Keep lobby and match screens focused on play.
2. Build the identity features from the [roadmap](roadmap.md). Add character choice, overcharge, interactive stages, glitch rounds, ghost activity, adaptive music, meowing, awards and a highlight replay. Preserve classic play and host authority.
3. Exercise menus with simulated input, inspect previews, run gameplay and networking regressions and record delivered features and limitations here.

## Implementation record

Phase 2 checkpoint committed as 4333649.

### First integration

The audit found missing direction controls in the main tuning panel, camera, audio, pause, network and lobby. Added shared navigation, keyboard and controller profiles, a controller diagram, a settings hub and local display preferences. The first rendering and localhost suites passed. Character choices, charge, ghosts, six glitch rules and arena interactions run in the shared simulation. Added an awards screen, a local highlight buffer and adaptive music. Remaining checks cover persistence, navigation paths and guest choices.

### How to play

The original Cats menu has moved into the [lobby cards](lobby-and-arenas.md). A guest controls their own choice. The eight designs use accessories and distinct meow pitches while retaining the seat colour and hitbox. The meow defaults are Z, right bracket and controller Y.

**Overcharge** fills the bar under a seat through dashes, wall jumps, low slides past shots, steals, timed catches and deflections. At 100 points it grants three seconds of stronger throws, faster dashes and weapon handling, and higher jumps. An elimination clears it. Adaptive music changes playback speed in the lobby, under pressure, in glitch transitions and during the final slow-motion sequence. Toggle it in Audio.

**Arena toys** adds a central spring on Sunset Relay, paired low portals on Split Summit and a vending machine on High Voltage. Shoot the machine to release a weapon. It rebuilds after six seconds.

**Ghost cats** lets eliminated players fly using movement, jump and down while a competitive round continues. Grab follows a living cat, jump cycles the target and grab again releases. Fire sends a heart. Optionally enable Ghost nudges to bump dropped gear with the emote. Ghosts cannot score, fight or affect camera framing.

**Glitches** defaults to off. Choose an interval of four or five rounds and set the pool in Party. Moon Cats halves gravity. Infinite Ammo removes shot consumption. Sword Night supplies katanas. One Shot gives each player a single blaster round and removes floor pickups. Hyperdrive runs the simulation at 130%. Random Kit rolls a starting weapon for each seat. An empty pool keeps the usual rules. Claw Lab always skips glitches.

**Awards** ranks seats by score. Replay shows the highest-ranked elimination sequence using a short rolling buffer of local player, shot and particle positions. It favours multiple eliminations, rapid movement and weapon action. Playback is a simplified diagram of the arena and is discarded on rematch or return to lobby. It does not record video or audio.

### Polish and fixes

The portal regression caught both gates activating on one tick. Movement now ends the portal check after the first transfer. The CRT check now locates the Play button from the layout. Controller capture swaps duplicates, supports triggers and protects fixed menu bindings. The controller guide highlights held actions. Gameplay keys are saved by physical position. The shared gamepad profile applies to all local controllers.

### Verification

Godot 4.7.2 passed gameplay, movement, combat, party and menu checks, audio, camera, rendering, CRT and zoom tests. All 96 seeded bot matches finished. The UI tests cover simulated direction and button events, saving and reloading duplicate swaps, delivery of the reassigned action, trigger mapping, resetting the controller layout, nested settings, the address keypad and replay entry and exit. The party tests exercise all six modifiers, interactive props, ghost following, charge and meowing.

The mixed-seat localhost test verified guest character selection, party settings, dash, throw and scoring with simulated delay and loss. A separate three-guest test reached 1,048 bytes of compressed snapshot payload. Physical controllers and separate computers still need hands-on testing. That build used protocol 5. See the [network guide](network.md) for the current version.
