# Fuse Cats development plan

The design goals are fast traversal, readable chain reactions and room for players to master tricks. Checked entries are playable. Unchecked entries are ideas, including extensions to features that already exist. Revisit these boxes and the verification notes when shipping a feature.

## Phase 1 — movement

- [x] Air dash, neon echoes, wall cling and wall jump
- [x] Slide under fire, fast fall and momentum jumps
- [x] Weapon recoil for traversal
- [x] Landing particles and movement poses
- [x] Live movement switches, sliders and defaults
- [x] Claw Lab with instant respawns, bots and multiplayer

See the [Phase 1 record](phase-1.md) for design choices and tests.

## Phase 2 — combat

Keep movement inputs intact. Use grab for stealing and timed catches, a dedicated throw button and fire for weapon actions. Preserve the existing four weapons. Test the new set in training and normal rotation. Extend host authority, guest prediction, bots and tuning together.

- [x] Throw weapons with impact damage, spin and recoverable ammo
- [x] Steal at close range with a cooldown and catch incoming weapons
- [x] Double-barrel shotgun with two shots and strong recoil
- [x] Ricochet rifle with three banks and self-hit risk
- [x] Cyber katana with lunge and bullet slicing
- [x] Baseball bat with knockback and returns
- [x] Sticky grenades with timed detonation
- [x] Grappling hook for traversal and pulling items
- [x] Expressive cat animations, reactive particles and hit feedback
- [x] Host-timed slow motion on final elimination
- [x] Combat controls in training, bots and network tests

## Phase 3 — identity

- [x] Overcharge from dashes, wall jumps, slide dodges, catches, steals and deflections. Three seconds of glowing ears, echoes, faster dashes, larger jumps, quicker handling and stronger throws. Keep one-hit eliminations.
- [x] Interactive spring, portals and a breakable vending machine on three existing stages
- [x] Optional System Glitch every four or five rounds, six selectable modifiers, visual transition and music pitch changes
- [x] Eight selectable cats with identical abilities and hitboxes
- [x] Ghost flight, follow mode, heart emotes, voices, trails and optional pickup nudges
- [x] Podium, match awards and a local highlight replay
- [x] Adaptive music and eight meow pitches
- [x] Settings, controller guide, gameplay remapping and directional navigation

See the [Phase 3 record](phase-3.md) for what shipped, controls and tests.

## Lobby and themed arenas

- [x] Input-driven title, zero default seats, four live cards, eight colours and independent device controls
- [x] Host-authoritative guest cat and colour choices, stable identity after a player leaves
- [x] First-arena picker, ten-stage rotation and themed dispenser refills
- [x] Petal Pass with bows and katanas, Cinder Pit with explosives and Orbit Nine with ricochet rifles and grapples
- [x] Scenery, platform art, parallax, drifting petals, embers, meteor trails and docking jets

See the [implementation notes and in-game previews](lobby-and-arenas.md) and [polish and particle checklist](polish.md).

## Idea bank

### Movement and tricks

- [ ] Downward pounce that disarms a target
- [ ] Universal timed parry that sends a projectile back
- [ ] Cat reflexes to flatten, play dead, slide off a ledge and spring up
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

- [ ] Bullet Train with low signs, Neon Laundromat launchers and Voltage District warning cables
- [ ] Skyline Express flying cars, destructible Reactor Core and Data Centre teleporters
- [ ] Rooftop Ramen with explosive stoves, Gravity Lab zones outside Orbit Nine and Waste Processing conveyors and crushers
- [ ] Nightclub beat platforms, Neon Pinball bumpers and Satellite Station low gravity and thrusters
- [x] [Map Lab and the first arena remaster pass](arena-remasters.md) across all ten arenas. Shattering glass, breakable supply crates, power cells, crystals, drones, lanterns and noodle bowls.
- [ ] Explosive barrels, falling neon signs and additional vending machine locations. Keep structural platforms intact.

### System Glitch pool

- [x] Moon Cats, Infinite Ammo, One Shot, Sword Night, 130% Hyperdrive and Random Kit
- [ ] Bullet Hell doubles shots, Tiny Trouble halves size and Big Heads enlarges hitboxes
- [ ] Rising Hot Floor and mirrored layout
- [ ] Bomb Delivery and universal Ricochet Madness
- [ ] Invisible Cats when stationary and Musical Guns swapping every four seconds
- [x] Enable modifiers individually in the lobby or debug menu

### Characters and animation

- [x] Byte, Miso, Vex, Pip, Ghost, Tank, Nori and Pixel with distinctive pixel accessories
- [ ] Expanded sprites with an oversized jacket for Pip and a flowing scarf for Miso
- [ ] Translucent tail for Ghost and full industrial armour for Tank
- [x] Ears flatten at speed, tail follows vertical motion and fur rises near grenades
- [ ] Tail leans with horizontal acceleration
- [x] Idle paw licks, wide falling eyes, happy catches, victory dances and little ghost cats
- [ ] Look toward approaching enemies
- [x] Synth cues for swings, returns, banks, grabs, hook and sticky contact
- [ ] Unique report for each gun, bass hit on round start and a music filter on the last knockout
- [ ] Explore 45–65 ms hit stop, 1–3 pixel camera shake, falling magazines and floating skulls
- [x] Bouncing shell casings, muzzle flashes, neon projectile trails, player-colour sparks and knockout faces

### Modes and awards

- [x] Classic one-life rounds and continuous training with selectable kits and bots
- [ ] Nine Lives across rounds, Gun Ladder, 30-second Crown Chase and 2v2 teams
- [x] Chaos with a modifier every round and Arms Race with score-based starting weapons
- [ ] King of the Rooftop moving zone, Hot Potato and Juggernaut
- [x] Trigger Happy for attacks, Street Samurai for melee, Thief for steals and Parkour Master for wall jumps
- [x] Wrong Button for self-eliminations, Pacifist for zero attacks, Return to Sender for reflected kills, Catastrophe for explosions and Cat Choir for meows
- [ ] Friendly Fire for accidental team kills when teams are implemented

## Phase 2 implementation record

Initial plan recorded before gameplay changes. Replaced the proposed grab and fire chord with an independent throw action to avoid accidentally dropping or firing a weapon. The new simulation covers six weapons, catches, steals, impact damage, grappling to ledges or walls and pulling pickups. Art and audio include distinct sprites, swing arcs, blinking fuses, cat reactions and bouncing particles. The first 96 seeded bot matches all finished. Validate each increment against the existing movement, camera, audio, local and network suites.

### Combat integration and verification

- Added all ten starting pickups to Claw Lab. The combat page supports 13 tuning rows, grouped switches, kit cycling, keyboard shortcuts and controller navigation. The hook uses the existing weapon slot and reels toward a point or fetches a pickup. Free swinging remains in the idea bank.
- A timed catch initially lost priority to floor pickups. The grab check now tests the incoming trajectory first. Added regression cases for that interaction and for transferring a sticky grenade from a pickup to its new owner.
- Added idle grooming, ear and tail motion, wide eyes, happy catches, a victory bounce and cosmetic ghosts. Projectiles and impacts drive sparks and shell casings. Explosions push nearby particles. The host locks the score before the slow-motion finish.
- Godot 4.7.2 passed gameplay, movement, combat, audio, camera, rendering, CRT and zoom checks. All 96 seeded bot matches completed. Separate combat checks exercised every new starting kit and all 13 controller adjustments.
- Protocol 4 carries the throw action, combat state and tuning. The mixed-seat localhost test passed with 50 ms outgoing delay and 10% loss on each endpoint. It checked the guest throw and synchronized finish. A host with three guests reached 962 bytes of compressed snapshot payload in the final run. Controllers were simulated and separate computers remain untested.

See the [combat drills](playtesting.md#combat) for controls and examples.

## Lobby match setup

- [x] Add host controls for Classic, Arms Race and Chaos, starting gear, party rules and the win condition.
- [x] Keep first to five as the default. Support a fixed round count with overtime until a unique leader emerges.
- [x] Show the host's selections to guests and carry them into gameplay, results and rematches.
- [x] Add Back to title and confirmed Exit actions with keyboard, controller and pointer navigation.
- [x] Verify scoring, local bots, training, network play, display and navigation.

### Remaster follow-up

- [x] Main release includes the first remaster, three saved host bot levels, a twelve-pose run cycle, synchronized camera sampling, [contributor notes](../AGENTS.md) and a single test runner.
- [x] [Experimental branch](live-arenas.md) includes rideable structures, destructible sections and distinct gameplay on each match arena, including solo drills and network verification.
