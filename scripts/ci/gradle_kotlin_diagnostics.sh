#!/usr/bin/env bash
set -u

phase="${1:-diagnostic}"
echo "=== Gradle Kotlin marker diagnostics: ${phase} ==="
echo "UTC timestamp: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "Java version:"
java -version 2>&1 || true

wrapper="$(find . -type f -name gradlew -not -path "./.git/*" -print -quit 2>/dev/null || true)"
if [ -n "$wrapper" ]; then
  echo "Gradle wrapper: $wrapper"
  echo "Gradle version:"
  (cd "$(dirname "$wrapper")" && ./gradlew --version) 2>&1 || echo "Gradle wrapper version command failed (see output above)."
else
  template_zip="$(find "$HOME/.local/share/godot/export_templates/4.8.stable" -type f -name android_source.zip -print -quit 2>/dev/null || true)"
  if [ -n "$template_zip" ]; then
    wrapper_entry="$(unzip -Z1 "$template_zip" | grep -E -m1 '(^|/)gradle-wrapper.properties$' || true)"
    if [ -n "$wrapper_entry" ]; then
      echo "Gradle wrapper version from Android template:"
      unzip -p "$template_zip" "$wrapper_entry" | grep -E '^(distributionUrl|distributionSha256Sum)=' || true
    else
      echo "Gradle wrapper version: template archive did not expose gradle-wrapper.properties."
    fi
  elif command -v gradle >/dev/null 2>&1; then
    echo "Gradle version:"
    gradle --version 2>&1 || true
  else
    echo "Gradle version: NOT AVAILABLE (no generated wrapper, template archive or system Gradle)."
  fi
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
  headers_file="$(mktemp)"
  err_file="$(mktemp)"
  metrics="$(curl --location --silent --show-error --connect-timeout 10 --max-time 25 --dump-header "$headers_file" --output /dev/null --write-out 'HTTP_STATUS=%{http_code} RESPONSE_TIME_SECONDS=%{time_total}' "$url" 2>"$err_file")"
  curl_status=$?
  echo "$name: $metrics CURL_EXIT=$curl_status"
  echo "$name full response headers (including Retry-After, if present):"
  if [ -s "$headers_file" ]; then
    cat "$headers_file"
  else
    echo "(no response headers captured)"
  fi
  if [ -s "$err_file" ]; then
    echo "$name DNS/TLS/transport diagnostics:"
    cat "$err_file"
  fi
  rm -f "$headers_file" "$err_file"
done

echo "=== End diagnostics: ${phase} ==="
