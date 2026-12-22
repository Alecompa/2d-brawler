# Desktop builds

[GitHub Actions](https://github.com/Alecompa/2d-brawler/actions/workflows/desktop.yml) · [Downloads](https://github.com/Alecompa/2d-brawler/releases) · [Steam checks](steam-playtest.md)

| Trigger | Jobs |
| --- | --- |
| Pull request | Linux quick checks |
| Push to main, a phase or an integration branch | Linux and Windows checks and archives |
| Manual run or published release | Linux, Windows and universal macOS builds, startup checks and verification of all six archives |

The [workflow](../../.github/workflows/desktop.yml) skips documentation-only pushes. Routine pushes avoid the macOS runner queue. For a Mac test build, run the workflow manually on your branch with publication off. Development artifacts expire after seven days. Extract the outer ZIP first.

## Build locally

Install [Godot 4.7.2 and matching export templates](https://godotengine.org/download/archive/4.7.2-stable/). Set `GODOT` to the editor executable if necessary. From the project root run `python3 tools/desktop/build.py` for Portable or add `--steam` for Steam 480. On a Mac, add `--target all` for cross-exports. Each target still needs a native launch check.

The [builder](../../tools/desktop/build.py) stages only tracked runtime files, boots the native package and writes archives under `dist/`. Stage new files before local testing. Share only clean builds with matching IDs. The Mac app is ad hoc signed and has not been notarized.

## Publish a release

1. On the tested `main` commit, choose **Desktop builds → Run workflow → Publish a GitHub pre-release**. Use this once per commit. Publishing a custom GitHub release also triggers the full build at its tag.
2. Wait for **assemble** and **publish**. If a runner times out before starting, rerun failed jobs in the same workflow. Keep packages from a single run together.
3. Check all six downloads and `SHA256SUMS.txt`. Verify with `shasum -a 256 -c SHA256SUMS.txt` on macOS or `sha256sum -c SHA256SUMS.txt` on Linux. On Windows compare `Get-FileHash` with the manifest.

Publication uploads Portable and Steam 480 for all three platforms to GitHub. Steam store distribution remains separate.
