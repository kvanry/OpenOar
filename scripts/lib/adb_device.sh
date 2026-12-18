#!/usr/bin/env bash
# Shared ADB device discovery and selection helper for Open Oar scripts.

require_adb() {
  if ! command -v adb >/dev/null 2>&1; then
    echo "Error: 'adb' not found in PATH. Install Android Platform Tools first." >&2
    exit 1
  fi
}

# Populates TARGET_SERIAL with the best-matching authorized ADB device,
# or validates TARGET_SERIAL if already provided by the caller.
select_target_device() {
  require_adb

  echo "==> Checking ADB devices..."
  adb start-server >/dev/null

  if [[ -n "${TARGET_SERIAL:-}" ]]; then
    if ! adb devices | awk 'NR>1 && $2=="device" {print $1}' | grep -Fxq "$TARGET_SERIAL"; then
      echo "Error: Specified device '$TARGET_SERIAL' is not connected or not authorized." >&2
      adb devices -l
      exit 1
    fi
    echo "Using specified device: $TARGET_SERIAL"
    return 0
  fi

  local -a mapfile_lines=()
  local line
  while IFS= read -r line; do
    mapfile_lines+=("$line")
  done < <(adb devices -l | awk 'NR>1 && $2=="device" {print $0}')

  if [[ ${#mapfile_lines[@]} -eq 0 ]]; then
    echo "No authorized Android devices found via ADB." >&2
    adb devices -l
    exit 1
  fi

  TARGET_SERIAL=""
  local best_score=-1
  local entry serial score model manufacturer characteristics ergatta_pkgs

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
    if [[ $score -gt $best_score ]]; then
      best_score=$score
      TARGET_SERIAL="$serial"
    fi
  done

  if [[ -z "$TARGET_SERIAL" ]]; then
    echo "Could not select a target ADB device." >&2
    exit 1
  fi
}
