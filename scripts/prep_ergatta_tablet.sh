#!/usr/bin/env bash
set -euo pipefail

# Standard ADB discovery and tablet diagnostics script for Open Oar.
# Note: This script inspects device-policy/admin state but does NOT bypass or
# strip Android Device Owner / MDM controls.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/adb_device.sh
source "$SCRIPT_DIR/lib/adb_device.sh"

usage() {
  cat <<EOF
Usage: $(basename "$0") [-s <serial>]

Discover and inspect an Ergatta/Android tablet over ADB (hardware info, USB OTG support,
installed Ergatta packages, and device policy state).

Options:
  -s <serial>   Target a specific ADB device serial (or set TARGET_SERIAL).
  -h, --help    Show this help message.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s)
      TARGET_SERIAL="${2:-}"
      if [[ -z "$TARGET_SERIAL" ]]; then
        echo "Error: -s requires a device serial." >&2
        exit 1
      fi
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

select_target_device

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
echo "==> Tablet setup check complete for $TARGET_SERIAL."
echo "    To build and install the production APK, run:"
echo "    ./scripts/install_open_oar.sh -s $TARGET_SERIAL"
