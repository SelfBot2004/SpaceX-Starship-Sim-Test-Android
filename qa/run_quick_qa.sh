#!/usr/bin/env bash
set -uo pipefail

# Keep this fast lane strictly bounded; full QA remains a separate workflow.
started=$SECONDS
budget=60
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
  local label="$1"
  local target="$2"
  local remaining=$((budget - (SECONDS - started)))
  if (( remaining <= 0 )); then
    echo "TIMEOUT: 60-second Quick QA budget exhausted before: $label"
    exit 124
  fi
  echo "[QUICK QA] $label (remaining budget: ${remaining}s)"
  timeout --signal=TERM --kill-after=2s "${remaining}s" godot --headless --path . --script "$target"
  status=$?
  if (( status != 0 )); then
    echo "FAIL: $label (exit $status)"
    exit "$status"
  fi
  echo "PASS: $label"
}

prepare_godot_project

run_check "Startup smoke" "res://qa/run_headless_smoke.gd"
run_check "Mobile flight UI and two-thumb controls" "res://qa/test_mobile_flight_ui.gd"
run_check "Content registry and loadout-lock regressions" "res://qa/test_content_registry.gd"
run_check "Booster recovery guidance regressions" "res://qa/test_booster_recovery_guidance.gd"

elapsed=$((SECONDS - started))
echo "PASS: Quick QA completed in ${elapsed}s (60-second execution budget)"
