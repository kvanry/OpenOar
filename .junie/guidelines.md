# Junie Project Guidelines — Open Oar

This project uses the root [`AGENTS.md`](../AGENTS.md) as the single source of truth for architecture, coding standards, Cubit-first state management, USB Serial efficiency, and the "Tron of water rowing" visual direction.

## Quick Reference for Junie

1. **Always read `AGENTS.md` first** for core rules and constraints.
2. **Consult `docs/`** before making architectural or UI decisions:
   - `docs/architecture.md` — Feature-first Clean Architecture, Cubit conventions, and DI boundaries.
   - `docs/design_system.md` — Colors, typography, glow/shader guidelines, and HUD layout.
   - `docs/usb_serial_protocol.md` — Background Isolate serial I/O, zero-churn parsing, and mock simulator.
   - `docs/roadmap.md` — Phased feature plan (Games -> Firebase -> Health -> AI Goal Builder).
3. **Verification**:
   - Run `flutter analyze` and `flutter test` after any Dart code changes.
   - Do not introduce `Bloc` where a `Cubit` suffices.
   - Do not block the UI isolate with USB Serial I/O or heavy parsing.
