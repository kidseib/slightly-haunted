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

The test suite exits non-zero on failure. It covers saves, migration, the
wallet, the catalog, all 20 Water Sort levels (solvability included), the
coloring pages and their hit testing, synthesized audio, and a big-button
layout audit at phone and tablet sizes.

## Build an Android APK

The APK is built in GitHub Actions (`.github/workflows/build.yml`): it runs the
same headless tests, then exports a debug-signed APK and uploads it as an
artifact; tag pushes (`v*`) also publish a prerelease. Debug-signed APKs install
fine on a phone for testing. Store signing is a separate, later step and its key
never enters this repository.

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

Everything above is verified by the headless suite on this machine. It has not
been run on a physical Android phone: touch feel, frame rate, audio latency and
install behaviour are still to be tested on hardware. The APK workflow was
written but has not run yet.

## License

MIT. All art and audio are drawn or synthesised in code; no third-party assets.
