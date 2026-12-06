# Changelog

All notable changes. Format loosely follows Keep a Changelog.

## [Unreleased]

### Added — first playable platform

- Godot 4.7.2 project with one scene mount (`src/main.gd`) and eight autoloads:
  Saves, Settings, Wallet, Catalog, Audio, Voice, Games, Router.
- Versioned, atomic, backed-up local saves with per-game namespaces and migration
  from the pre-version prototype. Saves survive updates; coins are preserved even
  though JSON reads whole numbers back as floats.
- Hub: procedural monster, games grid discovered from `res://games/*/manifest.tres`,
  coins pill, gallery, shop and settings buttons, big tap targets audited at phone
  and tablet sizes.
- Coloring Studio: 8 original drawn pages, fill and brush, undo, drafts per page,
  save to the local gallery with coins.
- Beat Lab: 12 original characters, 7 slots, spooky switch, 12-bar loop, saved
  mixes in a game namespace.
- Water Sort: 20 levels generated and proved solvable offline, pure rules module,
  undo, no timer, no lives.
- Monster Rush: three lanes, swipe and tap controls, jump and duck, comic bonks,
  coins banked as they are picked up, endless with no game over.
- Catalog: 16 original hats, skins and rooms with coins as the only currency.
- All art drawn procedurally; all audio synthesized at runtime (sfx and two-bar
  music stems). No asset files, no licensing, tiny APK.
- Headless test suite run as a scene: 754 checks, covering saves, migration,
  wallet, catalog, game discovery, coloring hit testing, audio, all 20 Water Sort
  levels proved solvable, and a big-button layout audit.
- GitHub Actions workflow: headless import + tests, Android SDK, debug APK build,
  artifact upload, prerelease on tags.
- Android export preset, app id `dev.kidseib.slightlyhaunted`.

### Fixed

- JSON float/integer mismatch reset the coin total on load.
- `namespace` is a reserved word in GDScript; draft storage renamed.
- Game cards shadowed `Button.icon`; glyph field renamed.
- Missing `Palette.SOFT`, a stray indent in the coloring save path, a renamed
  helper call in Monster Rush, and a missing "gallery" voice line.
- A tap now has its own sound rather than the generic fallback.

### Verified

- `TESTS passed=754 failed=0` headless.
- Project imports with no parse errors.

### Not yet verified

- The Android APK build has not run yet.
- Nothing has been installed or played on a physical Android phone.
