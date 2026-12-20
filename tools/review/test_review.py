"""Small integration test against a temporary store, never the player's decisions."""
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import Thread
from urllib.request import Request, urlopen
from urllib.error import HTTPError

import server


def check():
    with TemporaryDirectory() as tmp, server.ThreadingHTTPServer(("127.0.0.1", 0), server.Review) as app:
        server.FEEDBACK = Path(tmp) / "notes.json"
        host = f"http://127.0.0.1:{app.server_port}"
        Thread(target=app.serve_forever, daemon=True).start()

        def request(data=None, origin=host, expected=200):
            headers = {"Content-Type": "application/json", "X-Review": "phase4", "Origin": origin}
            req = Request(host + "/api/review", None if data is None else json.dumps(data).encode(), headers)
            try:
                with urlopen(req) as r:
                    assert r.status == expected
                    return json.load(r)
            except HTTPError as exc:
                assert exc.code == expected, exc

        items = request()["items"]
        by_id = {i["id"]: i for i in items}
        assert len(items) == len(by_id) == 64
        assert sum(2 in i["batches"] for i in items) == 14
        assert sum(1 in i["batches"] for i in items) == 26
        assert sum(3 in i["batches"] for i in items) == 11
        assert by_id["cat-heft"]["batches"] == [2, 3, 4]
        assert sum(4 in i["batches"] for i in items) == 15
        assert sum(i["group"] == "UI" for i in items) == 12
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
        app.shutdown()
        print("Review checks passed")


if __name__ == "__main__":
    check()
