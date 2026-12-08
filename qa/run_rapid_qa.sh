#!/usr/bin/env bash
set -uo pipefail

# Four escalating rapid tiers in one runner so Godot import is shared and CI
# does not create four competing runners for every small commit.
mkdir -p artifacts
ledger="artifacts/rapid-qa-ledger.jsonl"
: > "$ledger"
tier_started=$SECONDS
overall_started=$SECONDS
failed=0

record() {
  local tier="$1" status="$2" elapsed="$3" detail="$4"
  python3 - "$ledger" "$tier" "$status" "$elapsed" "$detail" <<'PY'
import json, os, subprocess, sys, time
path, tier, status, elapsed, detail = sys.argv[1:]
try:
    commit = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
except Exception:
    commit = "unknown"
entry = {"tier": tier, "status": status, "duration_seconds": int(elapsed),
         "commit": commit, "detail": detail, "recorded_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())}
with open(path, "a", encoding="utf-8") as f:
    f.write(json.dumps(entry, separators=(",", ":")) + "\\n")
print(json.dumps(entry))
PY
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

# Tier 1: 15 seconds. Static checks only; no Godot import cost.
if run_bounded "Micro QA / 15s" 15 bash -c '
  set -e
  git diff --check HEAD^ HEAD
  test -s project.godot
  test -s scenes/main.tscn
  test -s app/mobile_flight_console.gd
  test -s qa/run_headless_smoke.gd
  bash -n qa/run_quick_qa.sh qa/run_regression_3m.sh qa/run_engine_performance_5m.sh qa/run_rapid_qa.sh
'; then :; else failed=1; fi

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
  for target in qa/test_mobile_flight_ui.gd qa/test_booster_recovery_guidance.gd; do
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

# Tier 4: 2 minutes. Run the broad test collection, excluding the dedicated
# long engine benchmark. Every process shares a single hard tier deadline.
if (( failed == 0 )); then
  tier_start=$SECONDS
  for target in qa/test_*.gd; do
    [[ "$target" == "qa/test_engine_performance.gd" ]] && continue
    remaining=$((120 - (SECONDS - tier_start)))
    if (( remaining <= 0 )); then
      echo "TIMEOUT: Mini regression / 2m before $target"
      record "Mini regression / 2m" "TIMEOUT" 120 "tier budget exhausted before $target"
      failed=1
      break
    fi
    if ! run_bounded "Mini regression: $target" "$remaining" godot --headless --path . --script "res://$target"; then
      failed=1
      break
    fi
  done
  if (( failed == 0 )); then record "Mini regression / 2m" "PASS" "$((SECONDS-tier_start))" "all discovered test scripts except engine benchmark"; fi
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
echo "PASS: all four rapid QA tiers completed (${elapsed}s)"
