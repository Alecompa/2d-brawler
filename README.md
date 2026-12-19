# Fuse Cats

A local and networked 2–4 player arena game built in Godot 4.7.2. All graphics and sounds are generated in the project. No external assets or plugins are needed.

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

Tap jump for a short hop, hold for height. Combine up aim and movement to shoot diagonally. Shots pass through platforms. Bombs bounce and can take out their owner. Grab a glowing weapon within reach, even from your starting spot. The number beside your weapon in the top bar shows ammo. Fixed pickups replenish after four seconds with another weapon.

One hit or a fall ends your round. The last cat standing scores. Simultaneous elimination gives nobody a point. First to five wins by default. All seven maps appear once per shuffle, with no consecutive repeats. Press Space or Start to rematch.

## Network play

Use the same project version on all computers. Unzip it, import `project.godot` into Godot 4.7.2 and press **F5**. Use the game window for all shortcuts. Playing on one computer still works without a network session.

1. On the host computer, press **H** in the lobby. The network panel shows local IPv4 addresses. Choose the host's Wi-Fi or Ethernet address for a shared LAN. Press **N** to close the panel.
2. On each other computer, press **J** in the lobby. Type or paste the host IPv4 address without a port, then press **Enter**. Wait for the **YOU** seat. Each guest has one fighter and can press **1** for WASD, **2** for arrows, or **A** on a controller in the lobby.
3. Hosting from the default lobby keeps WASD and frees the second keyboard seat. Use **2** to restore it. Host controllers and bots still work. Each guest needs an open seat out of four. Remove bots with **-** if necessary.
4. Press **Space** on the host once everyone has joined. The host controls pause, tuning, rematches and map changes. Use **Esc**, then **L** on the host to return everyone to the lobby for new arrivals. A guest leaving mid-match is replaced by a bot. Remove that bot to reopen the seat.
5. Press **N**, then **X** to leave or stop hosting. Closing the host ends the session for everyone.

### Playing from different homes

Install [Tailscale](https://tailscale.com/download) on each computer and connect before hosting. The host can [share the host computer](https://tailscale.com/kb/1084/sharing) with each friend from the Machines page. After accepting the invite, each friend uses the shared host's IPv4 address shown in their own Tailscale app. This avoids router port forwarding. Sharing grants access to the machine subject to network policy and may expose other services. Use trusted friends only.

The game has no password and listens on all interfaces while hosting. Use a trusted LAN or private network. Keep public port forwarding off. If joining fails, confirm everyone is running this build, enough lobby seats are free, and the host firewall and network policy allow Godot's inbound UDP 28741 from the players. Guest Wi-Fi can isolate devices. Test with the LAN address on the same network or `127.0.0.1` in a second game instance on the host.

### Network diagnostics

**N** or **F2** toggles the live panel without pausing. The host sees per-seat round-trip times. Clients see the echoed round-trip time, pending inputs and movement correction in art pixels. RX is approximate application data per second, excluding transport headers. Gaps count missed or out-of-order updates. **[** and **]** change outgoing delay by 25 ms, **-** and **+** change outgoing loss by 5 points, and **0** clears both. Apply 50 ms on both ends to simulate about 100 ms extra round-trip time. Only real-time input and snapshot packets are affected. Close the panel before using bot or match hotkeys.

## Camera and larger arenas

Press **F3** to open or close the camera panel. The host and local players can also select **Tab → F3 Camera**. Use the mouse to drag sliders or scroll over them. Settings last until you quit. **Reset** restores the dynamic defaults. Guests can tune their own view with F3 without changing the host's settings.

**Dynamic** follows the living fighters, pulling back faster than it zooms in. **Fixed** centers the entire arena. The original five arenas fill the screen at 100%. The new stages fit at 67% and 50%. HUD text, player tags and menus stay the same size. Use **Medium** or **Large** to start that stage immediately with the current roster or reset the current round there. Only the host or local game can change maps. To explore alone, press B in the lobby, enable **Respawn** in the tuning menu and select a map on the camera page.

| Arena | Size in art pixels | Layout |
| --- | --- | --- |
| Sky Market | 480 × 270 | Suspended stalls, central high route and continuous street |
| Neon Canyon | 640 × 360 | Two towers, a suspended bridge and a gap in the lower floor |

**Max zoom** limits the close view. The camera favors whole display pixels at stable levels, so a small adjustment may keep the same level. **Margin** leaves room around players. **Dead zone** ignores small position changes. Higher **Pan speed** and **Zoom speed** respond faster. **Jump lead** adds upward framing during ascent. Set **Parallax** to 0 to lock the skyline. The camera can widen immediately to keep a respawning or fast-moving cat in view.

## Playtest

- **F1**, **Tab** or controller Back opens the tuning menu. Play continues while it is open. Use the mouse to adjust sliders and the ↔ button to move the panel. Settings last for the session.
- Try **Respawns** for continuous practice. **Kit** cycles the starting weapon. Both restart the round. **R** while the panel is open restarts the current arena. Use **Next map** to test each layout.
- Use **Hitboxes** to check damage areas and pickup range. The panel lists each player's active actions. If simultaneous keyboard inputs disappear, try controllers to avoid keyboard rollover limits.
- **Esc** closes the menu or pauses. **Start** toggles pause during play. **L** returns to the lobby while paused, tuning or after a match. **M** toggles sound. **F11** toggles fullscreen.

## Development

- `match.gd` owns seeded arena selection, physics, combat and scores. Feed one seven-bit input mask per player into tick() at 120 Hz. The simulation reads no device input.
- `arena.gd` owns device assignments, round transitions, HUD, tuning, fighter drawing, effects and audio. `skyline.gd` draws the cached background.
- Run `godot --headless --script tests.gd` to check gameplay, input mappings, map rotation and match transitions.
- `network.gd` runs an ENet session on UDP 28741. The host advances physics at 120 Hz and sends compressed snapshots at 60 Hz. Each guest sends recent input masks at 60 Hz, predicts its own movement locally, and replays unacknowledged inputs after each authoritative update. Remote fighters and projectiles interpolate between snapshots. The host resolves weapons, hits, deaths and scoring. There is no rollback, matchmaking, or host migration.
- Run `./test_network.sh` on macOS or Linux with the game server closed. Set `GODOT` to the executable path if needed. The first test uses two processes with two host keyboards, a bot and a guest, 50 ms added delay per direction and 10% simulated loss. The second starts a host and three clients. These tests exercise Sky Market and Neon Canyon, respectively, with different camera choices on each side. Use the same build on every computer because older versions lack the larger maps. Both use loopback and temporarily open the normal game port.

- `framing.gd` computes a local view from player positions. `world.gd` draws arena elements under this transform. Run `godot --headless --script camera_tests.gd` for framing, camera controls, parallax and bot tracking across all seven maps.

## Pixel rendering

The HUD, controls and lobby use a 320 × 180 grid. The default 1280 × 720 window displays each UI pixel as a 4 × 4 block. The arena is drawn on a single native pixel grid before zooming. During fractional zoom, only display pixels crossing a sprite pixel boundary blend adjacent colors. The camera locks the origin to whole display pixels at settled integer scales. Run `godot --script zoom_tests.gd` with a graphics driver to measure line thickness and check for backwards motion at three window scales. Godot uses integer scaling and centers the picture with borders when the window is between sizes. Try 960 × 540, 1280 × 720 or 1920 × 1080 for an exact fit.

Movement and collision use four simulation units per art pixel and each arena supplies its own bounds. Each rendered frame interpolates the last two physics samples for players and shots, then rounds once to the nearest art pixel. Animation follows distance travelled. The tuning sliders also accept mouse wheel steps for fine adjustments.

Edit the bitmap alphabet and shared drawing primitives in `pixels.gd`, the logo and sprite patterns in `art.gd`, and the seven skyline palettes in `skyline.gd`. Run `godot --script render_tests.gd` with a graphics driver to check integer scaling, motion and menu input. It saves ten preview frames in the Godot user data folder.

## Solo matches and bots

In the default lobby press **B** once for a duel, twice for three fighters or three times for a full arena. Press **-** to remove the last bot. The on-screen buttons and controller **RB / LB** also add and remove bots. Press **Space** or **Start** to begin. The first bot takes the default second keyboard seat and removing the last bot restores that layout. For mixed play, add the other keyboard again with **2** or join with a controller while there are open seats. Bot slots use a B prefix. To watch a bot-only match, fill three bot seats and toggle off keyboard 1.

Bots compete under the same rules and submit the same input masks as players. They pick up gear, pursue opponents, jump between platforms, drop through ledges and aim their weapons. Run `godot --headless --script bot_tests.gd` for lobby checks and 60 seeded rounds.

## CRT display

Press **C** in the lobby or during a match to toggle the CRT effect. It starts off. At 3× scale and above the shader shows the full RGB mask and scanlines. At smaller sizes these fade to avoid interference patterns. The shader adds slight glass curvature, softened highlights, color separation and darker rounded edges. Turning it off restores the original 320 × 180 integer-scaled viewport. Run `godot --script crt_tests.gd` with a graphics driver for display checks and captures.
