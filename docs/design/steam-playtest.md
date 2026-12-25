# Steam friend playtest

[Desktop builds](builds.md) · [Current LAN instructions](../network.md) · [Next playtests](../roadmap.md)

Download the **Steam** archive for your platform from [GitHub Releases](https://github.com/Alecompa/2d-brawler/releases). Downloads are public and rooms are invitation-only. The Steam edition includes the [GodotSteam extension](https://godotengine.org/asset-library/asset/2445). Portable and the project checkout run without Steam.

## Which Steam feature do we need?

| Need | Use | Who does the work |
| --- | --- | --- |
| Find and invite a friend | [Steam lobby](https://partner.steamgames.com/doc/features/multiplayer/matchmaking) | Steam delivers the invite. Fuse Cats checks the lobby, accepts a guest and assigns a seat. |
| Play across home networks | [Steam Networking Sockets](https://partner.steamgames.com/doc/api/ISteamNetworkingSockets) | The host simulates the match. Steam can [relay traffic through Valve’s network](https://partner.steamgames.com/doc/features/multiplayer/networking). No public IP entry, dedicated game server or manual UDP forwarding should be needed on this path. |
| Test the integration early | [Spacewar App ID 480](https://partner.steamgames.com/doc/sdk/api/example) | This is Valve’s shared example ID. Start matching Steam test builds on all machines first. Expect Spacewar branding. |
| Install and update Fuse Cats from a Steam library | [Steam Playtest](https://partner.steamgames.com/doc/features/playtest) | Set up a child App ID for Fuse Cats, distribute approved builds and grant test access. A lobby invitation alone does not grant access to the game. |

Try the shared ID first for a small development check. Treat a successful two-account test as the milestone. ID 480 gives us neither a private namespace nor control of what Steam installs or launches for Spacewar. Avoid public discovery and never put test data into Spacewar stats, achievements or Cloud.

## Compatibility

The [isolated check](../../tools/desktop/check_steam.py) tests [GodotSteam 4.24](https://godotengine.org/asset-library/asset/2445) with Steamworks SDK 1.65 on the official Godot 4.7.2 editor and release templates. To repeat it, run `python3 tools/desktop/check_steam.py` from the same environment as the [desktop build](builds.md#build-locally). Pass `--archive path/to/addon.zip` to reuse the pinned download. The script checks the archive SHA-256, creates a temporary project and deletes it on exit. It leaves the checkout and portable packages Steam-free.

- The probe requires the Steam singleton, lobby methods, overlay invite dialog, join callbacks and relay methods. It checks that `SteamMultiplayerPeer` can be instantiated as a `MultiplayerPeer` and exposes host, client, lobby and peer identity methods. See [the exact API assertions](../../tools/desktop/probe.gd).
- On the development Mac, a clean headless import crashed during shutdown when Godot discovered the extension during the scan. A subsequent import passed. Pre-registering the extension path in the temporary project’s `.godot/extension_list.cfg` before first launch fixed clean imports. Repeat this staging step when creating the Steam build. Keep generated caches out of Git.
- The release probe requires both the native extension and the Steam API library. The Mac check verifies both CPU slices in each library and validates the app signature.
- No Steam login, initialization, invitations or packets are involved. A positive result establishes API and packaging compatibility only. The next step is a two-account connection and disconnect test with ID 480.

## 1 · Developer setup

1. Install the [matching stock editor and export templates](builds.md#build-locally). From a clean checkout run `python3 tools/desktop/build.py --steam`. On a Mac use `python3 tools/desktop/build.py --steam --target all` for all three platforms. For distribution use the [release workflow](builds.md#publish-a-release). It exports and boots each package on its own OS without signing into Steam.
2. Run `./tests/run.sh only steam network` to check the admission rules and local packet exchange. The separate processes in [steam_auth.gd](../../tests/network/steam_auth.gd) use ENet with test identities and a real SceneMultiplayer handshake. They do not test Steam routing.
3. For an optional live check, sign into Steam and run `python3 tools/desktop/check_steam.py --private-host`. This creates and closes four private rooms (Classic and the three Party Night games), starts a bot round in each and checks room availability on return. It sends no invitations. The signed-in account may show Spacewar presence. Do not share raw SDK logs containing account IDs.
4. Production use requires the game's own identity. The Steam edition passes App ID 480 to `steamInitEx` and pumps callbacks in the fixed tick. No manual app ID file or bundle edits are needed. See [Valve’s initialization rules](https://partner.steamgames.com/doc/sdk/api).

### Play from the checkout

On a Mac double-click [Play Fuse Cats on Steam.command](../../Play%20Fuse%20Cats%20on%20Steam.command). Elsewhere run `python3 tools/desktop/play_steam.py`. It needs the stock editor, Python 3 and Git, and no export templates.

- The first start of each commit downloads the pinned GodotSteam archive if needed and prepares a copy in `dist/steam-play/`. Later starts skip this step.
- The build ID is the commit, as in an exported build. A friend with the Steam archive of the same commit can join. A checkout with local changes gets the `-dirty` suffix, is prepared again at every start and does not match a clean build.
- To check the setup without signing into Steam run `python3 tools/desktop/play_steam.py --headless --quit-after 240 -- --build-smoke`.

## 2 · First evening with friends

**Before the call** · Choose the same clean Steam test build ID for each machine. Extract the complete archive and keep all files together. Macs may block the ad hoc signed app after download. Use two different Steam accounts on separate computers, add each other as friends and start Steam. Begin with different home networks. Neither player needs Godot or the Steamworks SDK installed for an exported build.

1. Both players launch the supplied Fuse Cats build first. Check that the same build code appears in Network and that Steam is ready. With 480, accepting an invitation while closed can target the Spacewar application.
2. The host chooses **Versus** or a game in **Party Night**, then **Network → Host on Steam**. Leave an open fighter slot. Select **Invite friend** and pick the online friend in Steam’s overlay. **Online friends** offers a direct invitation when the overlay is hidden.
3. The guest accepts in Steam from Home, Versus or the Party Night lobby, checks the inviter name and chooses a local input if needed. If already seated, the first local human joins. Return to Cat Select with the guest’s card marked **You**. The host should see one new seat.
4. Play Classic on Sunset Relay, then a moving-platform arena. Pick up, throw and catch a weapon. Try a rematch, return to lobby, add a bot and play again. Reverse hosts.
5. Try each Party Night mode. Confirm that a Hot Potato tag changes carrier on every screen, that the selected card in Loser’s Pick applies to the next round and that Teams scores and rematches agree. Test with two players and then four. Start Teams only after friends join, as bots fill open seats.
6. Press **Tab / Select** to check ping. At 80–100 ms, try quick direction changes, taps, catches and moving platforms. Compare both screens. Record jitter, gaps, input queue and guest correction with **N** if a delay persists. Close the panel to control your cat.
7. The host leaves. Check that both players recover their local seats and can start a LAN or couch game. Save the build code, operating systems, observed delay and the step that failed if anything went wrong.

**First review target** · Join without exchanging an IP address or editing files. Capture both screens from invitation through the first shared round. Check controller focus after the overlay closes. A working lobby alone is insufficient to pass this review.

## 3 · Connection checks

- The host publishes the game, build, protocol, original owner, session token, match phase and remaining seats in one Steam lobby field. Local players and bots count toward capacity. The lobby closes to new guests during play and reopens on return if a seat is free.
- The guest confirms a running-game invitation. Invitees connect to the original owner through `create_client` on virtual port zero. The server uses `create_host`. This avoids creating guest-to-guest links. An owner transfer ends the match. Cold launch and recovery are future work.
- [SceneMultiplayer authentication](https://docs.godotengine.org/en/stable/classes/class_scenemultiplayer.html) checks the Steam identity reported by the peer, lobby membership and a matching session hello before gameplay RPCs. The host checks capacity again at admission. Existing inputs start after the first authoritative snapshot. Steam IDs never occupy game seats.
- A failed join returns to local play. A departing guest becomes a bot during play. Returning to the lobby, disconnecting and rehosting starts a fresh session.

| Symptom | First check |
| --- | --- |
| Steam unavailable | Correct app flavour, client signed in, expected App ID and loaded libraries. Offer Retry or LAN. |
| Overlay does not open | Test exported build, Steam overlay setting and platform support. Offer the in-game invite action. |
| Invitation opens Spacewar | Launch both Fuse Cats copies manually, then re-invite. Test cold launch on the owned app. |
| Lobby joins but no cat appears | Compare commit, protocol, seat availability, host identity, peer handshake and first snapshot. |
| A friend joins twice or the last slot is contested | Deduplicate by session and Steam identity. Accept one seat and return a clear refusal to the other request. |
| Connection stalls | Show which stage timed out. Check Steam availability, lobby entry, host verification and snapshot receipt. Restore local state on Cancel. |

## 4 · Move to Steam Playtest

Once the group wants repeat installs or automatic updates, use the game’s Steamworks partner account and parent app. Create a separate [Steam Playtest app](https://partner.steamgames.com/doc/features/playtest), configure the three OS launch entries, prepare depots and upload a reviewed build with [SteamPipe](https://partner.steamgames.com/doc/sdk/uploading). Complete Valve’s applicable review and set the playtest to Playable. For a small private test request Playtest keys for the group. Keep wider signups optional.

Use one shared tested build for the evening. Where useful, use [beta branches](https://partner.steamgames.com/doc/store/application/branches) to select a candidate and retain the prior build for rollback. Test a library install, an update, a closed-game invite and a stale client. Keep deployment under explicit approval. Development pushes should never silently update a friend’s game mid-session.
