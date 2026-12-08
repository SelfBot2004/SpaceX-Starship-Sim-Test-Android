#!/usr/bin/env bash
set -uo pipefail

# Rapid fast lane: 4x15s Micro, 30s import/startup, and 45s focused tests.
# The 2m regression tier is opt-in so this workflow stays within the requested <=60s modes.
# Godot import is shared so CI
# does not create four competing runners for every small commit.
mkdir -p artifacts
ledger="artifacts/rapid-qa-ledger.jsonl"
: > "$ledger"
tier_started=$SECONDS
overall_started=$SECONDS
failed=0

record() {
  local tier="$1" status="$2" elapsed="$3" detail="$4"
  local commit recorded
  commit="$(git rev-parse HEAD 2>/dev/null || echo unknown)"
  recorded="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '{"tier":"%s","status":"%s","duration_seconds":%s,"commit":"%s","detail":"%s","recorded_utc":"%s"}\n' "$tier" "$status" "$elapsed" "$commit" "$detail" "$recorded" | tee -a "$ledger"
}

run_bounded() {
  local label="$1" budget="$2"; shift 2
  local start=$SECONDS status elapsed
  echo "[RAPID QA] $label (hard budget: ${budget}s)"
  timeout --signal=TERM --kill-after=2s "${budget}s" "$@"
  status=$?
  elapsed=$((SECONDS - start))
  if (( status == 0 )); then
    echo "PASS: $label (${elapsed}s)"
    record "$label" "PASS" "$elapsed" "completed"
    return 0
  fi
  if (( status == 124 || status == 137 )); then
    echo "TIMEOUT: $label (${elapsed}s)"
    record "$label" "TIMEOUT" "$elapsed" "hard time budget exceeded"
  else
    echo "FAIL: $label (exit $status, ${elapsed}s)"
    record "$label" "FAIL" "$elapsed" "exit $status"
  fi
  return "$status"
}

# Tier 1: four independent 15-second Micro QA passes. Static checks only;
# each pass has its own hard timeout and ledger entry.
for micro_run in 1 2 3 4; do
  if (( failed != 0 )); then break; fi
  if run_bounded "Micro QA / 15s / pass $micro_run of 4" 15 bash -c '
    set -e
    git diff-tree --check --no-commit-id HEAD -- "*.gd" "*.sh" "*.yml" "*.yaml" "*.godot" "*.tscn"
    test -s project.godot
    test -s scenes/main.tscn
    test -s app/mobile_flight_console.gd
    test -s qa/run_headless_smoke.gd
    bash -n qa/run_quick_qa.sh qa/run_regression_3m.sh qa/run_engine_performance_5m.sh qa/run_rapid_qa.sh
  '; then :; else failed=1; fi
done

# Tier 2: 30 seconds. Project import and startup smoke, sharing generated cache
# with the remaining tiers. Import itself is bounded by this tier.
if (( failed == 0 )); then
  tier_start=$SECONDS
  remaining=30
  if run_bounded "Project import / 30s" "$remaining" godot --headless --editor --path . --quit; then
    used=$((SECONDS - tier_start))
    remaining=$((30 - used))
    if (( remaining > 0 )); then
      run_bounded "Startup smoke / 30s" "$remaining" godot --headless --path . --script res://qa/run_headless_smoke.gd || failed=1
    else
      echo "TIMEOUT: 30-second tier exhausted during import"
      record "Startup smoke / 30s" "TIMEOUT" "$used" "project import consumed tier budget"
      failed=1
    fi
  else failed=1
  fi
else
  record "Project import / 30s" "SKIPPED" 0 "earlier tier failed"
  record "Startup smoke / 30s" "SKIPPED" 0 "earlier tier failed"
fi

# Tier 3: 45 seconds. Focused player-facing and recovery regressions.
if (( failed == 0 )); then
  tier_start=$SECONDS
  for target in qa/test_mobile_flight_ui.gd qa/test_booster_recovery_guidance.gd qa/validate_json_files.gd; do
    remaining=$((45 - (SECONDS - tier_start)))
    if (( remaining <= 0 )); then
      echo "TIMEOUT: Focused regression / 45s"
      record "Focused regression / 45s" "TIMEOUT" 45 "tier budget exhausted before $target"
      failed=1
      break
    fi
    if ! run_bounded "Focused regression: $target" "$remaining" godot --headless --path . --script "res://$target"; then
      failed=1
      break
    fi
  done
  if (( failed == 0 )); then record "Focused regression / 45s" "PASS" "$((SECONDS-tier_start))" "mobile UI and booster recovery"; fi
else
  record "Focused regression / 45s" "SKIPPED" 0 "earlier tier failed"
fi

# Tier 4: optional 2-minute regression. The default rapid lane deliberately
# stops at 45 seconds; set QA_INCLUDE_2M=1 only for the separate longer tier.
if [[ "${QA_INCLUDE_2M:-0}" != "1" ]]; then
  record "Mini regression / 2m" "SKIPPED" 0 "excluded from <=60s rapid QA request"
elif (( failed == 0 )); then
  tier_start=$SECONDS
  mkdir -p artifacts/rapid-qa-logs
  batch_pids=()
  batch_targets=()
  batch_logs=()
  batch_starts=()
  flush_batch() {
    local i status elapsed target log
    for i in "${!batch_pids[@]}"; do
      target="${batch_targets[$i]}"
      log="${batch_logs[$i]}"
      elapsed=$((SECONDS - batch_starts[$i]))
      if wait "${batch_pids[$i]}"; then
        status=0
      else
        status=$?
      fi
      if (( status == 0 )); then
        echo "PASS: Mini regression: $target"
        record "Mini regression: $target" "PASS" "$elapsed" "parallel test completed; log=$log"
      else
        failed=1
        if (( status == 124 || status == 137 )); then
          echo "TIMEOUT: Mini regression: $target (exit $status)"
          record "Mini regression: $target" "TIMEOUT" "$elapsed" "budget exceeded; log=$log"
        else
          echo "FAIL: Mini regression: $target (exit $status)"
          record "Mini regression: $target" "FAIL" "$elapsed" "exit $status; log=$log"
        fi
        cat "$log"
      fi
    done
    batch_pids=()
    batch_targets=()
    batch_logs=()
    batch_starts=()
  }

  test_count=0
  for target in qa/test_*.gd; do
    [[ "$target" == "qa/test_engine_performance.gd" ]] && continue
    [[ "$target" == "qa/test_mobile_flight_ui.gd" || "$target" == "qa/test_booster_recovery_guidance.gd" ]] && continue
    remaining=$((120 - (SECONDS - tier_start)))
    if (( remaining <= 0 )); then
      echo "TIMEOUT: Mini regression / 2m before $target"
      record "Mini regression / 2m" "TIMEOUT" 120 "tier budget exhausted before $target"
      failed=1
      break
    fi
    log="artifacts/rapid-qa-logs/${target##*/}.log"
    echo "[MINI QA] $target (shared remaining budget: ${remaining}s)"
    timeout --signal=TERM --kill-after=2s "${remaining}s" godot --headless --path . --script "res://$target" >"$log" 2>&1 &
    batch_pids+=("$!")
    batch_targets+=("$target")
    batch_logs+=("$log")
    batch_starts+=("$SECONDS")
    test_count=$((test_count + 1))
    if (( ${#batch_pids[@]} >= 4 )); then
      flush_batch
    fi
  done
  if (( ${#batch_pids[@]} > 0 )); then
    flush_batch
  fi
  elapsed=$((SECONDS-tier_start))
  if (( failed == 0 )); then
    record "Mini regression / 2m" "PASS" "$elapsed" "$test_count test scripts; max parallelism=4"
  else
    record "Mini regression / 2m" "FAIL" "$elapsed" "$test_count test scripts attempted; inspect per-test logs"
  fi
else
  record "Mini regression / 2m" "SKIPPED" 0 "earlier tier failed"
fi

echo "[RAPID QA] Ledger:"
cat "$ledger"
elapsed=$((SECONDS-overall_started))
if (( failed != 0 )); then
  echo "FAIL: rapid QA pipeline stopped after a failed or timed-out tier (${elapsed}s)"
  exit 1
fi
echo "PASS: all enabled rapid QA tiers completed (${elapsed}s)"
