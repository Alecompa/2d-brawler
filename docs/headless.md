# Headless modes

Three windowless modes reuse the game for automation. They start from the main scene rather than a test script, so exported builds include them too. Game options follow `--`. None of them saves preferences, wardrobe profiles or unlocks. The first two use default settings.

| Mode | Use it for | Pace |
| --- | --- | --- |
| [Bot matches](#bot-matches) | Balance checks across many bot-only Versus matches | Roughly 40 to 70 times real time on a desktop CPU |
| [Agent](#agent) | Scripted playtests and AI agents that play the real game | Lockstep, as fast as the client sends steps |
| [Replay](#replay) | Read what happened in a recorded match | A round in about a second |

JSON uses simulation units: four per art pixel, x to the right and y downward. Player ids start at 0, so seat P1 or B1 is id 0.

## Bot matches

```sh
godot --headless --path . -- --bot-matches --matches 100 --players 4 --levels fierce,normal --out /tmp/fierce.json
```

Each match follows the game's flow on the bare simulation: rounds continue until one seat reaches the win target. Bots are dealt fresh each round, as in the game. A round that passes `--round-limit` is a timeout and scores nobody. The same options replay the same matches.

| Option | Default | Meaning |
| --- | --- | --- |
| `--matches N` | 10 | Matches to play. Match k uses seed + k. |
| `--players N` | 2 | Bots per match, 2 to 4. |
| `--levels LIST` | normal | Levels per seat: `chill`, `normal`, `fierce` or 0 to 2. A shorter list repeats its last level. |
| `--arenas LIST` | all | Names or numbers in rotation order, such as `"Sunset Relay,Switchyard"`. `all` shuffles every competitive arena like the game. |
| `--wins N` | 5 | Round wins that take a match. |
| `--seed N` | 1 | Seed of the first match. |
| `--round-limit S` | 120 | Simulated seconds before a round times out. |
| `--max-rounds N` | 60 | Rounds before an undecided match stops. |
| `--classic` | off | Classic rules instead of Expanded. |
| `--out PATH` | `user://bot-matches.json` | JSON report. The summary prints the absolute path. |
| `--quiet` | off | Print only the summary. |

The summary prints match and round wins, knockouts and deaths per seat, draws, timeouts and the longest round with its seed. The report adds:

- `matches[].rounds[]`: arena, winner (-1 for a draw or timeout), length in seconds and every knockout with `victim`, `by` and `cause`. Causes are `weapon`, `melee`, `return` (a returned shot), `self` and `stage` (falls and hazards).
- `matches[].stats[]`: the party counters behind the podium awards, such as attacks, steals and wall jumps.
- `summary.arenas`: rounds, average length and timeouts per arena.

Compare two reports to judge a balance change. Keep everything but the change identical, including the seed.

## Agent

The agent mode plays the real game scene, with its round flow, podium and rendering. The match only advances when a client sends `step`, so a slow client never misses a frame. Seat P1 is the agent and bots fill the other seats. The same seed and the same steps replay the same match.

The [client](../tools/fuse_agent.py) uses only the Python standard library. It starts the game in the background and sends one command per call:

```sh
python3 tools/fuse_agent.py launch -- --opponents 2 --levels chill,fierce --arenas "Sunset Relay" --seed 7
python3 tools/fuse_agent.py step --ticks 600 --until play --brief
python3 tools/fuse_agent.py step right jump --ticks 12 --brief
python3 tools/fuse_agent.py state
python3 tools/fuse_agent.py quit
```

From Python, keep one connection open:

```python
import sys
sys.path.insert(0, "tools")
from fuse_agent import Agent

with Agent() as game:
    game.step(ticks=600, until="play")
    game.step(["left"], ticks=8)
    game.step(["grab"])
    game.step([])
    reply = game.step(["right", "fire"], ticks=2)
    print(reply["events"], reply["state"]["players"][0])
```

### Game options

| Option | Default | Meaning |
| --- | --- | --- |
| `--port N` | 28742 | TCP port on 127.0.0.1. `0` picks a free port, which the game prints as `FUSE_AGENT_READY <port>`. |
| `--opponents N` | 1 | Bot opponents, 1 to 3. |
| `--levels LIST` | normal | Levels per opponent. |
| `--arenas LIST` | all | Rotation, as for bot matches. |
| `--wins N` | 5 | Round wins that take the match. |
| `--seed N` | 1 | Match seed. |
| `--classic` | off | Classic rules instead of Expanded. |

The client's `launch` adds `--headless`. Use `launch --xvfb` on Linux for a hidden display or `launch --window` for a real window. Screenshots need one of these. Set `FUSE_AGENT_PORT` or `--port` to run several games. Set `GODOT` if the executable is not on your PATH.

### Commands

Send one JSON object per line and read one reply line. Every reply has `ok`. A refused command has `error` and changes nothing.

| Command | Fields | Reply |
| --- | --- | --- |
| `state` | | `state` |
| `step` | `keys` (list), `ticks` (1 to 7200, default 1), `until` (optional mode) | `stepped`, `events`, `state` |
| `map` | | `map` with `bounds`, `ledges` and moving `surfaces`, each `[left x, top y, right x]` |
| `screenshot` | `path` (default `user://agent-<tick>.png`) | `path` and `size` of the saved window |
| `restart` | `seed` (optional, keeps the last seed) | `state` of a new match with the same settings |
| `help` | | Commands, keys and modes |
| `quit` | | Closes the game after replying |

Keys are `left`, `right`, `up`, `down`, `jump`, `grab`, `fire`, `dash`, `throw` and `meow`. They are held for every tick of the step. A press happens when a key appears that the previous tick did not hold, so release with an empty `keys` list before pressing again. The game runs at 120 ticks per second.

`state` reports `mode` (`ready`, `play`, `result`, `pick` or `over`), `round`, `scores`, `wins_needed`, `round_winner`, `champion` and the `arena`. Each player lists position, velocity, facing, weapon, ammo, aim and flags such as `on_ground`, `dashing` and `stunned`. `loot` lists pickups and whether they are ready. `shots` lists live projectiles with their owner. `events` lists what happened during the step, such as `fire`, `grab`, `jump` and `ko`, with the tick and player.

## Replay

```sh
godot --headless --path . -- --replay
godot --headless --path . -- --replay --file 12 --round 3 --from 10 --to 16 --every 0.1
xvfb-run godot --path . -- --replay --file 12 --round 3 --from 14 --to 15 --pictures /tmp/round-3
```

The game saves [a replay](playtesting.md#replays) of every match. This mode prints one as JSON, one object per line. Without `--round` it lists the rounds with their arena, seats, length, knockouts and marks. With a round it prints the cats, shots and loose weapons at each interval. Button changes, events and marks have their own rows at the exact time, in seconds from the start of the round.

| Option | Default | Meaning |
| --- | --- | --- |
| `--file` | `latest` | `latest`, a replay number or a `.fuse` path |
| `--folder` | `user://replays` | Where to look for recordings |
| `--round` | `0` | The round to follow, 0 lists all of them |
| `--from`, `--to` | whole round | Part of the round, in seconds |
| `--every` | `0.25` | Seconds between two rows of positions |
| `--pictures` | none | Folder for one PNG per row. Needs a display |
| `--out` | terminal | Write to a file instead |

Unlike the other text in this guide, seats are numbered from 1 here, as on screen.
