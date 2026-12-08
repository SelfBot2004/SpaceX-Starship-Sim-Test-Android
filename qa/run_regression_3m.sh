#!/usr/bin/env bash
set -uo pipefail
started=$SECONDS
budget=180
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
run_check run_headless_smoke.gd
for target in qa/test_*.gd; do
  [[ "$target" == "qa/test_engine_performance.gd" ]] && continue
  run_check "${target#qa/}"
done
elapsed=$((SECONDS - started))
echo "PASS: 3-minute regression suite completed in ${elapsed}s"
