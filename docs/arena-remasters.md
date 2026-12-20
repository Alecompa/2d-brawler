# Arena remaster plan

- [x] Give each of the ten match arenas a distinct playable structure, a moving landmark or ambient animation and scenery that responds to attacks.
- [x] Design Sunset Relay as a pair of roof and hallway routes. Move the torii at Petal Pass into the gameplay layer and make its lintel walkable at any zoom.
- [x] Let attacks break props with material-specific fragments and sound. Keep the main routes stable. Synchronize destroyed objects in network matches.
- [x] Add a local single-player Map Lab with a launcher, free exploration, quick resets, map changes and weapon testing. Keep Claw Lab and competitive play available.
- [x] Verify layouts, effect timing, bots, the camera, multiplayer and controller navigation. Capture in-game previews.

## Solo playtest

On macOS open [Play Map Lab.command](../Play%20Map%20Lab.command), then press **Space**, **2** or **A / Start** to choose your device. The launcher expects Godot in `/Applications/Godot.app`. For other installations run `godot --path . -- --map-lab` from the project root.

In the regular lobby, join with one local input and leave bots out. Choose **Arena** and press **Start / Space**. **Shuffle** starts solo practice at Sunset Relay. Adding a second fighter brings back competitive play. **T / X** still opens Claw Lab.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Pick an arena | Esc → Lab arena, or F6 / F7 to cycle | Start → Lab arena |
| Restore the map, props and spawn | F8 | Start → Reset map |
| Change weapon | F9, Shift + F9 to reverse | Start → Lab weapon, left / right |
| Switch full map and follow | Esc → Lab camera | Start → Lab camera |
| Show hitboxes | Tab → Hitboxes | Back → Hitboxes |
| Return to Cat Select | Esc → Lobby | Start → Lobby |

The lab starts with a blaster and unlimited firing ammo. Throwing a weapon still releases it. Resetting restores your selected kit and clears debris. Knockouts return you home after 0.35 seconds. The counter tracks currently broken props. Repaired bolts become available again. Match scoring and round modifiers are suspended. Leave **Arena toys** on to see the props. **Combat → Sparks** controls fragments.

## Routes and interactions

The bright tops of platforms indicate one-way floors. Drop through with down and jump. See [the interactive arena guide](live-arenas.md) for moving floors, powered hazards, collapses and recovery routes.

| Arena | Try this |
| --- | --- |
| Sunset Relay | Hold jump from the motel passage to reach the balcony. Release and jump again for the roof. Shoot through a pane twice. Break the centre cell to put the FUSE sign to sleep. |
| Split Summit | Jump across the cable cars in the snow. Spot the tiny passengers and dive through the portals at street level. |
| High Voltage | Break a cell to stop its fan and turn the service lights red. Shoot the vending machine between the two supply crates. |
| Switchyard | Fight on suspended containers above the passing train. Dash into a crate or knock out a hovering drone. |
| Twin Peaks | Run across ramen shop awnings beneath floating lights and smash a steaming bowl. |
| Sky Market | Follow the blimp across the stalls. Drop to the long street for a crate on either side. |
| Neon Canyon | Switch to Follow, climb past the spillways and shatter the crystals above the industrial towers. |
| Petal Pass | Jump inward onto the lower crossbeam, then up onto the torii. Sprint along its lintel between the two lanterns. Look below the prayer rope for koi. |
| Cinder Pit | Lob an explosive into the bowl. Breaking an upper cell changes the jet on that side to smoke. |
| Orbit Nine | Bank shots through the glass. Break a cell to darken the solar array on that side. |

![The ten remastered arenas in Map Lab](previews/map-lab.png)

[Glass and power cell debris in Sunset Relay](previews/map-lab-city.png) · [Running along the torii at Petal Pass](previews/map-lab-torii.png)

## Destruction and verification

Glass absorbs the first ordinary shot. Thrown weapons continue through, and dashes, bat or katana swings and explosions can clear props. A crate ejects gear from the map's weapon pool unless One Shot is active. Cells, drones and crystals grant 35 charge when Overcharge is enabled and the attacker is alive and unboosted. Lanterns are cosmetic targets. In Twin Peaks, breaking a bowl leaves a slippery patch.

[Scenery data and collision](../code/gameplay/scenery.gd) place each prop by floor index and horizontal art pixel. [Districts](../code/rendering/districts.gd) and [locations](../code/rendering/locations.gd) use the same floor edges as the simulation. The server sends a broken-prop mask every snapshot in [protocol 9](network.md). The order of sockets must match across peers.

Run the [test commands](../README.md#tests) with Godot 4.7.2. The solo tests exercise both jumps at the motel, the walkable gate, attacks, respawn, resets and simulated pad navigation. The graphical tests capture animation, break effects and cleanup in all ten arenas. The three-guest test checks that each guest sees a host-side break and that returning to local play clears it. All 132 seeded bot rounds passed. Three consecutive loopback runs passed with a delayed, lossy mixed-seat session and a separate host with three guests. Physical controllers and separate computers still need a hands-on pass.
