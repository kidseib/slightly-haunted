# Roadmap

Milestones, in order. Each one ends with an installable APK and updated docs.
Nothing ships as a placeholder.

## Phase 0 — Foundations (complete, first APK published)

- [x] Repository, design docs, master plan
- [x] Godot 4.7.2 project, autoload core (Saves, Settings, Wallet, Catalog, Audio,
      Voice, Games, Router)
- [x] Game manifest contract and dynamic discovery (`res://games/*/manifest.tres`)
- [x] Hub shell with procedural monster and big-button UI
- [x] Versioned saves with migration and atomic writes
- [x] Headless test harness (run as `res://tests/tests.tscn`)
- [x] GitHub Actions workflow (tests + debug APK + prerelease)

## Phase 1 — First playable release

- [x] Coloring Studio (Doodle): 8 pages, fill + brush, undo, gallery
- [x] Beat Lab: 12 original characters, 7 slots, spooky switch, saved mixes
- [x] Hub: coins, gallery, cosmetics, settings, grown-ups corner
- [x] Water Sort: 20 solvable levels, undo, no timer
- [x] Monster Rush: endless lanes, swipe/tap, comic fails, coins
- [x] Boo Crew: endless three-lane shooter, grow and keep the parade
- [x] Touch pass: 640-wide design, big UI on, 92-unit controls, wrapped palettes
- [x] Soft sound pass: quiet default, one grown-up toggle
- [x] Schema 2 saves: one-time migration to the new touch and audio defaults
- [ ] Acceptance on a real phone: installable APK, saves survive restart,
      speaker loudness and touch feel confirmed
- [ ] Beat Lab drag a character onto a chosen pod

## Phase 2 — Sandbox

- Monster Pets: feed/wash/dress/play, pet room, no suffering
- Block World: 2D creative tile sandbox, decorations, animals, save worlds

## Phase 3 — Arcade

- Monster Mayhem: multiplier gates, another crowd runner
- More Monster Rush obstacles, costumes and comic fails
- Boo Crew extra enemy kinds, a second road and crew abilities

## Phase 4 — Brain

- Puzzle Party: block puzzle with a guaranteed fitting tray, memory match
- Jigsaw and matching, no timer, never stuck

## Phase 5 — Voxel track

- 3D voxel creative sandbox in Block World, behind the same save contract

## Phase 6 — Expansion to 30 activities

- Digging, merging, cooking, gardening, decorating, memory, jigsaw, matching,
  hole-and-grow, ball runs, stickers, free draw, rhythm taps, cleaning, popping
- One folder per activity; hub code untouched

## Standing work

- Automated testing on every change; visual inspection of changed screens
- Save migration tests before every release
- Real-device acceptance before claiming touch, audio or performance
- APK prerelease per milestone with changelog
