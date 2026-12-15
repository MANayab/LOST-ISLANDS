#!/usr/bin/env bash
set -eu
count="$(git ls-files 'scripts/puzzle/*.gd' | wc -l | tr -d ' ')"
if [ "$count" -eq 0 ]; then
  echo "Puzzle dependency check FAILED: no tracked puzzle scripts." >&2
  exit 1
fi
set +e
hits="$(git grep -n -I -E 'extends[[:space:]]+Node|:[[:space:]]*Node([[:space:]]|$)|as[[:space:]]+Node([[:space:]]|$)|SceneTree|get_tree\(|get_node\(|NodePath|res://scenes/' -- 'scripts/puzzle/*.gd' 2>&1)"
status=$?
set -e
if [ "$status" -eq 0 ]; then
  printf '%s\n' "$hits" >&2
  echo "Puzzle dependency check FAILED: scene-tree dependency found." >&2
  exit 1
elif [ "$status" -ne 1 ]; then
  printf '%s\n' "$hits" >&2
  exit "$status"
fi
printf 'Puzzle dependency check PASSED: %s tracked puzzle scripts; no Node or scene-tree dependencies.\n' "$count"
