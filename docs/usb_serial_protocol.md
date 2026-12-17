# Open Oar — USB Serial & Telemetry Pipeline

## 1. Performance & Efficiency Goals

Rowing telemetry (paddle wheel / flywheel pulses, stroke catch/finish events, distance, instantaneous speed) arrives continuously over USB Serial. Efficiency is critical:

1. **Zero UI Jank**: Serial reads, framing, checksums, and protocol parsing must **never** run on Flutter's main UI isolate.
2. **Minimal Allocations**: Avoid creating temporary `String`s, `List<int>` copies, or intermediate objects per raw byte/packet in the hot loop.
3. **Backpressure & Throttling**: Decouple raw hardware packet rate from UI/game state updates. Emit immutable `RowerTelemetry` snapshots at a steady cadence (e.g., 20–30 Hz or on meaningful stroke-state change) while accumulating exact distance/stroke counts in the worker.

---

## 2. Pipeline Architecture

```text
[Physical Rower (USB-CDC / FTDI)]
        │  (USB Serial bytes)
        ▼
[Background Dart Isolate / Worker]
  ├── SerialTransport (platform USB serial plugin)
  ├── RingBuffer / Fixed Uint8List frame parser
  ├── Protocol Decoder (e.g., WaterRower S4 ASCII/binary frames)
  └── Telemetry Accumulator (split, watts, SPM, distance, stroke phase)
        │  (SendPort: immutable RowerTelemetry / StrokeEvent)
        ▼
[Main UI Isolate]
  ├── RowerRepository (Stream<RowerTelemetry>, Stream<RowerConnectionStatus>)
  ├── RowerConnectionCubit (low-frequency connection & calibration state)
  └── Game Engine / HUD (high-frequency Stream / ValueNotifier)
```

---

## 3. Abstraction & Mock Rower Simulator

All consumers depend on `RowerRepository` (defined in `domain/`), never on the USB plugin directly:

- **`UsbRowerRepository`**: Connects to the physical rower over USB Serial via the background Isolate.
- **`MockRowerRepository`**: Generates realistic, configurable rowing telemetry (simulated stroke curve: catch -> drive -> finish -> recovery, adjustable target SPM and watts) so all games, HUDs, and tests can run without physical hardware.

---

## 4. Reliability & Edge Cases

- **USB Attach / Detach**: Handle sudden cable disconnects gracefully without crashing the Isolate; transition `RowerConnectionCubit` to `disconnected` and allow auto-reconnect.
- **Partial / Corrupt Frames**: Frame parser must resynchronize cleanly on malformed or partial packets (e.g., missing `\r\n` terminator or bad checksum) without throwing uncaught exceptions.
- **Android / Desktop Permissions**: Document platform-specific USB host permissions (e.g., Android `USB_PERMISSION` intent filter and `device_filter.xml`) cleanly in the `rower_connection` feature.
