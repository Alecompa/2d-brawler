"""Local asset review. No external dependencies or access to arbitrary project files."""
import hashlib
import json
import mimetypes
import os
import shutil
import subprocess
import sys
from threading import Lock
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

PHASE = next((p for p in (7, 6, 5) if f"--phase{p}" in sys.argv), 4)
if PHASE == 7:
    ROOT = Path(__file__).resolve().parents[2]
    DIST = ROOT / "dist/phase7"
    ARENAS = ("train", "concert", "skyhook", "harbour", "storm", "flood", "rain", "snow", "eruption", "dark")
    MODES = {key: ["--" + key] for key in ARENAS}
    MODES.update(tour=[], lobby=["--lobby"])
    SHEETS = {key: DIST / f"{key}.gif" for key in ARENAS}
    for key in ARENAS[-4:]:
        SHEETS[key + "-original"] = DIST / f"{key}-original.png"
    ITEMS = {}
elif PHASE == 6:
    ROOT = Path(__file__).resolve().parents[2]
    DIST = ROOT / "dist/phase6"
    ITEMS = {"wardrobe": (DIST / "atlas.png", "Wardrobe", "Collection", "", "")}
    MODES = {"unlock": ["--unlock"], "studio": [], "cards": []}
    FRAMES, PAIRINGS, SHEETS, BATCHES = {}, {}, {"unlock.wav": DIST / "unlock.wav"}, {}
elif PHASE == 5:
    from phase5_catalog import BATCHES, DIST, FRAMES, ITEMS, PAIRINGS, ROOT, SHEETS
    REPORT = json.loads(Path(__file__).with_name("weapon_report.json").read_text())
    FINAL_REPORT = json.loads(Path(__file__).with_name("final_report.json").read_text())
    MODES = {"tour": ["--tour"], "catch": ["--catch"], "stomp": ["--stomp"], "flop": ["--flop"], "lift": ["--lift"], "tuna": ["--tuna"], "bubble": ["--bubble"], "magnet": ["--magnet"], "gravity": ["--gravity"], "rocket": ["--rocket"], "ball": ["--ball"], "blade": ["--blade"], "lid": ["--lid"], "match": [], "lobby": ["--lobby"]}
else:
    from catalog import BATCHES, DIST, FRAMES, ITEMS, PAIRINGS, ROOT, SHEETS
    MODES = {"tour": [], "lobby": ["--lobby"], "quick": ["--one-round"]}

HERE = Path(__file__).resolve().parent
PORT = 8740 + PHASE
FEEDBACK = DIST / "feedback.json"
STATIC = {"/": "index.html", "/style.css": "style.css", "/app.js": "app.js"}


if PHASE == 7:
    STATIC = {"/": "world.html", "/world.css": "world.css", "/world.js": "world.js"}
elif PHASE == 6:
    STATIC = {"/": "wardrobe.html", "/wardrobe.js": "wardrobe.js", "/wardrobe.css": "wardrobe.css"}


def catalog():
    if PHASE == 7:
        # Archive the ten clips and four original views under one review revision.
        clips = {name: path.read_bytes() for name, path in SHEETS.items()}
        revision = hashlib.sha256(b"".join(clips.values())).hexdigest()[:16]
        archive = DIST / revision
        if not archive.exists():
            archive.mkdir()
            for name, content in clips.items():
                (archive / SHEETS[name].name).write_bytes(content)
        return [dict(id="release", revision=revision)]
    rows = []
    for key, (path, group, title, sub, note) in ITEMS.items():
        revision = hashlib.sha256(path.read_bytes()).hexdigest()[:16]
        batches = [n for n, group_items in BATCHES.items() if key in group_items]
        rows.append(dict(id=key, batches=batches or [1], frames=FRAMES.get(key), song=PAIRINGS.get(key),
                         group=group, title=title, sub=sub, note=note,
                         revision=revision, url=f"/media/{key}?v={revision}"))
    return rows


def read_feedback():
    return json.loads(FEEDBACK.read_text()) if FEEDBACK.exists() else {}


def save(data):
    versions = {row["id"]: row["revision"] for row in catalog()}
    key = data["id"]
    if not isinstance(key, str) or key not in versions or versions[key] != data["revision"]:
        raise ValueError("This asset changed. Reload to review its new version.")
    if data["state"] not in ("pending", "approved", "changes"):
        raise ValueError("Unknown decision.")
    if not isinstance(data["note"], str) or len(data["note"]) > 2000:
        raise ValueError("Keep notes under 2,000 characters.")
    if data["state"] == "changes" and not data["note"].strip():
        raise ValueError("Describe what you want changed.")
    entries = read_feedback()
    history = entries.setdefault(key, {})
    revision = versions[key]
    if data.get("updated") != history.get(revision, {}).get("updated"):
        raise ValueError("Another tab saved feedback. Reload before editing.")
    record = dict(state=data["state"], note=data["note"], updated=datetime.now(timezone.utc).isoformat())
    history[revision] = record
    tmp = FEEDBACK.with_suffix(".tmp")
    tmp.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + "\n")
    tmp.replace(FEEDBACK)
    return record


class Review(BaseHTTPRequestHandler):
    def send(self, data, mime="application/json", status=200):
        if not isinstance(data, bytes):
            data = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type", mime)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Content-Security-Policy", "default-src 'self'; frame-ancestors 'none'; object-src 'none'")
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def valid_host(self):
        return self.headers.get("Host") in (f"127.0.0.1:{self.server.server_port}", f"localhost:{self.server.server_port}")

    def do_GET(self):
        if not self.valid_host():
            return self.send_error(403)
        target = urlsplit(self.path).path
        if target == "/api/review":
            return self.send(dict(phase=PHASE, items=catalog(), feedback=read_feedback(),
                                  report=REPORT if PHASE == 5 else None,
                                  finalReport=FINAL_REPORT if PHASE == 5 else None))
        if target == "/feedback.json":
            return self.send(read_feedback())
        if target == "/favicon.ico":
            return self.send(b"", "image/x-icon", 204)
        if target in STATIC:
            path = HERE / STATIC[target]
        elif target.startswith("/frames/") and target[8:] in SHEETS:
            path = SHEETS[target[8:]]
        elif target.startswith("/media/") and target[7:] in ITEMS:
            path = ITEMS[target[7:]][0]
        else:
            return self.send_error(404)
        self.send(path.read_bytes(), mimetypes.guess_type(path)[0] or "application/octet-stream")

    do_HEAD = do_GET

    writes = Lock()

    def do_POST(self):
        with self.writes:
            self.post()

    def post(self):
        if (not self.valid_host() or self.headers.get("Origin") != "http://" + self.headers["Host"]
                or self.headers.get_content_type() != "application/json" or self.headers.get("X-Review") != f"phase{PHASE}"):
            return self.send_error(403)
        try:
            length = int(self.headers["Content-Length"])
            if not 0 < length <= 16384:
                return self.send_error(413)
            data = json.loads(self.rfile.read(length))
            if self.path == "/api/review":
                return self.send(save(data))
            if self.path == "/api/play":
                mode = data.get("mode", "tour")
                if PHASE == 5 and mode == "duel":
                    pair = data.get("pair")
                    if (not isinstance(pair, list) or len(pair) != 2 or
                            any(type(i) is not int or not 0 <= i < len(REPORT["weapons"]) for i in pair)):
                        raise ValueError("Choose two weapons.")
                    args = ["--duel", *map(str, pair)]
                elif isinstance(mode, str) and mode in MODES:
                    args = MODES[mode]
                else:
                    raise ValueError("Unknown playtest")
                child = self.server.match
                if child and child.poll() is None:
                    return self.send({"message": "A playtest is already running."})
                script = "tools/phase6_cards.gd" if mode == "cards" else f"tools/phase{PHASE}_match.gd"
                self.server.match = subprocess.Popen(
                    [self.server.godot, "--path", str(ROOT), "--script", script, "--", *args],
                    cwd=ROOT, start_new_session=True)
                if mode == "cards":
                    return self.send({"message": "Lobby open. Up/down changes parts and left/right picks an item. Use WASD on P1 and arrows on P2."})
                return self.send({"message": "Game launched. Press Space or A to join."})
            return self.send_error(404)
        except (ValueError, KeyError, TypeError, OSError) as exc:
            self.send({"error": str(exc)}, status=400)


if __name__ == "__main__":
    catalog()  # Check the render bundle before opening the queue.
    with ThreadingHTTPServer(("127.0.0.1", PORT), Review) as server:
        server.godot = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
        server.match = None
        print(f"Review Phase {PHASE} at http://127.0.0.1:{PORT}/", flush=True)
        server.serve_forever()
