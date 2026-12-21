"""Summarize the two weapon_sweep.gd outputs for the local playtest picker."""
import json
import statistics
import sys
from pathlib import Path


def summarize(run):
    names = run["weapons"]
    rows = run["rows"]
    n = len(names)
    seen = set()
    counts = [[0] * n for _ in names]
    wins = [[0] * n for _ in names]
    draws = [[0] * n for _ in names]
    stalled = 0
    for stage, level, a, b, result, tick, trial in rows:
        key = stage, level, a, b, trial
        if key in seen or result not in (-2, -1, 0, 1) or not 0 < tick <= run["limit"]:
            raise ValueError(f"Bad trial {key}")
        seen.add(key)
        counts[a][b] += 1
        if result == -2:
            stalled += 1
        elif result == -1:
            draws[a][b] += 1
            if a != b:
                draws[b][a] += 1
        elif a != b:
            winner, other = (a, b) if result == 0 else (b, a)
            wins[winner][other] += 1
    if not all(c == 8 for row in counts for c in row):
        raise ValueError("Incomplete paired sweep")
    return dict(duels=len(rows), timeouts=stalled, medianTicks=statistics.median(r[5] for r in rows),
                wins=wins, draws=draws, totals=[sum(row) for row in wins])


if __name__ == "__main__":
    before, after = [json.loads(Path(path).read_text()) for path in sys.argv[1:3]]
    keys = lambda data: sorted((r[:4], r[6]) for r in data["rows"])
    if before["weapons"] != after["weapons"] or keys(before) != keys(after):
        raise ValueError("Opening schedules do not match")
    base, current = summarize(before), summarize(after)
    report = dict(weapons=after["weapons"], baseline=base["totals"], **current)
    final = "--final" in sys.argv
    if final:
        report.update(baselineTimeouts=base["timeouts"], baselineMedian=base["medianTicks"])
    path = Path(__file__).parent / "review" / ("final_report.json" if final else "weapon_report.json")
    path.write_text(json.dumps(report, separators=(",", ":")) + "\n")
    print("Non-mirror wins", base["totals"], current["totals"])
    print("Timeouts", base["timeouts"], current["timeouts"])
