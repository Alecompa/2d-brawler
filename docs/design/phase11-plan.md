# Phase 11 · Friend playtests and release

[Four-branch plan](../roadmap.md#parallel-development) · [Steam setup and first test](steam-playtest.md) · [Current LAN guide](../network.md) · [Test guide](../playtesting.md#automated-checks)

**Proposal for review.** Bring desktop builds and Steam invitations forward while the other phases are in development. First goal — a friend on another home network opens the same build, accepts an invitation, sees their own cat, plays Classic and rematches without typing an IP address. Keep local play, bots, the two labs and direct LAN usable without Steam.

The current tree uses Godot 4.7.2, protocol 27 and ENet. There are no export presets, GitHub Actions workflows or Steam libraries in the planning commit. All menus, packages and jobs described below are proposed.

## Review order

| Batch | Result | Evidence for approval |
| --- | --- | --- |
| 1 · Desktop builds | One commit produces three standalone packages. In parallel, verify that a candidate GodotSteam package exposes the required peer and lobby APIs in exported builds. | Download links for one build set, one clean launch per OS, dependency and architecture check. Split the portable build change into its own review so all branches can use it early. |
| 2 · First invitation | Two friends on separate connections play one full Classic match with the shared test ID. Keep ENet selectable. | Host and guest captures from invite to rematch, build IDs, route if reported, latency, errors and local fallback. This is the first remote friend review. |
| 3 · Couch plus online | Four cats across mixed computers, bots and local seats. Add reconnect and clearer diagnostics. | A two-seat couch plus two guests, one host plus three guests, a full-room refusal, an interrupted match and a recovered seat. Try Hot Potato once integrated. |
| 4 · Repeatable distribution | Move the accepted build to the game’s own Steam Playtest app when available. Resolve signing and clean-machine issues. | Private tester installs, updates, accepts an invite from cold start and rolls back to a prior reviewed build on each supported platform. |
| 5 · Release pass | Accessibility, reconnects, performance and onboarding across all four phases. | A new player’s first minute, one uninterrupted party session, a complete Solo run, a clean installation matrix and outstanding issues. |

Batches 1–3 can proceed before the other phases ship. Start the Steamworks application process separately if desired. A dedicated server, public matchmaking, host migration, rollback netcode and Steam Cloud are outside this first friend test.

## 1 · Automatic desktop builds

### Build once per candidate, from one commit

1. **Local export contract.** Add tracked `export_presets.cfg` and a small cross-platform entry point in `tools/` that CI also calls. Pin the [Godot 4.7.2 editor and matching official export templates](https://godotengine.org/download/archive/4.7.2-stable/) with verified checksums. Import a fresh checkout headlessly, then run [Godot’s release export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html) for the named preset. Fail on missing outputs, script or resource errors. Keep generated imports, credentials and builds out of Git.
2. **Portable build first.** A clean checkout must work without the Steam extension. Package only runtime resources, required notices and a short controls sheet. Exclude tests, private files, review tools, source manuals and previous exports. Check dynamically loaded music, ambience, shaders and outfits in the exported game. Keep Windows data files together, preserve Linux executable bits and preserve macOS app structure.
3. **One build identity.** Generate a common ID from the source commit and build flavour, visible in Diagnostics and in a manifest beside each package. Record the full commit, ref, build run, engine, wire version, enabled online features, dependency versions, platform and CPU. Use the same compatibility ID across operating systems. Put archive checksums outside the archives.
4. **Steam builds later.** Add a separate internal Steam test flavour only after the [peer check](steam-playtest.md#1--developer-setup). Stage the pinned native libraries before import in a clean workspace. Key caches by OS, architecture, engine, flavour and dependency digest. A missing Steam dependency must fail a Steam build. Keep the portable artefact available separately.

| Proposed preset | Runner and package | Verify on a clean machine |
| --- | --- | --- |
| Windows Desktop | Windows x86-64, ZIP | Launch the EXE with bundled game data, controller, audio and matching 64-bit libraries. |
| Linux | Linux x86-64, tar.gz | Preserve executable permissions, test native libraries, display, input and audio on a supported distribution. |
| macOS | macOS, zipped .app | Inspect the binary and every native dependency. Target universal Intel and Apple Silicon only if both slices work. Otherwise label tested architectures explicitly. Verify signatures and launch after download. |

For a shared Mac build, plan Developer ID signing and notarization on a trusted macOS runner. A locally runnable unsigned export may be blocked after download. Document which packages are local smoke tests and which can be handed to friends. See [Godot’s macOS export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html).

### GitHub Actions proposal

- **On changes.** Run quick checks on code pushes and pull requests. Run a [three-OS build matrix](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/run-job-variations) on game or build changes pushed to `main`, the four phase branches and any designated integration branch. Skip packaging on docs-only changes. Cancel superseded work only on the same ref and flavour. Never cancel another branch’s candidate.
- **On demand.** Offer [manual dispatch](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_dispatch) for an exact reviewed revision and flavour. Land the workflow on the default branch and bring that commit into all four worktrees. A workflow living only on Phase 11 cannot automatically build every other branch.
- **Verify.** Each native job must launch the packaged executable in a smoke test with isolated user data. Check title, loaded arena and clean exit. Keep real display, audio, physical controllers, overlay and cross-machine play as separate checks. Run the existing full suite before merging and the endurance sweep for significant gameplay or balance changes. A successful export alone cannot approve a friend test.
- **Collect.** Name outputs `Fuse-Cats-<ref>-<short-commit>-<flavour>-<os>-<cpu>` with slashes in refs normalised. [Upload workflow artefacts](https://docs.github.com/en/actions/how-tos/writing-workflows/choosing-what-your-workflow-does/storing-and-sharing-data-from-a-workflow) and a summary with all three results. Try seven-day retention for branch builds. Keep approved build sets and the last working rollback longer. An incomplete matrix must be labelled incomplete.
- **Share deliberately.** A coordinator selects one green build set for the evening. Players on different OSes use the matching packages from that same set. [Actions downloads require GitHub sign-in and repository read access](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/download-workflow-artifacts). For friends without access, use an approved private download or Steam Playtest. Keep code signing, Steam uploads and release promotion separate from branch builds, with protected credentials and explicit approval. Never distribute SDK source, signing material or account tokens.

**Acceptance** · Push separate candidate changes on two branches. Check that the six packages keep distinct IDs and that rerunning one branch leaves the other intact. Start one portable build without Steam, play locally, connect over LAN, enter both labs and return to the title. Reproduce the same build locally from its manifest.

## 2 · Steam session and transport

Follow the [Steam setup and invite flow](steam-playtest.md). Keep the original host authoritative at 120 Hz, with 60 Hz compressed snapshots, guest input history, local prediction and remote interpolation. Steam supplies account identity, invitations and a packet route. The host still runs the match.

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
