"""Regression tests for the suite selector and process failure handling."""
import contextlib
import io
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import plan
import runner


class SelectionTests(unittest.TestCase):
    suites = plan.discover()

    def test_release_coverage(self):
        full, sampled = plan.select("all", self.suites)
        self.assertFalse(sampled)
        self.assertEqual(full, set(self.suites) | {"network", "runner"})
        self.assertTrue(set(plan.GROUPS).isdisjoint(full))
        self.assertLess(plan.QUICK, full)
        self.assertLess(plan.SOAK - {"sweep"}, full)
        self.assertIn("sweep", plan.SOAK)
        self.assertTrue(plan.QUICK.isdisjoint({"network", "sweep", "arena_soak"}))

    def test_domains(self):
        for path, required in {
            "code/gameplay/combat.gd": {"bot", "rendering/weapon_art", "arena_hazards"},
            "assets/maps/claw_lab.gd": {"network", "rendering/claw_lab", "claw_lab"},
            "code/ui/collection.gd": {"unlock_match", "rendering/wardrobe", "network"},
            "code/ui/home.gd": {"arcade", "pilot", "sprint", "rendering/pilot"},
            "assets/challenges/sunset_sprint_3.gd": {"pilot", "sprint_records", "rendering/pilot"},
            "tests/fixtures/delivery.gd": {"arcade", "rendering/arcade"},
            "code/ui/tuning.gd": {"release", "camera", "rendering/zoom"},
            "code/ui/movement_panel.gd": {"bot", "rendering/render"},
            "code/network/snapshot.gd": {"network", "expansion_replay"},
            "code/gameplay/feature_settings.gd": {"camera", "arena_hazards", "network"},
            "code/rendering/effects.gd": {"rendering/weapon_art", "cat_pose", "audio_match", "foley"},
            "code/ui/menu.gd": {"release", "rendering/render"},
            "tests/fixtures/party_session.gd": {"network", "netcode"},
            "code/network/network.gd": {"network", "expansion_replay"},
            "code/gameplay/movement.gd": {"camera", "bot", "rendering/zoom"},
            "assets/maps/arenas.gd": {"mechanisms", "rendering/remaster"},
            "tests/rendering/crt_tests.gd": {"rendering/crt"},
            "assets/audio/effects.gd": {"foley", "audio"},
            "code/headless/agent.gd": {"agent", "rendering/agent", "bot_matches"},
            "tools/fuse_agent.py": {"agent", "rendering/agent"},
        }.items():
            with self.subTest(path=path):
                selected, sampled = plan.select("affected", self.suites, [path])
                self.assertTrue(sampled)
                self.assertLessEqual(required | plan.QUICK, selected)
                self.assertLessEqual(selected, set(self.suites) | {"network"})

    def test_bot_edits_are_headless(self):
        selected, _ = plan.select("affected", self.suites, ["code/gameplay/bot.gd"])
        self.assertLessEqual({"camera", "bot", "claw_lab", "mechanisms"}, selected)
        headless, _ = plan.select("headless", self.suites)
        self.assertLessEqual(selected, headless)

    def test_fallback(self):
        for path in ["project.godot", "tests/run.sh", "code/gameplay/match.gd", "unknown"]:
            self.assertEqual(plan.select("affected", self.suites, [path]),
                             plan.select("all", self.suites))
        self.assertEqual(plan.select("affected", self.suites, ["README.md"]),
                         plan.select("quick", self.suites))

    def test_batch_and_isolation(self):
        jobs = dict(runner.jobs(set(self.suites), self.suites, "godot"))
        self.assertIn(self.suites["tricks"], jobs["batch"])
        self.assertIn(self.suites["mechanisms"], jobs["batch"])
        self.assertIn("arena_soak", jobs)
        self.assertIn("ui_flow", jobs)
        self.assertNotIn("--headless", jobs["rendering/zoom"])
        for path in self.suites.values():
            self.assertEqual(sum(cmd.count(path) for cmd in jobs.values()), 1, path)

    def test_branch_diff(self):
        with patch.object(plan, "git", side_effect=[
            "topic", "main", "base", "commit", "a\0b\0", "new file\0"
        ]) as git:
            self.assertEqual(plan.changed(None), {"a", "b", "new file"})
            git.assert_any_call("merge-base", "main", "HEAD")


class FailureTests(unittest.TestCase):
    def test_exit_and_log_errors(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            for script, ok in [("print('0 failures')", True), ("raise SystemExit(4)", False),
                               ("print('SCRIPT ERROR: bad call')", False),
                               ("print('ERROR: load failed')", False), ("print('2 failures')", False)]:
                cmd = [sys.executable, "-c", script]
                self.assertEqual(runner.run_job("probe", cmd, os.environ, Path(tmp) / "probe.log"), ok)

    def test_capture_retry_does_not_hide_failure(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            env = {"FUSE_TEST_HOME": tmp, "GODOT": sys.executable}
            with patch.dict(os.environ, env), patch.object(runner, "run_job", side_effect=[False, True]) as job:
                self.assertEqual(runner.execute({"rendering/crt"}, plan.discover(), False, False), 1)
                self.assertEqual([call.args[2]["FUSE_CAPTURE"] for call in job.call_args_list], ["0", "1"])


if __name__ == "__main__":
    unittest.main()
