#!/usr/bin/env bash
set -euo pipefail

# Build and install the Open Oar production (release) APK onto a connected Android device.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib/adb_device.sh
source "$SCRIPT_DIR/lib/adb_device.sh"

FLUTTER_BIN="${FLUTTER_BIN:-/opt/homebrew/bin/fvm}"
FLUTTER_CMD=("$FLUTTER_BIN" flutter)
FLAVOR="prod"
APK_PATH="$REPO_ROOT/build/app/outputs/flutter-apk/app-${FLAVOR}-release.apk"
SKIP_BUILD=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [-s <serial>] [--skip-build]

Build and install the production (release) Open Oar APK onto a target Android device.

Options:
  -s <serial>   Target a specific ADB device serial (or set TARGET_SERIAL).
  --skip-build  Install existing release APK without rebuilding.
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
    --skip-build)
      SKIP_BUILD=true
      shift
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

if [[ "$SKIP_BUILD" == false ]]; then
  echo ""
  echo "==> Building Open Oar production ($FLAVOR release) APK..."
  (cd "$REPO_ROOT" && "${FLUTTER_CMD[@]}" build apk --release --flavor "$FLAVOR")
fi

if [[ ! -f "$APK_PATH" ]]; then
  echo "Error: Expected release APK not found at $APK_PATH" >&2
  exit 1
fi

echo ""
echo "==> Installing $APK_PATH onto $TARGET_SERIAL..."
adb -s "$TARGET_SERIAL" install -r "$APK_PATH"

echo ""
echo "==> Done! Launch Open Oar on $TARGET_SERIAL or run:"
echo "    adb -s $TARGET_SERIAL shell monkey -p com.openoar.open_oar -c android.intent.category.LAUNCHER 1"
