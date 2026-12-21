# Phase 8 · Party nights

[Roadmap and parallel work](../roadmap.md#parallel-development) · [Solo challenges](phase9-plan.md) · [Playtests](../playtesting.md) · [More ideas](ideas.md)

The [Claw Lab update](../playtesting.md#claw-lab) shipped before Phase 8. Batch 1 is playable on the Phase 8 worktree. Review Hot Potato before starting Batch 2 or merging.

**Proposal for review.** Start with one mode that friends can explain in a sentence. Make the second game easy to set up without making the first game harder to start. Keep Classic and existing lobby defaults intact. All timings below are starting values for playtests.

## Review order

Work on Party Night independently of [Solo](phase9-plan.md). Start each batch after reviewing the preceding playable build. Record decisions and revised tuning here.

| Batch | Playable result | Main review question |
| --- | --- | --- |
| 1 · Hot Potato | One chase through Party Night → Hot Potato → Cat Select, with bots, local controls and host-authoritative LAN play | Can every player identify the carrier and explain the last pass? |
| 2 · Loser’s pick | Three cards between eligible Classic rounds | Does the choice earn its time between rounds? |
| 3 · Teams | Four seats, two sides, team scoring and a paired podium | Can players recognise teammates and understand a draw? |
| 4 · Presets | Save and restore a host setup, then regression-test all four batches | Can another group start a favourite setup without inheriting someone’s identity? |

Keep new rules and presentation in Party Night modules. Limit shared edits to the entry points in the [parallel development plan](../roadmap.md#parallel-development). Party Night owns the gameplay fields in snapshots and replays. Coordinate incompatible protocol changes with [Phase 11](phase11-plan.md), which owns Steam and LAN transport. Start with ENet and repeat the chase through Steam when the adapter lands.

## 1 · Hot Potato

**Tag another cat before the fuse runs out. Last cat standing wins.**

Try two players on Sunset Relay, then four on Split Summit. A cat with a glowing bomb above its head chases the others. A well-timed dash can pass the bomb just before it bursts. A wall jump or a drop through a ledge can save the runner.

- **Start.** Rotate the opening carrier through occupied seats across rounds. Show the carrier during Ready. Start a seven-second fuse on Go. Allow two to four cats including bots.
- **Tag.** Use swept body contact so a dash can connect between ticks. Resolve the earliest contact first, then seat order for exact ties. Transfer at most once per tick. The fuse keeps burning. Prevent an immediate return for 0.4 seconds and until the pair separates.
- **Burst.** At zero, eliminate the carrier alone. If several cats survive, give the next live seat a fresh fuse. Resolve arena deaths first, expiry second, tags last. A carrier lost to a hazard or disconnect passes the role to the next survivor with a fresh fuse. One survivor wins, none means a draw. Reuse round scoring and rematch rules.
- **First trial.** Keep movement, platforms and map hazards. Suspend weapon spawns, kits, combat tricks, ghost nudges, glitches and overcharge for this mode. Restore the host’s previous choices on exit. Start with compact layouts and check how often the carrier can close the gap on larger maps.
- **Readability.** Draw a distinct bomb silhouette, a shrinking fuse and a pass spark on the 320 × 180 grid. Keep the marker visible near screen edges. Pair the handoff with a short chirp and accelerate ticks in the final two seconds. Test muted, with CRT and with four matching outfits.
- **Bots.** Carriers intercept a reachable runner. Runners seek another route and keep a safe landing in reach. Chill gives the runner more time. Fierce can cut off a route or save a dash for the final second. Use the same movement inputs and cooldowns as human seats.

The host owns the carrier, remaining ticks, return lock and elimination order. Record those in snapshots and replays. Deduplicate pass and burst cues after corrections. Tune fuse length and return delay in simulation ticks at 120 Hz, starting at 840 and 48.

**First review** · Share a short two-player chase, a four-cat last-second pass, the isolated handoff and countdown sounds, and a playable build through the regular lobby. Ask players to point out the carrier with audio muted and explain their last elimination. Track passes per fuse, opening-carrier losses, missed contacts and rounds with no pass. Compare five, seven and nine seconds before adding rules.

### Batch 1 work log

- Started from the shared `aebcb1f` baseline. Use the existing host tick, seat order and match scoring. Run the chase without changing the saved Versus rules.
- **Phase 11 handoff** · Preserve all 37 protocol 28 slots and all RPCs. Only Hot Potato adds a tagged trailing sample. The existing length guard rejects this mode on older clients. Keep the Steam adapter, version assignment, build metadata and CI on the shared baseline. Confirm the extension with Phase 11 before integration.

### Play the candidate

For each iteration, double-click [Play Hot Potato.command](../../Play%20Hot%20Potato.command) on macOS. It opens the current source in Hot Potato Cat Select with the first connected pad or WASD seated. Press **Start / Space** to play. Quit and reopen the same shortcut after edits. It uses a separate local profile in `dist/party-profile/`. Reserve exports for explicit build requests.

Choose **Party Night → Hot Potato**. Press **Space / Start** with one human for an instant bot duel. Add a second keyboard with **2**, join with a pad, or choose **Bots** for up to four seats. **Network → Host LAN / Join LAN** uses ENet on UDP 28741. Use this same candidate on every machine. The host can set the target, victory rule, arena toys and ghosts.

- With no arena picks, two cats open on Sunset Relay and three or four open on Split Summit. The other arenas then shuffle. Choose a single arena to practise on repeat. Leaving the cards restores the previous Versus rotation.
- Follow the glowing bomb and **TAG** card. Touch a cat to hand it off. The sender and receiver appear next to the timer. The fuse turns pink at two seconds and the tick doubles again at one. Once a pair tags, it needs 48 ticks of cooldown and separation before another pass between them.
- Movement and environmental hazards stay live. The chase suppresses gear, combat tricks, glitches, charge and ghost nudges without overwriting the Versus setup. An ENet departure eliminates that seat on the next play tick and a bot takes over next round. A local pad unplug still pauses for reconnection.
- Review the last tag with sound off, then with CRT on. Can each player identify the carrier during Ready and explain who went out? Try a dash across the carrier, an immediate return, then a drop through a ledge. Watch whether rapid passes in a three-cat pileup are clear.

### Bot comparison

Each trial used the same nine seeds per arena and seat count, three per bot level. The four arenas were Sunset Relay, Split Summit, Sky Market and Neon Canyon. Each length covered 36 duels and 36 four-seat rounds. A loss means the opening carrier did not win the round. The opening seat was fixed for this comparison. Normal play rotates it.

| Fuse | Passes / fuses | Mean passes per fuse | Opener losses, 2 cats | Opener losses, 4 cats | No-pass rounds |
| --- | --- | --- | --- | --- | --- |
| 5 s | 392 / 144 | 2.72 | 20 / 36 | 25 / 36 | 9 / 72 |
| 7 s | 586 / 144 | 4.07 | 8 / 36 | 24 / 36 | 1 / 72 |
| 9 s | 727 / 144 | 5.05 | 15 / 36 | 29 / 36 | 1 / 72 |

Keep **seven seconds** for review. Five produced more chases without a pass. Nine added up to six seconds to a four-seat round with the same no-pass count as seven. The low two-seat opener loss rate at seven seconds deserves human testing. Across all 216 rounds the overlap check found zero eligible end-of-tick body overlaps without a pass. A separate crossing test covers contacts between ticks. Human reports of missed tags remain open.

Initially 16 of 18 seven-second duels on the larger arenas had no tag. After bots committed to an intermediate platform through landing, only one of those 18 had no tag. The review folder contains the full trial table and real game captures driven by seeded inputs. On Split Summit B4 passes to B3 at tick 805 of 840.

### Integration notes

The optional final slot is `["hot-potato/1", sample]`. In Cat Select the sample is empty. In play it carries the carrier, remaining ticks, pair locks, elimination order, pass count, last sender and receiver, contact point and time, burst count and last victim. Replays use the same sample. Each machine derives the chirp, pop and tick sequence from state. Movement prediction cannot decide a tag. Missing effects packets do not freeze the fuse. The Steam invitation test and any shared schema decision remain with Phase 11.

### Candidate checks

- `./tests/run.sh affected --list` selected all 54 suites. All passed, including all three bot levels on all 21 competitive arenas, keyboard and pointer entry, simulated stick, D-pad and shoulder navigation, scoring, successive rematches, replay and muted matching outfits with CRT.
- Separate ENet processes on loopback with 50 ms delay and 10% loss passed with two and four seats. The four-seat rematch also exercised a departing carrier, a new full fuse and the replacement bot. A separate `aebcb1f` guest rejected the Hot Potato host with **GAME VERSION MISMATCH** and recovered its original local seat.
- Pending human review with physical pads, separate LAN computers and speakers. No live Steam session, publication or merge. Shared guide and roadmap updates remain for integration.

## 2 · Loser’s pick

Offer the first eliminated cat three compatible cards between Classic rounds. Try Moon Cats, One Shot and Hyperdrive from the existing glitch pool. Give the picker five seconds. A timeout, disconnected picker or empty pool keeps the base rules. A bot makes a seeded choice. Apply one card for one round, then clear it. Skip the prompt after the final round. The host offers and validates the choices. Show the same three icons and selection timer on every machine.

**Review** · Time the gap between rounds, try a last-tick selection and confirm that no card survives a rematch. Drop the prompt if it repeatedly slows down the group.

## 3 · Two against two

Use four seats with optional bots. Choose sides in Cat Select. Pair team emblems with seat colours and retain the wardrobe silhouette. Start with friendly fire off and test an explicit toggle. Credit the surviving side once, handle a simultaneous wipe as a draw and show the winning pair together on the podium. Check team assignments on rematch and return to setup if a missing seat leaves teams uneven.

**Review** · Try a mixed keyboard and pad couch, one human with three bots and two LAN pairs. Check friendly projectiles, explosions, throws, catches, teammate targeting and mirrored scores. Keep Hot Potato free-for-all until the chase works on its own.

## 4 · Save a party

Offer three named local slots for the host’s rules, ordered arena rotation and weapon pool. Preview the changes before applying them. Keep player identities, bindings, progress and network addresses out of presets. Store versioned IDs, drop missing entries and fall back to the default pool if a list becomes empty. Guests receive the resolved rules. Test invalid saves, explicit overwrite, cancellation and restart.

## Release checks

- [ ] Repeat Classic, Arms Race and Chaos before and after each new mode. Check scores, saved preferences, cosmetics and replay navigation.
- [ ] Exercise simultaneous tags, interruption on the expiry tick, hazards, lost seats, draws and consecutive rematches in seeded tests. Run each bot level on every eligible map.
- [ ] Verify keyboard, pointer, D-pad and stick navigation, visible focus, shoulder tabs, back and cancel. Check two physical pads and multiple players on the same screen.
- [ ] Compare two- and four-process sessions under delayed and dropped packets. Try separate computers. Check the carrier, fuse, teams, cards and podium against the host. Version changes to the protocol and reject incompatible peers clearly.
- [ ] Review each batch with short captures and regular game entry points. Update the roadmap, player guide, rulebook and network guide as features ship.
