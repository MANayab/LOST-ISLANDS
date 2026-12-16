#!/usr/bin/env bash
set -u
phase="${1:-diagnostic}"
echo "=== Gradle Kotlin marker diagnostics: ${phase} ==="
echo "UTC timestamp: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "Java version:"
java -version 2>&1 || true
wrapper="$(find android -type f -name gradlew -print -quit 2>/dev/null || true)"
if [ -n "$wrapper" ]; then
  echo "Gradle wrapper: $wrapper"
  echo "Gradle version:"
  (cd "$(dirname "$wrapper")" && ./gradlew --version) 2>&1 || echo "Gradle wrapper version command failed (see output above)."
elif command -v gradle >/dev/null 2>&1; then
  echo "Gradle version:"
  gradle --version 2>&1 || true
else
  echo "Gradle version: NOT AVAILABLE (wrapper not generated / gradle not on PATH)."
fi
group_path="org/jetbrains/kotlin/android/org.jetbrains.kotlin.android.gradle.plugin/2.1.21/org.jetbrains.kotlin.android.gradle.plugin-2.1.21.pom"
urls=(
  "Gradle Plugin Portal|https://plugins.gradle.org/m2/$group_path"
  "Maven Central|https://repo.maven.apache.org/maven2/$group_path"
  "Google Maven|https://dl.google.com/dl/android/maven2/$group_path"
)
for entry in "${urls[@]}"; do
  name="${entry%%|*}"
  url="${entry#*|}"
  err_file="$(mktemp)"
  metrics="$(curl --location --silent --show-error --connect-timeout 10 --max-time 25 --output /dev/null --write-out 'HTTP_STATUS=%{http_code} RESPONSE_TIME_SECONDS=%{time_total}' "$url" 2>"$err_file")"
  curl_status=$?
  echo "$name: $metrics CURL_EXIT=$curl_status"
  if [ -s "$err_file" ]; then
    echo "$name DNS/TLS/transport diagnostics:"
    sed -E 's@(https?://)[^/@ ]+:[^/@ ]+@@g' "$err_file"
  fi
  rm -f "$err_file"
done
echo "=== End diagnostics: ${phase} ==="
