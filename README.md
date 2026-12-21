# Fuse Cats

![Fuse Cats — two rival cats face off above the neon skyline](docs/previews/cover.png)

**One life. Four cats. Twenty layouts.** Win a round by being the last cat standing. Race for the crowned weapon, drop a bridge under a rival or catch a thrown weapon and send it back. Play on one machine, over a LAN or against bots.

**Phase 7 · World expansion is complete.** [Play Phase 7.command](Play%20Phase%207.command) starts a ten-round tour of the six new locations and four variants with three bots. Join with **Space** or **A**. For clips, solo drills and optional feedback, run [Review Phase 7.command](Review%20Phase%207.command) and visit the [local dashboard](http://127.0.0.1:8747/). See the [world expansion plan](docs/design/phase7-plan.md).

**Phase 6 · Wardrobe complete.** [Try mixing outfits on two lobby cards](Try%20Lobby%20Cards.command) with temporary profiles. Start [Review Phase 6.command](Review%20Phase%206.command) and open the [collection](http://127.0.0.1:8746/) for all eight looks and a short unlock match. These previews leave real saves untouched.

In Cat Select click **Wardrobe**, press **C** for WASD, **K** for arrows or click the **left stick**. Up/down changes category and left/right picks an item. Clicking LS also advances a category. Equip with C, K or pad A. Cancel with Q, slash or pad B. See the [unlock goals](docs/design/phase6-plan.md#collection) and [playtest guide](docs/playtesting.md#phase-6-wardrobe-drills).

**Phase 5 · Final review** on `codex/phase-5-playground`. Run [Review Phase 5.command](Review%20Phase%205.command) and open the [dashboard](http://127.0.0.1:8745/). Batch 7 has five GIFs, a [ten-arena tour](docs/playtesting.md#phase-5-weapon-tests), custom duels and [bot results](docs/design/weapon-interactions.md#final-balance-pass). For a quick first-to-three with three bots, run [Play Phase 5.command](Play%20Phase%205.command).

**Rules → Game set** defaults to **Expanded** on this branch. It adds Boomerang Blade, Trash Can Lid, Rocket Launcher, Teleport Ball, Magnet Gun, Gravity Cannon, Electric Tuna, Bubble Gun and four tricks. Choose **Original** for the ten-weapon pool without the tricks. The host chooses for everyone.

**Phase 4 is live.** Five new chiptunes join the shuffle. Each cat has a voice, close calls make ears twitch and the last knockout gets a skippable replay.

**Quick playtest on macOS** — Run [Play Phase 4.command](Play%20Phase%204.command) for five rounds against three bots. For a single round or the lobby, start [Review Phase 4.command](Review%20Phase%204.command), open the [local dashboard](http://127.0.0.1:8744/) and choose **Playtest**. These shortcuts launch the local Godot project with separate preferences.

[Playtest guide](docs/playtesting.md) · [Roadmap](docs/design/roadmap.md) · [Phase 5 plan](docs/design/phase5-plan.md) · [Design notebook](docs/design/ideas.md)

## Play a match

1. Open [project.godot](project.godot) in **Godot 4.7.2** and press **F5**, or run `godot --path .` from this folder. On macOS, [Play Fuse Cats.command](Play%20Fuse%20Cats.command) uses Godot in Applications.
2. Join with **A / Start** on a pad, **1 / Space** for WASD or **2** for arrows. Each friend joins on their own input. Choose a cat with **← / →** or **A / D** and a colour with **↑ / ↓** or **W / S**. Click a seat header to change input. Press **B** on the controller from a card to leave.
3. For bots, press **Y** or choose **Bots**. Pick **Chill**, **Normal** or **Fierce** with left/right and confirm **Add bot**. You can mix up to three, edit each one or remove it. Keyboard **B** adds a bot using the saved default and **-** removes the last one.
4. Open **Arena** to [preview the maps](docs/playtesting.md#arena-picker). Use **A / Enter** or click to add maps in play order. Select again to remove. **B / Esc** finishes the list. One pick loops that map. **All arenas** restores shuffle. **Rules** sets the mode and win condition. **Start / Space** plays. With just one human and no bots, Play opens Map Lab.

![Four seat lobby with individual controls and coloured button prompts](docs/previews/lobby.png)

In menus use the D-pad, left stick or arrows. **A / Enter** selects, **B / Esc** goes back and **LB / RB** or the bracket keys change tabs. In Cat Select press **A / Enter** to focus the menu. Open **Settings → Controller guide** to see your current bindings. Press a button to light it up. Choose **Button mapping** to swap controls.

**F4** opens the mixer. Adjust the music, weapons, effects, voices, ambience and menus separately. **Settings → Display** controls CRT, the camera, final replays, hit effects and controller rumble. Rumble starts off.

## Default controls

![Live controller guide with current bindings around the cat gamepad](docs/previews/controller-guide.png)

| Action | Keyboard 1 | Keyboard 2 | Controller |
| --- | --- | --- | --- |
| Move | A / D | ← / → | Stick or D-pad |
| Jump | W | ↑ | A |
| Air dash | R | Semicolon key | LB |
| Slide while running | S | ↓ | Down |
| Fast fall after the apex | Hold S | Hold ↓ | Hold down |
| Wall cling | Hold toward wall | Hold toward wall | Hold toward wall |
| Wall jump | W at wall | ↑ at wall | A at wall |
| Drop through a ledge | S + W | ↓ + ↑ | Down + A |
| Grab, swap, drop, steal or catch | E | Comma | X |
| Fire, swing or grapple | F | Period | RT or RB |
| Throw held weapon | X | Apostrophe | B |
| Meow | Z | Right bracket | Y |
| Aim up | Q | Slash | Stick or D-pad up |

In **Expanded**, tap Grab just before a thrown weapon lands for a faster return. Hold Down as you descend to stomp. Hold Down and press Meow to play dead, then release Meow to spring up. Step off the striped floor when a Sunset Relay lift flashes.

The last shot ends with a double click. A pink **0** means the weapon is empty. Throw it at a rival or grab a replacement. Pressing Fire again gives a short dry click.

Hold jump for height. Aim up while moving to shoot diagonally. **Start / Esc** pauses local play. **F10** opens settings. For network play, the host controls the match and guests can open their own settings with Start.

![Four cats fighting above the streets of Sunset Relay](docs/previews/sunset.png)

## Scoring and rematches

**Classic** starts empty-handed by default. **Arms Race** advances each winner's starting weapon. **Chaos** rolls a modifier every round from your glitch pool.

Choose a race to **1–15 wins** or the highest score after **1–15 rounds**. The default is first to five. Draws count as rounds and give no points. Ties for first go to overtime.

The final knockout plays once in slow motion. Skip with a click, **Enter**, **Space**, **Esc** or controller **A**, **B** or **Start**. Open **Replay** on the podium for one highlight per round, including direct rematches. Hold **← / →**, **LB / RB** or the on-screen buttons for 0.45 seconds to switch clips. Release before stepping again. The latest 64 clips stay on this device until you return to the lobby.

The podium shows each cat's round points, match award, match wins and total points. The streak counts consecutive match victories by the champion. **Rematch** keeps the series going. **Lobby** clears the series.

![Four animated podium places with scores after three matches](docs/previews/podium.png)

## Development roadmap

[![Fuse Cats roadmap showing the playable game and the proposed weapons, wardrobe, arenas, party modes, solo challenges, arcade and online release](docs/previews/fuse-cats-roadmap.png)](docs/previews/fuse-cats-roadmap.png)

## Guides

- [Phase 4 tour](docs/design/phase4-review.md) lists the five arena and music pairings, review clips and local dashboard controls.
- [Playtesting](docs/playtesting.md) covers Map Lab, all twenty layouts, Claw Lab, weapons, diagnostics and tuning.
- [Play with friends](docs/network.md) covers LAN, private networks, hosting and connection checks.
- [Features and ideas](docs/roadmap.md) lists what's playable and what to try next.
- [Contributor guide](AGENTS.md) maps the code and explains the simulation, graphics and network tests.
