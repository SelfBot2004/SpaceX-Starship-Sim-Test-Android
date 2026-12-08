#!/usr/bin/env bash
set -uo pipefail
started=$SECONDS
budget=180
# Populate Godot's global script-class cache before running scripts directly.
# Without this editor scan, class_name types are unavailable to --script processes
# on a fresh CI checkout.
prepare_godot_project() {
  local remaining=$((budget - (SECONDS - started)))
  if (( remaining <= 0 )); then
    echo "TIMEOUT: QA budget exhausted before Godot project import"
    exit 124
  fi
  echo "[QA] Importing project and building Godot script-class cache"
  timeout --signal=TERM --kill-after=2s "${remaining}s" godot --headless --editor --path . --quit
  local status=$?
  if (( status != 0 )); then
    echo "FAIL: Godot project import (exit $status)"
    exit "$status"
  fi
}
run_check() {
  local target="$1"
  local remaining=$((budget - (SECONDS - started)))
  if (( remaining <= 0 )); then echo "TIMEOUT: 180-second regression budget exhausted before $target"; exit 124; fi
  echo "[3-MIN QA] $target (remaining ${remaining}s)"
  timeout --signal=TERM --kill-after=2s "${remaining}s" godot --headless --path . --script "res://qa/${target}"
  local status=$?
  if (( status != 0 )); then echo "FAIL: $target (exit $status)"; exit "$status"; fi
  echo "PASS: $target"
}
prepare_godot_project
run_check run_headless_smoke.gd
for target in qa/test_*.gd; do
  [[ "$target" == "qa/test_engine_performance.gd" ]] && continue
  run_check "${target#qa/}"
done
elapsed=$((SECONDS - started))
echo "PASS: 3-minute regression suite completed in ${elapsed}s"
