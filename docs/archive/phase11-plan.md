# Phase 11 · Friend playtests and release

> Archived after integration. See the [current playtest list](../roadmap.md) for open work.

[Four-branch plan](roadmap.md#parallel-development) · [Steam setup and first test](../design/steam-playtest.md) · [Current LAN guide](../network.md) · [Test guide](../playtesting.md#automated-checks)

**Batch 2 in friend review.** The desktop workflow and optional Steam transport are on `main`. A friend test reported noticeable delay at 80–100 ms. The next review covers input latency, remote movement and all three Party Night games on separate connections. Keep local play, bots, the two labs and direct LAN usable without Steam.

The portable builds use Godot 4.7.2, protocol 28 and ENet. [GodotSteam checks](../design/steam-playtest.md#compatibility) run separately. Steam 480 builds add invitations and P2P transport. Two-account play remains the acceptance test.

## Review order

| Batch | Result | Evidence for approval |
| --- | --- | --- |
| 1 · Desktop builds | One commit produces Portable and Steam 480 archives for Windows, Linux and macOS. | Each OS launches both packages. Each release has six downloads and one checksum list. |
| 2 · First invitation | Two friends on separate connections play one full Classic match with the shared test ID. Keep ENet selectable. | Host and guest captures from invite to rematch, build IDs, route if reported, latency, errors and local fallback. This is the first remote friend review. |
| 3 · Couch plus online | Four cats across mixed computers, bots and local seats. Add reconnect and clearer diagnostics. | A two-seat couch plus two guests, one host plus three guests, a full-room refusal, an interrupted match and a recovered seat. Try Hot Potato once integrated. |
| 4 · Repeatable distribution | Move the accepted build to the game’s own Steam Playtest app when available. Resolve signing and clean-machine issues. | Private tester installs, updates, accepts an invite from cold start and rolls back to a prior reviewed build on each supported platform. |
| 5 · Release pass | Accessibility, reconnects, performance and onboarding across all four phases. | A new player’s first minute, one uninterrupted party session, a complete Solo run, a clean installation matrix and outstanding issues. |

Batches 1–3 can proceed before the other phases ship. Start the Steamworks application process separately if desired. A dedicated server, public matchmaking, host migration, rollback netcode and Steam Cloud are outside this first friend test.

## 1 · Automatic desktop builds

[Portable workflow run](https://github.com/Alecompa/2d-brawler/actions/runs/50812588376) · [Batch 1 build and extension checks](https://github.com/Alecompa/2d-brawler/actions/runs/50812919868)

The local suite passed all 50 checks, including graphics and UDP loopback. On Apple Silicon the extracted app launched with graphics and audio and closed normally with macOS Quit. Forcing a frame-count exit with `--quit-after` during music playback can leave an MP3 resource in the shutdown log. An outstanding playback reference also appeared on unchanged main. Check a normal exit during manual review.

### Choose a playtest build

1. For a published version, choose your platform and edition from [GitHub Releases](https://github.com/Alecompa/2d-brawler/releases). Compare the download against `SHA256SUMS.txt` and extract it once. For a development snapshot, sign in and download the corresponding `portable` or `steam480` artifact from a successful [Desktop builds run](https://github.com/Alecompa/2d-brawler/actions/workflows/desktop.yml) within seven days.
2. For a development snapshot, extract the outer ZIP. Compare the inner archive to `SHA256SUMS` with `shasum -a 256` on Mac, `sha256sum` on Linux or `Get-FileHash` in PowerShell. Extract the inner archive with its directory structure intact.
3. Launch the executable from the **Fuse Cats** folder. Check **Settings → Display → Debug text → Network stats** or `manifest.json` for the same build ID on every machine. Try Versus with a bot and [a LAN game](../network.md). The portable game has no Steam dependency.

| OS | Inner archive | Launch |
| --- | --- | --- |
| Windows x86-64 | ZIP | Open `FuseCats.exe` beside its PCK. |
| Linux x86-64 | tar.gz | Run `./FuseCats.x86_64` after extraction. |
| macOS universal | ZIP | Open `FuseCats.app`. Both binary slices are checked. The Mac runner tests its native slice. |

Mac builds use an ad hoc signature. Gatekeeper can block downloaded copies. Use the source checkout if necessary. Developer ID signing, notarization and clean-machine acceptance remain separate work. See [Godot’s macOS export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html).

### Build locally

Install the [official Godot 4.7.2 editor and matching templates](https://godotengine.org/download/archive/4.7.2-stable/). Point `GODOT` at the executable if needed. From the repository root, run `python3 tools/desktop/build.py` for the native target. A Mac with all templates can use `--target all` for cross-exports. Each native job unpacks and starts its own archive. Cross-exports still need their own native runs.

The [builder](../../tools/desktop/build.py) stages only tracked runtime inputs from this checkout and imports a fresh project. Stage new assets in Git before testing. Dirty builds carry a suffix and should stay local. The manifest records commit, ref, run, engine, protocol, platform, CPU and network features. Only share matching clean builds from `dist/`. The archives include controls and engine notices.

### Publish a release

- **New playtest** · Once the revision is approved, select [Desktop builds → Run workflow](https://github.com/Alecompa/2d-brawler/actions/workflows/desktop.yml) on `main` and enable **Publish a GitHub pre-release**. The workflow builds and verifies the entire set before creating `playtest-<12-character commit>` with all seven files. Use this once per commit.
- **Custom release or pre-release** · Publish it on GitHub against a revision containing the workflow. The [published event](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#release) starts a build at the tag. Downloads appear after CI finishes. Leave the six generated filenames and `SHA256SUMS.txt` free. This route needs editable release assets. Draft saves and ordinary branch pushes do not publish downloads to Releases.
- **Verify** · Wait for the publish job to compare each GitHub digest with its local file. Expect three Portable and three Steam archives plus `SHA256SUMS.txt`. Retry failed jobs in the same run for interrupted transfers. A conflicting asset fails verification and stays untouched. Never combine builds from different runs. CI does not upload to Steam or publish a store page.

### Automation and acceptance

- The [workflow](../../.github/workflows/desktop.yml) runs quick Linux tests for pull requests. Pushes to `main`, `codex/phase-*` and `codex/integration-*` run quick tests and the three native jobs. Documentation-only changes skip CI. New runs supersede older ones on the same ref.
- **Run workflow** with publication disabled tests a branch or tag. All three native runners export both editions and start them offline. The [release checker](../../tools/desktop/release.py) checks six unique platform and edition pairs, archive hashes, embedded manifests, commit, run, engine, protocol and pinned Steam dependency.
- CI checks the editor and templates against [pinned SHA-512 digests](../../tools/desktop/SHA512SUMS), including on cache hits. The native release test uses an isolated profile, verifies the title, wardrobe, music, ambience and shaders, then starts a match against a bot. Require the exact build ID and asset count in the success marker.
- For manual review check actual display, audio, physical controllers, LAN and Mac downloaded-app launch. Run `./tests/run.sh all` before merging. See [the playtest checklist](../playtesting.md) for graphics and network coverage.

**After integration** · Push separate candidate changes on two branches and verify both editions on each OS at each revision. Rerunning one branch must leave the other intact. Start one portable build without Steam, play locally, connect over LAN, enter both labs and return to the title. Reproduce the same build locally from its manifest. Keep a reviewed rollback set outside the seven-day retention window.

## 2 · Steam session and transport

The [Steam adapter](../../code/network/steam_session.gd) owns private lobbies, invitations, identity checks and callback processing. [Network](../../code/network/network.gd) attaches either an ENet peer or a Steam peer to the same simulation. [Steam menus](../../code/ui/steam_menu.gd) handle invitations and the friend list. The [build tool](../../tools/desktop/build.py) stages the extension only with `--steam`.

**Cat Select** · Check Back and Exit after the last seat leaves or a pad disconnects. An unseated controller can confirm a focused action without joining. A seated player can still edit their cat while another input navigates.

**Batch 2 connection polish** · Protocol 28 adds per-seat connection metrics. Check Select / Tab on a guest and host and verify [network diagnostics](../network.md#network-diagnostics) with simulated loss. Keep all players on the same revision. The earlier protocol 27 builds are superseded.

Signed-in App ID 480 host checks passed in Classic, Hot Potato, Loser’s Pick and Teams, including bot matches, lobby reopening and teardown. The [loopback checks](../playtesting.md#automated-checks) exercise the handshake with simulated identities. Real guest acceptance, internet routing, cross-platform matches and rematches still need a friend retest.

The host trims repeated input after stalls. Guests replay movement and smooth small corrections. [Presentation](../../code/network/presentation.gd) limits how far the renderer can project remote actors between snapshots. This keeps collision, scores and Party Night decisions on the host. Protocol 28 and the RPCs are unchanged.

Reservation and reconnect remain in Batch 3.

Follow the [Steam setup and invite flow](../design/steam-playtest.md). Keep the original host authoritative at 120 Hz, with 60 Hz compressed snapshots, guest input history, local prediction and remote interpolation. Steam supplies account identity, invitations and a packet route. The host still runs the match.

| Current location | Proposed change | Preserve |
| --- | --- | --- |
| [network.gd](../../code/network/network.gd) · `open_session` | Separate ENet address and port handling from common session startup. A Steam adapter supplies a compatible Godot peer after a lobby is ready. Track transport separately from host or client role. | Existing Host, Join, keyboard shortcuts and IPv4 validation on LAN. |
| `connected`, `links`, `game.devices` | Keep new Steam connections pending until lobby membership, original host, identity, build, protocol and seat availability agree. Map authenticated Steam IDs to connection peer IDs and seats. Reserve peer 1 for the host. | One guest fighter per remote machine, multiple local host seats, four cats total. Never put a 64-bit Steam ID directly into the negative device encoding. |
| `command`, `publish`, `snapshot` | Exercise unreliable input and snapshots plus reliable profile and lobby messages through the new peer. Test packet size, channel behaviour, refusal delivery and callback order. | The same simulation, clocks, input validation, compression and prediction on both transports. |
| [snapshot.gd](../../code/network/snapshot.gd) | Use the actual wire version in metadata and a connection compatibility check. Keep build identity distinct from wire layout. | Phase 8 owns Party Night fields. Changing transport alone need not reorder snapshots. Coordinate any incompatible RPC or schema change before assigning a version. |
| `begin_tick`, `disconnected`, `leave` | Distinguish connecting, joining, playing, recovering and leaving. Bound pending joins, cancel stale callbacks, close both peer and lobby, and restore local state once. | Existing timeout and bot fallback as the starting point. Host exit ends the session even if Steam elects another lobby owner. |
| [Network menu](../../code/ui/menu.gd) and [diagnostics](../../code/ui/diagnostics.gd) | Add Steam Host, Invite, accept or decline, status and recovery actions. Show transport, build, protocol, round trip, gaps, input backlog and correction. Show direct or relay only if reported. | A compact LAN path and clear controller, pointer and keyboard focus. Keep private identifiers out of normal screenshots. |

## 3 · Recovery and release

- **Rejoin trial.** First ship a clean return to the lobby on disconnect. Then test a 20-second reservation for the same verified Steam account. Let a bot control the seat while absent. Restore from a fresh authoritative snapshot at a safe tick, discard queued input and prevent duplicate profile credit. Preserve a knockout. Never revive a player on reconnect. Reject other new arrivals during play. If the lobby is locked, define a host-approved rejoin path before claiming mid-round recovery.
- **Fault checks.** Start with the existing two- and four-process ENet tests. Add a fake lobby and peer for offline callback order, missing libraries, double invites and cancellations. Use separate Steam accounts and real networks for the final test. Compare clean play with 50 ms delay on each side and 2–5% simulated packet loss. Include shots, catches, lifts, Claw Lab, rematches and a return to LAN. The current delay controls cover gameplay packets only.
- **Accessibility.** Try a disconnected controller, remapped actions, menu focus recovery after the overlay, mute, reduced shake and effects, redundant seat symbols, colour-independent warnings and CRT on and off. Keep carrier, gate, boss and reconnect cues legible together with a 320 × 180 HUD.
- **Release.** Check first install, update, rollback, profile preservation and offline fallback on each supported OS. Compare frame times with the last approved build using the same maps and settings. Update the network guide, README and rulebook only for verified player-facing behaviour. Record remaining untested OS and network combinations explicitly.
