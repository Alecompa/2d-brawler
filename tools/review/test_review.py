"""Small integration test against a temporary store, never the player's decisions."""
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import Thread
from urllib.request import Request, urlopen
from urllib.error import HTTPError

from unittest.mock import patch

import server


def check():
    with TemporaryDirectory() as tmp, server.ThreadingHTTPServer(("127.0.0.1", 0), server.Review) as app:
        server.FEEDBACK = Path(tmp) / "notes.json"
        host = f"http://127.0.0.1:{app.server_port}"
        Thread(target=app.serve_forever, daemon=True).start()

        def request(data=None, origin=host, expected=200, path="/api/review"):
            headers = {"Content-Type": "application/json", "X-Review": f"phase{server.PHASE}", "Origin": origin}
            req = Request(host + path, None if data is None else json.dumps(data).encode(), headers)
            try:
                with urlopen(req) as r:
                    assert r.status == expected
                    return json.load(r)
            except HTTPError as exc:
                assert exc.code == expected, exc

        items = request()["items"]
        by_id = {i["id"]: i for i in items}
        assert request()["phase"] == server.PHASE
        if server.PHASE == 7:
            assert list(by_id) == ["release"]
            assert set(server.MODES) == {*server.ARENAS, "tour", "lobby"}
            assert len(server.SHEETS) == 14
            for key, path in server.SHEETS.items():
                with urlopen(host + "/frames/" + key) as response:
                    assert response.read() == path.read_bytes()
        elif server.PHASE == 6:
            assert list(by_id) == ["wardrobe"]
            assert set(server.MODES) == {"studio", "unlock", "cards"}
            with urlopen(host + "/frames/unlock.wav") as response:
                assert response.read(4) == b"RIFF"
        elif server.PHASE == 5:
            assert len(items) == len(by_id) == 79
            assert sum(i["batches"] == [1] for i in items) == 12
            assert sum(i["batches"] == [2] for i in items) == 10
            assert sum(i["batches"] == [3] for i in items) == 11
            assert sum(i["frames"] == 64 for i in items) == 51
            assert sum(i["group"] == "Sound FX" for i in items) == 28
            assert sum(i["batches"] == [4] for i in items) == 14
            assert sum(i["batches"] == [5] for i in items) == 9
            assert sum(i["batches"] == [6] for i in items) == 18
            assert sum(i["batches"] == [7] for i in items) == 5
            for name in ("tour", "catch", "stomp", "flop", "lift"):
                assert server.MODES[name] == ["--" + name]
            assert request()["report"]["duels"] == 2592
            report = request()["finalReport"]
            assert report["timeouts"] == 0 and len(report["baseline"]) == 18
            assert len(report["weapons"]) == 18 and report["duels"] == 2592
            for i, row in enumerate(report["wins"]):
                assert sum(row) == report["totals"][i]
                for j, count in enumerate(row):
                    if i != j:
                        assert count + report["wins"][j][i] + report["draws"][i][j] == 16
            assert server.MODES["tuna"] == ["--tuna"] and server.MODES["bubble"] == ["--bubble"]
        else:
            assert len(items) == len(by_id) == 64
            assert sum(2 in i["batches"] for i in items) == 14
            assert sum(1 in i["batches"] for i in items) == 26
            assert sum(3 in i["batches"] for i in items) == 11
            assert by_id["cat-heft"]["batches"] == [2, 3, 4]
            assert sum(4 in i["batches"] for i in items) == 15
            assert sum(i["group"] == "UI" for i in items) == 12
        if server.PHASE != 7:
            for item in items:
                if item["frames"]:
                    with urlopen(host + "/frames/" + item["id"]) as response:
                        assert response.read(8) == b"\x89PNG\r\n\x1a\n"
                if item["group"] == "Ambience":
                    assert by_id[item["song"]]["group"] == "Music"
            for item in items:
                with urlopen(host + item["url"]) as response:
                    assert len(response.read()) > 1000
        row = dict(items[0], note="Faster ears, please", state="changes")
        request(row, origin="http://example.invalid", expected=403)
        request(dict(row, note=""), expected=400)
        request(dict(row, revision="stale"), expected=400)
        result = request(row)
        request(row, expected=400)
        row.update(state="approved", updated=result["updated"])
        result = request(row)
        assert request()["feedback"][row["id"]][row["revision"]] == result
        request(dict(row, state="pending", updated=result["updated"]))
        app.godot = "godot"
        app.match = None
        with patch.object(server.subprocess, "Popen") as launch:
            request({"mode": "../other"}, expected=400, path="/api/play")
            launch.assert_not_called()
            for mode, flags in server.MODES.items():
                request({"mode": mode}, path="/api/play")
                argv = launch.call_args.args[0]
                script = "tools/phase6_cards.gd" if mode == "cards" else f"tools/phase{server.PHASE}_match.gd"
                assert argv[4:] == [script, "--", *flags]
                launch.return_value.poll.return_value = None
                assert "already running" in request({"mode": mode}, path="/api/play")["message"]
                app.match = None
            assert launch.call_count == len(server.MODES)
            if server.PHASE == 5:
                for pair in (None, [-1, 0], [1, 18], [True, 1], [1], ["--help", 1]):
                    request({"mode": "duel", "pair": pair}, expected=400, path="/api/play")
                for pair in ([0, 17], [14, 15], [6, 6]):
                    request({"mode": "duel", "pair": pair}, path="/api/play")
                    assert launch.call_args.args[0][-3:] == ["--duel", *map(str, pair)]
                    app.match = None
        app.shutdown()
        print("Review checks passed")


if __name__ == "__main__":
    check()
