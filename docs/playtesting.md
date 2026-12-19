# Playtesting Fuse Cats

## Match controls

- **F1**, **Tab** or controller Back opens the tuning menu. Play continues while it is open. Use the mouse to adjust sliders and the ↔ button to move the panel. Settings last for the session.
- Try **Respawns** for continuous practice. **Kit** cycles the starting weapon. Both restart the round. **R** while the panel is open restarts the current arena. Use **Next map** to test each layout.
- Use **Hitboxes** to check damage areas and pickup range. The panel lists each player's active actions. If simultaneous keyboard inputs disappear, try controllers to avoid keyboard rollover limits.
- **Esc** closes the menu or pauses. **Start** toggles pause during play. **L** returns to the lobby while paused, tuning or after a match. **F4** opens the audio mixer. Use arrows to adjust levels or **Enter** to skip tracks. **M** toggles sound. **F11** toggles fullscreen.

## Camera and larger arenas

Press **F3** to open or close the camera panel. The host and local players can also select **Tab → F3 Camera**. Use the mouse to drag sliders or scroll over them. Settings last until you quit. **Reset** restores the dynamic defaults. Guests can tune their own view with F3 without changing the host's settings.

**Dynamic** follows the living fighters, pulling back faster than it zooms in. **Fixed** centers the entire arena. The original five arenas fill the screen at 100%. The new stages fit at 67% and 50%. HUD text, player tags and menus stay the same size. Use **Medium** or **Large** to start that stage immediately with the current roster or reset the current round there. Only the host or local game can change maps. To explore alone, press B in the lobby, enable **Respawn** in the tuning menu and select a map on the camera page.

| Arena | Size in art pixels | Layout |
| --- | --- | --- |
| Sky Market | 480 × 270 | Suspended stalls, central high route and continuous street |
| Neon Canyon | 640 × 360 | Two towers, a suspended bridge and a gap in the lower floor |

**Max zoom** limits the close view. The camera favors whole display pixels at stable levels, so a small adjustment may keep the same level. **Margin** leaves room around players. **Dead zone** ignores small position changes. Higher **Pan speed** and **Zoom speed** respond faster. **Jump lead** adds upward framing during ascent. Set **Parallax** to 0 to lock the skyline. The camera can widen immediately to keep a respawning or fast-moving cat in view.

## Pixel rendering

The HUD, controls and lobby use a 320 × 180 grid. The default 1280 × 720 window displays each UI pixel as a 4 × 4 block. The arena is drawn on a single native pixel grid before zooming. During fractional zoom, only display pixels crossing a sprite pixel boundary blend adjacent colors. The camera locks the origin to whole display pixels at settled integer scales. Godot uses integer scaling and centers the picture with borders when the window is between sizes. Try 960 × 540, 1280 × 720 or 1920 × 1080 for an exact fit.

Movement and collision use four simulation units per art pixel and each arena supplies its own bounds. Each rendered frame interpolates the last two physics samples for players and shots, then rounds once to the nearest art pixel. Animation follows distance travelled. The tuning sliders also accept mouse wheel steps for fine adjustments.

## CRT display

Press **C** to toggle the CRT shader. It starts off. It adds glass curvature, scanlines, an RGB mask, softened highlights and darker rounded edges. At smaller window sizes the mask and scanlines fade to reduce interference. The effect runs after the camera scales the arena.

[Back to the README](../README.md)
