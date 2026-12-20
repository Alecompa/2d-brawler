# Interactive arena plan

This follow-up lives on `feature/arena-remasters`. The first remaster and saved bot difficulties are on main.

- [x] Give the host a simulation clock for moving surfaces, riders, loot, anchors and respawning sections. Share state with guests and retain static play via Arena toys.
- [x] Add boarding lifts, cable cars, powered fans, breakable cargo, noodle spills, collapsing awnings, counterweights, a breakable torii span, timed volcanic vents and low gravity.
- [x] Draw controls, warnings and feedback on the native grid. Give Map Lab a hint for each arena.
- [x] Exercise each interaction, bots at different pressures, controller and keyboard controls, reset, camera, graphics and network restoration.

## Solo route guide

Launch [Play Map Lab.command](../Play%20Map%20Lab.command) on macOS and choose a keyboard or pad. In the regular game, join alone, leave bots out, choose **Arena** and press **Start / Space**. **F6 / F7** cycle maps, **F8** restores everything and **F9** changes weapon. **Start / Esc** opens the same controls and the camera selector. The gold hint along the bottom describes each mechanic.

Turn **Rules → Arena toys** off to compare fixed routes without props, hazards or special traversal. The switch is shared with the host's **Settings → Party** page. Claw Lab stays a separate movement course.

| Arena | What to try | How to counter it |
| --- | --- | --- |
| Sunset Relay | Stand on the glowing lift arrows by the outer doors. A car rises from street level, pauses at each hallway and carries you onto the roof. | Jump out early or drop through. The car retracts empty. The spring still works. |
| Split Summit | Ride the centre cable car across the gap. Its drone and dispenser move with it. | Wait for the return trip or use the lower portals. |
| High Voltage | Jump from the marked fan grates for 34% more takeoff speed. | Break the cell on the same ledge. The fan stops and its arrows go dark. |
| Switchyard | Ride the freight shuttle. Hit the red bolt on either upper corner container with a weapon, dash or explosion. | Jump to another route before the deck drops. |
| Twin Peaks | Break a ramen bowl. Running through the spill forces a short skid in your travel direction. | Jump across or use the extra speed to reach the next ledge. |
| Sky Market | Land on either striped stall beside the central street. A flashing bar counts down 0.65 seconds. | Jump before it falls, or bait a pursuer onto the weakened stall. |
| Neon Canyon | Stand on one central lift to lower it and raise the opposite lift. | Occupy both to bring them back to level. Use Follow camera for a close view. |
| Petal Pass | Hit the red and gold seal to break the middle of the lower crossbeam. | The upper lintel and the two side approaches remain walkable. |
| Cinder Pit | Watch for a flashing warning. Cross above a jet during its burst to launch upward. The sides alternate. | Break the upper cell on that side to leave a smoking vent. |
| Orbit Nine | Jump through the beacons. Gravity in the blue zone falls to 43% for cats, arrows, explosives and thrown weapons. | Fast-fall to shorten the arc or aim from outside the zone. |

Broken sections lose collision immediately and return after four simulation seconds. Dotted lights show where the floor will return. The associated dispenser disappears with the floor. Restored sections can be broken again.

![Map Lab with the new arena mechanics](previews/live-arenas.png)

[Sunset Relay elevator](previews/live-elevator.png) · [Petal Pass during collapse](previews/live-collapse.png)

## Implementation and tests

[Map definitions](../assets/maps/mechanisms.gd) describe the routes, target ledges and lab hints. [Simulation](../code/gameplay/mechanisms.gd) uses a private copy of the floors per match. Indexed floors keep their identity throughout a round. Collision, grappling and bots use the active surfaces. Actors and decks interpolate between the same two simulation samples. [Rendering](../code/rendering/mechanisms.gd) draws arrows, lift cabs, rails, warnings and collapse debris.

Use protocol 9 on every computer. Protocol 8 on main cannot join this experiment. Each host snapshot includes simulation time, both elevator cycles, the counterweight offset, the section timers and the broken prop mask. Local input replay advances the mechanism clock. The next authoritative snapshot corrects the result.

Run `./tests/run.sh all` for [mechanism tests](../tests/mechanisms_tests.gd), the standard suite, graphics and loopback multiplayer. The tests cover boarding, rider alignment between physics ticks, moving gear and sticky grenades, drop-through, power cuts, destruction, repairs, gravity, static mode, all three bot levels, resets and guest collision. For a hands-on pass, try two controllers on opposite counterweights and compare remote riders on two separate computers.

### Verification record

Godot 4.7.2 completed 132 seeded bot rounds. In ten 15-second three-bot drills per level, Chill made 120 attacks, Normal 212 and Fierce 317. The camera test measured zero reversed frames at 2×, 3× and 4×. The lift test compared deck and rider alignment at five interpolation fractions. All three guests observed the moving freight deck, the lost collision over a broken container and a clean return to the lobby.
