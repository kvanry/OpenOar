---
name: new-cubit-feature
description: >-
  Use this skill when creating or refactoring a feature slice in open_oar using
  feature-first Clean Architecture and Cubit state management (flutter_bloc).
---

# New Cubit Feature Workflow

Follow this procedure whenever adding a new feature or screen to `open_oar`.

## Prerequisites

1. Read [docs/architecture.md](../../../docs/architecture.md) to confirm layer boundaries.
2. Confirm whether the feature requires `Cubit` (default) or `Bloc` (only if `EventTransformer` operators are strictly needed).

## Steps

1. **Create Feature Directory Structure** under `lib/features/<feature_name>/`:
   - `domain/`: Pure Dart entities, value objects, and abstract repository interfaces. Zero Flutter/Firebase/USB imports.
   - `data/`: Concrete repository implementations, DTOs, and data sources (USB, Firebase, Health, AI).
   - `application/`: `<Feature>Cubit` and immutable `<Feature>State` (Dart 3 `sealed class` or `Equatable`).
   - `presentation/`: Pages, widgets, and `BlocBuilder`/`BlocSelector` bindings.
     - Add all user-facing copy to `lib/l10n/app_en.arb`, run `flutter gen-l10n`, and access strings via `context.l10n` (`lib/core/l10n/l10n_x.dart`).
     - Read theme tokens via `context.tronTheme`, `context.colorScheme`, and `context.textTheme` (`lib/core/theme/theme_x.dart`)—never hardcode `AppColors` or `AppTypography`.
     - For new reusable custom widgets, define a `ThemeExtension<T>` (with `copyWith` and `lerp`), register it in `AppTheme.dark`, and read it via `context.customTheme(fallback)`.
2. **Design the Cubit & State**:
   - Keep state transitions explicit (`initial`, `loading`, `ready`, `failure`).
   - Cancel any `StreamSubscription`s or timers in `close()`.
   - Never pass `BuildContext` into Cubit methods.
3. **Wire Dependencies**:
   - Register the repository and Cubit factory in `lib/app/di/`.
   - Provide the Cubit at the appropriate route or app scope.
4. **Write Tests** under `test/features/<feature_name>/`:
   - Domain unit tests for pure logic/math.
   - `bloc_test` unit tests for every Cubit state transition using mocked repositories.

## Verification

1. Run `flutter analyze` and confirm zero issues.
2. Run `flutter test` and confirm all tests pass.
