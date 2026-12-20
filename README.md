# Fuse Cats

![Fuse Cats — two rival cats face off above the neon skyline](docs/previews/cover.png)

**One life. Four cats. Ten arenas.** Win a round by being the last cat standing. Race for the crowned weapon, drop a bridge under a rival or catch a thrown weapon and send it back. Play on one machine, over a LAN or against bots.

[Phase 4 playtest and asset review](docs/design/phase4-review.md) · [Development roadmap](docs/design/roadmap.md) · [Design notebook](docs/design/ideas.md)

## Play a match

1. Open [project.godot](project.godot) in **Godot 4.7.2** and press **F5**, or run `godot --path .` from this folder. On macOS, [Play Fuse Cats.command](Play%20Fuse%20Cats.command) uses Godot in Applications.
2. Join with **A / Start** on a pad, **1 / Space** for WASD or **2** for arrows. Each friend joins on their own input. Left/right changes cat, up/down changes colour. Click a seat header to change input. Press **B** on the controller from a card to leave.
3. For bots, press **Y** or choose **Bots**. Pick **Chill**, **Normal** or **Fierce** with left/right and confirm **Add bot**. You can mix up to three, edit each one or remove it. Keyboard **B** adds a bot using the saved default and **-** removes the last one.
4. Open **Arena** to [preview the maps](docs/playtesting.md#arena-picker). Use **A / Enter** or click to add maps in play order. Select again to remove. **B / Esc** finishes the list. One pick loops that map. **All arenas** restores shuffle. **Rules** sets the mode and win condition. **Start / Space** plays. With just one human and no bots, Play opens Map Lab.

![Four seat lobby with individual controls and coloured button prompts](docs/previews/lobby.png)

In menus use the D-pad, left stick or arrows. **A / Enter** selects, **B / Esc** goes back and **LB / RB** or the bracket keys change tabs. In Cat Select press **A / Enter** to focus the menu. **Settings** includes remapping, a live controller guide, audio, CRT, camera and the default bot level.

## Default controls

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

Hold jump for height. Aim up while moving to shoot diagonally. **Start / Esc** pauses local play. **F10** opens settings. For network play, the host controls the match and guests can open their own settings with Start.

![Four cats fighting above the streets of Sunset Relay](docs/previews/sunset.png)

## Scoring and rematches

**Classic** starts empty-handed by default. **Arms Race** advances each winner's starting weapon. **Chaos** rolls a modifier every round from your glitch pool.

Choose a race to **1–15 wins** or the highest score after **1–15 rounds**. The default is first to five. Draws count as rounds and give no points. Ties for first go to overtime.

The podium shows each cat's round points, match award, match wins and total points. The streak counts consecutive match victories by the champion. **Rematch** keeps the series going. **Lobby** clears the series. Choose **Replay** to watch the highlight when available.

![Four animated podium places with scores after three matches](docs/previews/podium.png)

## Guides

- [Playtesting](docs/playtesting.md) covers Map Lab, all ten routes, Claw Lab, weapons, diagnostics and tuning.
- [Play with friends](docs/network.md) covers LAN, private networks, hosting and connection checks.
- [Features and ideas](docs/roadmap.md) lists what's playable and what to try next.
- [Contributor guide](AGENTS.md) maps the code and explains the simulation, graphics and network tests.
