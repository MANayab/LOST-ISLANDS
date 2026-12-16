#!/usr/bin/env bash
set -u

# Diagnostics are observational only; never let a probe prevent the export.
if ! bash scripts/ci/gradle_kotlin_diagnostics.sh pre-export; then
  echo "Pre-export diagnostics returned non-zero; continuing to Android export."
fi

mkdir -p build/android
log_file="${RUNNER_TEMP:-/tmp}/android-export.log"

for attempt in 1 2 3; do
  echo "Android export attempt ${attempt}/3"
  set +e
  Godot_v4.8-stable_linux.x86_64 --headless --path . --install-android-build-template --export-debug "Android" build/android/LOST-ISLANDS-debug.apk >"$log_file" 2>&1
  export_status=$?
  set -e
  cat "$log_file"

  if [ "$export_status" -eq 0 ]; then
    exit 0
  fi

  if ! grep -Fq "Plugin [id: 'org.jetbrains.kotlin.android', version: '2.1.21'] was not found" "$log_file"; then
    echo "Android export failed outside the known transient Kotlin plugin-resolution signature; not retrying."
    exit "$export_status"
  fi

  if [ "$attempt" -lt 3 ]; then
    if [ "$attempt" -eq 1 ]; then
      base_delay=30
    else
      base_delay=90
    fi
    jitter_limit=$((base_delay / 5))
    jitter=$((RANDOM % (jitter_limit + 1)))
    delay=$((base_delay + jitter))
    echo "Known Kotlin plugin-resolution failure; retrying after ${delay}s (base ${base_delay}s + ${jitter}s jitter)."
    sleep "$delay"
  fi
done

echo "Android export still fails with the known Kotlin plugin-resolution signature after 3 attempts."
exit 1
