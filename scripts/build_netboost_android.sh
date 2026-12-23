#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UPSTREAM="$ROOT/vendor/mqvpn"
NDK_VERSION="30.0.16248370"

if [[ ! -f "$UPSTREAM/scripts/build_android.sh" ]]; then
  echo "mqvpn submodule is missing. Clone with --recurse-submodules, or run:" >&2
  echo "  git submodule update --init --recursive" >&2
  exit 2
fi

: "${ANDROID_HOME:?ANDROID_HOME must point to the Android SDK}"
export ANDROID_NDK="${ANDROID_NDK:-$ANDROID_HOME/ndk/$NDK_VERSION}"
if [[ ! -f "$ANDROID_NDK/build/cmake/android.toolchain.cmake" ]]; then
  echo "Android NDK $NDK_VERSION was not found at $ANDROID_NDK" >&2
  exit 2
fi

export NETBOOST_VERSION_CODE="${NETBOOST_VERSION_CODE:-1}"
export NETBOOST_VERSION_NAME="${NETBOOST_VERSION_NAME:-0.1.0}"

python3 "$ROOT/scripts/rebrand_android.py" "$UPSTREAM"
(
  cd "$UPSTREAM"
  scripts/stage_apk_license_assets.sh
  scripts/build_android.sh --abi arm64-v8a
)

LOG_FILE="$(mktemp)"
trap 'rm -f "$LOG_FILE"' EXIT
(
  cd "$UPSTREAM/android"
  for attempt in 1 2 3; do
    echo "Gradle build attempt ${attempt}/3"
    if ./gradlew --no-daemon --console=plain test :app:assembleDebug -Pandroid.builder.sdkDownload=false 2>&1 | tee "$LOG_FILE"; then
      break
    else
      status=$?
      if grep -Eqi 'status code:? 429|HTTP 429|Too Many Requests' "$LOG_FILE" && (( attempt < 3 )); then
        delay=$((attempt * 30))
        echo "Maven Central rate limit detected; retrying after ${delay}s."
        sleep "$delay"
      else
        exit "$status"
      fi
    fi
  done
)

APK="$UPSTREAM/android/app/build/outputs/apk/debug/app-debug.apk"
test -s "$APK"
echo "Build complete: $APK"
sha256sum "$APK"
