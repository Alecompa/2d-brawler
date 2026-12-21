# Network play

Use the same project version on all computers. Unzip it, import `project.godot` into Godot 4.7.2 and press **F5**. At the title, join with **A / Start** on a pad or **1 / 2** for a keyboard. Use the game window for all shortcuts. Playing on one computer still works without a network session.

1. On the host computer, press **H** in the lobby. The network panel shows local IPv4 addresses. Choose the host's Wi-Fi or Ethernet address for a shared LAN. Press **N** to close the panel.
2. On each other computer, press **J** in the lobby. Type or paste the host IPv4 address without a port, then press **Enter**. Wait for the **YOU** seat. Each guest has one fighter and can press **1** for WASD, **2** for arrows, or **A** on a controller in the lobby.
3. Hosting preserves all explicitly joined seats. A guest starts with the first local human input they joined with. Host controllers and bots still work. Each guest needs an open seat out of four. Remove bots with **-** if necessary.
4. The host sets the map order in **Arena** and chooses **Rules** for the game mode, victory condition, target, game set, starting gear and party switches. Guests can review these settings in their lobby. Press **Space** on the host once everyone has joined. The host controls pause, tuning, rematches and map changes. Use **Esc**, then **L** on the host to return everyone to the lobby for new arrivals. A guest leaving mid-match is replaced by a bot. Remove that bot to reopen the seat.
5. Press **N**, then **X** to leave or stop hosting. Closing the host ends the session for everyone.

The lobby Network menu also supports controller hosting and joining. On the IP keypad use directions to choose digits or a dot, A to type, X to delete and the Join tile to connect. In Diagnostics, LB/RB or up/down selects the control and left/right adjusts its value. B closes the panel. Guests change their own card with left/right for the cat and up/down for colour, or A/D and W/S on WASD. The host resolves competing colour choices. Hosts control the other seats and party rules. Start opens local settings for a guest. Cosmetic replay clips come from each computer's own view and can differ under packet loss.

Protocol 24 carries seven wardrobe IDs per seat in snapshot field 34. Guests can [mix outfits in their own card](playtesting.md#phase-6-wardrobe-drills) while other seats keep choosing. Drafts stay on the guest machine. Equip submits the selection reliably. The host checks sender and slot values, then repeats the full selection in each snapshot so missing effects cannot lose a look. The host sends each connected guest a reliable completion token, active tick count and their own feat totals. Each machine saves its own progress and rejects duplicate delivery. Unlock ownership stays local. A disconnect before completion gives no credit and the replacement bot clears the guest outfit.

Each human card shows the last cat or colour row that player changed. The host sends the colour rows in an optional lobby field. Menu focus stays local. Players can skip the final replay independently. A host rematch ends any remaining playback for everyone.

## Training together

Use the same build on all machines. The combined build uses **protocol 24**. It rejects older integration builds and standalone phase builds because the snapshot must include wardrobe, weapon and arena state together. The first ten competitive IDs are unchanged. The six new arenas use 10–15, the four variants use 16–19 and Claw Lab uses 20. The player snapshot includes continuous time underwater so air meters recover after packet loss. The asteroid paths and alternating strike order use the shared clock, with no extra snapshot fields. Guests reconstruct speaker positions, sign sweeps, the girder, tide, lightning, raft, lava flights, splashes and DJ cues from the existing snapshot clock. Per-ledge timers preserve cracked, broken or submerged surfaces and the sag of a snow bridge. Each cat’s machinery cooldown prevents a second impact from the same sign. Rain Relay uses fixed waterfall bounds for movement on both host and guest. The host resolves rail, flame, drowning, lava and asteroid knockouts. Missing a sound or spark packet cannot change the route.

The host preserves the ammo left in dropped gear after a swap and distinguishes fixed Claw Lab racks from loose pickups. Snapshots also carry the game set, trick states, suspended shot ownership, weapon tuning, projectile return state, rocket lifetime, weapon charge, ball destination, charged ledge and bubble escape progress. The host checks grounded contact at discharge and counts distinct Jump presses. Guests receive the remaining charge and bubble times in snapshots. The host resolves disarms, captured projectiles, redirects and swaps. After everyone joins, the host presses **T** or controller **X** for Claw Lab. Use **G** for movement or **V** for combat. Guests can throw, catch and steal weapons. The host resolves impacts, attached grenades, weapon transfers and slow motion. Solo Map Lab is available after disconnecting.

Guests can open **Arena** to see the host’s numbered rotation and preview any map. Leaving restores each guest’s local list. The host configures individual bots in **Bots**. Guests receive the roster, bot levels, weapon stations, broken scenery, elevator times, counterweights, moving platforms and repair timers. The next snapshot repairs missed state. Sounds, debris and the replay are local. At match end all guests receive the series score and streak. Camera and audio stay local.

## Playing from different homes

Install [Tailscale](https://tailscale.com/download) on each computer and connect before hosting. The host can [share the host computer](https://tailscale.com/kb/1084/sharing) with each friend from the Machines page. After accepting the invite, each friend uses the shared host's IPv4 address shown in their own Tailscale app. This avoids router port forwarding. Sharing grants access to the machine subject to network policy and may expose other services. Use trusted friends only.

The game has no password and listens on all interfaces while hosting. Use a trusted LAN or private network. Keep public port forwarding off. If joining fails, confirm everyone is running this build, enough lobby seats are free, and the host firewall and network policy allow Godot's inbound UDP 28741 from the players. Guest Wi-Fi can isolate devices. Test with the LAN address on the same network or `127.0.0.1` in a second game instance on the host.

## Network diagnostics

For a compact overlay, enable **Settings → Display → Debug text → Network stats**. **N** or **F2** toggles the live panel without pausing. The host sees per-seat round-trip times. Clients see the echoed round-trip time, pending inputs and movement correction in art pixels. RX is approximate application data per second, excluding transport headers. Gaps count missed or out-of-order updates. **[** and **]** change outgoing delay by 25 ms, **-** and **+** change outgoing loss by 5 points, and **0** clears both. Apply 50 ms on both ends to simulate about 100 ms extra round-trip time. Only real-time input and snapshot packets are affected. Close the panel before using bot or match hotkeys.

## How synchronization works

The host runs the match at 120 Hz and sends compressed snapshots at 60 Hz. Each guest sends recent input masks at 60 Hz and predicts local movement. After each host update, the guest replays unacknowledged inputs and interpolates remote fighters and shots. The host resolves pickups, hits, deaths and scoring. Closing the host ends the match. There is no host migration, rollback or matchmaking.

[Back to the README](../README.md)
