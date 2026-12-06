# Mission State

Resumable state for a fresh agent with no conversation history.

## Current milestone

**Phase 0 — Foundations.** Complete except for the first CI APK. Four games are
playable, and the headless suite passes: `TESTS passed=754 failed=0` (the exact
number changes as tests are added; the important part is `failed=0`).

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

## Verified so far

- Project imports cleanly headless (no parse errors).
- Headless suite: saves defaults/migration/normalise, save round-trip, wallet,
  catalog, game discovery (4 games load and are instantiable), coloring page
  integrity and hit testing, synthesized audio (all sfx + all 12 characters),
  Water Sort structure and **all 20 levels proved solvable** with the included
  bounded solver, and a layout audit of hub buttons at 1080x1920 and 1920x1080.
- Water Sort levels were additionally generated and proved solvable offline in
  Python; the GDScript solver test re-proves them on every run.
- Four games are playable: Coloring Studio, Beat Lab, Water Sort, Monster Rush.

## Unverified (must not be claimed)

- Any frame rate, touch latency, audio latency or battery figure on Android hardware.
- Whether the game feels good on a real phone: swipe tuning, tap sizes, thumb reach.
- The Android APK workflow has not run yet; the first APK has not been built.
- Install behaviour on the user's older phone (Android 8+ assumed).
- Nothing has been tested on a physical Android device. Automated tests are not a
  substitute for a child playing it.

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
| 2026-12-06 | Signing keystore only in GitHub Actions secrets (not wired yet) | Never commit secrets |
| 2026-12-06 | Prerelease APKs are debug-signed | Installable for testing without any signing secret |

## Next actions

1. Push the repository, watch the first Actions run, fix anything CI reveals.
2. Build the first debug APK artifact and publish a `v0.1` prerelease.
3. Physically install on the target phone. Record real device observations in
   this file: install, launch, touch targets, frame rate, audio latency.
4. Tune Monster Rush swipe/tap thresholds on the device.
5. Next games: Monster Pets (pet room, no suffering), Block World (2D creative).

## Open questions for the user

- Exact phone model and Android version for the audio latency floor (currently
  designed defensively for Android 8+ and low-end hardware).
- Whether a code-signing key for store-ready builds should be set up later.
