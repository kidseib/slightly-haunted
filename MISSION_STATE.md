# Mission State

Resumable state for a fresh agent with no conversation history.

## Current milestone

**Phase 0 — complete.** The APK is built in CI, published on `v0.1` and now the
fixes are on `main` (`cdaaca6`) with 757 passing checks. The next release blocker
is the dp retune named by the first audit, not another game.

## Environment facts (this workspace)

- Godot: `.tools/Godot_v4.7.2-stable_linux.x86_64`, run headless for tests:
  `./.tools/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import` then
  `./.tools/Godot_v4.7.2-stable_linux.x86_64 --headless --path . res://tests/tests.tscn`
- The test suite MUST be run as the scene `res://tests/tests.tscn`, not with
  `--script`: autoload globals do not resolve in `--script` mode.
- `--import` must be re-run after adding classes or moving files; the project
  global class cache (`.godot/global_script_class_cache.cfg`) is what resolves
  `class_name` types.
- The Godot binary prints a harmless `libfontconfig` warning; it still runs.
- **No GL rendering in this sandbox.** Xvfb + Mesa starts X, but Godot's EGL/GL
  path segfaults here. There are NO rendered screenshots from this machine.
  Visual verification requires a real device or a desktop.
- No Java, no Android SDK, no `gh` CLI. APK builds happen in GitHub Actions.
- No git remote credentials in this workspace. Commits to GitHub are made with the
  GitHub integration tools (`GITHUB_COMMIT_MULTIPLE_FILES`).

## CI history

| Run | Commit | Result |
|---|---|---|
| 47604119225 | 99ca090 | test job passed; APK job failed at `android-actions/setup-android` license step |
| 47605004320 | 032ecee | test job passed; APK job failed at export-template install (4.7.2 has a top-level `templates/` layout) |
| 47606176509 | ed882f7 | test and APK jobs passed; APK artifact uploaded; `v0.1` asset published |
| 47606914586 | bede471 | test and APK jobs passed with the first fixes and docs |

## Verified so far

- Project imports cleanly headless (no parse errors).
- Headless suite: saves defaults/migration/normalise, save round-trip, restore
  points, wallet, catalog, game discovery, coloring page integrity and hit
  testing, synthesized audio, Water Sort structure and all 20 levels proved
  solvable, and a layout audit of hub buttons.
- Test and APK jobs pass in GitHub Actions; the APK can be downloaded.
- All first-fix changes are on `main`: Android back, confirm and grown-ups
  overlays through Router, gallery drafts, restore points, Music setting, room
  backdrop, Water Sort glyph undo and level voice line, Monster Rush sparkle,
  grown-ups single hold. The suite covers the restore-point exclusion and the
  level voice line; back, overlays and audio are code-reviewed, not unit-tested.

## Unverified (must not be claimed)

- Any frame rate, touch latency, audio latency or battery figure on hardware.
- Whether the game feels good on a real phone: swipe tuning, tap sizes, thumb
  reach.
- The APK has never been installed or launched on a physical Android device.
- Install behaviour on the user's older phone (Android 8+ assumed).

## Awaiting the first audit fix: dp sizing

The first audit found the UI is sized in 1280×720 virtual units, not dp. On a
1080-px-wide phone one unit is about 0.31 dp, so a 76-unit button is about 23 dp,
below the 64 dp design target. The layout audit measures units, so it cannot catch
this. Retuning every screen to dp, with one shared screen scaffold and a shared
backdrop, is the next release blocker and should be paired with the first physical
install. Remaining smaller audit items: Beat Lab drag to a chosen pod (next
iteration), dead code cleanup, and stronger shop/confirm/gallery coverage.

## Decisions log

| Date | Decision | Why |
|---|---|---|
| 2026-12-06 | Godot 4.7.2, Compatibility renderer | Long-term 2D+3D platform, physics/crowds/particles needed |
| 2026-12-06 | Games are top-level folders with `manifest.tres`; hub discovers `res://games/*/manifest.tres` | Adding a game must not touch hub or other games |
| 2026-12-06 | All art procedural (drawn in code) | Small APK, no licensing risk, consistent style |
| 2026-12-06 | All audio synthesized at runtime | No sample licensing, no audio files, tiny APK |
| 2026-12-06 | Music stems scheduled to the next bar | Hides Godot's Android trigger latency; keeps stems in sync |
| 2026-12-06 | Saves: one versioned `user://` JSON, atomic, namespaced per game | Must survive updates; per-game isolation |
| 2026-12-06 | Tests run as a scene, not `--script` | `--script` mode has no autoloads |
| 2026-12-06 | Numeric JSON fields coerced after load | JSON reads whole numbers back as floats; keeps coins across updates |
| 2026-12-06 | No ads, purchases, accounts, network, streaks, waiting | Non-negotiable mission rules |
| 2026-12-06 | Prerelease APKs are debug-signed | Installable for testing without any signing secret |
| 2026-12-06 | Layers live in Router, not in each screen | Android back has one owner |

## Next actions

1. Retune the UI to real dp, with a shared screen scaffold and a 64 dp target,
   and make the layout audit compute dp from the real viewport.
2. Install the `v0.1.1` APK on the target phone. Record real device
   observations in this file: install, launch, touch targets, frame rate, audio
   latency.
3. Tune Monster Rush swipe/tap thresholds on the device.
4. Next games: Monster Pets (pet room, no suffering), Block World (2D creative).
5. Beat Lab: drag a character to a chosen pod, and add shop/confirm/gallery
   coverage.

## Open questions for the user

- Exact phone model and Android version for the dp/audio target.
- Whether a code-signing key for store-ready builds should be set up later.
