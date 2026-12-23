"""Plan tests from the project root without starting Godot."""
from pathlib import Path
import subprocess

QUICK = set("gameplay duel movement combat weapon_interactions tricks lobby ui_flow rules weapon_snapshots steam hot_potato hot_lobby losers_pick pick_lobby teams team_lobby presets".split())
SOAK = set("arena_soak bot mechanisms expansion_replay camera gameplay sweep".split())
RUNNER = "runner"
NETWORK = "network"
SWEEP = "sweep"


def discover():
    suites = {}
    for folder, prefix in [("tests", ""), ("tests/rendering", "rendering/")]:
        for path in sorted(Path(folder).glob("*_tests.gd")):
            suites[prefix + path.name[:-len("_tests.gd")]] = str(path)
    return suites


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


def changed(base):
    # Include commits on topic branches as well as edited, deleted and new files.
    if not base:
        base = "HEAD"
        if git("branch", "--show-current").strip() != "main" and git("branch", "--list", "main"):
            base = git("merge-base", "main", "HEAD").strip()
    ref = git("rev-parse", "--verify", "--end-of-options", base + "^{commit}").strip()
    files = git("diff", "--name-only", "-z", "--no-renames", ref, "--")
    files += git("ls-files", "-z", "--others", "--exclude-standard")
    return set(files.split("\0")) - {""}


# Paths may select several groups, e.g. a weapon sprite also exercises rendering.
GROUPS = {
    "delivery": "arcade arcade_crane arcade_roof arcade_ticket arcade_shift rendering/arcade train bot parcel mechanisms audio ui_flow",
    "weapons": "arena_hazards combat_drills return_fire escapes stolen_gear parcel bot replay_library",
    "arenas": "arena_hazards arena_rotation mechanisms scenery variants districts concert dark_orbit "
              "eruption train parcel camera bot rendering/remaster",
    "lab": "claw_lab camera bot mechanisms rendering/claw_lab network",
    "motion": "camera cat_pose bot mechanisms rendering/zoom",
    "framing": "camera rendering/zoom rendering/crt rendering/claw_lab",
    "ui": "release party finale arena_rotation wardrobe rendering/render",
    "looks": "wardrobe unlock_match cat_pose rendering/wardrobe expansion_replay",
    "replay": "replay_library expansion_replay finale",
    "sound": "alerts audio audio_match foley",
    "art": "cat_pose rendering/render rendering/remaster rendering/weapon_art rendering/cover",
    "windowless": "bot_matches agent recording rendering/agent",
    "recordings": "recording rendering/duel ui_flow release",
    "duels": "duel recording bot_matches release gameplay rules weapon_snapshots netcode rendering/duel",
}


def groups(path):
    name = Path(path).stem
    if path.startswith("code/replay/") or path == "code/ui/replays.gd":
        return "recordings"
    if path == "code/gameplay/duel.gd":
        return "duels motion weapons bot"
    if path.startswith("code/headless/") or path in {"tools/fuse_agent.py", "tests/fixtures/agent_client.gd"}:
        return "windowless"
    if "/challenges/" in path or (path.startswith("tests/fixtures/") and name in {
        "sprint", "routes", "precision", "route_alts", "precision_alts", "rivals", "pilot",
        "route_finals", "precision_finals", "rival_finals",
    }):
        return "sprint sprint_records challenge_routes precision pilot rendering/pilot rendering/sprint rendering/challenge_routes rendering/precision foley"
    if path == "tests/fixtures/delivery.gd":
        return "delivery"
    if path.startswith(("assets/arcade/", "code/gameplay/arcade/", "code/ui/arcade/", "code/rendering/arcade/")):
        return "delivery"
    if path.startswith("tests/fixtures/"):
        if name in {"escape_clips", "gear_clips", "hazard_clips", "matchup_clips",
                    "trick_clips", "final_clips", "combat_drills"}:
            return "weapons rendering/weapon_art"
        if name.endswith("_clip"):
            return "arenas"
    if path.startswith("code/party_night/"):
        return ("hot_potato hot_lobby rendering/hot_potato losers_pick pick_lobby "
                "rendering/losers_pick teams team_lobby rendering/teams presets rendering/presets network replay sound")
    if path.startswith(("tests/network/", "code/network/")) or path in {"tests/fixtures/party_session.gd", "tests/fixtures/steam.gd"}:
        return "network netcode replay looks"
    if path.startswith(("code/audio/", "assets/audio/", "tools/render_")):
        return "sound ui" if name == "panel" else "sound"
    if path.startswith(("assets/shaders/", "code/rendering/framing.")):
        return "framing rendering/render"
    if path.startswith("assets/art/wardrobe/"):
        return "looks network"
    if path.startswith("code/ui/"):
        if name in {"home", "home_art"}:
            return "ui delivery pilot sprint rendering/pilot rendering/sprint hot_lobby pick_lobby team_lobby"
        if name in {"tuning", "movement_panel"}:
            return "motion ui"
        if name in {"collection", "wardrobe"}:
            return "ui looks network"
        if name in {"highlights", "replay_library", "replay_view", "podium"}:
            return "ui replay"
        return "ui"
    if path.startswith(("assets/maps/", "code/gameplay/", "code/rendering/")):
        if name == "claw_lab":
            return "lab"
        if name in {"combat", "hazards", "escapes", "return_fire", "stolen_gear",
                    "tricks", "gear_art", "escape_art", "hazard_art", "return_art"}:
            return "weapons rendering/weapon_art"
        if name == "feature_settings":
            return "motion weapons ui network"
        if name == "movement":
            return "motion"
        if name in {"bot", "bot_navigation", "bot_senses"}:
            return "bot mechanisms claw_lab camera duel"
        if name in {"series", "party"}:
            return "ui replay network"
        if name in {"arena", "match", "world", "pixels"}:
            return None
        if name == "effects":
            return "art looks audio_match foley"
        if name in {"art", "cat_poses", "impact", "contacts"}:
            return "art looks"
        if name == "parcel":
            return "weapons arenas"
        if path.startswith("assets/maps/") or name in {
            "concert", "dark_orbit", "districts", "eruption", "mechanisms", "scenery",
            "train", "variants", "new_districts", "props", "freight", "locations", "skyline"
        }:
            return "arenas"
    if path.startswith("assets/art/"):
        return "art ui"
    if path.startswith("tools/weapon_"):
        return "weapons"
    if path.startswith("docs/") or path.endswith(".md"):
        return ""
    return None  # Shared infrastructure or unknown path. Never silently omit coverage.


def select(mode, suites, paths=(), names=()):
    graphics = {k for k in suites if k.startswith("rendering/")}
    headless = set(suites) - graphics
    full = set(suites) | {NETWORK, RUNNER}
    levels = {"quick": QUICK, "soak": SOAK, "headless": headless, "graphics": graphics,
              "network": {NETWORK}, "all": full}
    by_path = {v: k for k, v in suites.items()}
    if mode == "only":
        return {by_path.get(n, n) for n in names}, False
    if mode != "affected":
        return levels[mode], mode == "quick"
    result = QUICK.copy()
    for path in paths:
        if path in by_path:
            result.add(by_path[path])
            continue
        tags = groups(path)
        if tags is None:
            return full, False
        for tag in tags.split():
            result.update(GROUPS.get(tag, tag).split())
    return result, True
