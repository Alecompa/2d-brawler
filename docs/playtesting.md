# Playtesting Fuse Cats

## Map Lab

For the ten match arenas, follow the [single-player route and destruction drills](arena-remasters.md).

## Claw Lab

Start with **A / Start** on a pad, **1 / Space** for WASD or **2** for arrows. For solo practice press **T** or controller **X** immediately. For more fighters, join additional inputs, add bots or invite guests. Eliminated cats return on the next 120 Hz tick. The score stays at zero. Press **Esc → L** or **Start → B** to leave.

| Drill | What to try |
| --- | --- |
| Dash gap | Jump from an upper ledge, then use R, the physical key immediately right of L on a US keyboard, or LB. You get one horizontal burst until you land. The DASH label dims while spent. Bullets can still hit you. |
| Wall route | Hold toward either striped boundary as you fall. Grip slows the descent briefly. Jump against the wall to launch away. A wall jump keeps the current dash charge. |
| Slide jump | Run along the base and tap down to slide under level shots. Jump during the slide and keep steering forward to carry speed. From a normal stance, down and jump together still drop through a ledge. |
| Fast fall | Hold down as you reach the top of a jump to dive to the next ledge. |
| Recoil | Pick up Scatter or select it with Kit. Jump and fire away from your destination. Blaster and Bow have lighter kicks. Bomb throws have none. |

### Movement editor

Open **G** or **Tab → Movement**. Click a name to toggle its feature. Related speed and duration rows share their switch. Drag a bar or scroll for fine steps. **Reset** restores all movement defaults, **Train** restarts Claw Lab and **<>** moves the editor to the other side. The editor stays live during play. Pause first to adjust without action continuing.

On a controller, press **Back → Y**, select rows with up/down, adjust with left/right, toggle with **A** and close with **B**. Only the controller operating the editor is reserved. Other local players, bots and guests can keep moving. Prompts follow connected controllers and the lobby shows input guides for active keyboard seats.

Speeds use simulation units per second and durations use milliseconds. **Carry** reduces air braking above run speed while steering forward. **Recoil** scales gun kick. **Echoes**, **Dust** and **Squash** control dash silhouettes, landing particles and the landing pose. Use the main tuning page for run speed, jump, gravity, air acceleration, coyote time and input buffering. Changes last for the session.

## Combat

Open Claw Lab with **T**. Press **V** or controller **Back → RB** to open Combat. Click a feature name to toggle it, drag or scroll its bar, or use the D-pad and **A**. Click the kit name or press **K** or **LB** to cycle the starting weapon. This restarts the current round with the same kit for every seat. From the lobby it sets the next starting kit. **Reset** restores combat tuning. Use **G** for recoil strength and **Tab** for shot speed, standard bomb fuse and blast radius.

| Weapon | Try this |
| --- | --- |
| Double | Fire twice in quick succession. Jump and aim backwards to cross the central gap. Double % changes spread. |
| Ricochet | Shoot at a side wall, then slide to dodge the return. After its first bounce a round can hit its shooter. The default limit is three bounces. |
| Katana | Face the shooter and slash just before a bullet reaches you. The forward arc slices bullets and arrows. Aim up for a rising lunge. |
| Bat | Swing into an incoming shot, thrown weapon or grenade to return it. Knock a rival into the side wall within 450 ms for an elimination. |
| Sticky | Fire at a cat, wall, platform or pickup. A trapped pickup transfers the grenade to the cat grabbing it. Watch the flash speed up as the fuse runs down. |
| Grapple | Hold fire toward a wall or aim up at a ledge to reel in. Release to detach. Aim at a distant pickup to bring it to your feet, then grab it. The hook uses the weapon slot. |

**Throw** with X, apostrophe or controller B to send your loaded weapon spinning. A direct hit knocks out a cat. Retrieve it with its remaining ammo. Fire with a bomb to light its fuse. Throwing the weapon passes the unlit pickup instead.

**Grab** with E, comma or controller X just before a thrown weapon arrives. The default catch window is 125 ms. Grab beside an armed rival to steal their weapon. A 420 ms cooldown prevents an immediate steal back. Catching has priority over nearby loot.

**Feedback** includes coloured sparks on contact, bouncing shell casings, sparks pushed by blasts, blinking fuses and floating knockout ghosts. Sparks % adjusts the burst count. In competitive rounds the final elimination locks the score and the host advances the scene at 25% speed for 450 ms by default. Slow ms adjusts the duration and Time % the speed. Training skips the finish.

## Match controls

- **F1**, **Tab** or controller Back opens the tuning menu. Play continues while it is open. Use the mouse to adjust sliders and the ↔ button to move the panel. Settings last for the session.
- Try **Respawns** for continuous practice. **Kit** cycles the starting weapon. Both restart the round. **F8** while the panel is open restarts the current arena. Use **Next map** to test each layout.
- Use **Hitboxes** to check damage areas and pickup range. The panel lists each player's active actions. If simultaneous keyboard inputs disappear, try controllers to avoid keyboard rollover limits.
- **Esc** closes the menu or pauses. **Start** toggles pause during play. **L** returns to the lobby while paused, tuning or after a match. **F4** opens the audio mixer. Use arrows to adjust levels or **Enter** to skip tracks. **M** toggles sound. **F11** toggles fullscreen.

## Camera and larger arenas

Press **F3** to open or close the camera panel. The host and local players can also select **Tab → F3 Camera**. Use the mouse to drag sliders or scroll over them. Settings last until you quit. **Reset** restores the dynamic defaults. Guests can tune their own view with F3 without changing the host's settings.

**Dynamic** follows the living fighters, pulling back faster than it zooms in. **Fixed** centers the entire arena. The eight standard arenas fill the screen at 100%. Sky Market and Neon Canyon fit at 67% and 50%. HUD text, player tags and menus stay the same size. Use **Medium** or **Large** to start that stage immediately with the current roster or reset the current round there. Only the host or local game can change maps. To explore alone, press B in the lobby, enable **Respawn** in the tuning menu and select a map on the camera page.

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
