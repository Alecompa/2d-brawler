# Fuse Cats roadmap

[Play](../README.md) · [Rulebook](manual/Fuse-Cats.pdf) · [Field guide](field-guide.md) · [Playtests](playtesting.md) · [Ideas](design/ideas.md)

## Current release

**Phases 1–7 are complete.** The game supports up to four local or LAN seats, including bots. Each round gives every cat one life. Every competitive map, weapon and movement option is available immediately. Progression unlocks cosmetics.

| Phase | Shipped |
| --- | --- |
| 1–3 · Arena combat | Fast movement, weapon swaps and throws, party rules, ghosts, three bot difficulties, ordered arena rotations and training labs. |
| 4 · Sound and character | Seven chiptunes, a victory theme, eight cat voices, reactive animation, controller feedback, remapping and round replays. |
| 5 · Weapon playground | [18 weapons](field-guide.md#expanded-arsenal), Original and Expanded sets, perfect catches, stomps, playing dead and lift crushes. The boomerang and teleport ball share a charge mechanic. |
| 6 · Wardrobe | [Eight outfits](field-guide.md#collection), five mixable visual layers, voices and celebrations, four local profiles and Guest. |
| 7 · World expansion | [21 arenas](playtesting.md#map-lab), including four variants and Lucky Freight. Contested crowns and throwable prize boxes keep special gear scarce. |

**[Claw Lab](playtesting.md#claw-lab)** is available in Solo and Versus. Its 22 targets, three weapon racks, lifts and underground firing lane support up to four seats including bots and [LAN guests on protocol 27](network.md). The [release checks](playtesting.md#combined-checks) cover bots, local controls, weapon interactions, snapshots, replay, graphics and loopback multiplayer.

The home screen opens Versus, Party Night and Solo. Versus and both labs are playable. Party Night, Challenges and Arcade currently preview the planned modes.

## Milestones

| Phase | Status | First playable result |
| --- | --- | --- |
| [8 · Party nights](design/phase8-plan.md) | Planning | A Hot Potato round with one clear carrier, a visible fuse, bots and multiplayer. Follow with modifier choices, teams and saved party presets. |
| [9 · Solo challenges](design/phase9-plan.md) | Planning | Sunset Sprint with instant retries and medals, followed by a personal-best ghost. Test eight rooms across five batches before scaling up. |
| 10 · Arcade | Proposed | A seeded run with a rival encounter, a mini-boss and a rooftop finale. Aim for 20–30 minutes. |
| 11 · Release | Proposed | Reconnects, online play, accessibility checks and clean-install tests on macOS, Windows and Linux. |

Keep the 320 × 180 art grid, shared screen and equal competitive hitboxes. Each new mechanic needs a readable warning, a counter and a solo drill. Update this page at the end of each reviewed batch.

## Parallel development

Use two chats in separate Git worktrees based on the same planning commit. Keep the primary checkout on `main` for integration. The phases can ship in either order. The first playtest in each branch must work without the other branch.

| Chat | Branch | Owns | First review |
| --- | --- | --- | --- |
| [Phase 8 · Party nights](design/phase8-plan.md) | `codex/phase-8-party-nights` | Party Night menus, competitive rules, bot chase behaviour, host authority, snapshots and round replays | Hot Potato with two and four seats, a last-second pass, sound cues and LAN verification |
| [Phase 9 · Solo challenges](design/phase9-plan.md) | `codex/phase-9-solo-challenges` | Solo → Challenges, room assets, objectives, retry flow, local records and personal ghosts | Sunset Sprint, one clear and one recovery, instant retry and restored couch seats |

### Shared files

- Keep mode logic in dedicated `party_night/` and `challenges/` folders under the relevant gameplay, UI and rendering directories. Keep `party.gd` compatible with existing Versus rules. Solo uses its own local session and never sets a Party Night variant.
- In `home.gd` and `home_art.gd`, edit only the relevant menu path. Phase 8 handles Party Night and its lobby preview. Phase 9 handles Challenges and the Solo return path. Preserve the Arcade preview, both labs and the default Versus flow.
- Keep edits in `arena.gd` and `match.gd` small. Dispatch to the active mode, keep the ordinary tick path intact and give each mode its own finish condition. If both branches need the same helper, land it once on the shared base and bring it into both worktrees. Neither branch should import the other’s unmerged modules.
- Use distinct test files and selection rules in `tests/plan.py`. Each chat updates its own plan and keeps temporary GIFs, audio and builds in its own ignored `dist/`. Use separate test profiles. Run graphics checks one at a time and reserve UDP 28741 for one network suite at a time.

### Review and integration

1. Review one batch at a time in each chat. Bring a playable menu path, captures, any new audio and test results. Record what was accepted and what needs revision in that phase’s plan.
2. Run `./tests/run.sh` during edits and `./tests/run.sh affected --list` followed by `./tests/run.sh affected` before review. Include focused room or mode tests. Run `./tests/run.sh all` before a merge. Use `soak` for balance and major releases.
3. Merge the first approved branch, then bring the updated `main` into the remaining worktree. Check both menu paths, test registrations and shared tick hooks together. Repeat the full suite on the combined build. Update the roadmap and player documentation for what actually shipped.
4. On the combined build, seat two humans and two bots. Play Hot Potato, retry a Solo challenge, visit both labs, then launch Classic. Check seats, profiles, rotation, loadouts, replays and scoring. Verify a fresh LAN session still starts.

### Starter messages for the two chats

**Party Night**

> Work in `codex/phase-8-party-nights`. Read AGENTS.md, the parallel development section of docs/roadmap.md and docs/design/phase8-plan.md. Implement only Batch 1, Hot Potato. Keep Solo untouched. Test bots, local play and LAN. Bring a playable build, GIFs, audio cues and results for review before Batch 2 or merging.

**Solo challenges**

> Work in `codex/phase-9-solo-challenges`. Read AGENTS.md, the parallel development section of docs/roadmap.md and docs/design/phase9-plan.md. Implement only Batch 1, Sunset Sprint. Keep Party Night and networking untouched. Test retries, timing, controls and restored seats. Bring a playable build, GIFs, audio cues and results for review before Batch 2 or merging.

## Next playtests

- [ ] Compare how often players run out of ammo on the three larger maps and the smaller arenas. Track whether a player can hold a crown spawn for the entire round.
- [ ] Check the mix on real speakers and try opt-in rumble on a knockout, catch and bat hit.
- [ ] Test shoulder navigation with two physical pads and check that all seated players can tell who is editing a card.
- [ ] Compare guest movement on lifts, hit feedback and end scores across separate computers with variable latency.
- [ ] In Lucky Freight, compare how often the first player to open a box also wins the round. Check whether opponents can contest the drop before backup weapons arrive.
