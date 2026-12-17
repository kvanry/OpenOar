# Open Oar — Visual Design System ("Tron of Water Rowing")

## 1. Aesthetic Philosophy

`open_oar` should feel like piloting a sleek hydro-craft across a dark, bioluminescent digital water grid. Every visual element must balance **futuristic spectacle** with **ergonomic legibility**—the user is physically rowing at high intensity and viewing the screen from 2–3 feet away.

---

## 2. Color Palette

| Role | Hex | Usage |
| :--- | :--- | :--- |
| **Abyssal Void** | `#05070D` | Primary canvas / deep water background |
| **Grid Slate** | `#0B1020` | Elevated HUD panels, translucent cards |
| **Electric Cyan** | `#00F0FF` | Primary boat trail, target pace line, active focus |
| **Hydro Teal** | `#00A3FF` | Water grid perspective lines, secondary telemetry |
| **Neon Magenta** | `#FF007A` | Sprint zones, rival/ghost craft, peak effort |
| **Solar Amber** | `#FFB800` | Threshold warnings, streak multipliers, PR alerts |
| **Emerald Pulse** | `#00FF9D` | Target zone lock-in, recovery phase, completion |
| **Frost White** | `#F0F6FF` | Primary numeric readouts (split, watts, SPM) |
| **Muted Steel** | `#6B7A99` | Units, secondary labels, inactive grid lines |

---

## 3. Typography & HUD Legibility

- **Numeric Readouts**: Always use `tabularFigures` (`FontFeature.tabularFigures()`) for live metrics (`500m split`, `Watts`, `SPM`, `Distance`, `Timer`) so numbers never jitter horizontally as they update.
- **Hierarchy**:
  - **Primary Metric** (e.g., `1:58.4 /500m` or `Watts`): Large, high-contrast Frost White with subtle cyan outer glow.
  - **Secondary Metrics** (`SPM`, `Distance`, `Elapsed`): Medium-large, crisp, anchored to consistent screen corners.
  - **Zone Indicator**: Color-coded peripheral glow or top/bottom light bar so the rower can read their effort zone with peripheral vision alone.

---

## 4. Motion, Shaders & Performance

- **Water Grid & Wake**:
  - Use perspective-projected vector grids or Fragment Shaders (`FragmentProgram`) driven by live boat velocity (`m/s`).
  - Render stroke-catch pulses as expanding cyan/teal ripples or light surges along the hull wake.
- **Frame Budget**:
  - Target locked **60 FPS** (or **120 FPS** on ProMotion/high-refresh displays).
  - Never allocate `Paint`, `Path`, or `Shader` objects inside `CustomPainter.paint()` on every frame—pre-allocate or cache them and mutate only transforms/uniforms.
  - Keep HUD overlays (`RepaintBoundary`) isolated from the 60/120 FPS game canvas so text repaints don't invalidate the entire scene.

---

## 5. Extendable Theme & Localization Architecture

- **Semantic & Widget `ThemeExtension`s** (`lib/core/theme/`):
  - `TronThemeExtension`: Semantic palette (`canvasBackground`, `surfacePanel`, `primaryAccent`, `secondaryAccent`, `sprintAccent`, `warningAccent`, `successAccent`, `primaryText`, `mutedText`) and `metricTabularStyle`, accessed via `context.tronTheme`.
  - Widget-specific extensions (`TronCardTheme`, `NeonButtonTheme`, `TronRiverTheme`) registered in `AppTheme.dark` allow subtree-level overrides via `Theme(data: theme.copyWith(extensions: [...]))` while falling back to `.dark` defaults.
  - Any new reusable custom widget should define its own `ThemeExtension<T>` with `copyWith` and `lerp`, register it in `AppTheme.dark`, and resolve it via `context.customTheme(fallback)`.
- **Localization (`l10n`)** (`lib/l10n/` & `lib/core/l10n/l10n_x.dart`):
  - All user-facing strings live in `lib/l10n/app_en.arb` and are accessed in widgets via `context.l10n`.
