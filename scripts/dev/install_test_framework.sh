#!/usr/bin/env bash
set -euo pipefail
source_dir="vendor/gdUnit4-source/addons/gdUnit4"
target_dir="addons/gdUnit4"
if [[ ! -f "$source_dir/plugin.cfg" || ! -f "$source_dir/runtest.sh" ]]; then
  echo "Pinned GdUnit4 submodule is missing its addon payload." >&2
  exit 1
fi
mkdir -p addons
rm -rf "$target_dir"
cp -a "$source_dir" "$target_dir"
echo "Installed pinned GdUnit4 addon into $target_dir"
