# Mission State

Resumable state for a fresh agent with no conversation history.

## Current milestone

**Phase 1 — five games, 893 checks.** `main` has 640-wide touch layout, quiet
audio, a persistent Boo Crew run, and schema 2 saves. The `v0.2.0` APK is
published and CI run `47613311435` passed all 893 checks on the tag. Nothing has
been installed on a physical Android phone yet; that is the next acceptance step,
not another game.

## Environment facts (this workspace)

- Godot: `.tools/Godot_v4.7.2-stable_linux.x86_64`, run headless for tests:
  `./.tools/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import` then
  `./.tools/Godot_v4.7.2-stable_linux.x86_64 --headless --path . res://tests/tests.tscn`
- The test suite MUST be run as the scene `res://tests/tests.tscn`, not with
  `--script`: autoload globals do not resolve in `--script` mode.
- `--import` must be re-run after adding classes or moving files; the project
  global class cache is what resolves `class_name` types.
- The Godot binary prints a harmless `libfontconfig` warning; it still runs.
- **No GL rendering in this sandbox.** Xvfb + Mesa starts X, but Godot's EGL/GL
  path segfaults here. There are NO rendered screenshots from this machine.
  Visual verification requires a real device or a desktop.
- No Java, no Android SDK, no `gh` CLI. APK builds happen in GitHub Actions.
- No git remote credentials. Commits to GitHub use the GitHub integration tools.

## CI history

| Run | Commit | Result |
|---|---|---|
| 47604119225 | 99ca090 | test passed; APK job failed at the SDK license step |
| 47605004320 | 032ecee | test passed; APK failed at export-template install |
| 47606176509 | ed882f7 | test and APK passed; `v0.1` asset published |
| 47606914586 | bede471 | test and APK passed with the first fixes and docs |
| 47607359543 | 17bd174 | test and APK passed; `v0.1.1` release published |
| 47608520506 | a817aa1 | Build run started for `v0.1.2`; no published release |
| 47612566829 | 1f6775e | test hung: the patch had tests but no Boo Crew files |
| 47613311435 | 1d022fa | `passed=893 failed=0`; APK built; `v0.2.0` published |

## Releases

- `v0.2.0` is the latest **published** prerelease: 640-wide touch, quiet
  audio, Boo Crew, schema 2 saves and all five games. Its APK came from tag
  build `47613311435`.
- `v0.1.1` remains downloadable, but it predates the save-before-leave and
  grown-ups fixes and the big touch layout.
- `v0.1.2` is a tag only; the tag build did not produce a published release.

## Verified so far

- Headless suite: **893 passed, 0 failed** locally and in the tag CI run.
- Saves defaults, schema 1→2 migration, normalise, round-trip, restore points,
  wallet, catalog, game discovery.
- Coloring pages and hit testing; synthesized audio; all 20 Water Sort levels
  proved solvable; grown-ups formatting.
- Boo Crew rules, actual tap firing, pop and rescue growth, edge-lane fan,
  pause/resume of a run, and 640-wide right-edge fitting for hub, settings,
  Coloring and Beat Lab.
- Quiet constants: Master −8 dB quiet, −2 normal; interface −10 dB; Beat Lab
  −14 dB.
- A ~65 dp target at 1080 px and 2.75 px/dp on a 640-wide canvas.

## Unverified (must not be claimed)

- Any frame rate, touch latency, audio latency or battery figure on hardware.
- Speaker loudness; the quietness is a constant and a test, not a listening test.
- Whether the game feels good on a real phone: swipe tuning, tap sizes, thumb
  reach. A 640-wide design is larger than the old 1280 one, but only a device
  can confirm the feel.
- The APK has never been installed or launched on a physical Android device.
- No screenshot of the new layout or Boo Crew has been rendered or inspected.

## Remaining work

1. Install the `v0.2.0` APK on the target phone. Record real observations in
   this file: install, launch, touch targets, loudness, frame rate, audio
   latency.
2. Beat Lab: drag a character onto a chosen pod, not just replace the last pod.
3. Shared screen scaffold: the back/coin/HUD pattern repeats in Monster Rush
   and Boo Crew; one shell would remove that duplication.
4. Next games: Monster Pets (no suffering), Block World, Monster Mayhem.
5. Stronger shop/confirm/gallery coverage.

## Decisions log

| Date | Decision | Why |
|---|---|---|
| 2026-12-06 | Godot 4.7.2, Compatibility renderer | Long-term 2D+3D platform |
| 2026-12-06 | Games are top-level folders with `manifest.tres`; hub discovers them | Adding a game must not touch hub or other games |
| 2026-12-06 | All art procedural, all audio synthesized | Small APK, no licensing, consistent style |
| 2026-12-06 | Music stems scheduled to the next bar | Hides Godot's Android trigger latency |
| 2026-12-06 | Saves: one versioned `user://` JSON, atomic, namespaced per game | Must survive updates; per-game isolation |
| 2026-12-06 | Tests run as a scene, not `--script` | `--script` mode has no autoloads |
| 2026-12-06 | 640×360 design canvas, big UI on by default | Doubles physical units so touch targets reach phone scale |
| 2026-12-06 | Quiet audio on by default, one toggle to turn it up | A child is never surprised by a loud tap |
| 2026-12-06 | Boo Crew saves its run, not only its best | A pause must not erase the parade |
