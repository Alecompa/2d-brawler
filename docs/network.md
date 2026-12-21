# Network play

## Steam friend test

Use matching private `steam480` packages. Both players launch Steam and Fuse Cats before the host chooses **Versus → Network → Host on Steam**. Select **Invite friend** or use **Online friends** for a direct invitation. Confirm from the guest's home screen or Versus lobby. Steam may report Spacewar. [Full test and known limits](design/steam-playtest.md).

## LAN

Use the same [portable build](../README.md#play-a-match) on all computers or open the same source revision in Godot 4.7.2 and press **F5**. Choose **Versus** on the home screen and join with **A / Start** on a pad or **1 / 2** for a keyboard. Use the game window for all shortcuts. Playing on one computer still works without a network session.

1. On the host computer, press **H** in the lobby. The network panel shows local IPv4 addresses. Choose the host's Wi-Fi or Ethernet address for a shared LAN. Press **N** to close the panel.
2. On each other computer, press **J** in the lobby. Type or paste the host IPv4 address without a port, then press **Enter**. Wait for the **YOU** seat. Each guest has one fighter and can press **1** for WASD, **2** for arrows, or **A** on a controller in the lobby.
3. Hosting preserves all explicitly joined seats. A guest starts with the first local human input they joined with. Host controllers and bots still work. Each guest needs an open seat out of four. Remove bots with **-** if necessary.
4. The host sets the map order in **Arena** and chooses **Rules** for the game mode, victory condition, target, game set, starting gear and party switches. Guests can review these settings in their lobby. Press **Space** on the host once everyone has joined. The host controls pause, tuning, rematches and map changes. Use **Esc**, then choose **Lobby** on the host to return everyone to the lobby for new arrivals. A guest leaving mid-match is replaced by a bot. Remove that bot to reopen the seat.
5. Press **N**, then **X** to leave or stop hosting. Closing the host ends the session for everyone.

The lobby Network menu also supports controller hosting and joining. On the IP keypad use directions to choose digits or a dot, A to type, X to delete and the Join tile to connect. In Diagnostics, LB/RB or up/down selects the control and left/right adjusts its value. B closes the panel. Guests change their own card with left/right for the cat and up/down for colour, or A/D and W/S on WASD. The host resolves competing colour choices. Hosts control the other seats and party rules. Start opens local settings for a guest. Cosmetic replay clips come from each computer's own view and can differ under packet loss.

Use **protocol 27** on every computer. Protocol 26 builds use the old training room and cannot join a protocol 27 session. Guests can inspect the host’s numbered rotation and rules. Leaving restores their local list. Everyone can skip the replay independently. A host rematch starts the next game for everyone.

## Profiles and training

Each player can [edit their outfit](playtesting.md#wardrobe) while friends choose theirs. The host sees equipped pieces. Drafts stay local. Each computer credits its own saved profiles once per completed match. A guest who disconnects before the finish receives no credit. The replacement bot clears that outfit.

After everyone joins, the host presses **T** or controller **X** for [Claw Lab](playtesting.md#claw-lab). All seats can take weapons from the racks. The host sends plate cooldowns, hit credit, hit totals and the machinery clock in every snapshot. Lost effects cannot erase points or keep a target down. Use **F5** for movement or **V** for combat. Try throwing, catching and stealing weapons with a guest. Disconnect for solo Map Lab.

## Playing from different homes with the LAN build

Install [Tailscale](https://tailscale.com/download) on each computer and connect before hosting. The host can [share the host computer](https://tailscale.com/kb/1084/sharing) with each friend from the Machines page. After accepting the invite, each friend uses the shared host's IPv4 address shown in their own Tailscale app. This avoids router port forwarding. Sharing grants access to the machine subject to network policy and may expose other services. Use trusted friends only.

The game has no password and listens on all interfaces while hosting. Use a trusted LAN or private network. Keep public port forwarding off. If joining fails, confirm everyone is running this build, enough lobby seats are free, and the host firewall and network policy allow Godot's inbound UDP 28741 from the players. Guest Wi-Fi can isolate devices. Test with the LAN address on the same network or `127.0.0.1` in a second game instance on the host.

## Network diagnostics

For a compact overlay, enable **Settings → Display → Debug text → Network stats**. **N** or **F2** toggles the live panel without pausing. The host sees per-seat round-trip times. Clients see the echoed round-trip time, pending inputs and movement correction in art pixels. RX is approximate application data per second, excluding transport headers. Gaps count missed or out-of-order updates. **[** and **]** change outgoing delay by 25 ms, **-** and **+** change outgoing loss by 5 points, and **0** clears both. Apply 50 ms on both ends to simulate about 100 ms extra round-trip time. Only real-time input and snapshot packets are affected. Close the panel before using bot or match hotkeys.

## How synchronization works

The host runs the match at 120 Hz and sends compressed snapshots at 60 Hz. Each guest sends recent input masks at 60 Hz and predicts local movement. After each host update, the guest replays unacknowledged inputs and interpolates remote fighters and shots. The host resolves pickups, hits, deaths and scoring. Closing the host ends the match. There is no host migration, rollback or matchmaking.

Steam invitations and standalone desktop builds are [planned for Phase 11](design/phase11-plan.md). See the [proposed friend test](design/steam-playtest.md) for the developer setup and differences between App ID 480 and Steam Playtest.

[Back to the README](../README.md)
