# Features and ideas

[Phase roadmap](design/roadmap.md) · [Detailed design notebook](design/ideas.md)

The [release checks](playtesting.md#combined-checks) for Phases 5–7 cover all 21 layouts, both weapon sets, saved outfits and protocol 25. [Upcoming milestones](design/roadmap.md#milestones) start with party modes.

## Playable features

| Area | Playable features |
| --- | --- |
| Multiplayer | Two to four seats, shared keyboard, gamepads, mixed local and LAN players, up to three bots with independent attack rates. Host authority, local prediction and reconnect-to-lobby flow. |
| Lobby | Join by input, eight cats with equal hitboxes, eight colours, individual player cursors, controller tabs, remapping, a live controller diagram and saved preferences. |
| Wardrobe | Five interchangeable visual layers, four extra voices and four winner poses. Four saved profiles and a temporary Guest. Equipped looks persist through LAN play, highlights and the podium. |
| Competition | Classic, Arms Race, Chaos, two victory conditions, selectable kits, ordered map rotations or full shuffle, animated podium, awards, skippable final knockout, manual highlight replay, running match wins, point totals and streaks until lobby return. |
| Movement | Air dash, wall cling and jump, slide, momentum jump, drop-through, fast fall and weapon recoil. Expanded adds head stomps, perfect catches, playing dead and lift crushes. |
| Weapons | Blaster, Bow, Bomb, Scatter, Double, Ricochet, Katana, Bat, Sticky and Grapple. Throw, catch, steal, slice shots and bat projectiles back. Expanded adds Boomerang Blade, Trash Can Lid, Rocket Launcher, Teleport Ball, Magnet Gun, Gravity Cannon, Electric Tuna and Bubble Gun. Charge the blade and ball for longer throws. Featured weapons arrive on the crown or in [prize boxes](design/phase5-plan.md#prize-boxes). |
| Arenas | 21 [layouts](playtesting.md#map-lab) with functional lifts, moving gear, portals, springs, fans, destructible sections, spills, collapsing stalls, vents, gravity zones, a train with exposed rails, DJ flame jets, a girder, ice floes, lightning, low-gravity water, waterfalls, snow, a lava raft with flying lava bombs, an asteroid shower and Lucky Freight’s two prize bays. Arena toys can be disabled. |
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

- [ ] Compare how often players run out of ammo on the three larger maps and the smaller arenas. Track whether a player can hold a crown spawn for the entire round.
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
