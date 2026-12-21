# Features and ideas

[Phase roadmap](design/roadmap.md) · [Detailed design notebook](design/ideas.md)

## Phase 4 · Complete

[Review guide](design/phase4-review.md) · [Local dashboard](http://127.0.0.1:8744/)

- [x] Prepare four cat reactions and three contact flashes with individual GIFs.
- [x] Add three original tracks, an initial five-song shuffle and 16 distinct sound cues.
- [x] Record 26 first-batch approvals with versioned feedback.
- [x] Add three more reactions, flybys, ticking fuses, menu cues and a seven-channel mixer.
- [x] Add Mango Static and Signal Rush to the shuffle, three ambient loops and a five-round review match.
- [x] Offer paired music and ambience playback and a full fuse countdown on the dashboard.
- [x] Apply the Batch 2 eye revision, check all rendered frames and add frame stepping.
- [x] Give eight cats distinct voices, four podium places distinct reactions and the winner a short theme.
- [x] Record ten Batch 3 approvals and shift Nori’s left eye one pixel after the regrip.
- [x] Frame the final knockout, support replay skip and offer local hit effects and opt-in rumble.
- [x] Audit mouse, keyboard and pad navigation, show individual lobby cursors and capture twelve menu screens.
- [x] Review Batch 4, lower the lobby action and match rows and give cat and colour changes separate input hints.
- [x] Draw two controller layouts with live buttons and verify remapped actions on the native pixel grid.
- [x] Approve the local and guest lobby revisions and Controller A. All 64 current previews were approved.

## Phase 5 · Final build in review

The [weapon playground plan](design/phase5-plan.md) covers eight weapon candidates, a separate set of movement and combat tricks, dashboard reviews and test cases. The [review launcher](../Review%20Phase%205.command) opens the playable review. Regular matches on this branch use Expanded by default.

- [x] Add a returning blade that anyone can catch and a shield that blocks frontal fire until thrown.
- [x] Add sparring drills, bot reactions, host-controlled combat, return effects, sounds and tuning.
- [x] Capture six exchanges and six sound samples for the [local dashboard](http://127.0.0.1:8745/).
- [x] Record all 12 Batch 1 approvals with no requested revisions.
- [x] Add the Rocket Launcher, Teleport Ball, recoil escapes, bat redirects, destination markers, bot support and network updates to preview matches.
- [x] Prepare two sparring drills, six GIFs and four weapon cues for Batch 2.
- [x] Record all ten Batch 2 approvals and add the requested hold-to-charge option to both Teleport Ball inputs.
- [x] Add Magnet Gun disarms, live bomb interceptions and directional Gravity Cannon pulls with bot and network support.
- [x] Prepare two new drills, a charged throw test, seven GIFs and four sound effects for Batch 3.
- [x] Record eight Batch 3 approvals and three requested revisions. Add a close magnetic pulse, pull nearby bombs, exempt nonmetal weapons and reserve a single cannon charge for occasional high crowns.
- [x] Add Electric Tuna and Bubble Gun, two practice drills, networked warning and escape state, nine GIFs and five cues for Batch 4.
- [x] Apply four Batch 4 requests alongside ten approvals. Limit the shock to one platform, automate the close-range magnet and lower the bubble pop.
- [x] Run the [weapon interaction pass](design/weapon-interactions.md) with all 18 starters, tune bots and combat, and check replays and multiplayer.
- [x] Add a duel picker, bot results, eight GIFs and one revised cue to Batch 5.
- [x] Record eight Batch 5 approvals and one revision. Add a 200 ms audible Magnet charge that cancels on separation.
- [x] Add perfect catches, head stomps, playing dead and Sunset Relay lift crushes. Give each a preview switch, bot drill, review pair and distinct sounds.
- [x] Verify the ten Batch 6 GIFs, eight cues, bot rounds, replays and multiplayer.
- [x] Record all 18 Batch 6 approvals with no requested revisions.
- [x] Add Expanded and Original game sets, paired pickups, rotating crowns and a ten-arena tour covering all 18 weapons.
- [x] Tune Katana, Electric Tuna, Gravity Cannon and bot decisions. Verify 2,592 duels, 90 four-bot rounds, local play and multiplayer over loopback.
- [ ] Review the five Batch 7 clips and compare the tour with human play before merging into main.

## Phase 6 · Complete

All eight outfits and the independent lobby cards are approved. Big Break and Night Market are available immediately. Each of the six [earned sets](design/phase6-plan.md#collection) requires both active match time and a gameplay goal. The [playtest notes](playtesting.md#phase-6-wardrobe-drills) include a two-player setup and remaining hardware checks.

- [x] Fit Pip’s bomber and Miso’s scarf to the existing poses, then complete six more looks.
- [x] Add local profiles, try-on, unlocks, voice and podium choices.
- [x] Verify replay and LAN consistency and prepare one review page.
- [x] Review all eight looks, grey out locked outfits and play a chime for new unlocks.
- [x] Mix outfits, voices and celebrations independently in [each lobby card](design/phase6-plan.md#mixing-inside-each-lobby-card) in local and LAN games.

## Phase 7 · World expansion complete

- [x] Add Midnight Express and Neon Concert to the rotation, Map Lab and scrolling picker.
- [x] Prepare two clips, solo drills and a two-round match for the [local dashboard](http://127.0.0.1:8747/).
- [x] Apply the requested train extension, lethal rails, animal audience, DJ warning and flame jets.
- [x] Add Skyhook Construction, Frozen Harbour, Storm Tower, Flood District and four variants. Check all twenty picker entries, clips and three loopback guests.
- [x] Apply the five [tour revisions](design/phase7-plan.md) and refresh all ten clips. The train follows the chase, the harbour has a neon skyline, and the flood, waterfalls and lava change how you cross the arena.
- [x] Rebuild the train with a full locomotive, coupled sleeper cars and a passing sign. Animate the planet and replace Dark Orbit’s outage with two destructive asteroid strikes.
- [x] Integrate the final layouts with Batch 5 weapons and the wardrobe on LAN protocol 23. Check [combined play](playtesting.md#playing-across-phases), replay state, dashboards and loopback guests.

## Playable features

| Area | Playable features |
| --- | --- |
| Multiplayer | Two to four seats, shared keyboard, gamepads, mixed local and LAN players, up to three bots with independent attack rates. Host authority, local prediction and reconnect-to-lobby flow. |
| Lobby | Join by input, eight cats with equal hitboxes, eight colours, individual player cursors, controller tabs, remapping, a live controller diagram and saved preferences. |
| Wardrobe | Five interchangeable visual layers, four extra voices and four winner poses. Four saved profiles and a temporary Guest. Equipped looks persist through LAN play, highlights and the podium. |
| Competition | Classic, Arms Race, Chaos, two victory conditions, selectable kits, ordered map rotations or full shuffle, animated podium, awards, skippable final knockout, manual highlight replay, running match wins, point totals and streaks until lobby return. |
| Movement | Air dash, wall cling and jump, slide, momentum jump, drop-through, fast fall and weapon recoil. |
| Weapons | Blaster, Bow, Bomb, Scatter, Double, Ricochet, Katana, Bat, Sticky and Grapple. Throw, catch, steal, slice shots and bat projectiles back. Sparse dispensers, longer refills and crowned power pickups. |
| Arenas | Twenty [layouts](playtesting.md#map-lab) with functional lifts, moving gear, portals, springs, fans, destructible sections, spills, collapsing stalls, vents, gravity zones, a train with exposed rails, DJ flame jets, a girder, ice floes, lightning, low-gravity water, waterfalls, snow, a lava raft with flying lava bombs and an asteroid shower. Arena toys can be disabled. |
| Party rules | Overcharge rewards tricks with three seconds of boosted movement and handling. Ghost cats fly, follow, emote and optionally nudge pickups. Six glitches include Moon Cats, Infinite Ammo, Sword Night, One Shot, Hyperdrive and Random Kit. |
| Presentation | Twelve-pose run cycle, ear and tail reactions, grooming, ghost trails, muzzle flashes, spinning weapons, blinking fuses, shell casings, debris, slow-motion finishes and victory dances. Local impact accents and optional controller rumble. |
| Sound | Seven shuffled chiptunes, a victory theme, eight cat voices and three ambient loops. Weapon cues, near misses, fuse warnings and a seven-channel mixer. Music and voice levels persist independently. |
| Playtesting | Solo Map Lab, multiplayer Claw Lab, tuning controls, input and performance overlays, network diagnostics, full-map or dynamic camera, parallax, integer scaling and optional CRT. |

## Bots and arena selection

- [x] Chill holds its starting ledge. Fierce intercepts moving targets, retreats during cooldowns and reacts to projectiles and bombs.
- [x] All three levels track incoming shots with different reaction windows and cooldowns. Moving bots can slide on long ledges. Bots check live landing surfaces, brake near gaps, steer in the air and use jumps or a remaining dash to recover.
- [x] Pick one or more maps in play order. Numbered picks loop until the match ends. Guests see the host’s list, and disconnecting restores their local selections.
- [x] Raised tabs show the active menu. The arena browser renders a 160 × 90 preview from the stage artwork and platform geometry.
- [x] Test bot decisions, arena selection, controller navigation, preview rendering and network play.

## Next playtests

- [ ] Compare how often players run out of ammo on the two largest maps and the smaller arenas. Track whether a player can hold a crown spawn for the entire round.
- [ ] Check the mix on real speakers and try opt-in rumble on a knockout, catch and bat hit.
- [ ] Test shoulder navigation with two physical pads and check that all seated players can tell who is editing a card.
- [ ] Compare guest movement on lifts, hit feedback and end scores across separate computers with variable latency.

## Ideas to consider

### Movement and tricks

- [ ] Downward pounce that disarms a target
- [ ] Universal timed parry that sends a projectile back
- [x] Play dead, slide off a ledge and spring up in Expanded
- [ ] Throw loose props, fish and spent weapons as well as loaded equipment

### More weapons and gadgets

- [ ] Neon Revolver with spinning reload, telegraphed Railgun through walls, floating Bubble Blaster traps
- [ ] Overheating Plasma Hose, backwards Reverse Gun and projectile-bending Pocket Black Hole
- [ ] Self-propelling Chainsaw, stealing Electric Whip, reflective Frying Pan and three-strike Laser Claws
- [ ] Cluster Grenade, Remote C4, spinning Disco Bomb lasers, Gravity Grenade, travelling Firecracker chain and passable Hot Potato
- [ ] Dedicated gadget slot beside the weapon. Explore swinging on the grapple and pulling held weapons.
- [ ] Teleport Beacon, running Hologram, EMP and short Jetpack flight
- [ ] Magnetic Gloves, Smoke Bomb with glowing eyes and paired portals for cats and shots
- [ ] Cardboard Box disguise, Catnip speed boost, Laser Pointer decoy and position Swap Device

### Arena experiments

The [Phase 7 plan](design/phase7-plan.md) covers six new arenas and four variants in the ten-round tour. The remaining experiments below stay in the backlog.

- [ ] Neon Laundromat launchers and Voltage District warning cables
- [ ] Skyline Express flying cars, destructible Reactor Core and Data Centre teleporters
- [ ] Rooftop Ramen with explosive stoves, Gravity Lab zones outside Orbit Nine and Waste Processing conveyors and crushers
- [ ] Neon Pinball bumpers and Satellite Station low gravity and thrusters
- [ ] Explosive barrels, falling neon signs and additional vending machine locations.

### System Glitch pool

- [ ] Bullet Hell doubles shots, Tiny Trouble halves size and Big Heads enlarges hitboxes
- [ ] Rising Hot Floor and mirrored layout
- [ ] Bomb Delivery and universal Ricochet Madness
- [ ] Invisible Cats when stationary and Musical Guns swapping every four seconds

### Characters, effects and sound

- [x] Expanded sprites with an oversized jacket for Pip and a flowing scarf for Miso
- [x] Translucent tail for Ghost and full industrial armour for Tank
- [ ] Tail leans with horizontal acceleration
- [ ] Look toward approaching enemies
- [x] Distinct weapon reports and a round start cue
- [x] A 55 ms visual hold and two-pixel camera kick after a round is decided
- [x] Contact flashes on catches and katana cuts, directional sparks on ricochets
- [ ] Try a music filter on the last knockout, falling magazines and floating skulls
- [ ] Reduced-effects mode that preserves hazard warnings, tags, trails and weapon visibility
- [ ] Material-specific landing dust, blasts disturbing petals, embers and orbital dust

### Modes and awards

- [ ] Nine Lives across rounds, Gun Ladder, 30-second Crown Chase and 2v2 teams
- [ ] King of the Rooftop moving zone, Hot Potato and Juggernaut
- [ ] Friendly Fire for accidental team kills when teams are implemented
