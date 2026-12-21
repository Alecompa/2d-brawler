# Phase 6 · Wardrobe and unlocks

**Complete. All eight outfits and the independent lobby cards are approved.** [Design notebook](ideas.md#6--wardrobe-and-identity) · [Roadmap](roadmap.md) · [Acceptance drills](../playtesting.md#wardrobe)

Can you follow your cat through a four-way scramble, then recognise it on the podium? The hardest test puts four players in the same costume on the same cat at maximum zoom out. Keep player colour, seat marker, eyes, paws and weapon readable through every pose.

## Mixing inside each lobby card

Every human seat has an independent draft in its 72 × 93 card. The regular game, LAN and [Try Lobby Cards.command](../../tools/launchers/Try%20Lobby%20Cards.command) use the same editor. The Try Lobby Cards shortcut starts with two temporary players already editing. Other players can join, change cats, change colour or edit their own outfits while a card is open.

- Open on Outfit. Left/right picks a whole set. Switch to Fur, Head, Face, Body, Tail, Voice, Victory or Profile with up/down. Clicking LS also advances one category. The header names the category and the row below the cat names the item.
- Mix pieces in any order. Presets replace five visual layers and preserve voice and victory. The Outfit row shows Custom when the combination differs from all presets. Voice plays a sample and Victory animates inside the card.
- Locked items show a grey preview, a padlock and progress. Leaving that category restores the last owned choice. The confirmation button cannot equip a locked preview.
- Equip saves just that seat. Cancel drops its draft. Drafts follow seats when someone leaves. LAN guests can edit only their own seats. Starting a match closes all cards and uses the last equipped selections.
- See [controls and simultaneous playtests](../playtesting.md#wardrobe).

## Achievement audio

A fresh unlock emits `outfit_unlocked(profile_index, outfit_id)` locally. At the crown lift, 400 ms into the podium, play the 802 ms `ui_unlock` chime once for all new rewards. It follows the Menus volume and mute settings. Save loading, browsing and repeat results stay silent.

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


## Saving and network play

Four profiles save to `user://wardrobe.cfg`. Guest is temporary. Only one seat can use a profile at a time. Equip and completed matches save changes. Defeats count toward progression. Abandoned games, labs, replays and scripted previews give no credit. The [collection](../../code/ui/collection.gd) validates IDs, handles recovery and credits each result once. Append new parts to preserve existing IDs.

[Drafts](../../code/ui/wardrobe.gd) stay local. The host checks a guest’s selection and repeats equipped parts in every snapshot. Completion tokens and feat counts go back to the guest for local saving. The game records outfits in replays. The simulation uses identical collision and movement for every outfit.

[Wardrobe drills](../playtesting.md#wardrobe) · [Network guide](../network.md)
