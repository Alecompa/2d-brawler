# Steam friend playtest · Setup proposal

[Phase 11 plan](phase11-plan.md) · [Current LAN instructions](../network.md) · [Parallel development](../roadmap.md#parallel-development)

**Planned feature.** The current game supports local and LAN sessions. This guide describes the first Steam experiment and the acceptance test for the future build. There is no Steam button in the current game.

## Which Steam feature do we need?

| Need | Use | Who does the work |
| --- | --- | --- |
| Find and invite a friend | [Steam lobby](https://partner.steamgames.com/doc/features/multiplayer/matchmaking) | Steam delivers the invite. Fuse Cats checks the lobby, accepts a guest and assigns a seat. |
| Play across home networks | [Steam Networking Sockets](https://partner.steamgames.com/doc/api/ISteamNetworkingSockets) | The host simulates the match. Steam can [relay traffic through Valve’s network](https://partner.steamgames.com/doc/features/multiplayer/networking). No public IP entry, dedicated game server or manual UDP forwarding should be needed on this path. |
| Test the integration early | [Spacewar App ID 480](https://partner.steamgames.com/doc/sdk/api/example) | This is Valve’s shared example ID. Supply matching internal test builds separately and start both copies first. Expect Spacewar branding. |
| Install and update Fuse Cats from a Steam library | [Steam Playtest](https://partner.steamgames.com/doc/features/playtest) | Set up a child App ID for Fuse Cats, distribute approved builds and grant test access. A lobby invitation alone does not grant access to the game. |

Try the shared ID first for a small development check. Treat a successful two-account test as the milestone. ID 480 gives us neither a private namespace nor control of what Steam installs or launches for Spacewar. Avoid public discovery and never put test data into Spacewar stats, achievements or Cloud.

## Batch 1 · Compatibility

The [isolated check](../../tools/desktop/check_steam.py) tests [GodotSteam 4.24](https://godotengine.org/asset-library/asset/2445) with Steamworks SDK 1.65 on the official Godot 4.7.2 editor and release templates. To repeat it, run `python3 tools/desktop/check_steam.py` from the same environment as the [desktop build](phase11-plan.md#build-locally). Pass `--archive path/to/addon.zip` to reuse the pinned download. The script checks the archive SHA-256, creates a temporary project and deletes it on exit. It leaves the game and its downloads Steam-free.

- The probe requires the Steam singleton, lobby methods, overlay invite dialog, join callbacks and relay methods. It checks that `SteamMultiplayerPeer` can be instantiated as a `MultiplayerPeer` and exposes host, client, lobby and peer identity methods. See [the exact API assertions](../../tools/desktop/probe.gd).
- On the development Mac, a clean headless import crashed during shutdown when Godot discovered the extension during the scan. A subsequent import passed. Pre-registering the extension path in the temporary project’s `.godot/extension_list.cfg` before first launch fixed clean imports. Repeat this staging step when creating the Steam build. Keep generated caches out of Git.
- The release probe requires both the native extension and the Steam API library. The Mac check verifies both CPU slices in each library and validates the app signature.
- No Steam login, initialization, invitations or packets are involved. A positive result establishes API and packaging compatibility only. The next step is a two-account connection and disconnect test with ID 480.

## 1 · Developer setup

1. **Keep the portable game working.** Pin the [stock Godot 4.7.2 editor and templates](https://godotengine.org/download/archive/4.7.2-stable/). Start with the [GodotSteam GDExtension](https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/) and its matching redistributable libraries. Use one integration type. The extension uses normal Godot templates. Mixing a module build and the extension causes duplicate registrations.
2. **Prove the peer before touching the lobby.** Evaluate [GodotSteam 4.24](https://github.com/GodotSteam/GodotSteam/releases/tag/v4.24) or a reviewed newer build containing the [peer identity fix](https://steamcommunity.com/groups/godotsteam/announcements/detail/686395970023325928). Verify the actual archive, architecture, licences, checksums and exported class list for every target. Require both the Steam singleton and a working SteamNetworkingSockets-backed [MultiplayerPeer](https://docs.godotengine.org/en/stable/classes/class_multiplayerpeer.html). Verify the actual `SteamMultiplayerPeer` API against that build. Do not assume a lobby wrapper provides transport. If missing, evaluate a compatible maintained peer build in isolation before committing to it. Keep ENet available meanwhile.
3. **Prove packaging.** Stage the extension and native runtime only in the Steam export. Check the right Windows DLL, Linux shared objects and macOS libraries and signatures. No hard references to absent extension classes in the portable game. Test from exported applications, since the overlay can behave differently in the editor. Record a pass or blocker for each OS before distributing a build.
4. **Select the development identity.** For a direct development launch, put just `480` in a temporary `steam_appid.txt` beside the executable and use that directory as the working directory. Check the actual working directory for macOS bundle launches. Prepare a tested development launcher or explicit development initialization where needed. Keep this identity out of the signed production bundle and remove the file before any Steam depot upload. Never ask a tester to modify a signed app. See [Valve’s initialization rules](https://partner.steamgames.com/doc/sdk/api).
5. **Start Steam once.** Require a running, signed-in Steam client for online features. Initialize the Steam API once, verify the expected App ID and local identity, connect callbacks before creating or joining a lobby and ensure callbacks are pumped exactly once by the integration. Start [relay network preparation](https://partner.steamgames.com/doc/api/ISteamNetworkingUtils#InitRelayNetworkAccess) if supported. Keep callbacks active in menus, pause and the overlay. On failure, show a short reason and leave local and LAN usable.
6. **Test a small round trip.** On separate machines establish host peer 1 and one authenticated guest. Exchange a reliable ready message and an unreliable sequence in both directions. Check correct peer IDs, disconnect cleanup and rehosting. Then attach existing game RPCs via the [session changes](phase11-plan.md#2--steam-session-and-transport). Never send gameplay frames through lobby chat or lobby metadata.

## 2 · First evening with friends

**Before the call** · Pick one green build set by short commit. Send the corresponding package for each machine, with the same Steam test flavour. Use two different Steam accounts on separate computers, add each other as friends and start Steam. Begin with different home networks. Neither player needs Godot or the Steamworks SDK installed for an exported build.

1. Both players launch the supplied Fuse Cats build first. Check that the same build code appears in Network and that Steam is ready. With 480, accepting an invitation while closed can target the Spacewar application.
2. The host chooses **Versus → Cat Select → Network → Host on Steam**. Leave an open fighter slot. Select **Invite friend** and pick the online friend in Steam’s overlay.
3. The guest accepts while Fuse Cats is running, chooses a local input if needed and confirms the host name. Return to Cat Select with the guest’s card marked **You**. The host should see one new seat.
4. Play Classic on Sunset Relay, then a moving-platform arena. Pick up, throw and catch a weapon. Try a rematch, return to lobby, add a bot and play again. Reverse hosts.
5. The host leaves. Check that both players recover their local seats and can start a LAN or couch game. Save the build code, operating systems, observed delay and the step that failed if anything went wrong.

**First review target** · Join without exchanging an IP address or editing files. Capture both screens from invitation through the first shared round. Check controller focus after the overlay closes. A working lobby alone is insufficient to pass this review.

## 3 · What the game should do

- **Host.** Open a private invite-only lobby for up to four Steam accounts. Prepare a host peer, then publish the Fuse Cats identifier, compatible build ID, protocol, original host Steam ID, session ID, phase and available fighter slots. Enable invitations once both the lobby and peer are ready. Count local humans and bots against the four fighters. Two local humans plus one bot leave space for just one remote fighter.
- **Invite.** Use Steam’s `ActivateGameOverlayInviteDialog`. Provide a small in-game friend list using `InviteUserToLobby` if the overlay is unavailable. Handle an already-running invitation through `GameLobbyJoinRequested_t`. For an owned App ID also support Steam’s `+connect_lobby` cold-start path after initialization. Resolve both through one pending request. Never silently abandon an active match, Solo attempt or existing host session. See [Valve’s lobby flow](https://partner.steamgames.com/doc/features/multiplayer/matchmaking).
- **Join.** Confirm the inviter, join the Steam lobby asynchronously and validate its metadata before attaching the gameplay peer. Reject wrong game, changed host, wrong build, full or playing rooms and stale invitations. Lobby metadata is a compatibility hint. Verify the connection’s Steam identity against current membership and the expected host. Treat IDs as full-width values, never floating-point numbers. Use only admission-checked peers for gameplay.
- **Connect.** Use a host-and-guests topology over Steam P2P, for example a listen socket and a client dial to the original host on virtual port zero if the peer exposes that model. Keep Godot’s logical peer IDs separate. Exchange a versioned reliable hello with the expected session ID. The host makes the final seat decision atomically. Start input only after acceptance and the first authoritative snapshot. On rejection close the pending connection and leave the Steam lobby.
- **Leave.** Close new joins at match start, reopen after returning to lobby if seats are available. For the first test, disconnected guests become bots as on LAN. Later support a reserved-seat reconnect. Steam can [transfer lobby ownership automatically](https://partner.steamgames.com/doc/api/ISteamMatchmaking#GetLobbyOwner). End the game if the original host leaves. Clear invitations, timers, callbacks tied to the old session, buffered packets and roster reservations exactly once.

| Symptom | First check |
| --- | --- |
| Steam unavailable | Correct app flavour, client signed in, expected App ID and loaded libraries. Offer Retry or LAN. |
| Overlay does not open | Test exported build, Steam overlay setting and platform support. Offer the in-game invite action. |
| Invitation opens Spacewar | Launch both Fuse Cats copies manually, then re-invite. Test cold launch on the owned app. |
| Lobby joins but no cat appears | Compare commit, protocol, seat availability, host identity, peer handshake and first snapshot. |
| A friend joins twice or the last slot is contested | Deduplicate by session and Steam identity. Accept one seat and return a clear refusal to the other request. |
| Connection stalls | Show which stage timed out. Distinguish Steam initialization, lobby entry, relay readiness, peer connection and snapshot receipt. Restore local state on Cancel. |

## 4 · Move to Steam Playtest

Once the group wants repeat installs or automatic updates, use the game’s Steamworks partner account and parent app. Create a separate [Steam Playtest app](https://partner.steamgames.com/doc/features/playtest), configure the three OS launch entries, prepare depots and upload a reviewed build with [SteamPipe](https://partner.steamgames.com/doc/sdk/uploading). Complete Valve’s applicable review and set the playtest to Playable. For a small private test request Playtest keys for the group. Keep wider signups optional.

Use one shared tested build for the evening. Where useful, use [beta branches](https://partner.steamgames.com/doc/store/application/branches) to select a candidate and retain the prior build for rollback. Test a library install, an update, a closed-game invite and a stale client. Keep deployment under explicit approval. Development pushes should never silently update a friend’s game mid-session.
