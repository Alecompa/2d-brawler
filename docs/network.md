# Network play

## Steam friend test

Choose matching **Steam** packages from the same [GitHub release](https://github.com/Alecompa/2d-brawler/releases). All players launch Steam and Fuse Cats before the host chooses **Versus** or a **Party Night** game, then **Network → Host on Steam**. Select **Invite friend** or use **Online friends** for a direct invitation. Confirm from the guest's home screen, Versus lobby or Party Night lobby. Steam may report Spacewar. [Full test and known limits](design/steam-playtest.md).

## LAN

Use the same [portable build](../README.md#play-a-match) on all computers or open the same source revision in Godot 4.7.2 and press **F5**. Choose **Versus** or a **Party Night** game on the home screen and join with **A / Start** on a pad or **1 / 2** for a keyboard. Use the game window for all shortcuts. Playing on one computer still works without a network session.

1. On the host computer, press **H** in the lobby. The network panel shows local IPv4 addresses. Choose the host's Wi-Fi or Ethernet address for a shared LAN. Press **N** to close the panel.
2. On each other computer, press **J** in the lobby. Type or paste the host IPv4 address without a port, then press **Enter**. Wait for the **YOU** seat. Each guest has one fighter and can press **1** for WASD, **2** for arrows, or **A** on a controller in the lobby.
3. Hosting preserves all explicitly joined seats. A guest starts with the first local human input they joined with. Host controllers and bots still work. Each guest needs an open seat out of four. Remove bots with **-** if necessary.
4. The host sets the map order in **Arena** and chooses **Rules** for the game mode, victory condition, target, game set, starting gear and party switches. Guests can review these settings in their lobby. Press **Space** on the host once everyone has joined. The host controls pause, tuning, rematches and map changes. Use **Esc**, then choose **Lobby** on the host to return everyone to the lobby for new arrivals. In Versus, a bot replaces a guest who leaves mid-match. Remove that bot to reopen the seat. See [Party Night](#party-night) for its departure rules.
5. Press **N**, then **X** to leave or stop hosting. Closing the host ends the session for everyone.

The lobby Network menu also supports controller hosting and joining. On the IP keypad use directions to choose digits or a dot, A to type, X to delete and the Join tile to connect. In Diagnostics, LB/RB or up/down selects the control and left/right adjusts its value. B closes the panel. Guests change their own card with left/right for the cat and up/down for colour, or A/D and W/S on WASD. The host resolves competing colour choices. Hosts control the other seats and party rules. Start opens local settings for a guest. Cosmetic replay clips come from each computer's own view and can differ under packet loss.

Use the same revision on every computer. **Protocol 30** adds the duel rules and the win fuse. Builds with an earlier protocol cannot join. Guests can inspect the host’s numbered rotation and rules. Leaving restores their local list. Everyone can skip the replay independently. A host rematch starts the next game for everyone.

## Party Night

On the host, choose **Party Night → a game → Network**. Choose **Host on Steam** and invite friends, or **Host LAN** and have each guest choose **Join LAN** from Cat Select. Leave seats open until guests arrive. Teams fills empty seats with bots when you start. The host can press **P** or click the right stick to apply a saved party while guests are seated. Guests see the resolved game, arena order, kits, rules and sides. Preset names and files stay on the host. [Controls and scoring](field-guide.md#party-night)

| Game | What stays in sync | If a guest leaves |
| --- | --- | --- |
| Hot Potato | Carrier, remaining fuse, return locks, passes and eliminations | The seat goes out on the next play tick. A lost carrier gives the next survivor a fresh fuse if at least two cats remain. A bot plays next round. |
| Loser’s Pick | First cat out, cards, cursor, selection and time left | A bot takes the seat. A departing picker loses the deal and the next round uses Classic. The host must receive a choice within five seconds. |
| Teams | All four side assignments, friendly fire and the score shared by each pair | Play stops and everyone returns to Cat Select. The vacant side is available to a new guest or a bot. |

The host fills empty Teams seats with bots on Play. Invite guests before starting. On a guest machine, leaving the session restores its local seats and rules.

## Profiles and training

Each player can [edit their outfit](playtesting.md#wardrobe) while friends choose theirs. The host sees equipped pieces. Drafts stay local. Each computer credits its own saved profiles once per completed match. A guest who disconnects before the finish receives no credit. The replacement bot clears that outfit.

In Versus, after everyone joins, the host presses **T** or controller **X** for [Claw Lab](playtesting.md#claw-lab). All seats can take weapons from the racks. The host sends plate cooldowns, hit credit, hit totals and the machinery clock in every snapshot. Lost effects cannot erase points or keep a target down. Use **F5** for movement or **V** for combat. Try throwing, catching and stealing weapons with a guest. Disconnect for solo Map Lab.

## Playing from different homes with the LAN build

Install [Tailscale](https://tailscale.com/download) on each computer and connect before hosting. The host can [share the host computer](https://tailscale.com/kb/1084/sharing) with each friend from the Machines page. After accepting the invite, each friend uses the shared host's IPv4 address shown in their own Tailscale app. This avoids router port forwarding. Sharing grants access to the machine subject to network policy and may expose other services. Use trusted friends only.

The game has no password and listens on all interfaces while hosting. Use a trusted LAN or private network. Keep public port forwarding off. If joining fails, confirm everyone is running this build, enough lobby seats are free, and the host firewall and network policy allow Godot's inbound UDP 28741 from the players. Guest Wi-Fi can isolate devices. Test with the LAN address on the same network or `127.0.0.1` in a second game instance on the host.

## Network diagnostics

| View | Open and close | Use |
| --- | --- | --- |
| Players | Tap **Select / Back / View** or **Tab** during a network match. Tap again to hide. | Each guest’s ping and connection quality to the host. You can keep playing. Couch players and bots have no network hop. |
| Live stats | **Settings → Display → Debug text → Network stats** | Keep the build ID, route, ping, loss estimates, jitter, gaps and receive rate on screen while playing. |
| Diagnostics | **F2** or **N**, or **Network → Diagnostics** in the lobby | Inspect each link and adjust test conditions. The match continues but gameplay input on this device is blocked while the panel is open. |

**Ping** is smoothed round-trip time in milliseconds, including time between game updates. Jitter is smoothed variation between successive RTT samples. Hosts see the highest link jitter. Bars use the worst of latency and estimated loss in either direction. Four bars mean at most 70 ms and 1% loss. Three allow 120 ms and 3%, two allow 200 ms and 7%. A dash means no sample. Stale means no new data for over 1.2 seconds.

**Estimated loss** counts missing sequence numbers over the last 120 received updates. Late updates discarded after a newer one count as gaps. Estimates appear after 12 samples. UP measures guest inputs reaching the host. DOWN measures snapshots reaching the guest. The percentages describe gameplay delivery, including test impairments, and do not measure raw Wi-Fi signal or transport-level packet loss. Gaps are cumulative. RX approximates application bytes and accepted packets per second, excluding transport headers.

**Input queue** shows the largest current host queue across guests in milliseconds. **Inputs awaiting ACK** counts a guest’s unconfirmed samples, including time in transit. **Correction** shows the raw local prediction error in art pixels before visual smoothing. A nonzero correction after a late packet is normal.

**Test controls** affect outgoing real-time updates only. Use **[ / ]** for 25 ms delay steps, **− / +** for five percentage points of simulated loss, and **0** to reset both. TEST shows the configured impairment and simulated drops separately. Try 50 ms delay on each side for about 100 ms additional round trip. Reset both devices before playing normally.

## How synchronization works

The host runs the match at 120 Hz and sends compressed snapshots at 60 Hz. Each guest sends recent input masks at 60 Hz and predicts local movement. The host skips redundant repeats of a held input when delayed packets arrive. Within the 12-sample history, presses and releases stay in order. This prevents a brief stall from turning into lasting input delay.

After each host update, guests replay unacknowledged movement. Small corrections ease out on screen. Teleports beyond 16 art pixels, respawns and new rounds snap to the new state. Remote cats project their recent movement by at most six ticks, shots by two, both capped at five art pixels. The camera uses the same positions. Projection stops during packet stalls and never changes hit tests. The host resolves pickups, hits, deaths and scoring. Closing the host ends the match. There is no host migration, rollback or matchmaking.

### Snapshot compatibility

Versus and the labs send 39 fields in protocol 30. The last two hold the duel rules with their switches, and the seconds left on the win fuse. Party Night appends a single pair containing a mode tag and its state. The tags are `hot-potato/1`, `losers-pick/1` and `teams/1`. The first two send empty state in Cat Select. Teams sends the four positions and friendly fire setting there too. Gameplay state travels with each snapshot even if an effects packet is lost. During the deal, the picker sends an absolute slot and confirmation through the ordinary input channel. A fresh input generation separates combat from selection.

Older readers reject the extra field with **GAME VERSION MISMATCH**. The new reader also rejects unknown tags and malformed mode samples. Update every computer to the same revision before rejoining. Steam still requires matching build IDs. The [friend checklist](design/steam-playtest.md#2--first-evening-with-friends) covers invitations and separate networks.

[Back to the README](../README.md)
