# Changelog

All notable changes. Format loosely follows Keep a Changelog.

## [0.2.0] — bigger touch, softer sound, Boo Crew

### Added

- **Boo Crew**, an endless three-lane shooter. Swipe to slide, tap a lane to
  boo down it, and every grump or sock you bop joins the parade behind you.
  Every 6 crew adds a boo to the fan (up to three lanes). Big grumps take two
  boos. A gate needs two boos, or one well-timed swipe-up hop. The run never
  ends; it resumes with the same parade after a pause, a back or a killed app.
  Nine kid-safe milestone jokes, from "certified spooky" to "the parade is
  ungovernable".
- A run snapshot in the game's own save namespace, so pausing or leaving no
  longer loses the crew a child just built.
- `CrewRules`, a small deterministic rules module with tests for lanes, drag,
  bullets, hit boxes, growth, the cap, milestones and every joke line.

### Changed

- **Touch targets:** the design canvas is 640×360 instead of 1280×720, so every
  control is physically twice as large on a phone. Bigger controls is the
  default. Round buttons are 92 units; the settings switches and the crowded
  hub header were reflowed instead of squeezed.
- Coloring's ten swatches are now five per row at 92 units; Beat Lab's seven
  pods wrap four per row and its twelve chips five per row at 92 units. The
  old 52- and 62-unit buttons were 37–44 dp and are gone.
- Settings lives in a scroll container, so its rows still fit a short phone.
- **Sound:** quiet is the default. Master is −8 dB (−2 when turned up),
  interface voices are −10 dB, Beat Lab stems are −14 dB, and turning quiet
  off in Settings → Soft sounds raises the whole app a little.
- Saves schema 2: existing v1 saves migrate to big touch and quiet sound once;
  missing settings keys are added afterward without dropping a choice.
- Version 0.2.0 in `project.godot`.

### Fixed

- A three-boo fan no longer duplicates a lane at the left or right edge.
- A malformed v1 `settings` value no longer crashes migration.
- The grown-ups version line formats correctly over the whole sentence.
- Coloring swatches and Beat Lab chips no longer run off a 640-wide screen.

### Verified

- `TESTS passed=893 failed=0` headless locally and on the tag in CI run `47613311435`.
- The new checks cover Boo Crew's rules, real tap firing, pop and rescue
  growth, unique edge lanes, pause/resume of a run, 640-wide fitting, a
  ~65 dp target at 1080 px and 2.75 px/dp, and quiet audio constants.
- The `v0.2.0` prerelease carries the APK built from this tag. The
  `v0.1.1` APK remains downloadable, but it predates every fix in this
  section. The `v0.1.2` tag was created for the save-before-leave change; it
  never produced a published release.

### Not verified

- No physical Android install, speaker loudness, touch feel, frame rate or
  audio latency has been measured. The touch and sound claims are design
  calculations and code constants, not a phone observation.
- No rendered screenshot or visual inspection exists from this environment.

### Still next

- Beat Lab has no drag-to-a-chosen-pod; a tapped chip still replaces the last
  pod.
- A shared screen scaffold would remove the repeated back/coin/HUD code.

## [0.1.1] — first downloadable APK

### Added

- Debug-signed APK built in GitHub Actions, uploaded as a workflow artifact
  and published on the `v0.1.1` prerelease.
- A `level` voice line for Water Sort.
- The equipped room drawn behind the hub.

### Fixed

- Android back closes a layer, steps back to the hub, and only leaves the app
  from the hub. Confirmations and the grown-ups corner live in Router.
- Backing out of a saved gallery drawing no longer overwrites that page's
  in-progress draft.
- Restore points no longer offer `before-restore.json` back.
- Beat Lab respects the Music setting.
- Monster Rush places its coin sparkle after the sparkle has a size.
- Water Sort's Undo is a glyph button; the grown-ups corner needs one 1.2 s
  hold; a new drawing plays its success sound again.
- CI uses the runner's Android SDK and the 4.7.2 `templates/` layout.

### Verified

- `TESTS passed=757 failed=0` headless locally and in the CI test job.
- CI run `47606176509` built the APK and published the `v0.1` asset.
- Nothing was installed or played on a physical phone.

### Known limitations

- Pages and mixes were planned to save on pause, but did not in this build:
  system back could lose a draft or mix. That is fixed in 0.2.0.
- The UI was 1280×720 virtual units, about 23 dp for a 76-unit button on a
  1080-px phone. That is fixed in 0.2.0.
- Beat Lab could not drag a chip to a chosen pod.
