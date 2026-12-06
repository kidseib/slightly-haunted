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
| Boo Crew: endless lane shooter, bop grumps, grow a parade | Built |
| Block World, Monster Pets, Monster Mayhem, more | Roadmap |

Boo Crew is the newest game: swipe to slide, tap a lane to boo down it, bop a
grump and it joins the parade behind you. Every six crew adds a boo to the fan.
A gate needs two boos or one well-timed hop. Nothing ends the run; the whole
parade resumes after a pause or a back, and a big grump takes two boos.

## Run it

Godot 4.7.2 is used. Any Godot 4.4+ should open the project; 4.7.2 is what CI
verifies.

```sh
godot --path .              # play on desktop
godot --headless --path . --import
godot --headless --path . res://tests/tests.tscn   # headless test suite
```

The test suite exits non-zero on failure. Its 872 checks cover saves, schema 2
migration, restore points, the wallet, the catalog, all 20 Water Sort levels
(solvability included), the coloring pages and hit testing, synthesized audio,
every discovered game, Boo Crew's rules, actual tap firing, pop and rescue
growth, the edge-lane fan, pause/resume of a run, 640-wide fitting with
64-dp-scale targets, and quiet audio defaults.

## Get the APK

A debug-signed APK is published as a prerelease on
[`v0.2.0`](https://github.com/kidseib/slightly-haunted/releases/tag/v0.2.0)
and uploaded as a workflow artifact on every green `main` build. Debug-signed
APKs install fine on a phone for testing. Store signing is a separate, later
step and its key never enters this repository.

## Big touch, soft sound

The whole app is laid out on a 640×360 virtual canvas instead of 1280×720, so
one unit is twice as physically large on a phone. Bigger buttons is the default
(`big_ui`), and the round controls are 92 units before that scale. On a
1080-px-wide phone at 2.75 px per dp, a 92-unit button is about 65 dp; the
layout test checks that target and the right edge of every hub, settings,
Coloring and Beat Lab button at 640.

Sound is quiet by default (`quiet`). The Master bus is at −8 dB, interface
sounds at −10 dB, and Beat Lab stems at −14 dB. A grown-up can turn the
gentleness off in Settings → Soft sounds. There is still no volume slider; the
two levels are deliberately simple for a child.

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

Everything above is verified by the headless suite, and the APK is built in CI.
Nothing has been installed on a physical Android phone yet: touch feel, frame
rate, audio loudness on speakers and install behaviour are still unmeasured.
No screenshots have been rendered here; there is no GL rendering in this
environment. The 65 dp figure is a design calculation at 1080 px and 2.75
px/dp, not a measurement on the target phone.

The code still has duplicated screen scaffolding: Boo Crew repeats the back /
coin / HUD pattern from Monster Rush, and the hub header is its own long builder.
A shared screen shell is worthwhile, but it is not a promise of this release.
Beat Lab still cannot drag a chip onto a chosen pod; tapping replaces the last
pod instead. Those are the honest next refinements, not hidden work.

## License

MIT. All art and audio are drawn or synthesised in code; no third-party assets.
