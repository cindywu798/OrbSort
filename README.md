# OrbSort

> **Tactile Murano Glass Ball Sort Puzzle for iPhone & iPad**

Native **SwiftUI** universal iOS & iPadOS puzzle game (`iOS 16.0+`, Swift 5, zero third-party dependencies, 100% English UI, 100% offline-ready, zero ads, zero tracking).

## Highlights

- **60 Solver-Verified Progressive Levels (Easy → Master) Across 6 Chapters**:
  - **Chapter 1 · First Pour (1–10 · Easy)**: 2–5 lustrous Murano hues in classic 4-orb borosilicate glass vials (`par 3–18`).
  - **Chapter 2 · Rising Spectrum (11–20 · Medium)**: 6–8 richly interleaved color stacks (`par 18–28`).
  - **Chapter 3 · Mystery Veils (21–30 · Tricky)**: Frosted `?` orbs stay veiled until uncovered from above.
  - **Chapter 4 · Tall & Tight (31–40 · Hard)**: Introduces 5-orb Tall Chalices, half-height 2-orb Mini Buffer vials, and the Single Sanctuary (`1` empty tube).
  - **Chapter 5 · Grand Palette (41–50 · Expert)**: 9–11 colors combining tall vessels and mystery veils (`par 28–40`).
  - **Chapter 6 · Master's Crucible (51–60 · Master)**: Up to 12 colors, tall 5-orb vessels, mini buffers, and mystery veils (`par 34–52`) — every level strictly A* solver-proven solvable without boosters!
  - **Daily Sort**: Deterministic UTC daily puzzle with live solvability verification and streak tracking.
  - Level 1 of every difficulty tier (`1, 11, 21, 31, 41, 51`) is unlocked immediately so players can progress sequentially or test any difficulty right away.
- **Fluid Parabolic Pour Choreography & On-Device A* Solver**:
  - Contiguous matching top orbs launch in staggered parabolic arcs across the board, sealing completed vessels with a golden wax-seal cap and crystal chime chord.
  - Built-in pure-Swift weighted A* solver (`BallSortSolver.swift`) powers live **Hint** guidance and automatic **Deadlock** detection.
  - Lossless **Undo**, **Hint**, **+Tube** lifeline, and instant **Restart**.
- **Colorblind Accessibility & 4 Unlockable Studio Themes**:
  - One-tap **Colorblind Orb Symbols** overlay gives all 12 Murano colors a distinct high-contrast emblem.
  - Unlock **Sunlit Atelier**, **Botanical Glass**, **Twilight Observatory**, and **Gilded Apothecary** purely through Stars earned in gameplay.
- **Procedural Murano Glass Audio (`AVAudioEngine`) & Core Haptics**:
  - Zero bundled audio assets; polite `.ambient` audio session yielding to Apple Music/Podcasts, plus optional **Atelier Rain** soundscape.
- **Universal iPhone & iPad Adaptive Workbench**:
  - Scales smoothly from iPhone SE through iPhone 16 Pro Max (up to 14 glass vials without clipping) and transforms into a two-column **iPad Landscape Workbench**.

## Automated iOS CI / TestFlight

- Workflow [`.github/workflows/testflight.yml`](.github/workflows/testflight.yml) archives on `xcode-27` (Universal iPhone + iPad), auto-registers `com.cindy.OrbSort`, exports via Apple Cloud Signing ([`ExportOptions.plist`](ExportOptions.plist)), and uploads straight to TestFlight.
- **Bundle ID**: `com.cindy.OrbSort` · **Apple Team ID**: `G52H23284U` · **Targets**: Universal iPhone & iPad (`TARGETED_DEVICE_FAMILY = "1,2"`)

## Interactive Web Preview

Open [`WebPreview/index.html`](WebPreview/index.html) in any browser to play all **60 Easy-to-Master levels** + **Daily Sort** with parabolic orb flight, live in-browser A* Hints, Colorblind Symbols, all 4 Studio Themes, and procedural Web Audio glass chimes.
