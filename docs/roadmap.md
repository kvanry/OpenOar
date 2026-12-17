# Open Oar — Product Roadmap

## Phase 1: Core Rower & Tron Games (Current)
- **USB Serial Foundation**:
  - `RowerRepository` contract + `MockRowerRepository` simulator.
  - Background Isolate USB Serial transport & protocol parser.
  - `RowerConnectionCubit` with attach/detach/reconnect lifecycle.
- **Tron Design System**:
  - Dark obsidian theme, neon cyan/magenta/emerald tokens, tabular HUD typography, and reusable glowing components.
- **Initial Game Suite**:
  1. **Open Row (Free Grid)**: Endless bioluminescent water grid with live stroke-wake ripples and HUD.
  2. **Pulse / Zone**: Stay locked inside moving target intensity/SPM zones to charge multipliers.
  3. **Meteor / Intervals**: Timed sprint & recovery gates approaching down the Tron water lane.
  4. **Ghost Race**: Side-by-side lane race against a personal best (PB) or target split pace-boat.

## Phase 2: Firebase Persistence & Profiles
- **Authentication**: Anonymous + Google/Apple sign-in via Firebase Auth.
- **Cloud Firestore**: Save completed workouts, split histories, calibration settings, and personal records (with offline-first local caching).

## Phase 3: Health App Integrations
- **Apple HealthKit & Google Health Connect**:
  - Write completed rowing workouts (duration, distance, active calories).
  - Optional live/post-workout heart rate ingestion for zone-based games.

## Phase 4: AI Goal & Workout Builder
- **Goal-to-Workout Engine**:
  - Users describe goals in natural language (e.g., *"Improve my 2k split by 5 seconds over 6 weeks, 3x/week"*).
  - AI generates structured, progressive workouts mapped directly to `open_oar` game modes, target zones, and interval blocks.
