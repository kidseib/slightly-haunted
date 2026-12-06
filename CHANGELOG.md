# Changelog

All notable changes. Format loosely follows Keep a Changelog.

## [0.1.1] — first downloadable APK

### Added

- Debug-signed APK built in GitHub Actions, uploaded as a workflow artifact and
  published on the `v0.1` prerelease (about 28.5 MB).
- A `level` voice line for Water Sort, so finishing a level no longer says
  "Saved!".
- The equipped room is now drawn behind the hub, in its shape and accent colour.

### Fixed

- Android back now closes a layer, steps back to the hub, and only leaves the
  app from the hub. Pages and mixes save on pause as well as on back.
- Backing out of a saved gallery drawing no longer overwrites that page's
  in-progress draft.
- Restore points no longer offer `before-restore.json` back, which used to flip
  the same restore on a second press.
- Beat Lab respects the Music setting: turning music off stops the stems, turning
  it on restarts them on the next bar.
- Monster Rush places its coin sparkle after the sparkle has a size.
- Water Sort's Undo is a glyph button like the rest of the app instead of a text
  button.
- The grown-ups corner needs one 1.2 s hold, not two invisible waits.
- CI: the runner's own Android SDK is used with its licenses accepted; the
  4.7.2 export templates are installed from their top-level `templates/` layout.

### Verified

- `TESTS passed=757 failed=0` headless locally and in the CI test job.
- CI run `47606176509`: test job and APK job both succeeded; APK artifact and
  `v0.1` prerelease asset exist.
- The APK has not been installed or played on a physical phone.

### Known release blocker

The UI is laid out in 1280×720 virtual units, not dp. On a 1080-px-wide phone a
76-unit button is about 23 dp, below the 64 dp target. The layout audit counts
units, so it cannot catch this. Retuning every screen to dp is the next release
blocker, best done together with the first physical install.

## [Unreleased]

### Added — first playable platform

- Godot 4.7.2 project with one scene mount (`src/main.gd`) and eight autoloads:
  Saves, Settings, Wallet, Catalog, Audio, Voice, Games, Router.
- Versioned, atomic, backed-up local saves with per-game namespaces and migration
  from the pre-version prototype. Saves survive updates; coins are preserved even
  though JSON reads whole numbers back as floats.
- Hub: procedural monster, games grid discovered from `res://games/*/manifest.tres`,
  coins pill, gallery, shop and settings buttons.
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
- Android export preset, app id `dev.kidseib.slightlyhaunted`.

### Fixed

- JSON float/integer mismatch reset the coin total on load.
- `namespace` is a reserved word in GDScript; draft storage renamed.
- Game cards shadowed `Button.icon`; glyph field renamed.
- Missing `Palette.SOFT`, a stray indent in the coloring save path, a renamed
  helper call in Monster Rush, and a missing "gallery" voice line.
- A tap now has its own sound rather than the generic fallback.

### Not yet verified

- Nothing has been installed or played on a physical Android phone.
- Frame rate, touch latency, audio latency and battery life are unmeasured.
