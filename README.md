# Fuse Cats

A 2–4 player pixel-art arena brawler built with **Godot 4.7.2**. Each cat gets one life per round. Grab a weapon, dodge the other cats and survive to score a point. First to five wins by default. The game rotates through ten arenas.

## Run the game

1. Open [project.godot](project.godot) in the standard Godot editor and press **F5**. No plugins, external asset packs or .NET runtime are needed.
2. Press **A / Start** on your controller, **1 / Space** for WASD or **2** for arrows. Only that input joins. Clicking the title opens an empty lobby.
3. Friends join with **A** on their own pad or **1 / 2** for an unused keyboard layout. To play alone, add a bot with **RB** or **B** on the keyboard. Press **Start / Space** to play.
4. Press **Esc** to pause and **L** to return to the lobby. Press **Space** or controller **Start** to rematch.

On macOS, [Play Fuse Cats.command](Play%20Fuse%20Cats.command) launches the game if Godot is installed at `/Applications/Godot.app`. From a terminal with Godot on your PATH, run `godot --path .` in the folder containing `project.godot`.

## Interactive arena branch

[Gameplay and solo drills for all ten maps](docs/live-arenas.md) cover lifts, moving cover, collapsing routes, spills, powered jumps and altered gravity. Leave **Arena toys** on to try them. Multiplayer needs the same build on all computers. This branch uses protocol 9 and the first remaster on main uses protocol 8.

## Explore the remasters solo

Double-click [Play Map Lab.command](Play%20Map%20Lab.command) on macOS and press **Space** or **A / Start** at the title. From a terminal use `godot --path . -- --map-lab`. In the regular game, join alone, choose **Arena** and press **Space / Start** for Map Lab. Leave bots out for this mode.

Use **Esc / Start** to choose a map, reset, change weapons or switch between full-map and follow cameras. **F6 / F7** cycle maps, **F8** resets and **F9** changes weapon. See [the solo playtest guide and arena gallery](docs/arena-remasters.md).

## Bot difficulty

Choose **Bot level** in **Rules** or **Settings**. The host sets one saved level for every bot and can change it during a match. **Chill** fires less often, waits longer before attacking and skips steals. **Normal** is the default. **Fierce** keeps the original aggressive firing pace. All three share the same movement, jumps and weapons.

## Match rules

Open **Rules** in the lobby with a click or use **A / Enter** and the directional controls. Left and right change a value. The host sets the rules and guests can inspect them.

| Mode | How it plays |
| --- | --- |
| Classic | Last survivor scores one point. Choose an empty or armed start and optional periodic glitches. |
| Arms Race | Everyone starts with a blaster. Each win advances that player's next starting weapon. The ladder skips disabled weapons and wraps. Floor pickups remain available. Glitches are off. |
| Chaos | Every round rolls a modifier from the enabled glitch pool. An empty or unavailable pool gives a normal round. |

**First to** ends when someone reaches the win target. **Most wins** compares scores after the chosen round count. Draws count as rounds and give no points. A tie for first sends everyone into overtime until one player leads. Both modes of scoring use a target of 1–15. Rematches keep your settings.

**Back** or **Esc** from the lobby clears seats and returns to the title. Press **A / Enter** then up from Play to focus Back. **Exit** is available on both screens. Exiting and leaving an online lobby require confirmation.

![Match rules](docs/previews/rules.png)

## Settings and controller navigation

Use the **D-pad**, left stick or keyboard arrows to move through menus. **A / Enter** selects, **B / Esc** goes back, and left/right adjusts a value. In the lobby, choose **Settings**. During a match, press **Start / Esc** and select **Settings**. Guests can use Start for local settings. **F10** opens settings directly without pausing.

- **Controller guide** shows the current pad layout. Highlighted actions respond to held inputs.
- **Button mapping** lets you switch between both keyboard layouts and a shared controller layout. Select an action and press the replacement key, button or trigger. Reusing an input swaps actions. Back on the controller or Esc cancels capture. Reset restores both keyboards together or just the controller. Menu navigation and left-stick movement stay available.
- **Audio** controls volume, mute, playlist and adaptive music. **Display** controls fullscreen, CRT and dynamic camera. Each computer stores bindings and display preferences in `user://preferences.cfg`.
- **Party** controls overcharge, interactive arenas, ghost play and glitch rounds. **Tuning** and **Camera** provide fine adjustments. Party rules are set by the host and last for the session.

In **Cat Select**, each player uses left/right for their cat and up/down for their colour. WASD uses **A/D** and **W/S**. The eight cats share hitboxes and abilities. Click a device header to cycle free inputs, a portrait to change the cat, or an available swatch to choose its colour. Bot cards support portrait and colour clicks too. Press **A / Enter** to focus the bottom menu, then use directions and **A / Enter** to select. **B / Esc** returns to the cards.

Choose **Arena** to pick the first round, then the shuffle continues through the remaining stages. Choose **Shuffle** for a random opener again. [Lobby and arenas](docs/lobby-and-arenas.md) describes the layouts and weapon pools. See the [polish and particle checklist](docs/polish.md) for what shipped and what is planned.

[Phase 3 details](docs/phase-3.md) cover the arena features, ghost controls and highlight replay.

## Try the training arena

Press **T** or **X on a controller** in the lobby to enter Claw Lab with the current roster. For solo play, join with one input. For training against bots, press **B** up to three times before entering. Everyone respawns on the next physics tick. Claw Lab stays out of normal matches.

Press **G** or controller **Back → Y** to tune movement. See the [movement drills and settings](docs/playtesting.md#claw-lab) and [Phase 1 development record](docs/phase-1.md).

Press **V** or **Back → RB** to tune combat. In that panel, **K** or **LB** cycles the starting weapon for everyone. Claw Lab opens with all ten weapons on the map by default. See the [combat drills](docs/playtesting.md#combat) and [development roadmap](docs/roadmap.md) for implemented features and future ideas.

## Players and controls

Press **1** or **2** to toggle a keyboard layout. On a controller, **A** joins and **B** leaves from the cards. A full roster keeps every seat until someone leaves or a bot is removed.

| Action | Keyboard 1 | Keyboard 2 | Controller |
| --- | --- | --- | --- |
| Move | A / D | ← / → | Stick or D-pad |
| Jump | W | ↑ | A |
| Air dash | R | Semicolon key | LB |
| Slide while running | S | ↓ | Down |
| Fast fall after the apex | Hold S | Hold ↓ | Hold down |
| Wall cling | Hold toward wall | Hold toward wall | Hold toward wall |
| Wall jump | W at wall | ↑ at wall | A at wall |
| Drop through a ledge | S + W | ↓ + ↑ | Down + A |
| Grab, swap, drop, steal or catch | E | Comma | X |
| Fire, swing or grapple | F | Period | RT or RB |
| Throw held weapon | X | Apostrophe | B |
| Meow | Z | Right bracket | Y |
| Aim up | Q | Slash | Stick or D-pad up |

Hold jump for height. Combine up aim with movement to shoot diagonally. Ordinary bullets pass through platforms. Ricochets bounce off the tops of ledges and can come back at you. Bombs bounce and can take out their owner. Ammo appears beside the weapon in the top bar. Pickups replenish after four seconds. A simultaneous elimination awards no points.

- **Bots** — Press **B** or **RB** to add up to three bots. Press **-** or **LB** to remove one. To watch a bot match, add three bots and toggle off keyboard 1.
- **Network play** — Press **H** to host or **J** to join by IPv4 address. Use the same build on all computers and a trusted network. See the [LAN and Tailscale guide](docs/network.md) for setup, troubleshooting and diagnostics.
- **Playtesting** — **Tab** opens tuning, **N** opens network diagnostics, **F3** switches camera settings and **C** toggles CRT. See the [playtesting guide](docs/playtesting.md) for practice mode, camera controls and pixel scaling.

## Music and sound

Fuse Cats picks [Voltage Alley](assets/audio/music/voltage_alley.mp3) or [Midnight Express](assets/audio/music/midnight_express.mp3) at random on startup, then alternates between them. Music continues across rounds and lobby transitions.

Press **F4** or choose **Settings → Audio**. Drag a slider, scroll over it or use **↑ / ↓** to select and **← / →** to adjust. **Enter** skips to the next track and **Esc** closes the mixer. **M** toggles mute even with the mixer closed. The game keeps running while the mixer is open.

Master starts at 85%, music at 42% and effects at 85%. Each computer saves its own mix and mute setting in `user://audio.cfg`. Set music to zero to play with effects alone.

## Project layout

```text
project.godot             Godot entry point and display settings
scenes/
  arena.tscn              Main scene for the lobby and matches
assets/
  art/                    Sprite patterns, bitmap font and skyline palettes
  audio/                  Sound effect presets and music tracks
  maps/                   Arena names, bounds and platform layouts
  shaders/                Pixel scaling and CRT shaders
code/
  ui/                     Title, player cards, settings, bindings and highlights
  arena.gd                Input, lobby, round transitions, HUD and tuning
  gameplay/               Movement, tuning, match simulation and bot decisions
  audio/                  Playlist, mixer, controls and effect synthesis
  network/                ENet sessions, prediction and diagnostics
  rendering/              World drawing, camera, parallax and pixel primitives
docs/                     Network and playtesting guides
tests/
  network/                Multi-process host and guest tests
  rendering/              GPU, CRT and zoom tests
  *.gd                    Gameplay, audio, bot and camera tests
tools/                    Offline music renderer
```

### Where to make changes

The game generates its art and sound effects at runtime and plays pre-rendered MP3 tracks. The GDScript files under `assets/` hold data tables that you can edit directly.

| Change | Start here |
| --- | --- |
| Cat sprites, weapons or logo | [Sprite patterns](assets/art/sprites.gd) and [drawing code](code/rendering/art.gd) |
| Bitmap lettering | [Glyphs](assets/art/font.gd) and [pixel primitives](code/rendering/pixels.gd) |
| Arena geometry | [Arena data](assets/maps/arenas.gd). Each ledge stores left X, top Y and right X. The first four ledges are spawn points. |
| Skyline colors and parallax | [Skyline data](assets/art/skylines.gd) and [renderer](code/rendering/skyline.gd). The [non-city renderer](code/rendering/locations.gd) draws the three themed locations and their platforms. |
| Music | [Score and renderer](tools/render_music.py) and [playlist](code/audio/mixer.gd). To rebuild both MP3s, run `python tools/render_music.py` with NumPy, SciPy and FFmpeg installed. |
| Sound effects | [Presets](assets/audio/effects.gd) and [synthesizer](code/audio/synth.gd) |
| Movement and tuning | [Movement simulation](code/gameplay/movement.gd) and [live controls](code/gameplay/movement_panel.gd) |
| Weapons | [Combat rules and tuning ranges](code/gameplay/combat.gd) |
| Scoring and bots | [Match simulation](code/gameplay/match.gd) and [bot decisions](code/gameplay/bot.gd) |
| Camera and filters | [Framing](code/rendering/framing.gd), [pixel zoom](assets/shaders/pixel_zoom.gdshader) and [CRT](assets/shaders/crt.gdshader) |
| Multiplayer | [Network session](code/network/network.gd) |

[The main scene](scenes/arena.tscn) loads [arena.gd](code/arena.gd). The host or local game passes one ten-bit input mask per fighter to the simulation at 120 Hz. [The world renderer](code/rendering/world.gd) draws the result at native art resolution. Each computer controls its own camera.

## Tests

[Contributor guide](AGENTS.md) covers module ownership, coordinate systems, networking and extension points. Run `./tests/run.sh` for headless tests or `./tests/run.sh all` to include graphics and multiplayer.

Run these commands from the project root. Substitute the path to your Godot executable for `godot` if needed.

```sh
# Simulation, input mappings, 132 bot rounds and camera tracking
godot --headless --script tests/lobby_tests.gd
godot --headless --script tests/rules_tests.gd
godot --headless --script tests/audio_tests.gd
godot --headless --script tests/gameplay_tests.gd
godot --headless --script tests/movement_tests.gd
godot --headless --script tests/combat_tests.gd
godot --headless --script tests/party_tests.gd
godot --headless --script tests/bot_tests.gd
godot --headless --script tests/camera_tests.gd
godot --headless --script tests/scenery_tests.gd
godot --headless --script tests/mechanisms_tests.gd

# Requires a graphical display
godot --script tests/rendering/render_tests.gd
godot --script tests/rendering/crt_tests.gd
godot --script tests/rendering/zoom_tests.gd
godot --script tests/rendering/remaster_tests.gd

# macOS or Linux, with the game host stopped
./tests/network/test_network.sh
```

The rendering tests save preview frames in Godot's user data folder. The zoom test tracks a one-pixel stripe at three display scales. The network runner opens UDP 28741 and connects local processes over loopback. It checks mixed seats with simulated loss and delay, then a host with three guests. Set `GODOT` to override its executable path.
