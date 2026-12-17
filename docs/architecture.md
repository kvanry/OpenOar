# Open Oar — Architecture Guide

## 1. Guiding Principles

- **Feature-First Clean Architecture**: Organize `lib/` by vertical feature slices rather than giant horizontal layers, while keeping strict inward dependency rules (`presentation -> application -> domain <- data`).
- **Cubit-First (`flutter_bloc`)**: Default to `Cubit<State>` for all state management. Only use full `Bloc<Event, State>` if a feature genuinely needs `EventTransformer` operators (e.g., `debounce`, `restartable`, `droppable`).
- **Hardware & Cloud Agnostic Domain**: The `domain` layer defines pure Dart entities and repository contracts. It must never import Flutter UI, USB Serial plugins, Firebase SDKs, or HealthKit/Health Connect packages.
- **High-Frequency vs. Low-Frequency State**:
  - **Low-frequency** (connection status, workout phase, game selection, user profile): Managed via `Cubit` states.
  - **High-frequency** (stroke-by-stroke watts, 500m split, SPM, distance, boat velocity): Streamed from the telemetry pipeline and consumed via `StreamBuilder`, `ValueNotifier`, or `CustomPainter` / game loop ticks without triggering full-screen widget rebuilds.

---

## 2. Target Directory Structure

```text
lib/
├── main.dart
├── app/
│   ├── app.dart                  # Root MaterialApp, theme, global Cubit providers
│   ├── router/                   # Navigation / route definitions
│   └── di/                       # Dependency injection setup
├── core/
│   ├── theme/                    # "Tron of water rowing" colors, typography, shaders
│   ├── utils/                    # Formatting (500m split, duration, watts)
│   └── widgets/                  # Shared glowing HUD cards, neon buttons, gauges
└── features/
    ├── rower_connection/         # USB Serial discovery, Isolate worker, Mock simulator
    │   ├── domain/               # RowerTelemetry entity, RowerRepository interface
    │   ├── data/                 # SerialTransport, Isolate parser, MockRowerRepository
    │   ├── application/          # RowerConnectionCubit & RowerConnectionState
    │   └── presentation/         # Connection banner, device picker, diagnostics
    ├── games/                    # Gamified rowing modes
    │   ├── shared/               # Shared game engine loop, HUD overlay, audio/haptics
    │   ├── pulse_zone/           # Zone-targeting Tron wave game
    │   ├── meteor_interval/      # Sprint/recovery obstacle/target game
    │   └── ghost_race/           # Head-to-head Tron lane race vs. ghost/PB
    ├── workout_history/          # Local persistence -> Firebase sync (Phase 2)
    ├── health_sync/              # HealthKit / Health Connect (Phase 3)
    └── ai_coach/                 # AI goal setting -> structured workouts (Phase 4)
```

---

## 3. Cubit & State Conventions

1. **One Responsibility per Cubit**: Keep Cubits focused (e.g., `RowerConnectionCubit`, `WorkoutSessionCubit`, `GameHudCubit`).
2. **Immutable States**:
   - Prefer Dart 3 `sealed class` hierarchies or `Equatable` value classes for state.
   - Include explicit status states (`initial`, `loading`/`connecting`, `ready`/`active`, `paused`, `completed`, `failure`) rather than ambiguous nullable flags.
3. **No Side-Effect Leaks**:
   - Cancel stream subscriptions and dispose `Isolate` ports in `Cubit.close()`.
   - Never pass `BuildContext` into a Cubit method.
4. **Testing**:
   - Every Cubit must have unit tests using `bloc_test` with mocked repositories.
   - Domain calculators (e.g., 500m split math, intensity zones, calorie estimation, workout scoring) must have pure Dart unit tests.
