# Optional tours and review tools

Use [Play Fuse Cats](../../Play%20Fuse%20Cats.command) for normal saves or [Map Lab](../../Play%20Map%20Lab.command) to practise. Import the project in Godot 4.7.2 before using these macOS shortcuts. Set `GODOT` if the executable is outside Applications.

| Shortcut | What to check | Review dashboard |
| --- | --- | --- |
| [Music Tour](Music%20Tour.command) | Five rounds with music, ambience and three bots | [Audio and animation](Review%20Audio%20and%20Animation.command) · [8744](http://127.0.0.1:8744/) |
| [Weapon Tour](Weapon%20Tour.command) | Twelve stops with all 18 weapons and Lucky Freight | [Combat](Review%20Combat.command) · [8745](http://127.0.0.1:8745/) |
| [Try Lobby Cards](Try%20Lobby%20Cards.command) | Two temporary players editing outfits | [Wardrobe](Review%20Wardrobe.command) · [8746](http://127.0.0.1:8746/) |
| [Arena Tour](Arena%20Tour.command) | Seven new locations and four variants | [Arenas](Review%20Arenas.command) · [8747](http://127.0.0.1:8747/) |

[Try Lucky Freight](Try%20Lucky%20Freight.command) opens solo practice with the Boomerang Blade and both boxes. Join with Space or pad A, then hold Fire or Throw. Press F8 to reset.

Run the corresponding Review shortcut before opening a port link. The local dashboards use Python 3. Generating audio and combat previews requires Pillow. Set `PYTHON` to the interpreter with Pillow installed. Arena clips require FFmpeg. Media and feedback stay in this checkout under `dist/phaseN/`. Stop the local server with Control+C.

From the project root, run `godot --path . --script tools/phase5_match.gd -- --duel 14 15` to pit Magnet against Gravity or replace `--duel 14 15` with `--catch` to practise a perfect catch. See [playtesting](../../docs/playtesting.md) for the other drills. Use `python3 -B tools/review/test_review.py --phase5` to check a prepared dashboard. Substitute the corresponding phase number for the others.
