# Illustrated manuals

[Core rules · 8 pages](Fuse-Cats.pdf) · [Party Night & Solo · 12 pages](Fuse-Cats-Modes.pdf)

![Both covers and the Arcade boss guide](preview.png)

Both PDFs are in reading order. Print with the booklet setting for two and three folded sheets respectively. The core booklet ends with a reusable scorecard. The companion covers Party Night, Challenges, Arcade, Steam and LAN.

## Rebuild

[booklet.py](booklet.py) embeds the original generated comic plates from [art](art/) alongside [Godot frames](frames/) and [arena previews](../previews/). The text, control table and scorecard remain selectable.

1. Use Python 3 with `reportlab`, `Pillow`, `pypdf` and `pypdfium2`.
2. Point `FUSE_FONTS` to a directory with `BebasNeue-Bold.ttf`, `SourceSans3-SemiBold.ttf`, `SourceSans3-Black.ttf` and `SourceSans3-BlackItalic.ttf`. The default is `/Library/Fonts`. The PDF embeds subsets of [Bebas Neue](https://github.com/dharmatype/Bebas-Neue) and [Source Sans 3](https://github.com/adobe-fonts/source-sans).
3. To refresh the lab map, run `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh only rendering/claw_lab --capture` and copy `claw-hybrid.png` from the temporary Fuse Cats user data folder to `docs/previews/claw-lab.png`.
4. For Party Night, run `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh only rendering/hot_potato rendering/losers_pick rendering/teams rendering/presets --capture` and copy the matching `hot-ready`, `hot-pass`, `pick-opening`, `teams-pairs`, `teams-podium` and `presets-preview` PNGs into `frames/`.
5. For Challenges, run `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh only rendering/pilot --capture` and copy the eight matching `pilot-*.png` files already listed in `frames/` from the temporary profile.
6. For Arcade, run `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh only rendering/arcade --capture` and refresh the four matching `delivery-*.png` files.
7. Run `python3 docs/manual/booklet.py` from the project root to build both booklets, check page counts and text, and render the preview. Check the arrows on page 6 after changing the Lucky Freight image.

## Reference shelf

These digitized manuals from Nintendo’s collections informed the page layouts. The illustrations and game captures depict Fuse Cats.

| Reference | What guided the design |
| --- | --- |
| [Kirby’s Adventure, p. 17](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NAAPE.pdf#page=17) | Give a single move a big, expressive character illustration. |
| [Super Mario World, p. 16](https://www.nintendo.co.jp/clvs/manuals/common/pdf/CLV-P-SAAAE.pdf#page=16) | Put the input beside its effect so players can try it immediately. |
| [Super Metroid, p. 15](https://www.nintendo.co.jp/clvs/manuals/common/pdf/CLV-P-SAAHE.pdf#page=15) | Set a game screen against character line art. |
| [F-ZERO, p. 8](https://www.nintendo.co.jp/clvs/manuals/common/pdf/CLV-P-SAABE.pdf#page=8) | Show what players see at the start alongside step-by-step directions. |
| [Super Mario Bros. 3, p. 6](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NAACE_en.pdf#page=6) | Use coloured callouts to locate important objects on a map. |
| [Balloon Fight, p. 2](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NAARE_en.pdf#page=2) | Keep a compact control table for players passing the pad. |
| [Castlevania, p. 5](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NABQE.pdf#page=5) | Pair button names with an actual controller view. |
| [Super C, p. 4](https://www.nintendo.co.jp/clv/manuals/en/pdf/CLV-P-NABVE_en.pdf#page=4) | Frame a small, well-chosen action screenshot next to the rule. |
| [Zelda II, Japanese edition, p. 22](https://www.nintendo.co.jp/clv/manuals/ja/pdf/CLV-P-HAASJ.pdf#page=22) | Compare different combat postures in separate pictures. |
