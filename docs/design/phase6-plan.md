# Phase 6 · Wardrobe and unlocks

**Complete. All eight outfits and the independent lobby cards are approved.** [Design notebook](ideas.md#6--wardrobe-and-identity) · [Roadmap](roadmap.md) · [Acceptance drills](../playtesting.md#phase-6-wardrobe-drills)

Can you follow your cat through a four-way scramble, then recognise it on the podium? The hardest test puts four players in the same costume on the same cat at maximum zoom out. Keep player colour, seat marker, eyes, paws and weapon readable through every pose.

## Mixing inside each lobby card

Every human seat has an independent draft in its 72 × 93 card. The regular game, LAN and [Try Lobby Cards.command](../../Try%20Lobby%20Cards.command) use the same editor. The preview starts with two temporary players already editing. Other players can join, change cats, change colour or edit their own outfits while a card is open.

- Open on Outfit. Left/right picks a whole set. Switch to Fur, Head, Face, Body, Tail, Voice, Victory or Profile with up/down. Clicking LS also advances one category. The header names the category and the row below the cat names the item.
- Mix pieces in any order. Presets replace five visual layers and preserve voice and victory. The Outfit row shows Custom when the combination differs from all presets. Voice plays a sample and Victory animates inside the card.
- Locked items show a grey preview, a padlock and progress. Leaving that category restores the last owned choice. The confirmation button cannot equip a locked preview.
- Equip saves just that seat. Cancel drops its draft. Drafts follow seats when someone leaves. LAN guests can edit only their own seats. Starting a match closes all cards and uses the last equipped selections.
- See [controls and simultaneous playtests](../playtesting.md#phase-6-wardrobe-drills).

## Achievement audio

A fresh unlock emits `outfit_unlocked(profile_index, outfit_id)` locally. At the crown lift, 400 ms into the podium, play the 802 ms `ui_unlock` chime once for all new rewards. It follows the Menus volume and mute settings. Save loading, browsing and repeat results stay silent. A future Steam integration can listen for this signal after deciding which local profile represents the signed-in account. No platform calls are made.

## Collection

Keep all eight original looks, colours and voices available immediately. Each row is a one-click preset and a source of interchangeable parts for **any** cat. The named cat models it on the sheet. Blank slots retain the base look. Both requirements accumulate independently across completed matches for each saved player. Time counts at 120 ticks per second during active rounds, including time as a ghost. Pauses, countdowns and results do not count.

| Model and preset | Visual signature | How to get the whole set |
| --- | --- | --- |
| Pip · Big Break | Oversized bomber, striped cuffs, tabby cheeks, fluffy tail | Starter |
| Miso · Night Market | Short flowing scarf, kimono, calico patches, ramen bowl | Starter |
| Byte · Live Wire | Cybernetic seams, cyber-eye, lightning tail | 10 min + 50 attacks |
| Nori · Paper Ronin | Folded samurai helmet, sash, tuxedo bib | 25 min + 3 melee KOs |
| Ghost · Moonwalk | Open space visor, flight suit, translucent tail with a solid colour tip | 45 min + 10 wall jumps |
| Tank · Foundry | Industrial armour, riveted shoulders, segmented robot tail | 60 min + 10 steals |
| Vex · Hot Streak | Orange stripes, cropped hoodie, flame tail with no trail | 90 min + 5 match wins |
| Pixel · Box Royalty | Cardboard crown, box tunic, round glasses | 120 min + 15 completed matches |

Use colour on a broad face patch and a second visible area such as cuffs or hem. Keep the cardboard crown brown and folded, clear of the gold prize silhouette. Keep flame pixels inside the tail and Ghost’s body opaque so neither resembles a gameplay effect. Simplify a piece when it masks an expression, charge cue or weapon. Preserve existing bare-cat art.

Offer Deep, Tiny, Robotic and Dramatic meows and Nap, Groom, Flex and Breakdance winner poses as paired bonuses with Live Wire, Paper Ronin, Foundry and Box Royalty respectively. Keep the original voice and celebration as defaults. Preview audio on demand through the voice mixer. Change only the winner’s podium performance. Leave combat sounds, losing reactions and replay timing intact.

Save additional fur, face props, knockout effects, trophies, personal bests, mastery challenges, music rewards and secret feats for a later collection. Every competitive map, weapon, rule and movement option remains available from the start.

## Player flow and saving

- Keep quick join, cat and colour shortcuts and Play intact. Add **Wardrobe** on the active seat card with a visible keyboard, pad and pointer route. Bind editing to that seat. Other players keep their selections. Close or cancel the draft on seat loss or match start.
- Start on **Outfit** with a live cat, then browse Fur, Head, Face, Body, Tail, Voice and Victory. Put Miso’s scarf and Nori’s sash in Body with their garments. Any visible outfit replaces the original signature accessory. Voice and victory choices alone leave the original intact. Use a compact head-only variant on small HUD icons.
- Show a locked item's requirement and progress, for example “20/25 min + 2/3 melee KOs”. Allow try-on. Equip only owned parts. Back discards the draft. Original clears the outfit while retaining cat and colour. At the podium show newly earned items briefly without blocking rematch. Never auto-equip.
- Provide four local profile slots and a temporary Guest. Allow each saved slot on one seat at a time. Remember cat, preferred colour and parts per profile. Resolve colour collisions through existing lobby rules without overwriting a preference on temporary reassignment. Move profile bindings with seats on removal or reorder.
- Track completions per saved profile. Count one finished standard match, win or lose, with human or bot opponents, including direct rematches and LAN. Skip bots, temporary profiles, abandoned games, labs, drills and replay playback. A round or repeated results screen earns nothing extra. Review matches credit only the disposable save.
- Store versioned local data under `user://` separately from controls. Save on Equip and completion. Write the count and last credited match token together via a temporary file with backup recovery. Derive ownership from thresholds. Validate each ID independently, preserve valid fields, and keep unreadable or newer saves intact.

## Integration notes

The [collection](../../code/ui/collection.gd) owns stable part IDs, unlock rules and `user://wardrobe.cfg`. Append new entries to preserve saved and networked IDs. The [card editor](../../code/ui/wardrobe.gd) keeps unfinished choices local. Each equipped look contains Fur, Head, Face, Body, Tail, Voice and Victory in that order. The base cat still comes from `party.skins`.

The [network snapshot](../network.md) carries four equipped looks in field 34. Keep profile IDs, progress and ownership local. When combining branches, use a distinct protocol version for the combined packet and run the three-guest test. Preserve the host’s match token and reliable results so each saved player earns credit once.

Highlights capture the equipped looks alongside the poses. Keep cosmetics out of the ten input bits, 120 Hz simulation, bot decisions and collision geometry. The seeded comparison checks player state, scores and RNG state with and without outfits.

## Verification

Launch [Review Phase 6.command](../../Review%20Phase%206.command) and open the [wardrobe page](http://127.0.0.1:8746/). The 80 frames come from the game renderer with scripted poses. The regular launcher keeps real goals and local saves. All review modes run with disposable profiles.

- [x] Check time and feat boundaries, save round trips, newer save protection, duplicate results, seat changes, replay look retention and same-map seeded simulation parity.
- [x] Capture static and animated renders, including slides, wall cling, dash, both directions, CRT, camera changes and winner poses.
- [x] Exercise keyboard, pointer, simulated pad and three loopback guests. Check the unlock launcher with a loss and equip the reward.
- [x] Approve the eight designs and the final in-card editor. Full outfits and individual pieces use the same controls.
- [ ] Try simultaneous editing on physical pads. Separate machines and longer-term progression pacing remain hands-on checks.
