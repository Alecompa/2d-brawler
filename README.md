# Fuse Cats

A local 2–4 player arena game built in Godot 4.7.2. All graphics and sounds are generated in the project. No external assets or plugins are needed.

## Start a match

On this Mac, double-click **Play Fuse Cats.command**. Alternatively, open project.godot in Godot and press F5. For the command line, run `godot --path .` from this directory.

Two keyboard seats are ready by default. **1** and **2** toggle the two layouts independently. Press **A** on each additional controller to join, **B** to leave, or **Y** to remove both keyboards and join with that pad. If all four seats are occupied, joining with a new pad replaces a keyboard seat if available. Check the top bar, then press **Space**, **Enter** or **Start**.

| Action | Keyboard 1 | Keyboard 2 | Controller (Xbox labels) |
| --- | --- | --- | --- |
| Move | A / D | ← / → | Stick or D-pad |
| Jump | W | ↑ | A |
| Drop through | S + W | ↓ + ↑ | Down + A |
| Grab, swap or drop | E | Comma | X |
| Shoot or throw | F | Period | RT or RB |
| Aim up | Q | Slash | Stick or D-pad up |

Tap jump for a short hop, hold for height. Combine up aim and movement to shoot diagonally. Shots pass through platforms. Bombs bounce and can take out their owner. Grab a glowing weapon within reach, even from your starting spot. The number next to your player tag shows ammo. Fixed pickups replenish after four seconds with another weapon.

One hit or a fall ends your round. The last cat standing scores. Simultaneous elimination gives nobody a point. First to five wins by default. All five maps appear once per shuffle, with no consecutive repeats. Press Space or Start to rematch.

## Playtest

- **F1**, **Tab** or controller Back opens the tuning menu. Play continues while it is open. Use the mouse to adjust sliders and the ↔ button to move the panel. Settings last for the session.
- Try **Respawns** for continuous practice. **Kit** cycles the starting weapon. Both restart the round. **R** while the panel is open restarts the current arena. Use **Next map** to test each layout.
- Use **Hitboxes** to check damage areas and pickup range. The panel lists each player's active actions. If simultaneous keyboard inputs disappear, try controllers to avoid keyboard rollover limits.
- **Esc** closes the menu or pauses. **Start** toggles pause during play. **L** returns to the lobby while paused, tuning or after a match. **M** toggles sound. **F11** toggles fullscreen.

## Development

- `match.gd` owns seeded arena selection, physics, combat and scores. Feed one seven-bit input mask per player into tick() at 120 Hz. The simulation reads no device input.
- `arena.gd` owns device assignments, round transitions, HUD, tuning, fighter drawing, effects and audio. `skyline.gd` draws the cached background.
- Run `godot --headless --script tests.gd` to check gameplay, input mappings, map rotation and match transitions.
- This build runs on one computer. There is no network transport, state synchronization or online lobby yet.

## Pixel rendering

The world, fighters, type, HUD and tuning menu share a 320 × 180 viewport. The default 1280 × 720 window displays each pixel as a 4 × 4 block. Godot uses integer scaling and centers the picture with borders when the window is between sizes. Try 960 × 540, 1280 × 720 or 1920 × 1080 for an exact fit.

Movement and collision still use the original 1280 × 720 world coordinates. Each rendered frame interpolates the last two physics samples for players and shots, then rounds once to the nearest art pixel. Animation follows distance travelled. The tuning sliders also accept mouse wheel steps for fine adjustments.

Edit the bitmap alphabet and shared drawing primitives in `pixels.gd`, the logo and sprite patterns in `art.gd`, and the five skyline palettes in `skyline.gd`. Run `godot --script render_tests.gd` with a graphics driver to check integer scaling, motion and menu input. It saves eight preview frames in the Godot user data folder.

## Solo matches and bots

In the default lobby press **B** once for a duel, twice for three fighters or three times for a full arena. Press **-** to remove the last bot. The on-screen buttons and controller **RB / LB** also add and remove bots. Press **Space** or **Start** to begin. The first bot takes the default second keyboard seat and removing the last bot restores that layout. For mixed play, add the other keyboard again with **2** or join with a controller while there are open seats. Bot slots use a B prefix. To watch a bot-only match, fill three bot seats and toggle off keyboard 1.

Bots compete under the same rules and submit the same input masks as players. They pick up gear, pursue opponents, jump between platforms, drop through ledges and aim their weapons. Run `godot --headless --script bot_tests.gd` for lobby checks and 60 seeded rounds.

## CRT display

Press **C** in the lobby or during a match to toggle the CRT effect. It starts off. At 3× scale and above the shader shows the full RGB mask and scanlines. At smaller sizes these fade to avoid interference patterns. The shader adds slight glass curvature, softened highlights, color separation and darker rounded edges. Turning it off restores the original 320 × 180 integer-scaled viewport. Run `godot --script crt_tests.gd` with a graphics driver for display checks and captures.
