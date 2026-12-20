# Lobby and arena plan

- [x] Start with zero seats. Require a deliberate press, preserve the initiating controller or keyboard layout and keep mouse entry neutral.
- [x] Show four live cards. Let each player choose a cat and an unused colour, join or leave independently and reach training, bots, settings and network play.
- [x] Keep colour and cat together through seat changes, matches and network snapshots. Restrict guests to their own card.
- [x] Add three non-city arenas with original pixel scenery, ambient motion, specific platform layouts and themed weapon refills. Keep all three in the shuffle and allow a first-stage choice.
- [x] Catalogue shipped and planned effects. Exercise input, visuals, bots and multiplayer.

## Joining and choosing a fighter

At the title, connecting a controller, moving the stick or releasing a button leaves every card open. Press **A / Start** to claim a card with that controller. **Space**, **Enter**, **1** or a WASD direction joins keyboard one. **2** or an arrow joins keyboard two. Clicking the title opens the lobby without claiming a fighter.

![Title screen](previews/title.png)

Each device controls its own card. Left/right changes cat, up/down changes colour. Keyboard one uses A/D and W/S. Click the card header to switch to a free input, the left or right side of the portrait to change cat, or a bright swatch to select its colour. Dark swatches belong to another fighter. Bot portraits and swatches are clickable too. **B** on a pad leaves that seat from its card. **1 / 2** toggle the corresponding keyboard seats.

![Controller, keyboard and bot in Cat Select](previews/lobby.png)

Press **A / Enter** for the menu strip. Move with the D-pad, left stick or arrows and confirm with **A / Enter**. **B / Esc** returns to the cards. **RB / LB** or **B / minus** adds or removes a bot. **Start / Space** launches with two or more fighters. With one local fighter **Start / Space** opens [Map Lab](arena-remasters.md) on the selected arena. **X / T** opens training even when playing alone.

## First arena

Choose **Arena** from the menu strip. Your selection starts each match until you choose **Shuffle** or restart the game. The remaining nine competitive arenas still rotate without repeats in the first cycle. Training stays separate.

![Arena picker with weapon pools](previews/arenas.png)

All three new stages use a 320 × 180 art grid. The themed weapons apply to floor pickups and refills. Starting kits and glitch rules still apply. Disabled weapons drop out of the rotation. If both Orbit Nine weapons are disabled, the dispensers supply blasters.

### Petal Pass

A broad lower lane lets archers line up shots. Jump onto the torii crossbeam and then its upper lintel to approach from above. Drifting petals pass in front of the torii and behind the fighters.

![Petal Pass](previews/petal-pass.png)

### Cinder Pit

The lower bowl catches bombs. Climb the outer ledges to lob explosives or place sticky grenades above the central approach. The lava is scenery. Falling past the stage edge costs a life.

![Cinder Pit](previews/cinder-pit.png)

### Orbit Nine

Separated docking pads reward grappling across the central gap. Angled shots can bank off walls. Animated jets, a ringed planet and passing meteors are cosmetic. The blue beacons mark the low-gravity zone when Arena toys is enabled.

![Orbit Nine](previews/orbit-nine.png)

## Verification

Godot 4.7.2 passed lobby input and pool tests, gameplay, movement, combat, party menus, audio, camera, rendering, CRT and zoom. Bots completed all 132 seeded rounds including 36 on the new stages. The network tests checked guest cat and colour changes with 50 ms outgoing delay and 10% loss per endpoint and a separate host with three guests. The [interactive arenas](live-arenas.md) use protocol 9. Controllers were simulated, and networking was tested on loopback. Physical controllers and separate computers still need a hands-on pass.

See the [polish checklist](polish.md) and [multiplayer setup](network.md).
