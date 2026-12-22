# Fuse Cats roadmap

> Archived after integration. See the [current playtest list](../roadmap.md) for open work.

[Play](../../README.md) · [Rulebook](../manual/Fuse-Cats.pdf) · [Field guide](../field-guide.md) · [Playtests](../playtesting.md) · [Ideas](ideas.md)

## Current release

**Phases 1–7 are complete.** The game supports up to four local or LAN seats, including bots. Each round gives every cat one life. Every competitive map, weapon and movement option is available immediately. Progression unlocks cosmetics.

| Phase | Shipped |
| --- | --- |
| 1–3 · Arena combat | Fast movement, weapon swaps and throws, party rules, ghosts, three bot difficulties, ordered arena rotations and training labs. |
| 4 · Sound and character | Seven chiptunes, a victory theme, eight cat voices, reactive animation, controller feedback, remapping and round replays. |
| 5 · Weapon playground | [18 weapons](../field-guide.md#expanded-arsenal), Original and Expanded sets, perfect catches, stomps, playing dead and lift crushes. The boomerang and teleport ball share a charge mechanic. |
| 6 · Wardrobe | [Eight outfits](../field-guide.md#collection), five mixable visual layers, voices and celebrations, four local profiles and Guest. |
| 7 · World expansion | [21 arenas](../playtesting.md#map-lab), including four variants and Lucky Freight. Contested crowns and throwable prize boxes keep special gear scarce. |

**[Claw Lab](../playtesting.md#claw-lab)** is available in Solo and Versus. Its 22 targets, three weapon racks, lifts and underground firing lane support up to four seats including bots and [LAN guests on protocol 28](../network.md). The [release checks](../playtesting.md#combined-checks) cover bots, local controls, weapon interactions, snapshots, replay, graphics and loopback multiplayer.

**[Party Night](../field-guide.md#party-night)** is playable from source. Choose Hot Potato, Loser’s Pick or Teams and save up to three host setups. Use the same revision on every LAN machine. Earlier builds lack the new modes. Solo includes both labs, [Arcade](../field-guide.md#arcade) and [Challenges](../field-guide.md#solo-challenges). The first level of every stage is open. Gold unlocks the next level of that stage.

## Milestones

| Phase | Status | First playable result |
| --- | --- | --- |
| [8 · Party nights](phase8-plan.md) | Complete in source | Hot Potato, Loser’s Pick, Sun vs Moon teams and saved host setups. [Playtest all four](../playtesting.md#party-night). |
| [9 · Solo challenges](phase9-plan.md) | Complete in source | Eight stages, 24 levels, instant retries, medal grid, splits, personal ghosts and per-level top fives. [Playtest TODO](#phase-9-playtest-todo). |
| [10 · Arcade](phase10-plan.md) | Complete in source | [The Last Delivery](../field-guide.md#arcade) has eight stops, branching routes, two bosses, local records and an unlockable Night Shift. |
| [11 · Friend playtests and release](phase11-plan.md) | Batch 2 in friend review | Six downloads per release, Steam invites, Party Night sessions and guest movement smoothing. Follow with reconnects, Steam Playtest distribution, accessibility and clean installs. |

Keep the 320 × 180 art grid, shared screen and equal competitive hitboxes. Each new mechanic needs a readable warning, a counter and a solo drill. Update this page at the end of each reviewed batch.

## Phase 9 playtest TODO

Phase 9 is closed for development. Keep feedback here for a future tuning pass. Use the [playtest steps](../playtesting.md#solo-challenges) and [scripted benchmarks](phase9-plan.md#level-3-benchmarks).

- [ ] Have a new player try each first level without hints. Record the first clear, first medal, points of confusion and voluntary retries.
- [ ] Have experienced players earn each unlock without a seeded save. Log attempts to gold on Levels 1 and 2, best Level 3 results and any jump, shield or firing window that feels unfair. Start with Return to Sender and Nine Seconds. Compare play with the ghost on and off.
- [ ] Try a physical pad, remapped controls and a disconnect during play. Check Restart and the results tabs, then restore two humans and two bots on the couch.
- [ ] Check the three-row medal grid and checkpoint cues on a TV with CRT on and off. Compare muted play with real speakers. Listen for shield, fuse and unlock cues against the music.

## Parallel development

Use one chat and linked worktree per phase. Keep the primary checkout on `main` for shared changes.

| Phase and plan | Local branch | First independent review |
| --- | --- | --- |
| [8 · Party Night](phase8-plan.md) | `codex/phase-8-party-nights` | Hot Potato with two and four seats, timed handoffs, bots and ENet LAN |
| [9 · Solo challenges](phase9-plan.md) | `codex/phase-9-solo-challenges` | Complete in source · [24 levels](../field-guide.md#solo-challenges) |
| [10 · Arcade](phase10-plan.md) | `codex/phase-10-arcade` | Switchyard, a choice of two routes and a rival duel on Midnight Express |
| [11 · Friend playtests and release](phase11-plan.md) | `codex/phase-11-online-builds` | [Batch 2 in review](../design/steam-playtest.md#2--first-evening-with-friends) · Retest Classic and Party Night with friends at 80–100 ms |

### What to bring forward

1. **Start from the shared baseline.** All four branches include the desktop workflow, protocol 28 and optional Steam transport. Fast-forward clean branches from `main` when possible. If a branch has independent commits or local edits, coordinate integration with its owner.
2. **Check invitations and latency.** Follow the [Steam friend checklist](../design/steam-playtest.md). Compare Classic and all three Party Night modes on the same build. Both Solo modes remain playable offline.
3. **Choose a candidate for each evening.** For one feature, share that branch’s reviewed build set. To combine several unfinished features, use a temporary integration branch from current `main` and merge only the agreed commits there. Build and test that exact revision. Record the included commits. Keep temporary integration changes out of the four development branches. Give every friend the same commit and flavour for their OS.
4. **Promote stable work independently.** Bring each reviewed merge into the remaining worktrees before their next integration test. Start the Steam Playtest account and app setup when useful. Final release checks follow the combined build.

### Shared files

| Area | Who changes what |
| --- | --- |
| Home, lobby and menus | Phase 8 owns Party Night and its preview. Phase 9 replaces only Challenges. Phase 10 replaces only Arcade. Phase 11 owns Network menus and diagnostics. Keep changes in `home.gd`, `home_art.gd` and `menu.gd` to small route-specific edits. |
| Simulation and presentation | Use separate `party_night/`, `challenges/` and `arcade/` folders where relevant. Keep `arena.gd` and `match.gd` focused on dispatch. Modes own their finish conditions. Keep Versus defaults and competitive map IDs stable. |
| Solo | Both modes use the current seat borrowing and restoration path. Keep challenge records and Arcade saves separate. Phase 9 coordinates changes to shared Solo navigation and profiles. A common helper lands once on the shared base after review. Neither mode imports the other’s unfinished code. |
| Networking | Phase 8 owns Party Night state, replay fields and their snapshot round trip. Phase 11 owns peer creation, Steam identity, invitations, connection lifecycle and build checks. Agree on any incompatible RPC or schema change together. Use a single version assignment per agreed change and test mismatched clients. Never independently claim the same next protocol number. |
| Builds, tests and docs | Phase 11 owns export presets, native dependencies and CI. Each branch adds distinct suites and selectors in `tests/plan.py`, updates its own plan and keeps temporary review media inside its own ignored `dist/`. Update the shared release tables and player guides at integration. |

### Review and integration

- **Each batch** · Use the normal menu entry, provide a playable candidate, captures and new audio where relevant, list tests and outstanding decisions, then wait for feedback before expanding. Record the approved changes in the phase plan.
- **Each worktree** · Import once. Run `./tests/run.sh` during edits, then `./tests/run.sh affected --list` and `./tests/run.sh affected`. Use isolated test homes. On one computer serialize graphics runs and network suites using UDP 28741. Separate folders do not isolate Godot’s normal user profile. Use disposable profiles for manual save tests.
- **Before merge** · Run `./tests/run.sh all` on the combined candidate. Use `soak` for major or balance changes. Review shared menu focus, snapshot versions, test selection and export contents. A green build does not verify physical pads or Steam invitations.
- **Combined session** · Seat two humans and two bots, play Hot Potato, retry a challenge, exit Arcade mid-run, visit both labs and launch Classic. Check seats, profiles, loadouts, replays, rotation and scoring. From a fresh install test LAN, a Steam invite across two networks, a rematch, a guest reconnect and offline fallback.

## Next playtests

- [ ] Collect [Arcade player feedback](../playtesting.md#open-player-feedback) and compare the Challenges and Arcade record screens for profile identity, units and navigation.
- [ ] Run [Party Night](../playtesting.md#party-night) with two physical pads and on separate LAN computers. Include all three modes in the four-player Steam test after Phase 11 verifies Classic invitations.
- [ ] Compare how often players run out of ammo on the three larger maps and the smaller arenas. Track whether a player can hold a crown spawn for the entire round.
- [ ] Check the mix on real speakers and try opt-in rumble on a knockout, catch and bat hit.
- [ ] Test shoulder navigation with two physical pads and check that all seated players can tell who is editing a card.
- [ ] Compare guest movement on lifts, hit feedback and end scores across separate computers with variable latency.
- [ ] In Lucky Freight, compare how often the first player to open a box also wins the round. Check whether opponents can contest the drop before backup weapons arrive.
