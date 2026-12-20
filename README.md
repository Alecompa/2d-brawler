# Fuse Cats

A 2–4 player pixel-art arena brawler built with **Godot 4.7.2**. Each cat gets one life per round. Grab a weapon, dodge the other cats and survive to score a point. First to five wins by default. The game rotates through seven arenas.

## Run the game

1. Open [project.godot](project.godot) in the standard Godot editor and press **F5**. No plugins, external asset packs or .NET runtime are needed.
2. For two players on one keyboard, press **Space**. For a solo match, press **B** to replace the second keyboard seat with a bot, then **Space**.
3. Press **Esc** to pause and **L** to return to the lobby. Press **Space** or controller **Start** to rematch.

On macOS, [Play Fuse Cats.command](Play%20Fuse%20Cats.command) launches the game if Godot is installed at `/Applications/Godot.app`. From a terminal with Godot on your PATH, run `godot --path .` in the folder containing `project.godot`.

## Settings and controller navigation

Use the **D-pad**, left stick or keyboard arrows to move through menus. **A / Enter** selects, **B / Esc** goes back, and left/right adjusts a value. In the lobby, choose **Settings**. During a match, press **Start / Esc** and select **Settings**. Guests can use Start for local settings. **F10** opens settings directly without pausing.

- **Controller guide** shows the current pad layout. Highlighted actions respond to held inputs.
- **Button mapping** lets you switch between both keyboard layouts and a shared controller layout. Select an action and press the replacement key, button or trigger. Reusing an input swaps actions. Back on the controller or Esc cancels capture. Reset restores both keyboards together or just the controller. Menu navigation and left-stick movement stay available.
- **Audio** controls volume, mute, playlist and adaptive music. **Display** controls fullscreen, CRT and dynamic camera. Each computer stores bindings and display preferences in `user://preferences.cfg`.
- **Party** controls overcharge, interactive arenas, ghost play and glitch rounds. **Tuning** and **Camera** provide fine adjustments. Party rules are set by the host and last for the session.

Choose **Cats** in the lobby to change a seat's character with left/right. The eight cats share hitboxes and abilities. [Phase 3 details](docs/phase-3.md) cover the arena features, ghost controls and highlight replay.

## Try the training arena

Press **T** or **X on a controller** in the lobby to enter Claw Lab with the current roster. For solo play, press **2** first to remove the second keyboard seat. For training against bots, press **B** up to three times before entering. Everyone respawns on the next physics tick. Claw Lab stays out of normal matches.

Press **G** or controller **Back → Y** to tune movement. See the [movement drills and settings](docs/playtesting.md#claw-lab) and [Phase 1 development record](docs/phase-1.md).

Press **V** or **Back → RB** to tune combat. In that panel, **K** or **LB** cycles the starting weapon for everyone. Claw Lab opens with all ten weapons on the map by default. See the [combat drills](docs/playtesting.md#combat) and [development roadmap](docs/roadmap.md) for implemented features and future ideas.

## Players and controls

Press **1** or **2** to toggle a keyboard layout. On a controller, **A** on Play joins, **B** leaves and **Y** switches to controllers only. In a full lobby a new controller can replace a keyboard seat. Check the roster at the top before starting.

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
  ui/                     Settings, bindings, controller guide and highlights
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
| Skyline colors and parallax | [Skyline data](assets/art/skylines.gd) and [renderer](code/rendering/skyline.gd). Keep palette and sun entries in the same order as maps. |
| Music | [Score and renderer](tools/render_music.py) and [playlist](code/audio/mixer.gd). To rebuild both MP3s, run `python tools/render_music.py` with NumPy, SciPy and FFmpeg installed. |
| Sound effects | [Presets](assets/audio/effects.gd) and [synthesizer](code/audio/synth.gd) |
| Movement and tuning | [Movement simulation](code/gameplay/movement.gd) and [live controls](code/gameplay/movement_panel.gd) |
| Weapons | [Combat rules and tuning ranges](code/gameplay/combat.gd) |
| Scoring and bots | [Match simulation](code/gameplay/match.gd) and [bot decisions](code/gameplay/bot.gd) |
| Camera and filters | [Framing](code/rendering/framing.gd), [pixel zoom](assets/shaders/pixel_zoom.gdshader) and [CRT](assets/shaders/crt.gdshader) |
| Multiplayer | [Network session](code/network/network.gd) |

[The main scene](scenes/arena.tscn) loads [arena.gd](code/arena.gd). The host or local game passes one ten-bit input mask per fighter to the simulation at 120 Hz. [The world renderer](code/rendering/world.gd) draws the result at native art resolution. Each computer controls its own camera.

## Tests

Run these commands from the project root. Substitute the path to your Godot executable for `godot` if needed.

```sh
# Simulation, input mappings, 96 bot rounds and camera tracking
godot --headless --script tests/audio_tests.gd
godot --headless --script tests/gameplay_tests.gd
godot --headless --script tests/movement_tests.gd
godot --headless --script tests/combat_tests.gd
godot --headless --script tests/party_tests.gd
godot --headless --script tests/bot_tests.gd
godot --headless --script tests/camera_tests.gd

# Requires a graphical display
godot --script tests/rendering/render_tests.gd
godot --script tests/rendering/crt_tests.gd
godot --script tests/rendering/zoom_tests.gd

# macOS or Linux, with the game host stopped
./tests/network/test_network.sh
```

The rendering tests save preview frames in Godot's user data folder. The zoom test tracks a one-pixel stripe at three display scales. The network runner opens UDP 28741 and connects local processes over loopback. It checks mixed seats with simulated loss and delay, then a host with three guests. Set `GODOT` to override its executable path.
