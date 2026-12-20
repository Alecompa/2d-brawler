# Phase 6 · Wardrobe and unlocks

**Proposed on `codex/phase-6-wardrobe`.** [Design notebook](ideas.md#6--wardrobe-and-identity) · [Roadmap](roadmap.md) · [Acceptance drills](../playtesting.md#phase-6-wardrobe-drills)

Can you follow your cat through a four-way scramble, then recognise it on the podium? The hardest test puts four players in the same costume on the same cat at maximum zoom out. Keep player colour, seat marker, eyes, paws and weapon readable through every pose.

## One review for the whole phase

Build and test the complete collection before asking for feedback. The first pair is an internal art test. No sign-off between pairs, on individual items or on this plan.

1. Open a single local review page with an eight-look sheet at game size and enlarged, plus one looping clip of four matching cats crossing, sliding and firing. Include the originals for comparison.
2. Offer one optional short match with three bots, a profile one match away from a reward, and quick access to every outfit in preview. Show the unlock, equip it and play again. Use a disposable save.
3. **Approve all or flag exceptions** by look or timestamp in one response. Record notes against the build in ignored `dist/phase6/`. Fix flagged items and rerun checks internally. Only reopen a decision if the fix changes the agreed scope or art direction.

## Collection

Keep all eight original looks, colours and voices available immediately. Each row is a one-click preset and a source of interchangeable parts for **any** cat. The named cat models it on the sheet. Blank slots retain the base look. Names and thresholds are proposed defaults.

| Model and preset | Visual signature | How to get the whole set |
| --- | --- | --- |
| Pip · Big Break | Oversized bomber, striped cuffs, tabby cheeks, fluffy tail | Starter |
| Miso · Night Market | Short flowing scarf, kimono, calico patches, ramen bowl | Starter |
| Byte · Live Wire | Cybernetic seams, cyber-eye, lightning tail | Finish 1 match |
| Nori · Paper Ronin | Folded samurai helmet, sash, tuxedo bib | Finish 2 matches |
| Ghost · Moonwalk | Open space visor, flight suit, translucent tail with a solid colour tip | Finish 3 matches |
| Tank · Foundry | Industrial armour, riveted shoulders, segmented robot tail | Finish 4 matches |
| Vex · Hot Streak | Orange stripes, cropped hoodie, flame tail with no trail | Finish 5 matches |
| Pixel · Box Royalty | Cardboard crown, box tunic, round glasses | Finish 6 matches |

Use colour on a broad face patch and a second visible area such as cuffs or hem. Keep the cardboard crown brown and folded, clear of the gold prize silhouette. Keep flame pixels inside the tail and Ghost’s body opaque so neither resembles a gameplay effect. Simplify a piece when it masks an expression, charge cue or weapon. Preserve existing bare-cat art.

Offer Deep, Tiny, Robotic and Dramatic meows and Nap, Groom, Flex and Breakdance winner poses as paired bonuses at matches 1, 2, 4 and 6 respectively. Keep the original voice and celebration as defaults. Preview audio on demand through the voice mixer. Change only the winner’s podium performance. Leave combat sounds, losing reactions and replay timing intact.

Save additional fur, face props, knockout effects, trophies, personal bests, mastery challenges, music rewards and secret feats for a later collection. Every competitive map, weapon, rule and movement option remains available from the start.

## Player flow and saving

- Keep quick join, cat and colour shortcuts and Play intact. Add **Wardrobe** on the active seat card with a visible keyboard, pad and pointer route. Bind editing to that seat. Other players keep their selections. Close or cancel the draft on seat loss or match start.
- Start on **Sets** with a live cat, then browse Fur, Head, Face, Body, Tail, Voice and Victory. Put Miso’s scarf and Nori’s sash in Body with their garments. A custom head or face replaces conflicting signature pixels. Define the occlusion mask per item. Use a compact head-only variant on small HUD icons.
- Show a locked item's requirement and progress, for example “2/3 matches”. Allow try-on. Apply only owned parts. Back discards the draft. Original clears the outfit while retaining cat and colour. At the podium show newly earned items briefly without blocking rematch. Never auto-equip.
- Provide four local profile slots and a temporary Guest. Allow each saved slot on one seat at a time. Remember cat, preferred colour and parts per profile. Resolve colour collisions through existing lobby rules without overwriting a preference on temporary reassignment. Move profile bindings with seats on removal or reorder.
- Track completions per saved profile. Count one finished standard match, win or lose, with human or bot opponents, including direct rematches and LAN. Skip bots, temporary profiles, abandoned games, labs, drills and replay playback. A round or repeated results screen earns nothing extra. Review matches credit only the disposable save.
- Store versioned local data under `user://` separately from controls. Save on Apply and completion. Write the count and last credited match token together via a temporary file with backup recovery. Derive ownership from thresholds. Validate each ID independently, preserve valid fields, and keep unreadable or newer saves intact.

## Implementation order

| Step | Work and ownership | Internal exit check |
| --- | --- | --- |
| 1 · Catalogue and first pair | Add stable item IDs, slot definitions, colour masks and presets in `assets/art/wardrobe/`. Add a compositor in `code/rendering/wardrobe.gd` using `cat_poses.gd` anchors. Prove Pip’s sleeves and Miso’s scarf first. | Compare original and dressed frames in both directions. Check the slide path where `world.gd` currently skips accessories. No clipping into the firing hand or eyes. |
| 2 · Remaining art | Once the anchors work, split art if useful. One agent owns Byte, Ghost and Tank files. Another owns Nori, Vex and Pixel files. Keep catalogue registration, shared drawing and integration with one owner. | Render every preset on every cat and colour. Check mixed layers, compressed poses, ghost state, lobby, HUD, podium and replay. Capture stills and moving sequences. |
| 3 · Profiles and editor | Implement storage and reward rules in a local profile module. Add `code/ui/wardrobe.gd` via `lobby.gd`. Wire seat lifecycle in `arena.gd`, voice lookup in the audio path and victory options in `podium.gd`. | Fresh profile → try locked set → cancel → finish → unlock → equip → restart. Verify two simultaneous local profiles and Guest. |
| 4 · Results and LAN | Freeze the seat looks and local profile bindings on Play. At host match completion beside `series.record()`, issue a unique session and match token with participating seats. Deliver reliable results to connected owners and deduplicate locally. | Repeated results, replay skips, dropped effects and disconnects cannot duplicate credit. A rematch gets a new token. An early disconnect earns nothing. |
| 5 · Integration and review | Reconcile the current Phase 5 branch before finalising shared rendering, audio and protocol edits. Extend the existing review tooling with a separate Phase 6 output directory, isolated launch and one collection decision. Update controls, network notes and playtests. | Run the checks below on the integrated build. Deliver one review page and a short list of any outstanding hardware checks. |

### Integration boundaries

Keep `party.skins` as the eight base cat indices. Pass a separate per-seat cosmetic selection to presentation. Draw the tail behind the body, fur and clothes under the paws, then face and head details at the animated head anchor. Reuse the same pose and camera sample. Capture the selected look with each highlight so later edits cannot restyle an old replay.

Guests submit only their own equipped IDs. The host checks sender, slot, range and compatibility, resolves colours and distributes accepted looks in reliable lobby and match-start state. Include a recoverable full selection in host state, with original parts for unknown IDs. Clear stale selections on disconnect. Keep profile IDs, progress and ownership local. Update both codecs, protocol version from the integrated branch, cleanup, loopback tests and [network guide](../network.md) together.

Keep the ten input bits and 120 Hz simulation unchanged. Compare identical seeds and inputs with original and dressed cats for the same positions, hits, scores and RNG state. No wardrobe work in bot decisions or collision geometry.

## Ready for review when

- [ ] Headless tests cover catalogue references, slot conflicts, save migration and recovery, eligibility, threshold boundaries, duplicate tokens, seat changes and simulation parity.
- [ ] Graphics tests cover original art, all presets, mixed combinations, both facings, full run cycle, slide, wall cling, dash, recoil, regrip, danger, knockout, replay and podium. Compare full-map and follow cameras with CRT off and on.
- [ ] Keyboard, pointer, simulated pads and host plus three loopback guests pass the [wardrobe drills](../playtesting.md#phase-6-wardrobe-drills). Run `./tests/run.sh all` with a display and UDP 28741 available. Inspect logs for script errors.
- [ ] The review page shows the collection, the four-cat tracking test and the isolated unlock match. Record physical-pad and separate-machine checks separately from automated coverage.
