#!/usr/bin/env bash
set -euo pipefail

# Godot CI runs inside a container with a different UID from the checkout owner.
# Mark only the workspace supplied by Actions as safe before querying git metadata.
git config --global --add safe.directory "$PWD"
required_files=(AGENTS.md docs/AI_HANDOVER.md docs/AI_INSTRUCTIONS.md docs/DEVELOPMENT_PLAN.md docs/DEVELOPMENT_LOG.md docs/QA_TEST_REGISTER.md docs/VEHICLE_COMPLETION_MATRIX.md docs/ISSUE_REGISTER.md)
for file in "${required_files[@]}"; do
  if [[ ! -s "$file" ]]; then echo "HANDOVER GATE FAILED: missing or empty $file" >&2; exit 1; fi
done
grep -q 'NON-NEGOTIABLE SESSION ENTRY GATE' docs/AI_HANDOVER.md
grep -q 'Anti-loop rule' docs/AI_HANDOVER.md
grep -q 'GitHub issue lifecycle' docs/AI_HANDOVER.md
grep -q 'Exact next actions' docs/AI_HANDOVER.md
if [[ "$GITHUB_EVENT_NAME" == 'pull_request' ]]; then
  changed_files="$(git diff --name-only "origin/${GITHUB_BASE_REF}...HEAD")"
else
  changed_files="$(git diff-tree --no-commit-id --name-only -r "$GITHUB_SHA")"
fi
if ! grep -Fxq 'docs/AI_HANDOVER.md' <<< "$changed_files"; then
  echo 'HANDOVER GATE FAILED: this commit/PR does not update docs/AI_HANDOVER.md.' >&2
  echo 'Read AGENTS.md, docs/AI_HANDOVER.md and docs/AI_INSTRUCTIONS.md before work, then submit a complete checkpoint.' >&2
  exit 1
fi
echo 'Handover gate passed: required project memory exists and this commit/PR updates the live handover.'
