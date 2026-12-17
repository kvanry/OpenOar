---
name: new-rowing-game
description: >-
  Use this skill when designing or implementing a new gamified rowing workout
  mode in open_oar with the "Tron of water rowing" aesthetic and 60/120 FPS rendering.
---

# New Rowing Game Workflow

Follow this procedure when building a new gamified workout mode (e.g., Pulse/Zone, Meteor/Intervals, Ghost Race).

## Prerequisites

1. Read [docs/design_system.md](../../../docs/design_system.md) for the Tron water-row palette, tabular HUD typography, and frame-budget rules.
2. Read [docs/architecture.md](../../../docs/architecture.md) for decoupling high-frequency telemetry from Cubit state rebuilds.

## Steps

1. **Define Game Domain Model** in `lib/features/games/<game_name>/domain/`:
   - Workout configuration (targets, intervals, zones, duration/distance).
   - Scoring / streak / zone-accuracy rules as pure, unit-testable Dart logic.
2. **Create Game State Cubit** in `application/`:
   - Manage **low-frequency** lifecycle only: `countdown`, `active`, `paused`, `completed`, `aborted`.
   - Do **not** emit Cubit states on every telemetry packet if it triggers full-tree widget rebuilds.
3. **Build the 60/120 FPS Render Loop** in `presentation/`:
   - Use a `Ticker`, `CustomPainter`, `FragmentProgram`, or game loop that reads high-frequency telemetry (`RowerTelemetry` stream / `ValueNotifier`).
   - Pre-allocate `Paint`, `Path`, and `Shader` objects outside `paint()`.
   - Wrap the HUD overlay in a separate `RepaintBoundary` from the water-grid canvas.
   - Use `FontFeature.tabularFigures()` on all live numeric readouts.
   - Read colors and HUD styles from `context.tronTheme` / custom `ThemeExtension`s (`lib/core/theme/theme_x.dart`) and all HUD copy from `context.l10n` (`lib/l10n/app_en.arb`).
4. **Test with Mock Rower**:
   - Verify gameplay end-to-end using `MockRowerRepository` across varied stroke rates (18–36 SPM) and sudden pauses/resumes.

## Verification

1. Run `flutter analyze` and `flutter test`.
2. Profile frame build/raster times in Flutter DevTools (Profile mode) to confirm no dropped frames or GC spikes.
