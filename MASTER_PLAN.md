# Slightly Haunted — Master Plan

The definitive design and build document. Engine: Godot 4.7.2. Android, side-loaded.
Resumable by a fresh agent with no conversation history.

---

## 1. Mission

A premium, completely free, completely offline Android gaming **platform** for kids ages
5–10, replacing ad-infested casual games with genuinely entertaining alternatives.

Entertainment first — not an educational product. The measure of success is a child
asking for it again, and a parent who never has to see an ad or a purchase prompt.

**Hard rules — these never bend:**

| Property | Requirement |
|---|---|
| Advertisements | Zero, forever |
| Purchases / IAP | None |
| Accounts | None |
| Tracking / analytics | None |
| Network | Not required, not permitted |
| Energy / lives / timers | None |
| Rewards | Earned through play only |
| Distribution | Side-loaded APK |
| Updates | Must preserve every save |

No daily streaks, no push notifications, no artificial waiting, no loot, no gacha,
no FOMO, no manipulative engagement loops. No pet ever suffers from inactivity.

## 2. Audience and visual identity

Ages 5–10: a 5-year-old must be able to play with **no reading**, and a 10-year-old
must find it funny, not babyish.

- **Cute, slightly spooky monsters.** Original characters only. Soft spooky, comedy,
  deadpan — a ghost in sunglasses, a sandwich with googly eyes, a sad trombone.
- **No gore, no disturbing imagery, no jumpscares**, no copied characters or assets.
  Never the Sprunki black-hat gore flip. Nothing that would worry a parent.
- **No "fellow kids" cringe.** Humor comes from characters and sound, not slang.
- **Icons over text.** Every screen is understandable without reading. Optional
  spoken instructions, never required.
- **Art is procedural by default** — vector-drawn monsters, UI and particles, so the APK
  stays small and there are no asset-licensing risks. Every asset in this project is
  original.

## 3. The roster: 8 venues, 30 activities

The 8 approved categories are **venues**. Activities are individual games inside a
venue. Adding an activity never adds an app.

| Venue | Activities | Notes |
|---|---|---|
| Doodle Studio | Coloring Studio, Free Draw, Stickers & Stamps, Gallery | Coloring is the #1 category for the age band |
| Beat Lab | Beat Mixer, Rhythm Taps | Original synthesized music, soft-spooky switch |
| Block World | Creative Build, Decorating, Animals & Life, Voxel Sandbox (3D) | 2D grid first; the voxel path is its own track |
| Monster Rush | Endless Run, Obstacles & Coins, Costumes | Swipe runner, comic fails |
| Satisfying Stuff | Water Sort, Slime, Popping, Cleaning, Digging, Merging | Calm, no fail, very high retention category |
| Monster Pets | Pet Care, Feeding, Washing, Dressing, Pet Room | Pets never suffer; interaction only adds joy |
| Monster Mayhem | Multiplier Gates, Hole & Grow, Ball Run | Crowd runners, comic chaos |
| Puzzle Party | Block Puzzle, Memory Match, Jigsaw, Matching | No timer, never stuck |

**Order of work:** Coloring Studio → Beat Lab → Water Sort → Monster Rush → Monster
Pets → Puzzle Party → Monster Mayhem → Block World → Voxel sandbox → polish.
Do not build a shallow placeholder to raise a game count. A game ships only when the
child finds it fun and it is polished.

## 4. Architecture: adding a game touches no other game

```
project.godot
src/
  core/            autoload singletons
    games.gd       Games — discovers res://games/*/manifest.tres
    router.gd      Router — screen stack, one host node
    saves.gd       Saves — versioned user:// JSON, migration
    wallet.gd      Wallet — shared coins, earned everywhere, spent everywhere
    catalog.gd     Catalog — cosmetics data, owned + equipped
    audio.gd       Audio — synthesized UI sfx + music clock
    voice.gd       Voice — optional spoken instructions (device TTS, graceful off)
    settings.gd    Settings — sound, voice, reduced motion, large UI
  ui/              theme, procedural monster drawing, big-button widgets
  hub/             home grid, gallery, cosmetics (shop), settings screen
  games/           no: games live at res://games/, top level
```

Games live at `res://games/<id>/`. The contract:

- A **game folder** contains `manifest.tres` (a `GameManifest` resource) and the
  game's script/scenes. Nothing else is required.
- `Games` scans `res://games/` at startup and lists every manifest. The hub renders
  whatever it finds; adding a game changes **no hub code**.
- A game implements a small, stable interface: `id`, `title`, `icon`, `accent`,
  `start()`, `earn_coins()`, `on_back()`. It writes only inside its own save
  namespace (`Saves.ns(id)`).
- Shared services are **autoloads**; games never own currency, saves or audio.
- Development build ships only finished games; unfinished venues are absent from the
  hub, not greyed-out placeholders.

## 5. Technology: Godot 4.7.2

Godot is the right call for a long-lived platform with 2D + future 3D, physics,
crowds, particles and animated characters.

- **Renderer:** Compatibility (OpenGL 3.3) for the widest Android reach and smallest
  binary. 2D-only start; the 3D voxel track may switch to Mobile per scene later.
- **APK size:** keep small with VRAM-compressed imports, size caps, no 3D renderer
  until needed, arm64-v8a + armeabi-v7a only. Budget: 40–70 MB for the full eight.
- **Audio:** all music is synthesised at runtime into `AudioStreamWAV` buffers; stems
  are pre-mixed in key and tempo and started on a shared musical clock, so adding a
  stem is scheduled to the next bar and never sounds late. One-shot UI sfx are short
  and triggered with the immediate visual feedback first. If measured tap→sound is worse
  than ~100 ms on the real device, a small Android `SoundPool` plugin handles one-shots
  and music stays in Godot. **Unverified until measured on hardware.**
- **Touch:** big targets (≥ 64 dp), no hover dependence, per-game orientation,
  responsive layouts for phone and tablet.
- **Persistence:** `user://` JSON with a schema version and migration from day one,
  atomic writes, save on change and on app pause. Six save slots' worth of data max.
- **Accessibility:** optional voice via device TTS (off by default, gracefully absent if
  no voice is installed), reduced motion, larger UI toggle.
- **Parental:** a long-press grown-ups corner with credits, backup/restore to a local
  file, and how-it-works. No other parent features.

## 6. Build and release

- **CI:** GitHub Actions builds the Android APK on every push to `main` and on tags,
  runs the headless test suite, and checks save migration and a frame-budget smoke run.
- **Signing:** one stable application ID and one stable keystore, stored in GitHub
  Actions secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
  `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`). Never in the repo, never in chat.
  Losing the keystore means no updates can install over an existing app — back it up.
- **Release:** each milestone publishes a prerelease APK asset with a changelog entry.
  Updates must preserve existing saves.

Current build state: the CI workflow is written but has not run yet; it uses a
**debug-signed** APK so no signing secret is needed for the first prerelease.

## 7. Verification policy (honesty rules)

Automated verification and physical-device testing are **separate claims**.

- Automated: headless Godot test runs (unit, save round-trip, migration, per-game
  logic), scene instantiation smoke tests, and layout checks. Rendered screenshots on
  the software renderer are visual evidence, not hardware evidence.
- Physical: anything about actual touch latency, frame rate, battery or feel on a real
  Android device is **unverified** until installed and measured on hardware. Never
  claim hardware performance from a desktop screenshot or an emulator.
- Every milestone records in MISSION_STATE.md what was verified, how, and what remains
  unverified.

## 8. Development process

Working in continuous, milestone-based increments. Each milestone:

1. Implements only complete, polished activities — never placeholders.
2. Runs the headless test suite and records results.
3. Renders and inspects the screens it changed (where rendering is available).
4. Commits and pushes verified progress.
5. Updates MISSION_STATE.md and CHANGELOG.md.
6. Publishes an APK prerelease when the milestone is meaningfully playable.

Stop only for a genuine blocker (missing credentials, unavailable toolchain, a hardware
behaviour that needs the user's device).
