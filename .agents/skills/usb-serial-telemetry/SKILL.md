---
name: usb-serial-telemetry
description: >-
  Use this skill when working on USB Serial rower communication, background
  Isolate packet parsing, telemetry math, or the MockRowerRepository simulator.
---

# USB Serial & Telemetry Workflow

Follow this procedure when modifying hardware communication, packet decoding, or telemetry simulation.

## Prerequisites

1. Read [docs/usb_serial_protocol.md](../../../docs/usb_serial_protocol.md).
2. Ensure all hardware-specific code stays inside `lib/features/rower_connection/data/`.

## Steps

1. **Preserve the Domain Boundary**:
   - Consumers only interact with `RowerRepository` and `RowerTelemetry` in `domain/`.
   - Never leak platform USB types or raw byte buffers outside `data/`.
2. **Isolate & Zero-Churn Rules**:
   - Keep serial I/O, ring-buffer framing, and protocol decoding inside the dedicated background `Isolate`.
   - Avoid per-packet `String` allocations or list copies in the hot parsing path.
   - Handle partial/corrupt frames by resynchronizing cleanly without crashing the Isolate.
3. **Keep the Mock Simulator in Sync**:
   - Whenever `RowerTelemetry` gains a new field (e.g., stroke phase, drag factor, heart rate), update `MockRowerRepository` so games and tests remain realistic.
4. **Handle Lifecycle & Disconnects**:
   - Test USB attach/detach, permission denial, and clean `Isolate.kill` / port disposal on `Cubit.close()`.

## Verification

1. Write unit tests for the protocol decoder using raw `Uint8List` byte fixtures (including split/corrupt frames).
2. Run `flutter analyze` and `flutter test`.
