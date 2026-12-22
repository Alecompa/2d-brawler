# Phase 10 · The Last Delivery

> Archived after integration. See the [current playtest list](../roadmap.md) for open work.

[How to play](../field-guide.md#arcade) · [Playtest checklist](../playtesting.md#arcade) · [Parallel development](roadmap.md#parallel-development)

The eight-stop campaign runs offline in a private Expanded match. Arcade borrows the first local human and returns the original roster, controls, cosmetics, rotation and competitive results on exit. The two practice labs use the campaign boss patterns without spending a saved ticket or awarding records.

## Design decisions

- **Route variety.** Each seed offers two choices at each of three forks. The opening cast, fork order, drops and rival openings are reproducible. Different seeds cover 18 paths. Same route reuses the ticket. New run rolls fresh offers.
- **Encounter pacing.** A lost exchange on the train costs no retry until Zip wins the duel. Ties replay for free. Shorter countdowns keep ordinary retries and repeated exchanges moving. Both bosses keep their full introductions and warnings.
- **Fair warnings.** Stripes mark the press location, the scanner traces the low deck, arrows mark collapsing edges and mint marks exposed targets. The same simulation state drives collision and drawing. The center deck and both refill points always survive. Warnings must remain legible with sound off and impacts reduced.
- **Progress.** Completing Day unlocks Night and the Arcade courier outfit. Night gives Zip the other offered kit at both meetings, increases bot levels up to Veteran, doubles both Clamp slams and adds an early Postmaster sweep. The extra challenge leaves warning durations intact.
- **Persistence.** A verified temporary file replaces `user://arcade-<slot>.cfg` per local profile. Guest stays in memory. A successful resume consumes the checkpoint. Older tickets retain their original route offers. Shorter records stay separate and cannot grant unlocks. Incompatible files are backed up on replacement. Challenge records and shared equipment IDs remain independent.

## Evidence and outstanding feedback

The reported loss of controller movement after returning from Solo or restarting was reproduced with a provisional keyboard seat. Confirming with a pad now transfers the single seat. Simulated stick checks cover re-entry, restart, retry, replacement and every checkpoint on both shifts. Hardware confirmation is still open.

Two visual reviews covered the tickets, route art, scorecard, outfits and boss arenas. Fixes included matching the first Night sweep to its warning, correcting the second double slam and keeping the courier cap aligned during movement. The result still needs first-time player feedback.

A 32-seed Veteran pilot sample per ordinary encounter found no 24-second stalls in 704 fights across both shifts. Reducing one Freight rival to Chill raised Day wins from 12 to 18. Wider starting positions reduced Night eliminations under a second from 16 to 2 on Petal Pass and 13 to 0 at Neon Concert. Petal had only 7 Night wins and the train had 13 single-exchange wins. These results identify playtest priorities. Human difficulty, run length and replay interest remain unmeasured.

Keep the manual checks and feedback prompts in the [playtest checklist](../playtesting.md#arcade). Compare the two Solo record views and rerun the mixed-mode session after Phase 9 lands.
