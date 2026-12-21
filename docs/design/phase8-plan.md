# Phase 8 · Party nights

[Roadmap and parallel work](../roadmap.md#parallel-development) · [Solo challenges](phase9-plan.md) · [Playtests](../playtesting.md) · [More ideas](ideas.md)

All four batches passed player review. [Play from source](../playtesting.md#party-night) or see [the rules](../field-guide.md#party-night). This log records the original proposals, the playtest decisions and the final integration checks. The review media directories below are local to the Phase 8 worktree.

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
- **Phase 11 handoff** · Preserve all 37 protocol 28 slots and all RPCs. Hot Potato adds a tagged trailing sample only in that mode. The existing length guard rejects this mode on older clients. Keep the Steam adapter, version assignment, build metadata and CI on the shared baseline. See the [integration decision](#integration-review).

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

### Play Batch 2

Double-click [Play Losers Pick.command](../../Play%20Losers%20Pick.command) on macOS and press **Start / Space** to face a bot. Quit and reopen the same shortcut to play the latest source. Both shortcuts use the isolated `dist/party-profile/` saves. For regular entry choose **Party Night → Loser's Pick**. Add a second keyboard with **2**, join with pads or use **Network → Host LAN / Join LAN** with this revision on all computers.

- The opener uses Classic combat and the selected rotation. After a round, the first cat out gets five seconds to change **only the next round**. Move with left/right and confirm with Jump. Defaults for P1 are **A/D and Space**. A controller uses the stick, D-pad or shoulders and **A**. A mouse click also locks a card on the picker's machine.
- The first hand offers **Moon Cats** (half gravity), **One Shot** (one bullet each) and **Hyperdrive** (30% faster). Later deals draw up to three distinct cards from **Rules → Glitch pool**. The other options are Infinite ammo, Sword Night and Random Kit. Disabling Katana removes Sword Night. Smaller pools produce smaller hands.
- A timeout, empty pool or departing picker leaves Classic in effect. A bot makes a seeded choice after 0.7 seconds. A local pad unplug still pauses for reconnection. Match winners skip the deal. A rematch starts fresh. Returning to Versus restores its variant and automatic glitch schedule.

### Pacing trial

Measured at 120 Hz from the result screen to the first playable frame, including Ready. The clock stops during a host pause. The deal replaces 0.4 seconds of the usual result hold. Confirming adds a 36-tick reveal and starts the next round without waiting out the timer.

| Trial | Ticks | Gap |
| --- | ---: | ---: |
| Classic comparison | 278 | 2.32 s |
| Immediate choice | 267 | 2.23 s |
| Bot choice | 351 | 2.93 s |
| Five-second timeout | 830 | 6.92 s |
| Choice on the final tick | 866 | 7.22 s |
| Empty pool | 230 | 1.92 s |

Try choosing immediately, then wait out a deal. Does the group enjoy watching the choice, or does the pause feel long? The review page in `dist/pick-review/index.html` includes the scripted picks, a seeded four-bot One Shot replay and both audio cues.

### One Shot playtest

The first bot trial covered all six cards, both two- and four-cat matches and all three difficulty levels. All three four-cat One Shot rounds reached the 60-second cutoff on Split Summit. The survivors had fired their bullets and thrown their empty pistols. No more weapons could spawn.

For this candidate, **Loser's Pick only** calls a scoreless **DRAW / NO SHOTS** when multiple cats survive without any remaining ammunition, possible throws, projectiles or pickups. A last throw can still win. The first elimination still earns the deal. With no eliminations the next round returns to Classic. Versus One Shot keeps its existing rules.

All 36 seeded rounds then finished within 10.27 seconds. The previously stalled rounds took 4.33, 3.18 and 1.77 seconds. Review the draw in the four-bot capture. These trials used Sunset Relay for duels and Split Summit for four cats, one seed per combination.

### Batch 2 verification and Phase 11 handoff

- All 14 quick suites and all 57 affected suites passed on Godot 4.7.2 after the draw change. Checks include the source launcher timing probe (run separately), keyboard and mouse controls, simulated pads, last-tick selection, timeout, empty pool, rematch, playback of the recorded rule, CRT and four-seat rendering. Test logs and media stay in the ignored review folder.
- Loser's Pick uses the optional final slot `["losers-pick/1", sample]`. Cat Select sends an empty sample. During a match the sample contains the first eliminated seat, ordered cards, cursor, ticks left, chosen rule and reveal ticks. The regular glitch field carries the applied rule and replay frames store that rule.
- The host starts a fresh input generation on the deal. Only the picker's seat can submit an absolute slot and confirm bit through the existing input channel. The host checks eligibility and accepts a command through tick 600. A LAN command must reach the host by that deadline.
- The 37 base protocol 28 slots and RPCs are unchanged. A baseline `aebcb1f` guest rejected the Loser's Pick host with **GAME VERSION MISMATCH** and restored its local seat. Phase 11 approved the optional tags in the [integration review](#integration-review). Steam transport and release tooling remain unchanged.
- Separate ENet processes with 50 ms delay and 10% packet loss exercised a guest picking One Shot, the replicated cursor and reveal, a two-seat rematch and a four-seat picker disconnect with bot replacement. Physical controllers and separate computers still need a hands-on check.

## 3 · Two against two

Use four seats with optional bots. Choose sides in Cat Select. Pair team emblems with seat colours and retain the wardrobe silhouette. Start with friendly fire off and test an explicit toggle. Credit the surviving side once, handle a simultaneous wipe as a draw and show the winning pair together on the podium. Check team assignments on rematch and return to setup if a missing seat leaves teams uneven.

**Review** · Try a mixed keyboard and pad couch, one human with three bots and two LAN pairs. Check friendly projectiles, explosions, throws, catches, teammate targeting and mirrored scores. Keep Hot Potato free-for-all until the chase works on its own.

### Play Batch 3

Double-click [Play Teams.command](../../Play%20Teams.command) on macOS. Like the other Phase 8 shortcuts it reads the latest source and uses the separate `dist/party-profile/` saves. Press **Start / Space** with one player to get a bot partner and two bot opponents. For normal entry, choose **Party Night → Teams**.

- **Sun vs Moon** · Look for the gold sun or turquoise crescent beside each cat. Each player keeps their seat colour and outfit. The same emblems appear over the cats, on the four player panels, beside the score and in replays.
- **Sides** · The host can press **T** on the keyboard, **X** on a pad or use the Sides button. Cycle through all six balanced assignments including reversed colours. Seats 1 and 3 start together against 2 and 4. Press once to put 1 and 2 on Sun together. Add a second keyboard with **2**, join on a pad, or choose **Network → Host LAN / Join LAN** on matching revisions. Play fills open seats with bots.
- **Rules → Friendly fire** starts off. Shots can pass through a partner. A teammate can catch a thrown weapon or shoot a partner free of a bubble. Self-damage and ownerless arena hazards stay live. Bots choose opponents as targets even with friendly fire on. Teams uses Classic combat and the selected kit, without changing the saved Versus variant. With no arena selection the first match opens on Split Summit.
- **Scoring** · The surviving side earns one point whether one or both cats survive. A simultaneous wipe gives neither side a point. Fixed-round ties continue to overtime. The pair shares one series win, and both players receive their own win credit, including an eliminated teammate. Both winners dance with crowns. Rematch keeps the teams. If a local seat or LAN peer leaves during play, return to Cat Select. The remaining cats keep their emblems and the new seat inherits the vacant side.

### Batch 3 playtest

The seeded four-bot trial covered all 21 competitive arenas, three levels and both friendly fire settings. Each combination ran once with the default seats and Expanded combat. All 126 rounds finished before the 60-second cutoff. The median round lasted 2.07 seconds. Use these samples to check for stalls. More seeds and rotated seats are needed to judge balance.

| Friendly fire | Sun wins | Moon wins | Draws | Longest round |
| --- | ---: | ---: | ---: | ---: |
| Off | 29 | 34 | 0 | 11.33 s |
| On | 28 | 34 | 1 | 11.33 s |

The review folder `dist/teams-review/` contains two in-game recordings from those seeds, the side change and point cues, and the test results. Split Summit shows Sun earning a single point with both players on the podium. Cinder Pit shows the simultaneous wipe with friendly fire on. The clips use a one-point target and skip the automatic replay. The regular shortcut keeps the current target and replay preferences.

**Review** · Try switching a keyboard and controller onto the same side. Can both players find their partner when the four cats cross at the centre? Can they explain why the Cinder Pit score stays at 0–0?

### Batch 3 checks and Phase 11 handoff

- All 16 quick suites and all 60 affected suites passed on Godot 4.7.2. The tests cover all six lineups, keyboard, mouse, simulated pads, combat with friendly fire on and off, fixed-round overtime, score validation, CRT, replay and the paired podium. Separate checks exercised all three source shortcuts and a final KO replay with matching outfits, the follow camera and two surviving partners.
- Both the two-process session with two bots and the four-process session with two human pairs used ENet loopback, 50 ms delay and 10% loss. They exercised a draw, one surviving teammate, mirrored scores, local profile credit, rematch and a peer leaving during play. The existing LAN arrangement uses one seat per guest. Real controllers and separate computers remain for hands-on play.
- The optional last snapshot slot is `["teams/1", [sides, friendly]]`. The host sends all four assignments, including open seats in Cat Select. During play each pair must have matching scores and there must be four seats. Team series entries use indices 0 and 1 for Sun and Moon. Replays record the assignment and friendly fire switch. The base 37 slots, protocol 28, RPCs and Steam transport are unchanged. A baseline `aebcb1f` guest rejected the Teams host with **GAME VERSION MISMATCH** and restored its local seat. Phase 11 approved the optional tags in the [integration review](#integration-review).

## 4 · Save a party

Offer three named local slots for the host’s rules, ordered arena rotation and weapon pool. Preview the changes before applying them. Keep player identities, bindings, progress and network addresses out of presets. Store versioned IDs, drop missing entries and fall back to the default pool if a list becomes empty. Guests receive the resolved rules. Test invalid saves, explicit overwrite, cancellation and restart.

### Play Batch 4

Double-click [Play Save a Party.command](../../Play%20Save%20a%20Party.command) on macOS. It opens the local slots directly from source with the first pad or WASD seated. All four shortcuts share the isolated `dist/party-profile/` directory. A fresh profile opens on Hot Potato with three empty slots. Reopening highlights the first readable slot and waits for **Apply**.

1. Choose **Cat Select** or press **Esc / B**. For a different game use **Back** and choose a Party Night card. Try Teams with **T / X** for a different pairing, **Rules → Target** set to three, and Cinder Pit then Split Summit in **Arena**.
2. In Teams and Loser’s Pick, **Rules → Weapon pool** toggles the optional weapons in the current game set. Blaster, Bow, Bomb and Scatter stay available. Disabling the starting kit clears it. Hot Potato keeps its chase rules and leaves weapon choices alone.
3. Press **P**, click **Presets** or click the **right stick** in Party Night Cat Select. Move up or down for a slot and left or right for an action. **Save here** stores the current lobby. Type up to 12 letters, numbers, spaces or hyphens, then press **Enter**. With a pad use the on-screen keys, **A** to type, **X** to delete and **Start** to finish. Replacing an occupied slot needs a second choice that defaults to Cancel.
4. Quit and reopen the shortcut. Use **[ / ]**, **LB / RB** or the arrow buttons to inspect the saved rules, arena order, weapons and cards. Gold highlights differences on the detail pages. **Apply** returns to Cat Select. Press **Space / Start** to play. Teams fills vacant places with bots. Returning to Home restores the previous Versus rules, kit and rotation.

**Review** · Save a favourite setup, change the players and outfits, then restore it. Does everyone keep their own cat and controls? Can the next host explain the changes before pressing Apply?

### Batch 4 work log

Use three independent local files for the host. Store only the named mode, its rules and ordered IDs. Team assignments describe positions, so a new group inherits the sides while keeping its own players. Preview the resolved setup before Apply. Keep the existing 37 protocol 28 fields and the three mode tags. No slot data, names or new RPCs travel over LAN.

Files `user://party-1.json` through `party-3.json` use version 1. Each write closes a temporary file before renaming it over the destination. An unreadable or newer slot cannot be loaded and needs explicit replacement. Ignore missing IDs and duplicates in order. If nothing survives, use shuffled arenas, the selected weapon set or all cards. The separate Classic-only flag preserves a deliberately empty deal. A missing starting kit becomes Empty.

The host computer owns the files. A host may apply a slot while guests are seated. Returning from a network session restores the guest’s own lobby. The save and load cues use the Menus volume. The review folder `dist/preset-review/` holds both cues, the Save and Apply clips and verification logs.

### Batch 4 checks and Phase 11 handoff

- Godot 4.7.2 passed all 17 quick suites and all 62 affected suites. The latter included all four batches, graphics and ENet. Rechecked each source shortcut. With an isolated profile, one process saved Teams and another applied the slot and launched Cinder Pit with three bots and a six-win target.
- Covered malformed and newer files, removed IDs, Classic-only cards, explicit replacement, cancellation, keyboard and pointer input, simulated stick, D-pad and shoulder navigation. Applied a two-keyboard Teams slot with two bots. A separate comparison started Classic, Arms Race and Chaos before and after each of the three saved party modes. All nine restored the previous rules, original weapon set, kit, map order, seats, looks and starting scores.
- The ENet preset check switched a connected guest from Hot Potato to Teams with 50 ms delay and 10% loss. Both processes saw the arena order, friendly fire, sides, target, ghost rule, kit and weapon restrictions. The guest could not access host slots and recovered its setup after leaving. Earlier two- and four-process cases passed again. No change to snapshot fields, protocol 28, Steam or build tooling.
- Try the saved setup with physical pads and two LAN computers. Phase 11 reviewed the optional tags during integration. Use the local review page at `dist/preset-review/index.html`. No export, publication or merge.

## Integration review

- Phase 11 reviewed the network changes in `d04fa70` against `aebcb1f` and agreed to keep protocol 28. [Snapshot compatibility](../network.md#snapshot-compatibility) documents the three optional tags and older guest behaviour. Preserve exact Steam build matching. Version incompatible mode-specific changes with a new tag and agree on a single protocol change for incompatible shared fields or RPCs. Phase 11 should account for all three departure behaviours when adding reconnection.
- The player list now closes before the card deal. Replays remember whether each seat was human or a bot when recorded. Changing the rematch target leaves the winning team on the podium. Arena previews hide prize boxes in Hot Potato and refresh when the host changes games.
- Expanded the bot check for Loser’s Pick to four cats on 21 arenas, six forced single-card pools and three bot levels. All 378 rounds finished within 60 seconds. The longest took 14.11 seconds. Each combination used one seed. More seeds and rotated seats would be needed to judge balance.
- The [rulebook](../manual/Fuse-Cats.pdf) covers Party Night on pages 8–11. The source shortcuts share the playtest profile within a checkout. A separate checkout has its own profile.

## Release checks

- [x] Compare Classic, Arms Race and Chaos before and after each party mode. Check scores, profile isolation, outfits and replay navigation.
- [x] Exercise crossing tags, expiry, hazards, lost seats, draws and consecutive rematches. Run each bot level across the competitive maps.
- [x] Verify keyboard, pointer, simulated D-pad, stick, shoulder tabs, back and cancel. Check visible focus, team crowns, arena previews and replay markers.
- [x] Compare two- and four-process ENet sessions under delay and loss. Verify mismatch recovery and the Phase 11 compatibility decision.
- [x] Review all four batches through normal entry points and short captures. Update the roadmap, player guide, playtests, rulebook and network guide.
- [ ] Try two physical controllers and separate computers on LAN. Check the carrier, deals, paired podium, guest departure and preset application against the host.
- [ ] After Classic invitations pass, include all three modes in Phase 11’s four-player Steam test. Live invitations and release packaging remain separate from this source integration.
