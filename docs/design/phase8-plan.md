# Phase 8 · Party nights

[Roadmap and parallel work](../roadmap.md#parallel-development) · [Solo challenges](phase9-plan.md) · [Playtests](../playtesting.md) · [More ideas](ideas.md)

The [Claw Lab update](../playtesting.md#claw-lab) shipped before Phase 8. Party Night remains in planning.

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
