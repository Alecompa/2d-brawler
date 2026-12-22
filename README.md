# Fuse Cats

![Fuse Cats pixel art title over the city](docs/previews/cover.png)

**One life. Four cats. Twenty-one arenas.** Catch a weapon at the last instant, play dead under a bullet or ride the speaker above a burst of flame. Fight on a shared screen or a LAN, mix in three levels of bots, or practise solo.

[Illustrated rulebook](docs/manual/Fuse-Cats.pdf) · [Play with friends](docs/network.md) · [Party Night](#party-night) · [Arena guide](docs/playtesting.md#map-lab) · [Wardrobe unlocks](docs/field-guide.md#collection) · [Roadmap](docs/roadmap.md)

![Four cats duel above the floor jets at Neon Concert](docs/previews/concert.png)

## Play a match

[**Download Fuse Cats**](https://github.com/Alecompa/2d-brawler/releases) · New releases contain two editions for Windows x86-64, macOS Universal and Linux x86-64. Choose one archive for your platform and extract the whole folder. Everyone in a session needs the same edition and commit. Mac downloads are ad hoc signed and may be blocked by Gatekeeper.

- **Portable** runs local multiplayer, bots, training and LAN without Steam.
- **Steam** adds experimental friend invites. Launch Steam and Fuse Cats on all computers first. Choose **Versus** or a **Party Night** game, then **Network → Host on Steam → Invite friend**. Steam may show Spacewar because the test uses App ID 480. [Steam playtest guide](docs/design/steam-playtest.md#2--first-evening-with-friends)

For development snapshots, select a successful [Desktop builds run](https://github.com/Alecompa/2d-brawler/actions/workflows/desktop.yml) and extract the artifact and the archive inside. [Build and release guide](docs/design/phase11-plan.md#publish-a-release)

1. Launch the extracted game, or open [project.godot](project.godot) in **Godot 4.7.2** and press **F5**, or run `godot --path .` from this folder. On macOS, [Play Fuse Cats.command](Play%20Fuse%20Cats.command) uses Godot in Applications.
2. Choose **Versus**. Join with **A / Start** on a pad, **1 / Space** for WASD or **2** for arrows. Each friend joins on their own input. Choose a cat with **← / →** or **A / D** and a colour with **↑ / ↓** or **W / S**. Click a seat header to change input. Press **B** on the controller from a card to leave.
3. For bots, press **Y** or choose **Bots**. Pick **Chill**, **Normal** or **Fierce** with left/right and confirm **Add bot**. You can mix up to three, edit each one or remove it. Keyboard **B** adds a bot using the saved default and **-** removes the last one.
4. Open **Arena** to [preview the maps](docs/playtesting.md#arena-picker). Use **A / Enter** or click to add maps in play order. Select again to remove. **B / Esc** finishes the list. One pick loops that map. **All arenas** restores shuffle. **Rules** sets the mode and win condition. **Start / Space** plays. With one human and no opponents, **VS Bot** adds a bot and starts the match.

Before joining Cat Select, press **↑ / W** or push the **left stick up** to highlight **Back**. Move right for **Exit**. Confirm with **Enter / A**. Press **↓ / S** to reach the lower menu.

![Home menu with Versus, Party Night and Solo](docs/previews/home.png)

**Solo** opens [Claw Lab](#claw-lab), [Map Lab](docs/playtesting.md#map-lab), [Challenges](docs/field-guide.md#solo-challenges) and [Arcade](docs/field-guide.md#arcade). In **The Last Delivery**, choose your path at three forks, duel Zip and deliver the sunrise to unlock Night Shift. On macOS, [Play Arcade.command](Play%20Arcade.command) starts the campaign with a separate playtest profile.

**Solo → Challenges** has eight stages and 24 levels. Choose a first level, then earn gold to open the next level of that stage. Click the medal grid or use **Tab / pad Y** to change rows. Press **R / pad Back** to restart. Compare splits, five personal times and your best ghost. On macOS, [Play Challenges.command](Play%20Challenges.command) opens the picker from source with a separate playtest profile.

![Cat Select with a controller, WASD, a bot and an open seat](docs/previews/lobby.png)

In menus use the D-pad, left stick or arrows. **A / Enter** selects, **B / Esc** goes back and **LB / RB** or the bracket keys change tabs. In Cat Select press **A / Enter** to focus the menu. Open **Settings → Controller guide** to see your current bindings. Press a button to light it up. Choose **Button mapping** to swap controls.

**F4** opens the mixer. Adjust the music, weapons, effects, voices, ambience and menus separately. **Settings → Display** controls CRT, the camera, final replays, hit effects and controller rumble. Rumble starts off.

### Party Night

Choose **Party Night** on the home screen and pick a game. In Cat Select, join friends on the same screen or open **Network** for [LAN or Steam play](docs/network.md#party-night). Playing solo? Press **Space / Start** to jump in with bots.

| Game | How to play |
| --- | --- |
| **Hot Potato** | Touch another cat to pass the bomb. The seven-second fuse keeps burning. Last cat standing wins. |
| **Loser's Pick** | The first cat out has five seconds to change the next round. Move left or right and press Jump, or click a card. |
| **Teams** | Fight two against two, Sun against Moon. Press **T** or controller **X** to change sides. Play fills empty seats with bots. Friendly fire starts off. |

To save a favourite setup, press **P** or click the **right stick** in Party Night Cat Select. Choose one of three local slots and **Save here**. Next time, preview the rules and arena order, then choose **Apply**. Everyone keeps their own cat and controls. [Party rules and preset controls](docs/field-guide.md#party-night)

### Pick your rules

**Expanded** includes 18 weapons, perfect catches, head stomps, playing dead and lift crushes. Choose **Rules → Game set → Original** for ten weapons without the four tricks. In network play the host sets the rules. Every computer needs the same build.

### Race for a prize

![Lucky Freight with both parcel bays open](docs/previews/freight.png)

**Lucky Freight** opens with two striped loading bays. Grab a question-mark box and use **Throw** or **Fire**. It bursts on impact and drops a weapon anyone can take. Catch a flying box to keep it sealed. Backup weapons arrive after four seconds.

In Expanded, **Switchyard** and **Sky Market** each get one opening box. Other arenas feature at most one special weapon on the crown. [See the arena pools](docs/field-guide.md#weapon-rotation).

### Dress your cat

Click **Wardrobe** on your card or press **C** for WASD, **K** for arrows or **LS** on your controller. Use up/down to change category and left/right to preview an item. Equip with **C / K / A** or cancel with **Q / Slash / B**. Everyone can edit at once. Four local profiles save progress. Guest is temporary.

![Two simultaneous wardrobe edits with a starter outfit and a locked preview](docs/previews/wardrobe.png)

## Default controls

![Live controller guide with current bindings around the cat gamepad](docs/previews/controller-guide.png)

| Action | Keyboard 1 | Keyboard 2 | Controller |
| --- | --- | --- | --- |
| Move | A / D | ← / → | Stick or D-pad |
| Aim up | W | ↑ | Stick or D-pad up |
| Jump | Space | Right Ctrl | A |
| Air dash | Left Shift | L | LB |
| Slide while running | S | ↓ | Down |
| Fast fall after the apex | Hold S | Hold ↓ | Hold down |
| Wall cling | Hold toward wall | Hold toward wall | Hold toward wall |
| Wall jump | Space at wall | Right Ctrl at wall | A at wall |
| Drop through a ledge | S + Space | ↓ + Right Ctrl | Down + A |
| Grab, swap, drop, steal or catch | G | Semicolon key | Y |
| Fire, swing or grapple | H | Apostrophe | X or RT |
| Throw held weapon | F | O | RB |
| Meow | E | P | B |

Up aims. Either Shift or Ctrl key works for its assigned action. **F5** now opens movement tuning. If you previously used F5, that action moves to its default key or an unused key. Check **Settings → Button mapping** to see the replacement.

In **Expanded**, tap Grab just before a thrown weapon lands for a faster return. Hold Down as you descend to stomp. Hold Down and press Meow to play dead, then release Meow to spring up. Step off the striped floor when a Sunset Relay lift flashes.

Hold Fire or Throw with the **Boomerang Blade** or **Teleport Ball**. Release to launch. A tap keeps the normal distance. Hold for 0.7 seconds for twice the reach. The blade comes back to the release point and can hit you.

The last shot from a gun ends with a double click. A pink **0** means the weapon is empty. Throw it at a rival or grab a replacement. Pressing Fire again gives a short dry click.

Hold jump for height. Aim up while moving to shoot diagonally. **Start / Esc** pauses local play. Choose **Lobby** from Pause or the podium to leave. **F10** opens settings. For network play, the host controls the match and guests can open their own settings with Start.

![A rocket explodes over Sunset Relay](docs/previews/sunset.png)

## Scoring and rematches

**Classic** starts empty-handed by default. **Arms Race** advances each winner's starting weapon. **Chaos** rolls a modifier every round from your glitch pool.

Choose a race to **1–15 wins** or the highest score after **1–15 rounds**. The default is first to five. Draws count as rounds and give no points. Ties for first go to overtime.

The final knockout plays once in slow motion. Skip with a click, **Enter**, **Space**, **Esc** or controller **A**, **B** or **Start**. Open **Replay** on the podium for one highlight per round, including direct rematches. Hold **← / →**, **LB / RB** or the on-screen buttons for 0.45 seconds to switch clips. Release before stepping again. The latest 64 clips stay on this device until you return to the lobby.

The podium shows each cat's round points, match award, match wins and total points. In Teams the winning pair shares a single match win and both cats wear crowns. The streak counts consecutive match victories by the champion. **Rematch** keeps the series going. **Lobby** clears the series.

![Four animated podium places with scores after three matches](docs/previews/podium.png)

## Claw Lab

![Underground training arena with two lifts, three weapon racks and a full-width shooting range](docs/previews/claw-lab.png)

Choose **Solo → Claw Lab** to practise alone. For up to four players, join **Versus**, add friends or bots, then press **T** or controller **X** in Cat Select. In a [LAN session](docs/network.md), the host starts the lab.

- **Shoot** · Stand still on the spawn deck and press **Down + Jump**. Aim past the moving pink targets to hit a red bullseye at the far end. Each cat has a hit counter and respawns immediately.
- **Climb** · Hold Jump to reach a cyan step, then jump back to the armory. The three racks stock all 18 weapons in Expanded. Ride a lift up to the moving shuttle.
- **Practise a catch** · In Solo, use **Pause → Partner → Pitch**. Tap Grab just before the weapon hits. Try the other [training drills](docs/playtesting.md#claw-lab) or see page 4 of the [rulebook](docs/manual/Fuse-Cats.pdf).

## Explore the game

| [Midnight Express](docs/playtesting.md#map-lab) | [Dark Orbit](docs/playtesting.md#map-lab) |
| --- | --- |
| ![Chase on the train roof](docs/previews/train.png) | ![A falling asteroid over the lower bridge](docs/previews/dark-orbit.png) |

- [Playtesting](docs/playtesting.md) covers Map Lab, Claw Lab, party rules, controller settings and debugging.
- [Field guide](docs/field-guide.md) covers weapon pools, counters, tricks and outfit unlocks.
- [Automated checks](docs/playtesting.md#automated-checks) run with `./tests/run.sh` for quick feedback, `./tests/run.sh affected` for changed areas, `./tests/run.sh all` before merging and `./tests/run.sh soak` for extended balance testing.
- [Code map](AGENTS.md#where-a-change-belongs) links gameplay, tuning, network snapshots and effects to their source files. The [contributor guide](AGENTS.md#verification) explains how to add tests.

## Instruction booklet

[![Fuse Cats booklet cover and sample pages](docs/manual/preview.png)](docs/manual/Fuse-Cats.pdf)

[Read or print the sixteen-page PDF](docs/manual/Fuse-Cats.pdf) · [Illustrations, sources and printing notes](docs/manual/README.md)

## Connection check

In a Steam or LAN match, tap **Select / View / Back** or **Tab** to toggle the player list with ping and connection bars. Use **Settings → Display → Debug text → Network stats** for live delivery stats. **F2** or **N** opens [network diagnostics](docs/network.md#network-diagnostics).

## Development roadmap

**Phase 8 adds [Party Night](docs/design/phase8-plan.md)** with Hot Potato, Loser’s Pick, Teams and three saved setups. Use the same game revision on all LAN computers. Older protocol 28 builds lack the Party Night modes.

[Phase 9](docs/design/phase9-plan.md) adds Solo Challenges. [Arcade](docs/design/phase10-plan.md) adds The Last Delivery. [Phase 11](docs/design/phase11-plan.md) adds private Steam invitation tests alongside [local and LAN play](docs/network.md).

See the [roadmap](docs/roadmap.md) for milestones and the [idea backlog](docs/design/ideas.md) for future experiments.

[![Fuse Cats development phases from movement through online play](docs/previews/fuse-cats-roadmap.png)](docs/previews/fuse-cats-roadmap.png)
