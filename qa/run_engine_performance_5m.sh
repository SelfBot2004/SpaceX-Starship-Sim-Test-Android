#!/usr/bin/env bash
set -uo pipefail
started=$SECONDS
budget=300
remaining=$((budget - (SECONDS - started)))
echo "[5-MIN ENGINE QA] Starting bounded engine performance and stress suite"
timeout --signal=TERM --kill-after=3s "${remaining}s" godot --headless --path . --script res://qa/test_engine_performance.gd
status=$?
if (( status != 0 )); then echo "FAIL: engine performance suite (exit $status)"; exit "$status"; fi
elapsed=$((SECONDS - started))
echo "PASS: 5-minute engine performance suite completed in ${elapsed}s"
