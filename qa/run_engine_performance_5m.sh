#!/usr/bin/env bash
set -uo pipefail
started=$SECONDS
budget=300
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
remaining=$((budget - (SECONDS - started)))
prepare_godot_project
echo "[5-MIN ENGINE QA] Starting bounded engine performance and stress suite"
timeout --signal=TERM --kill-after=3s "${remaining}s" godot --headless --path . --script res://qa/test_engine_performance.gd
status=$?
if (( status != 0 )); then echo "FAIL: engine performance suite (exit $status)"; exit "$status"; fi
elapsed=$((SECONDS - started))
echo "PASS: 5-minute engine performance suite completed in ${elapsed}s"
