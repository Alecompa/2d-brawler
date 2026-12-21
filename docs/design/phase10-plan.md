# Phase 10 · Arcade

[Parallel development](../roadmap.md#parallel-development) · [Solo challenges](phase9-plan.md) · [Arena mechanics](../playtesting.md#map-lab) · [Builds and online play](phase11-plan.md)

**Proposal for review.** Steal a delivery route from a rival courier, ride the last train uptown and bring down the corporate robot cat on the roof. A folding transit ticket shows the route, stamps earned and retries left. The first playtest asks whether the player wants to take the other route after finishing.

Enter through **Solo → Arcade**. Keep the two labs and Challenges independent. Start with one local human, existing controls and the normal one-hit combat rules. Use the same cat, outfit and voice the player chose. No online account, challenge medals or competitive wins are required.

## 1 · The last delivery

**First playable run** · Three stops, one route choice and a results ticket. Use the existing arenas, guns and bot inputs. Target a few minutes for this first review.

| Stop | What happens | What the player can learn |
| --- | --- | --- |
| Switchyard | Beat one guard. The shuttle carries a weapon past a marked container bolt. | Break the floor under the guard or intercept the weapon. |
| Pick a route | **Lucky Freight** offers two rivals racing for a crate. **Sky Market** offers one pursuer on collapsing stalls. Show the hazard and the next starting weapon on each ticket. | Freight earns a bat for the duel. Market earns a bow. Pick for the fight you want. |
| Midnight Express | Face the courier on the roof. Win two exchanges before the rival does. The low sign and rails stay live. | Return fire with the bat or shoot across the roof. Read the sign and change levels. |

Give the rival a torn scarf, a distinct silhouette and a two-note whistle. Telegraph the first move with a glance at a landing spot. Try one opening that races for the upper path and another that waits for the sign. Use seeded choices and normal cooldowns. The rival never reads future player input.

**First review** · Show the menu path, both tickets, one loss followed by a retry, a clean duel and the result screen. Provide a playable build, a short GIF of the sign dodge, the rival cue and a muted clip. Check whether a new player understands the reward before choosing and can explain why they lost. Compare route picks and how often players try the same seed again.

## 2 · Run rules and records

- **Entry.** A new run rolls a seed. Show a short seed on the ticket. Offer Same Route on results to replay the same encounters and choices, or New Run to draw another. Keep a fixed test seed for each branch of the route.
- **Retries.** Start with two spare ticket punches. A lost encounter spends one on Retry. Reset opponents, drops, arena machinery, selected kit and encounter RNG to their entry state. Keep earlier progress and the time already spent. An exchange in a duel costs no punch until the duel is lost. A simultaneous wipe replays that exchange without a charge or points. With no punches remaining, a loss ends the run.
- **Carry-over.** Route rewards apply to the next encounter only, including its retries. Refill on entry. Clear ordinary pickups, temporary effects and projectiles between stops. Never add permanent damage or movement bonuses to a profile.
- **Scoring.** Try 1,000 per cleared stop, 250 extra for a first-try clear and 500 per unused punch on victory. Award each stop once. Rank completed runs by points, then fewer active ticks. Separate route, difficulty and rules revision. Show time, score and rank on the ticket. Start with completion, no continues and no lost exchanges as three visible rank goals. Check the names and thresholds against real attempts before locking them.
- **Pause and exit.** Offer Resume, Restart Stop with the cost shown, and Leave Run with confirmation. After Batch 2, offer Save & Quit at a cleared stop. Resume from the ticket before the next fight. Guard against counting a reward twice after reload. Store a versioned checkpoint and best results per local profile, separate from wardrobe and challenge files. Guest is session-only. An incompatible save offers New Run and preserves the old file.
- **Local seats.** Capture the active profile before borrowing the Solo seat. Pause on pad loss. On every exit restore the couch roster, bots, bindings, cosmetics, camera, rules and rotation. Keep the previous Versus series, replays and match credits untouched.

## 3 · The city run

Build toward a 20–30 minute first successful run. Measure active time, retries and time spent in menus separately. If a clean run is shorter and replayable, keep it fast. Add encounters only when they introduce a decision.

| District | Signature choice | Climax |
| --- | --- | --- |
| Freight line | Take a crate fight or cross the market stalls. | The courier on Midnight Express. |
| Power district | Take Orbit Nine’s low-gravity route or time the discharges on Storm Tower. | A moving crane mini-boss at Skyhook Construction. |
| Upper city | Choose the lift crossing at Neon Canyon or the speaker route at Neon Concert. | A courier rematch, then the corporate cat on a collapsing roof. |

Draw a small ordered list of encounters from reviewed templates for each district. Keep the opening and finales fixed. Prevent consecutive duplicate arenas, impossible weapon requirements and two unavoidable hazards at once. Show only the current stop and next choice during play.

### Mini-boss · The crane

A striped shadow marks the landing area before a magnet claw slams down. Step clear, then dash onto the lowered arm and shoot the exposed latch. Two broken latches end the fight. Provide an ordinary pickup on a safe ledge if the player runs dry. Compare shooting from below with riding the arm. Give the warning a silhouette and a sound, and leave at least one reachable escape route.

### Rooftop finale · The corporate cat

A giant robot paw dents a roof panel, then a sweeping eye beam forces a level change. Hit the exposed bell during recovery. After each bell hit, drop a marked outer section and leave a stable route to a refill. Try three bell hits. Teach the paw and beam separately before combining them. Give each attack a distinct wind-up, a safe response and a visible recovery window. Make the final silhouette readable with CRT and screen shake disabled.

## 4 · Implementation order

| Batch | Deliver | Review gate |
| --- | --- | --- |
| 1 · Three stops | Replace only the Arcade preview. Play both routes, retry, finish and restart from results. | One keyboard and one pad run, both routes reachable, every exit restores the roster. |
| 2 · Ticket | Seeded route generation, scoring, results, checkpoints and resume. | Same seed and choices give the same kit and opponents. Test stale saves, quit at a fork and no duplicate points. |
| 3 · Crane | Power district, first boss and guaranteed refill route. | Show both counters, loss and recovery. Play with empty ammo, muted audio and reduced effects. |
| 4 · Rooftop | Upper city, rematch, collapsing stage and ending. | Show every warning, safe route, final hit and score. Record a complete run. |
| 5 · Pacing | Tune encounter variety, rival difficulty, retries, music transitions and ranks. | Compare first-time and returning players, stalled fights, unfair deaths and repeat runs. |

Each review includes playable menu access, short captures, isolated new sound cues and results from focused checks. Record accepted revisions here before expanding. Keep co-op, daily runs, boss rush and global leaderboards for later discussion.

## 5 · Boundaries and checks

Use `assets/arcade/` for encounter data, `code/gameplay/arcade/` for the run, opponents and boss patterns, and dedicated Arcade UI and rendering folders. Store encounter ID, revision, arena, seed, opponent slots, objective, reward and eligible next stops. Derive separate RNG streams for route, fight and cosmetics. The run owns its own score and progression. A fight may reuse ordinary match resolution without entering the competitive podium.

Begin with the existing [Solo seat flow](../../code/ui/home.gd), [match](../../code/gameplay/match.gd), [bot](../../code/gameplay/bot.gd) and [mechanisms](../../code/gameplay/mechanisms.gd). Use Arcade-only overlays for changed geometry. Keep all competitive arena IDs, LAN snapshots and Party Night rules stable. Phase 10 can start before Phase 9 lands. Share a helper only after both modes demonstrate the same need.

- [ ] Replay fixed inputs at multiple render rates. Test last-punch loss, double knockout, late projectiles, idle opponents, paused timers and switching routes.
- [ ] Enumerate route combinations and verify a valid start, weapon source and finish. Check moving platforms and at least one reachable safe position for each boss pattern.
- [ ] Test remapped keyboard and pad, pointer, fresh profile, Guest, unplugged controller, failed save and returning to a full couch after a run.
- [ ] Run the [test selection and release checks](../playtesting.md#automated-checks). Compare the busiest boss with ordinary arena frame times. Review HUD text at the native 320 × 180 grid, then at integer scales with CRT.
