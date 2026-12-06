# Slightly Haunted — a kids' arcade app

**Date:** 2026-12-06
**Status:** approved 2026-12-06. The product goals and rules below still stand.
The technology changed after approval: the app is now Godot 4.7.2 rather than
web/Capacitor, because the long-term plan is 2D plus a future 3D voxel world.
See MASTER_PLAN.md for the current architecture.

---

## The why

A dad's son (5–10) plays ad-stuffed hyper-casual games: coloring books, Sprunki,
Minecraft, Roblox, subway runners. Every one interrupts play with an ad every ~30
seconds, and several ship a trigger that turns a cute music toy into gore —
Sprunki's black hat flips the screen to floating eyes and blood-red skies, and
Australia's eSafety Commissioner and primary schools have warned parents about it.

This app is those games with **zero ads, zero accounts, zero internet permission,
zero purchases**. Side-loaded straight onto a phone. The bar is his reaction:

> "oooo dad can I download this"

## What it is

One Android app. A home grid of five separate mini-games. No punishing fail
states, no stressful timers, nothing to buy.

Tone: **soft-spooky** — a ghost in tiny sunglasses, a sandwich with googly eyes, a
sad trombone when something flops. Deadpan and funny, slightly cursed. Never gory,
never horror, never "hey there, fellow kids".

Everything he makes lives in one gallery and survives closing the app.

## Goals

- Five distinct games, each a complete little toy, reachable in one tap from home.
- Nothing he makes is ever lost.
- Every screen is playable by a 5-year-old with no reading.
- Works on a phone held portrait and a tablet.

**Non-goals:** horror or gore, ads, analytics, accounts, cloud sync, leaderboards,
multiplayer, in-app purchases, ratings prompts, online content of any kind.

**Anti-goals:** anything that makes a 5-year-old feel like he is failing; any
paywall, rating or sign-in screen; any text he must read to proceed; anything a
parent would be uneasy about leaving him alone with.

## The five games

1. **Doodle** — coloring. Eight line-art pages, each drawn as
   region-addressable closed paths with stable ids, so a tap fills exactly the
   shape he tapped. Tap-to-fill bucket plus a brush, undo. A saved drawing is a
   **per-region colour map** keyed to the page id, not a flat image — so he can
   reopen it later and keep colouring. Art and coloring is the strongest category
   at this age (art & coloring 37–50% of kid play by age band).
2. **Beat Lab** — a Sprunki-style mixer. Seven stage slots; drag character chips
   onto them and each layers a loop — beat, effect, melody, voice — all in key and
   on the beat. Twelve chips across those four loop types; a chip can be swapped
   into an occupied slot, not only cleared. A **spooky switch** shifts everything
   to a minor key and a purple palette. Soft-spooky, never gore: no black-hat gore
   trigger, no eyes, no blood. A saved mix is the **arrangement** — seven chip ids
   plus the spooky state — not an audio file, so it reopens live and he keeps
   mixing.
3. **Block World** — snap-block scene builder. One fixed room per screen, tap to
   place a block, no pan or zoom, so a 5-year-old finger never drags the world by
   accident. Build a little room, leave, come back to it exactly as it was.
4. **Block Puzzle** — drag shaped pieces onto a grid, clear lines. No timer, no
   game over, no punishment for a bad guess. When nothing fits, the tray gently
   reshuffles to always include a piece that does, so he is never stuck.
5. **Rush** — a swipe endless runner. Coins he actually spends: they unlock
   goofy costumes, all earned by playing, nothing purchased. Silly flops, comic
   fails.

Plus **the gallery**: drawings, mixes and worlds in one place, all reopenable.

## Art direction

- Bright candy base palette so a 5-year-old is delighted, with a purple/near-black
  "spooky" accent layer for the 10-year-old's sense of humor.
- The humor comes from characters and sound, never from text — a ghost in
  sunglasses, a block with googly eyes, a sad trombone on a flop. No reading gate.
- Icons-only UI. Tap targets ≥ 64 dp. Primary controls inside thumb reach.
- Portrait on a phone; reflows to a wider stage and canvas on a tablet.

## The how

**Built in Godot 4.7.2, shipped as a side-loaded Android APK.**

Chosen over a web/Capacitor wrapper and over native Kotlin:

- A single engine carries 2D art, rhythm play and a future 3D voxel world, so the
  platform is not rewritten when it grows.
- Everything offline, no WebView, no browser engine, no network permission.
- Procedural art and synthesized audio keep the APK small and the look its own.

- **Stack:** Godot 4.7.2, Compatibility renderer, GDScript. One host scene and
  autoload services; no framework sprawl.
- **Audio:** stems synthesised at runtime into `AudioStreamWAV` (drum machine, bell,
  arp, pad, and a formant "doo" lead). No audio files, no licensing, tiny APK.
- **Storage:** one versioned `user://saves/save.json`, atomic writes, a backup copy
  and per-game namespaces.
- **Manifest:** no `INTERNET`, no `AD_ID`, no billing, no analytics. Verified
  after the first build.
- **Everything local:** no network calls anywhere; fully working in airplane mode.
- **Device floor:** Android 8+ assumed, defensive canvas, audio and touch APIs.

## Sizing

A project. Phased so there is something to play after every phase:

- **Phase 1 — the shell, Doodle and Beat Lab.** The two he is drawn to hardest;
  proves the whole stack end to end, and **ends with an installable APK** so he has
  something real in his hand from phase 1 onward.
- **Phase 2 — Monster Pets, Block World and the gallery.**
- **Phase 3 — Rush, Monster Mayhem, Puzzle Party, polish and APK packaging.**

## Calls I made (correctable)

- Five games rather than two, because "most complete app feel" was the ask.
- Godot over a web wrapper, to keep canvas, audio and a future 3D world in one
  engine and to stay fully offline.
- Synthesised stems instead of sample files, for licensing and APK size.
- A long-press "grown-ups" corner with credits and how-it-works — nothing else
  aimed at parents.

## Resolved after the builder check

- **Doodle line art** is hand-authored region paths, 8 pages; a saved drawing keeps
  its per-region colours and reopens for more colouring.
- **Beat Lab mixes save as arrangements**, not audio files, and reopen live.
- **Rush coins unlock costumes** — earned, never bought.
- **Block Puzzle never dead-ends:** the tray reshuffles to always offer a fitting
  piece.
- **Block World is one fixed room** per screen, no pan or zoom.
- **APK from phase 1**, so the toolchain is front-loaded rather than a phase-3
  surprise.
- **Device floor is defensive**, so an older phone or a Fire tablet still works.

## What is left to the builder

- Exact palette values, page art and character designs.
- Whether Rush gets a gentle no-fail mode or a comic fail.
- Android build toolchain (JDK, Android SDK, Gradle) setup and the signing key.

## Risks

- The APK cannot be run on a real device from this machine — the son and dad are
  the first to test the install.
- Packaging the APK needs a full Android toolchain in CI. If that is unavailable,
  the project still runs on desktop and can be sideloaded later.
