#!/usr/bin/env python3
"""Drive a Fuse Cats match from scripts, agents or the shell.

The game's agent mode plays the real scene in lockstep: it only advances when a
client sends "step". Commands and replies are JSON lines over 127.0.0.1 TCP.

    python3 tools/fuse_agent.py launch                 # windowless, no screenshots
    python3 tools/fuse_agent.py launch --xvfb          # hidden display, screenshots work
    python3 tools/fuse_agent.py state --brief
    python3 tools/fuse_agent.py step right jump --ticks 12
    python3 tools/fuse_agent.py step --ticks 600 --until play
    python3 tools/fuse_agent.py screenshot /tmp/fuse.png
    python3 tools/fuse_agent.py quit

Game options for launch follow "--", for example
`launch -- --opponents 2 --levels fierce --arenas "Sunset Relay" --seed 7`.

From Python:

    from fuse_agent import Agent
    with Agent() as game:
        game.step(["right"], ticks=30)
"""
import argparse
import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAC_GODOT = "/Applications/Godot.app/Contents/MacOS/Godot"
PORT = int(os.getenv("FUSE_AGENT_PORT", "28742"))
READY = "FUSE_AGENT_READY"


class AgentError(RuntimeError):
    pass


class Agent:
    """One connection to a running agent-mode game."""

    def __init__(self, port=PORT, host="127.0.0.1", timeout=60):
        self.sock = socket.create_connection((host, port), timeout=timeout)
        self.stream = self.sock.makefile("rwb")

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.close()

    def close(self):
        self.stream.close()
        self.sock.close()

    def send(self, cmd, **fields):
        self.stream.write((json.dumps({"cmd": cmd, **fields}) + "\n").encode())
        self.stream.flush()
        line = self.stream.readline()
        if not line:
            raise AgentError("The game closed the connection.")
        reply = json.loads(line)
        if not reply.get("ok"):
            raise AgentError(reply.get("error", "Unknown error"))
        return reply

    def state(self):
        return self.send("state")["state"]

    def map(self):
        return self.send("map")["map"]

    def step(self, keys=(), ticks=1, until=None):
        fields = {"keys": list(keys), "ticks": ticks}
        if until:
            fields["until"] = until
        return self.send("step", **fields)

    def screenshot(self, path):
        return self.send("screenshot", path=str(Path(path).resolve()))["path"]

    def restart(self, seed=None):
        return self.send("restart", **({} if seed is None else {"seed": seed}))["state"]

    def quit(self):
        return self.send("quit")


def godot():
    return os.getenv("GODOT") or (MAC_GODOT if Path(MAC_GODOT).exists() else "godot")


def launch(port=PORT, window=False, xvfb=False, game_args=(), wait=120):
    """Start the game in agent mode in the background and return (pid, port, log)."""
    command = [godot()]
    env = dict(os.environ)
    if xvfb:
        if not shutil.which("xvfb-run"):
            raise AgentError("xvfb-run is not installed. Use --window on a desktop instead.")
        # Godot needs a 24-bit screen for OpenGL. Keep it on X11 inside Xvfb.
        env.pop("WAYLAND_DISPLAY", None)
        command = ["xvfb-run", "-a", "-s", "-screen 0 1280x720x24", *command,
                   "--display-driver", "x11", "--rendering-driver", "opengl3"]
    elif not window:
        command.append("--headless")
    command += ["--audio-driver", "Dummy", "--path", str(ROOT), "--", "--agent", "--port", str(port), *game_args]
    log = Path(tempfile.gettempdir()) / f"fuse-agent-{port}.log"
    with open(log, "wb") as out:
        process = subprocess.Popen(command, stdout=out, stderr=subprocess.STDOUT, env=env,
                                   stdin=subprocess.DEVNULL, start_new_session=True)
    deadline = time.monotonic() + wait
    while time.monotonic() < deadline:
        text = log.read_text(errors="replace")
        for line in text.splitlines():
            if line.startswith(READY):
                return process.pid, int(line.split()[1]), log
        if process.poll() is not None:
            raise AgentError(f"The game exited with code {process.returncode}. Log: {log}\n{text[-2000:]}")
        time.sleep(0.2)
    process.terminate()
    raise AgentError(f"The game did not report ready within {wait} s. Log: {log}")


def brief(state):
    lines = [
        f"tick {state['tick']} · {state['mode']} · round {state['round']} · {state['arena']['name']}"
        f" · scores {' '.join(map(str, state['scores']))} (first to {state['wins_needed']})"
    ]
    if state["champion"] >= 0:
        lines[0] += f" · P{state['champion'] + 1} wins the match"
    elif state["round_winner"] >= 0:
        lines[0] += f" · P{state['round_winner'] + 1} won the round"
    for p in state["players"]:
        x, y = p["pos"]
        vx, vy = p["velocity"]
        flags = [name for name, on in [("ground", p["on_ground"]), ("dash", p["dashing"]),
                                       ("slide", p["sliding"]), ("stun", p["stunned"]),
                                       ("bubble", p["in_bubble"])] if on]
        who = "you" if p["seat"] == "agent" else f"bot {p['level'].lower()}"
        status = "" if p["alive"] else " KO"
        weapon = f"{p['weapon']} {p['ammo']}" if p["weapon"] else "empty paws"
        lines.append(f"  P{p['id'] + 1} {who:<12} ({x:7.1f}, {y:6.1f}) v ({vx:6.1f}, {vy:6.1f})"
                     f" face {p['facing']:+d} {weapon}{status} {' '.join(flags)}".rstrip())
    for item in state["loot"]:
        x, y = item["pos"]
        lines.append(f"  loot {item['weapon']} at ({x:.0f}, {y:.0f}){'' if item['ready'] else ' refilling'}")
    for shot in state["shots"]:
        x, y = shot["pos"]
        lines.append(f"  shot {shot['weapon']} from P{shot['owner'] + 1} at ({x:.0f}, {y:.0f})")
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--port", type=int, default=PORT, help=f"agent TCP port ({PORT}, or FUSE_AGENT_PORT)")
    sub = parser.add_subparsers(dest="command", required=True)
    start = sub.add_parser("launch", help="start the game in agent mode in the background")
    start.add_argument("--window", action="store_true", help="open a real window so screenshots work")
    start.add_argument("--xvfb", action="store_true", help="render on a hidden X display (Linux)")
    start.add_argument("game_args", nargs=argparse.REMAINDER, help="game options after --")
    for name in ["state", "map"]:
        sub.add_parser(name, help=f"print the {name}").add_argument(
            "--brief", action="store_true", help="one line per player instead of JSON")
    step = sub.add_parser("step", help="hold keys for some ticks (120 per second)")
    step.add_argument("keys", nargs="*", help="left right up down jump grab fire dash throw meow")
    step.add_argument("--ticks", type=int, default=1)
    step.add_argument("--until", help="stop early when the game reaches this mode, such as play or result")
    step.add_argument("--brief", action="store_true", help="summarise instead of JSON")
    shot = sub.add_parser("screenshot", help="save the game window as PNG")
    shot.add_argument("path")
    again = sub.add_parser("restart", help="start a new match with the same settings")
    again.add_argument("--seed", type=int)
    sub.add_parser("quit", help="close the game")
    sub.add_parser("help", help="list the game's commands")
    raw = sub.add_parser("send", help="send one raw JSON command")
    raw.add_argument("json")
    args = parser.parse_args(argv)

    try:
        if args.command == "launch":
            extra = args.game_args[1:] if args.game_args[:1] == ["--"] else args.game_args
            pid, port, log = launch(args.port, args.window, args.xvfb, extra)
            print(f"Agent ready on port {port} (pid {pid}). Log: {log}")
            return 0
        with Agent(args.port) as game:
            if args.command == "send":
                reply = game.send(**json.loads(args.json))
            elif args.command == "step":
                reply = game.step(args.keys, args.ticks, args.until)
            elif args.command == "screenshot":
                print(game.screenshot(args.path))
                return 0
            elif args.command == "restart":
                reply = game.send("restart", **({} if args.seed is None else {"seed": args.seed}))
            else:
                reply = game.send(args.command)
        if getattr(args, "brief", False):
            if args.command == "map":
                m = reply["map"]
                print(f"{m['arena']['name']} {m['bounds'][0]:.0f} × {m['bounds'][1]:.0f}")
                for i, (x1, y, x2) in enumerate(m["ledges"]):
                    print(f"  ledge {i}: x {x1:.0f} to {x2:.0f} at y {y:.0f}")
                return 0
            if args.command == "step":
                kinds = [f"{e['kind']}@{e['tick']}" for e in reply["events"]]
                print(f"stepped {reply['stepped']}" + (f" · events {' '.join(kinds)}" if kinds else ""))
            print(brief(reply["state"]))
            return 0
        reply.pop("ok", None)
        print(json.dumps(reply, indent=1))
        return 0
    except (AgentError, ConnectionError, OSError) as error:
        print(f"fuse_agent: {error}", file=sys.stderr)
        if isinstance(error, ConnectionRefusedError):
            print("Is the game running? Start it with: python3 tools/fuse_agent.py launch", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
