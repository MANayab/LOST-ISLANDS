#!/usr/bin/env bash
set -eu

tracked_file_count="$(git ls-files | wc -l | tr -d ' ')"
printf 'Tracked files scanned: %s\n' "$tracked_file_count"

set +e
matches="$(git grep -n -I -i -E "sayanjali|nexus" -- . ':!scripts/ci/identity_check.sh' 2>&1)"
grep_status=$?
set -e

if [ "$grep_status" -eq 0 ]; then
  printf '%s\n' "$matches"
  printf 'Identity check FAILED: forbidden identity hit(s) found.\n' >&2
  exit 1
elif [ "$grep_status" -ne 1 ]; then
  printf '%s\n' "$matches" >&2
  printf 'Identity check ERROR: git grep exited with status %s.\n' "$grep_status" >&2
  exit "$grep_status"
fi

printf 'Identity check PASSED: zero forbidden identity hits.\n'
