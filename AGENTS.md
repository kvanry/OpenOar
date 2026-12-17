# Open Oar — AI Agent Guidelines

> **Project**: `open_oar` — A Flutter-based, open-source replacement for the Ergatta subscription rowing app.
> **Aesthetic**: Futuristic water rowing ("Tron of water rowing").
> **Scope**: Shared instructions for **Antigravity** and **JetBrains Junie**.

---

## 1. Project Vision & Roadmap

`open_oar` delivers high-craft, gamified indoor water-rowing workouts without a recurring subscription.

1. **Phase 1 — Core Rower & First Games (Current Focus)**:
   - Low-latency USB Serial communication with the physical rower (e.g., WaterRower S4 / USB-CDC / FTDI).
   - Deterministic mock/simulator telemetry source so UI and games can be developed and tested without hardware.
   - Clean, Cubit-driven architecture and the core "Tron of water rowing" design system.
   - Multiple gamified workout modes (e.g., Pulse/Zone, Interval/Meteor, Race/Ghost, Open Row).
2. **Phase 2 — Cloud Sync & Persistence**:
   - Firebase (Auth + Firestore) for user profiles, workout history, personal records, and calibration.
3. **Phase 3 — Health Ecosystem Integration**:
   - Apple HealthKit / Google Health Connect sync for completed workouts, heart rate, calories, and distance.
4. **Phase 4 — AI Goal & Workout Builder**:
   - AI-assisted goal setting that translates user fitness objectives into structured, gamified workout plans.

---

## 2. Tech Stack & Conventions

- **Framework**: Flutter (Dart SDK `^3.12.2`, see `pubspec.yaml`).
- **State Management**: `flutter_bloc` — **prefer `Cubit` over `Bloc`** for lower boilerplate and overhead unless event-stream transformations (`debounce`, `droppable`, `restartable`) are strictly required.
- **Architecture**: Feature-first Clean Architecture (Presentation -> Application/Cubit -> Domain -> Data/Hardware).
- **Linting**: `package:flutter_lints/flutter.yaml` via `analysis_options.yaml`. Keep `flutter analyze` at zero warnings/errors.

### Essential Commands

```bash
flutter pub get          # Install dependencies
flutter gen-l10n         # Generate AppLocalizations from lib/l10n/*.arb
flutter analyze          # Static analysis (must pass cleanly)
flutter test             # Run unit, Cubit, and widget tests
```

---

## 3. Architectural Rules (Strict)

1. **Cubit-First State Management**:
   - Use `Cubit<State>` with immutable state classes (e.g., `Equatable` or sealed Dart 3 state classes).
   - Keep Cubits thin: they coordinate use cases/repositories and emit UI states. No raw USB byte parsing, no direct SQL/Firebase calls, and no `BuildContext` inside Cubits.
2. **Isolate-Based USB Serial Efficiency**:
   - **Never** perform USB Serial polling, framing, or byte-to-metric parsing on the main UI isolate.
   - Run serial I/O and packet parsing inside a dedicated background `Isolate` (or worker) and emit immutable, throttled telemetry snapshots to the main isolate.
   - Avoid per-frame/per-packet heap allocations in hot paths (reuse byte buffers / `Uint8List` views where practical).
   - All hardware access must sit behind a `RowerTransport` / `RowerRepository` abstraction so a **Mock Rower Simulator** can be swapped in seamlessly for tests and desktop/emulator development.
3. **60/120 FPS Game Rendering**:
   - Decouple the game render loop (`Ticker` / `CustomPainter` / Flame / Fragment Shaders) from Cubit state rebuilds.
   - Use `BlocSelector` or `ValueListenable` / `Stream` for high-frequency telemetry (split pace, watts, stroke rate, distance) so the entire widget tree does not rebuild on every packet.
4. **Dependency Boundaries**:
   - `domain/` must have **zero** Flutter UI (`material.dart`, `cupertino.dart`), Firebase, or USB plugin imports.
   - External integrations (USB Serial, Firebase, HealthKit/Health Connect, AI providers) belong in `data/` behind domain interfaces.
5. **Localization (Zero Hardcoded UI Strings)**:
   - **Never** hardcode user-facing strings in presentation widgets.
   - Add all UI copy to `lib/l10n/app_en.arb` (with `@key` descriptions and placeholder metadata), run `flutter gen-l10n`, and access strings via `context.l10n` (`lib/core/l10n/l10n_x.dart`).
   - Keep `domain/` and `application/` free of `BuildContext` and `AppLocalizations`—throw typed domain failures/codes and map them to localized copy in `presentation/`.
6. **Extendable Theming (`ThemeExtension`)**:
   - **Never** reference `AppColors.*` or `AppTypography.*` directly inside feature pages or custom widgets.
   - Read colors and typography from `context.tronTheme`, `context.colorScheme`, and `context.textTheme` (`lib/core/theme/theme_x.dart`).
   - When creating a new reusable custom widget with dedicated visual tokens, define an immutable `ThemeExtension<MyWidgetTheme>` (implementing `copyWith` and `lerp`), register its default instance in `AppTheme.dark`, and resolve it with `Theme.of(context).extension<MyWidgetTheme>() ?? MyWidgetTheme.dark` (or `context.customTheme(MyWidgetTheme.dark)`) so subtrees and future themes can override it cleanly.

---

## 4. Visual Direction ("Tron of Water Rowing")

- **Palette**: Deep obsidian/void water backgrounds (`#05070D`–`#0B1020`), electric cyan (`#00F0FF`) for primary telemetry and water-wake trails, neon magenta/amber for intensity zones, sprints, and rival/ghost pacing.
- **Motion & Feel**: Crisp glowing vector lines, perspective water-grid lanes, responsive stroke-ripple feedback, and high-contrast, glanceable typography readable at a distance while rowing.
- **Audio/Visual Sync**: Every catch, drive, and recovery phase should feel tactile and responsive.

---

## 5. Reference Documentation & Skills

Read these before designing or implementing features in their respective areas:

- **Architecture & Folder Structure**: [docs/architecture.md](docs/architecture.md)
- **Visual Design System**: [docs/design_system.md](docs/design_system.md)
- **USB Serial & Telemetry Pipeline**: [docs/usb_serial_protocol.md](docs/usb_serial_protocol.md)
- **Product Roadmap & Game Concepts**: [docs/roadmap.md](docs/roadmap.md)

Antigravity Skills (in `.agents/skills/`):
- `new-cubit-feature` — Feature-first Cubit + repository + test workflow.
- `new-rowing-game` — Building a new Tron-styled gamified workout mode.
- `usb-serial-telemetry` — High-efficiency Isolate-based USB Serial & simulator work.

## 6. Technical Environment Details

Flutter 3.44.6 • channel stable • https://github.com/flutter/flutter.git
Framework • revision ee80f08bbf (5 months ago) • 2026-07-08 15:02:06 -0700
Engine • hash d3a3293399556a85388faf8c6f0723a7a5597aa8 (revision 83675ed276) (5 months ago) • 2026-06-30 16:59:03.000Z
Tools • Dart 3.12.2 • DevTools 2.57.0
