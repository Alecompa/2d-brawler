"""Run Godot checks with ./tests/run.sh. Defaults to quick."""
import argparse
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time

import plan

MAC_GODOT = "/Applications/Godot.app/Contents/MacOS/Godot"
ERROR = re.compile(r"(?:SCRIPT ERROR:|ERROR:|[1-9]\d* failures\b|\bFAIL\b)")
PURE_SUITE = re.compile(r'^extends (?:RefCounted|"res://tests/fixtures/suite\.gd")$', re.M)
MODES = "quick affected all soak headless graphics network only".split()


def jobs(selected, suites, godot):
    if plan.RUNNER in selected:
        yield "runner", [sys.executable, "-m", "unittest", "discover", "-s", "tests", "-p", "test_*.py"]
    pure = []
    for key in sorted(selected & suites.keys()):
        path = suites[key]
        if "/" not in key and PURE_SUITE.search(Path(path).read_text()):
            pure.append(path)
    if pure:
        yield "batch", [godot, "--headless", "--path", ".", "--script", "tests/batch.gd", "--", *pure]
    for key in sorted(selected & suites.keys(), key=lambda k: (k.startswith("rendering/"), k)):
        if suites[key] in pure:
            continue
        flags = ["--audio-driver", "Dummy"] if key.startswith("rendering/") else ["--headless"]
        yield key, [godot, *flags, "--path", ".", "--script", suites[key]]
    if plan.NETWORK in selected:
        yield "network", ["./tests/network/test_network.sh"]
    if plan.SWEEP in selected:
        yield "sweep", [godot, "--headless", "--path", ".", "--script", "tools/weapon_sweep.gd"]


def run_job(key, command, env, log):
    start = time.monotonic()
    with log.open("w") as out:
        proc = subprocess.Popen(command, env=env, stdout=out, stderr=subprocess.STDOUT,
                                start_new_session=True)
        try:
            code = proc.wait(timeout=900 if key == "sweep" else 120)
        except (KeyboardInterrupt, subprocess.TimeoutExpired) as exc:
            # Stop the host and all guests too, so another run can bind UDP 28741.
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait()
            if isinstance(exc, KeyboardInterrupt):
                raise
            print("ERROR: timed out", file=out)
            code = 1
    text = log.read_text(errors="replace")
    failed = code != 0 or ERROR.search(text) or (key == "batch" and "Batch complete" not in text)
    if key == "batch":
        scripts = command[command.index("--") + 1:]
        key += " (" + ", ".join(Path(p).stem[:-len("_tests")] for p in scripts) + ")"
    if key == "sweep" and not failed:
        print(next((s for s in text.splitlines() if s.startswith("Sweep:")), ""))
    elapsed = time.monotonic() - start
    print(f"{'FAIL' if failed else 'PASS'}  {elapsed:6.2f}s  {key}", flush=True)
    if failed:
        lines = text.splitlines()
        first = next((i for i, line in enumerate(lines) if ERROR.search(line)), len(lines))
        print("\n".join(lines[max(0, first - 4):first + 10]))
        print("Log:", log)
    return not failed


def execute(selected, suites, sampled, capture):
    godot = os.getenv("GODOT") or (MAC_GODOT if Path(MAC_GODOT).exists() else "godot")
    godot = shutil.which(godot)
    if not godot and selected != {plan.RUNNER}:
        raise ValueError("Godot not found. Set GODOT to the executable path.")
    supplied = os.getenv("FUSE_TEST_HOME")
    home = Path(supplied).resolve() if supplied else Path(tempfile.mkdtemp(prefix="fuse-tests-"))
    home.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, HOME=str(home), GODOT=godot or "", FUSE_TEST_HOME=str(home),
               FUSE_SAMPLE=str(int(sampled)), FUSE_CAPTURE=str(int(capture)))
    if sys.platform != "darwin":
        env.update(XDG_DATA_HOME=str(home / ".local/share"), XDG_CONFIG_HOME=str(home / ".config"),
                   XDG_CACHE_HOME=str(home / ".cache"))
    logs = Path(tempfile.mkdtemp(prefix="logs-", dir=home))
    failures = []
    keep = True
    start = time.monotonic()
    try:
        for key, command in jobs(selected, suites, godot):
            log = logs / (key.replace("/", "-") + ".log")
            if not run_job(key, command, env, log):
                failures.append(key)
                if key.startswith("rendering/") and not capture:
                    print("Re-running for screenshots. Original failure retained.")
                    run_job(key, command, dict(env, FUSE_CAPTURE="1"), log.with_suffix(".capture.log"))
        keep = bool(supplied or capture or failures or plan.SWEEP in selected)
        status = "FAILED " + ", ".join(failures) if failures else "PASS"
        print(f"{status}  {len(selected)} suites in {time.monotonic() - start:.2f}s")
        return int(bool(failures))
    finally:
        if keep:
            print("Retained test profile:", home)
        else:
            shutil.rmtree(home)


def main():
    parser = argparse.ArgumentParser(prog="./tests/run.sh", description=__doc__)
    parser.add_argument("mode", nargs="?", choices=MODES, default="quick")
    parser.add_argument("names", nargs="*", help="suite names for only, or explicit repository paths for affected")
    parser.add_argument("--base", help="compare affected files against this Git revision")
    parser.add_argument("--list", action="store_true", help="print selection and exit")
    parser.add_argument("--capture", action="store_true", help="save selected graphics tests' PNGs")
    args = parser.parse_args()
    if args.base and (args.mode != "affected" or args.names):
        parser.error("--base requires affected without explicit paths")
    if args.mode == "only" and not args.names:
        parser.error("use 'only NAME [NAME ...]' to choose suites")
    if args.names and args.mode not in ("only", "affected"):
        parser.error("paths or names require affected or only")
    suites = plan.discover()
    if not suites:
        parser.error("no tests found")
    try:
        paths = set()
        if args.mode == "affected":
            paths = {str(Path(n)) for n in args.names} or plan.changed(args.base)
        selected, sampled = plan.select(args.mode, suites, paths, args.names)
        missing = selected - suites.keys() - {plan.NETWORK, plan.SWEEP, plan.RUNNER}
        if missing:
            parser.error("unknown suite(s): " + ", ".join(sorted(missing)))
        if args.capture and not any(k.startswith("rendering/") for k in selected):
            parser.error("--capture requires graphics tests, e.g. graphics --capture")
        print(args.mode, "(sampled)" if sampled else "(full)", len(selected), "suites", flush=True)
        if args.list:
            print(" ".join(sorted(selected)))
            return 0
        return execute(selected, suites, sampled, args.capture)
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    sys.exit(main())
