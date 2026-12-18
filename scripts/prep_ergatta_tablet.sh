#!/usr/bin/env bash
set -euo pipefail

# Standard ADB discovery, diagnostics, and APK prep script for Open Oar.
# Note: This script inspects device-policy/admin state but does NOT bypass or
# strip Android Device Owner / MDM controls.

FLUTTER_BIN="${FLUTTER_BIN:-/opt/homebrew/bin/fvm}"
FLUTTER_CMD=("$FLUTTER_BIN" flutter)
APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"

if ! command -v adb >/dev/null 2>&1; then
  echo "Error: 'adb' not found in PATH. Install Android Platform Tools first." >&2
  exit 1
fi

echo "==> Checking ADB devices..."
adb start-server >/dev/null

mapfile_lines=()
while IFS= read -r line; do
  mapfile_lines+=("$line")
done < <(adb devices -l | awk 'NR>1 && $2=="device" {print $0}')

if [[ ${#mapfile_lines[@]} -eq 0 ]]; then
  echo "No authorized Android devices found via ADB." >&2
  adb devices -l
  exit 1
fi

TARGET_SERIAL=""
BEST_SCORE=-1

for entry in "${mapfile_lines[@]}"; do
  serial=$(awk '{print $1}' <<<"$entry")
  # Skip local emulators unless nothing else is connected
  score=0
  if [[ "$serial" != emulator-* ]]; then
    score=$((score + 10))
  fi

  model=$(adb -s "$serial" shell getprop ro.product.model 2>/dev/null | tr -d '\r' || true)
  manufacturer=$(adb -s "$serial" shell getprop ro.product.manufacturer 2>/dev/null | tr -d '\r' || true)
  characteristics=$(adb -s "$serial" shell getprop ro.build.characteristics 2>/dev/null | tr -d '\r' || true)
  ergatta_pkgs=$(adb -s "$serial" shell pm list packages 2>/dev/null | grep -i "ergatta" || true)

  if [[ "$characteristics" == *"tablet"* ]]; then
    score=$((score + 5))
  fi
  if [[ -n "$ergatta_pkgs" ]]; then
    score=$((score + 50))
  fi

  echo "Found device: serial=$serial manufacturer=${manufacturer:-unknown} model=${model:-unknown} score=$score"
  if [[ $score -gt $BEST_SCORE ]]; then
    BEST_SCORE=$score
    TARGET_SERIAL="$serial"
  fi
done

if [[ -z "$TARGET_SERIAL" ]]; then
  echo "Could not select a target ADB device." >&2
  exit 1
fi

echo ""
echo "==> Selected target tablet: $TARGET_SERIAL"
echo "    Model:        $(adb -s "$TARGET_SERIAL" shell getprop ro.product.model | tr -d '\r')"
echo "    Android SDK:  $(adb -s "$TARGET_SERIAL" shell getprop ro.build.version.sdk | tr -d '\r')"
echo "    ABI:          $(adb -s "$TARGET_SERIAL" shell getprop ro.product.cpu.abi | tr -d '\r')"
echo "    Screen size:  $(adb -s "$TARGET_SERIAL" shell wm size | tr -d '\r')"

echo ""
echo "==> Checking USB Host (OTG) feature..."
if adb -s "$TARGET_SERIAL" shell pm has-feature android.hardware.usb.host | grep -q "true"; then
  echo "    android.hardware.usb.host: SUPPORTED"
else
  echo "    android.hardware.usb.host: NOT REPORTED (USB Serial may not work)"
fi

echo ""
echo "==> Inspecting Ergatta packages & device policy (read-only)..."
adb -s "$TARGET_SERIAL" shell pm list packages | grep -i "ergatta" || echo "    No packages matching 'ergatta' found."
adb -s "$TARGET_SERIAL" shell dumpsys device_policy | grep -E "Device Owner|Profile Owner|Admin:" || echo "    No active Device Owner / Admin entries reported."

echo ""
echo "==> Building Open Oar debug APK..."
"${FLUTTER_CMD[@]}" build apk --debug

if [[ ! -f "$APK_PATH" ]]; then
  echo "Error: Expected APK not found at $APK_PATH" >&2
  exit 1
fi

echo ""
echo "==> Installing $APK_PATH onto $TARGET_SERIAL..."
adb -s "$TARGET_SERIAL" install -r "$APK_PATH"

echo ""
echo "==> Done! Launch Open Oar on $TARGET_SERIAL or run:"
echo "    adb -s $TARGET_SERIAL shell monkey -p com.openoar.open_oar -c android.intent.category.LAUNCHER 1"
