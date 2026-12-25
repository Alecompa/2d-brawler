# Fuse Cats

![Fuse Cats pixel art title over the city](docs/previews/cover.png)

**One life, four cats, 21 arenas.** Catch a flying weapon, throw an empty gun or play dead under a bullet. Fight on the couch, over LAN or with Steam friends.

[**Download the game**](https://github.com/Alecompa/2d-brawler/releases) · [8-page rulebook](docs/manual/Fuse-Cats.pdf) · [Party Night & Solo guide](docs/manual/Fuse-Cats-Modes.pdf)

## Play a match

1. Download **Portable** for local or LAN play, or **Steam** for experimental friend invites. Extract the whole archive. Windows, Linux and macOS builds are available. Mac builds are ad hoc signed and may prompt Gatekeeper.
2. Choose **Versus**. Press **A** on a controller, **1** for WASD or **2** for arrows. Pick a cat with left/right and a colour with up/down.
3. Have friends join or add up to three bots with **Bots**. Pick maps in **Arena**, set the win condition in **Rules**, then press **Start / Space**.

For Steam, everyone needs the same build and Steam running. Choose **Network → Host on Steam → Invite friend**. Steam may show Spacewar because the playtest uses App ID 480. [Connection guide](docs/network.md)

## More ways to play

- **Party Night** — Pass a live bomb in Hot Potato, change the next round in Loser’s Pick or team up for two against two.
- **Solo** — Try 24 challenges, take on the eight-stop Arcade campaign or practise in Claw Lab and Map Lab.

## Default controls

| Action | Controller | WASD | Arrows |
| --- | --- | --- | --- |
| Move / aim | Stick or D-pad | WASD | Arrow keys |
| Jump | A | Space | Right Ctrl |
| Slide | Down while moving, or held as you land | S | Down arrow |
| Grab, catch or throw | Y | G | Semicolon |
| Walk backwards (air dash in Arcade and Challenges) | Hold LB | Left Shift | L |
| Glide | A again in the air, hold | Space | Right Ctrl |
| Fire / throw | X or RT / RB | H / F | Apostrophe / O |
| Meow | B | E | P |

Versus uses the [duel rules](docs/field-guide.md#duel-rules). Every match is saved as a small [replay](docs/playtesting.md#replays) you can watch from **Replays** on the home screen.

Change bindings in **Settings → Button mapping**. Open the **Controller guide** to see your layout.

## Run from source

Open [project.godot](project.godot) in Godot 4.7.2 and press **F5**. On macOS, [Play Fuse Cats.command](Play%20Fuse%20Cats.command) starts the game with Godot in Applications.

[Play Fuse Cats on Steam.command](Play%20Fuse%20Cats%20on%20Steam.command) starts the Steam edition the same way, with no build to export. It needs a Git clone, Python 3 and Steam open. On Linux and Windows run `python3 tools/desktop/play_steam.py`. Everyone has to be on the same commit without local changes. See the [Steam guide](docs/design/steam-playtest.md#play-from-the-checkout).

[Field guide](docs/field-guide.md) · [Next playtests](docs/roadmap.md) · [Tests](docs/playtesting.md#automated-checks) · [Headless modes](docs/headless.md) · [Builds](docs/design/builds.md)
