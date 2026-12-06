# Slightly Haunted

A completely free, offline, ad-free Android game platform for kids ages 5–10.
Softly spooky, funny, original, and made to be actually fun: no streaks, no
timers, no purchases, no accounts, no internet.

## The promise

- Zero ads, purchases, accounts or tracking.
- Zero internet requirement. Everything is offline.
- No limited lives, no artificial waiting, no manipulative rewards.
- Saves always survive updates (versioned, atomic, backed up).

These are non-negotiable: see `MASTER_PLAN.md` and `docs/2026-12-06-slightly-haunted-design.md`.

## What is playable

| Activity | State |
| --- | --- |
| Hub: games, coins, gallery, shop, settings, grown-ups corner | Built |
| Coloring Studio: 8 original pages, fill, brush, undo, save to gallery | Built |
| Beat Lab: 12 original characters, 7 slots, spooky switch, saved mixes | Built |
| Water Sort: 20 proved-solvable levels, undo, no timer | Built |
| Monster Rush: endless lanes, swipe/tap, comic fails, coins | Built |
| Block World, Monster Pets, Monster Mayhem, more | Roadmap |

## Run it

Godot 4.7.2 is used. Any Godot 4.4+ should open the project; 4.7.2 is what CI verifies.

```sh
godot --path .              # play on desktop
godot --headless --path . --import
godot --headless --path . res://tests/tests.tscn   # headless test suite
```

The test suite exits non-zero on failure. It covers saves, migration, restore
points, the wallet, the catalog, all 20 Water Sort levels (solvability
included), the coloring pages and their hit testing, synthesized audio, and a
big-button layout audit at phone and tablet sizes.

## Get the APK

A debug-signed APK is published on the [`v0.1` prerelease](https://github.com/kidseib/slightly-haunted/releases/tag/v0.1)
and uploaded as a workflow artifact on every green `main` build. Debug-signed
APKs install fine on a phone for testing. Store signing is a separate, later
step and its key never enters this repository.

## Layout

```
project.godot        Godot project; autoloads are the only global state
src/core/            saves, settings, wallet, catalog, audio, voice, game loading, router
src/ui/              palette, procedural glyphs and shapes, kit, monster, buttons
src/hub/             hub shell, cards, gallery, shop, settings, grown-ups corner
src/main.gd          the one scene every screen is mounted inside
games/<id>/          one folder per game: manifest.tres + its scripts
tests/               headless suite and the scene that runs it
docs/                the approved design and plans
```

Adding a game means adding one folder with a `manifest.tres`. The hub discovers
it; no hub code changes. That is how the 30-game roadmap grows.

## Honest status

Everything above is verified by the headless suite, and the APK is now built in
CI and published as a prerelease. Nothing has been installed on a physical
Android phone: touch feel, frame rate, audio latency and install behaviour are
still to be tested on hardware.

The screens are laid out in 1280×720 virtual units, not dp. On a phone that is
about 0.3 dp per unit, so a 76-unit button is roughly 23 dp, below the design's
64 dp target. Retuning the UI to real dp is the next release blocker and should
be done together with the first physical install. The layout audit measures
virtual units, so it cannot catch this; only a device can settle it.

## License

MIT. All art and audio are drawn or synthesised in code; no third-party assets.
