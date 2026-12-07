#!/usr/bin/env python3
"""Evidence-led, deterministic 15-lens QA council for the Starship simulator.

This is a rules-based review panel, not 15 human reviewers or LLM agents.
It audits test design and supplied runtime evidence, never invents observations.
"""
from __future__ import annotations
import argparse
import json
import os
import re
from dataclasses import asdict, dataclass
from datetime import datetime, timezone
from pathlib import Path

@dataclass
class Finding:
    reviewer: str
    speciality: str
    verdict: str
    severity: str
    confidence: str
    evidence: str
    recommendation: str

ROOT = Path(__file__).resolve().parents[1]

def read(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8")
    except OSError:
        return ""

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--runtime-log", type=Path)
    parser.add_argument("--out", type=Path, default=Path("qa-council-report"))
    args = parser.parse_args()
    root = args.root.resolve()
    tests_dir = root / "godot/tests"
    tests = {p.name: read(p) for p in sorted(tests_dir.glob("test_*.gd"))}
    all_tests = "\n".join(tests.values())
    workflow = read(root / ".github/workflows/gameplay-qa.yml")
    project = read(root / "godot/project.godot")
    runtime = read(args.runtime_log) if args.runtime_log else ""
    findings: list[Finding] = []

    def add(name, speciality, verdict, severity, confidence, evidence, recommendation):
        findings.append(Finding(name, speciality, verdict, severity, confidence, evidence, recommendation))

    # Each seat has a deliberately narrow remit and a reproducible evidence rule.
    if "propellant_remaining_kg" in all_tests and re.search(r"thrust|propulsion", all_tests, re.I):
        add("01 — The Propulsion Traditionalist", "Engine start, thrust, fuel accounting",
            "CONDITIONAL PASS", "MEDIUM", "HIGH", "Tests assert thrust and propellant changes, including the two-stage suite.",
            "Add a calibrated thrust-versus-mass-flow check per engine class and explicit feed-pressure starvation cases.")
    else:
        add("01 — The Propulsion Traditionalist", "Engine start, thrust, fuel accounting",
            "GAP", "HIGH", "HIGH", "No clear paired thrust and propellant assertions found in the test corpus.",
            "Add engine-level thrust, Isp, mixture-ratio, starvation and mass-flow assertions.")

    private_calls = sorted(set(re.findall(r"\\b(vehicle|ship|booster)\\._[A-Za-z0-9_]+\\s*\\(", all_tests)))
    velocity_match = re.search(r"ship_v=\\([^,]+,\\s*([-+0-9.eE]+)", runtime)
    observed_vertical_speed = float(velocity_match.group(1)) if velocity_match else None
    if observed_vertical_speed is not None and abs(observed_vertical_speed) > 1000.0:
        add("02 — The Physics Purist", "Rigid-body integration and physical causality",
            "BLOCK", "CRITICAL", "HIGH", f"Runtime trace reports Ship vertical velocity {observed_vertical_speed:.2f} m/s in the short coupled-ascent regression.",
            "Trace every physics tick, identify the first velocity discontinuity, and assert bounded acceleration/Δv. Do not clamp the result or loosen the assertion.")
    elif private_calls:
        add("02 — The Physics Purist", "Rigid-body integration and physical causality",
            "OBJECTS", "HIGH", "HIGH", "Tests call private simulation methods directly: " + ", ".join(private_calls[:8]),
            "Keep these as unit tests, but add scene-driven tests that advance physics frames and observe resulting state without calling private update methods.")
    else:
        add("02 — The Physics Purist", "Rigid-body integration and physical causality",
            "PASS", "LOW", "MEDIUM", "No direct calls to private simulation methods detected.",
            "Retain end-to-end physics-frame tests and assert momentum, energy and relative-stage constraints.")

    if re.search(r"ASCENT|BELLYFLOP|FLIP|LANDING|BOOSTBACK", all_tests):
        add("03 — The Guidance Absolutist", "Flight phases, control authority, guidance transitions",
            "CONDITIONAL PASS", "MEDIUM", "MEDIUM", "Flight-phase and guidance transitions are represented in automated tests.",
            "Add trajectory envelopes with maximum cross-track error, attitude error, dynamic pressure and touchdown-state tolerances.")
    else:
        add("03 — The Guidance Absolutist", "Flight phases, control authority, guidance transitions",
            "GAP", "HIGH", "HIGH", "No meaningful guidance phase coverage found.",
            "Add deterministic full-profile guidance flights and phase-transition boundary tests.")

    damage_terms = re.findall(r"structural|damage|failure|overload|health", all_tests, re.I)
    if "phase=STRUCTURAL_FAILURE" in runtime:
        add("04 — The Structural Skeptic", "Loads, damage propagation, failure containment",
            "BLOCK", "CRITICAL", "HIGH", "The integrated-flight runtime trace shows the Ship entering STRUCTURAL_FAILURE before the intended hot-stage ignition.",
            "Capture the first structural-failure event with timestamp, component, applied load, allowable load and damage increment; correct the initiating cause before ignition.")
    else:
        add("04 — The Structural Skeptic", "Loads, damage propagation, failure containment",
            "CONDITIONAL PASS" if damage_terms else "GAP", "HIGH" if not damage_terms else "MEDIUM",
            "MEDIUM", f"Found {len(damage_terms)} structural/damage-related references in test source.",
            "Inject known axial, bending, engine-bay and tank loads; assert damage location, propagation, telemetry and safe shutdown.")

    staging_terms = ["separate_stages", "hot_staging", "interstage_joint"]
    staging_hits = [x for x in staging_terms if x in all_tests]
    add("05 — The Staging Hardliner", "Hot staging, joint release, collision-free separation",
        "CONDITIONAL PASS" if len(staging_hits) >= 2 else "GAP", "HIGH", "HIGH",
        "Staging test hooks found: " + (", ".join(staging_hits) if staging_hits else "none"),
        "Exercise staging at multiple attitudes, angular rates and relative velocities; assert no hull interpenetration and correct impulse conservation.")

    thermal = re.findall(r"thermal|heat_flux|temperature|TPS|hot.stage", all_tests, re.I)
    add("06 — The Thermal Alarmist", "Plume heating, TPS and hot-stage thermal margins",
        "CONDITIONAL PASS" if thermal else "GAP", "HIGH", "MEDIUM",
        f"Found {len(thermal)} thermal/hot-stage references in test source.",
        "Test exposure duration and heat-flux boundaries, thermal soak, protection-layer failure and post-separation cooldown; label the model as lumped, not CFD.")

    aero = re.findall(r"drag|dynamic_pressure|grid.fin|flap|atmosphere", all_tests, re.I)
    add("07 — The Aerodynamics Contrarian", "Atmosphere, aero coefficients and control surfaces",
        "CONDITIONAL PASS" if aero else "GAP", "MEDIUM", "MEDIUM",
        f"Found {len(aero)} aerodynamic references in test source.",
        "Add Mach/density sweeps, wind gusts, off-axis angle-of-attack cases and coefficient-boundary tests; compare outputs against labelled reference envelopes.")

    recovery = re.findall(r"catch|boostback|landing|splashdown|recovery", all_tests, re.I)
    add("08 — The Recovery Cynic", "Boostback, entry, landing and catch",
        "CONDITIONAL PASS" if recovery else "GAP", "HIGH", "MEDIUM",
        f"Found {len(recovery)} recovery-related references in test source.",
        "Run repeatable end-to-end recovery trajectories with miss-distance, contact velocity, propellant reserve and catch-envelope measurements.")

    persistence = re.findall(r"persistent|restore|save|world_store|migration", all_tests, re.I)
    add("09 — The Save-Game Auditor", "World persistence, migration and mid-flight restoration",
        "CONDITIONAL PASS" if persistence else "GAP", "HIGH", "MEDIUM",
        f"Found {len(persistence)} persistence-related references in test source.",
        "Save and restore both stages at ascent, hot-stage exposure, separation, boostback and caught states; compare all physical state and engine inventories.")

    android_markers = ["renderer/rendering_method.mobile", "application/run/max_fps", "handheld/orientation"]
    android_hits = [x for x in android_markers if x in project]
    add("10 — The Android Device Snob", "Handset performance, thermal throttling and input",
        "DESKTOP EVIDENCE ONLY", "HIGH", "HIGH",
        "Project mobile settings present: " + (", ".join(android_hits) if android_hits else "none") + ". No handset run can be inferred from desktop CI.",
        "Add a documented Galaxy A15 device run: cold launch, sustained 60/30 FPS, memory, thermal soak, touch controls, suspend/resume and low-storage behaviour.")

    timeout_hits = re.findall(r"timeout\s+\d+", workflow)
    add("11 — The Reliability Paranoiac", "Hangs, determinism, timeouts and flaky runs",
        "CONDITIONAL PASS" if timeout_hits else "GAP", "MEDIUM", "HIGH",
        f"Explicit test timeouts found: {len(timeout_hits)}.",
        "Add per-test time budgets, repeated seeded runs and automatic rerun diagnostics; distinguish a timeout from an assertion failure.")

    bypass = sorted(set(re.findall(r"\._(?:step|update|sync|apply)_[A-Za-z0-9_]+\s*\(", all_tests)))
    add("12 — The Test-Quality Prosecutor", "Test isolation, black-box coverage and false confidence",
        "OBJECTS" if bypass else "PASS", "HIGH" if bypass else "LOW", "HIGH",
        "Tests directly invoke internal helpers: " + (", ".join(bypass[:10]) if bypass else "none detected"),
        "Label white-box tests explicitly and pair each critical path with a black-box scene test that exercises the public controls and physics loop.")

    traces = re.findall(r"print\(.*(?:TRACE|SUMMARY|telemetry)", all_tests, re.I)
    add("13 — The Telemetry Stickler", "Diagnostics, reproducibility and actionable failure reports",
        "CONDITIONAL PASS" if traces else "GAP", "MEDIUM", "MEDIUM",
        f"Found {len(traces)} trace/summary print statements in tests.",
        "Emit structured JSONL per scenario with seed, timestep, vehicle config, key state, units, assertion ID and reproducible replay parameters.")

    negative = re.findall(r"engine.out|failure|fault|starvation|overload|invalid|missed|timeout", all_tests, re.I)
    add("14 — The Adversarial Breaker", "Fault injection, edge cases and hostile operating conditions",
        "CONDITIONAL PASS" if negative else "GAP", "HIGH", "MEDIUM",
        f"Found {len(negative)} failure/negative-case references; keyword presence does not prove adequate fault injection.",
        "Build a fault matrix: engine-out, failed relight, valve/feed fault, sensor bias, actuator jam, low propellant, corrupted save and catch miss.")

    required = ["test_super_heavy_vehicle.gd", "test_hot_staging_ring.gd",
                "test_two_stage_stack.gd", "test_integrated_two_stage_flight.gd"]
    missing = [name for name in required if name not in tests]
    runtime_failures = re.findall(r"(?:FAIL|ERROR):?[^\\n]*", runtime)
    critical_outcomes = {
        "hot_staging": os.environ.get("QA_HOT_STAGING_OUTCOME", "NOT_PROVIDED"),
        "booster": os.environ.get("QA_BOOSTER_OUTCOME", "NOT_PROVIDED"),
        "separation": os.environ.get("QA_SEPARATION_OUTCOME", "NOT_PROVIDED"),
        "integrated_two_stage": os.environ.get("QA_INTEGRATED_TWO_STAGE_OUTCOME", "NOT_PROVIDED"),
    }
    failed_outcomes = {k: v for k, v in critical_outcomes.items() if v.lower() in ("failure", "cancelled", "skipped")}
    unreported_outcomes = {k: v for k, v in critical_outcomes.items() if v == "NOT_PROVIDED"}
    if missing or runtime_failures or failed_outcomes:
        verdict = "BLOCK"
        severity = "CRITICAL"
        evidence = (f"Missing critical suites: {missing}. " if missing else "") + (f"Runtime failure lines: {runtime_failures[:5]}. " if runtime_failures else "") + (f"Critical CI step outcomes: {failed_outcomes}." if failed_outcomes else "")
    else:
        verdict = "NOT RELEASE APPROVED"
        severity = "HIGH"
        evidence = "Critical CI outcomes: " + str(critical_outcomes) + (". Unreported: " + str(unreported_outcomes) if unreported_outcomes else ".")
    add("15 — The Release Gatekeeper", "Evidence quality and release readiness",
        verdict, severity, "HIGH", evidence,
        "Require green CI on the exact commit, reviewed council findings, no unresolved critical/high defects, repeatability evidence and a separate physical Android device sign-off.")

    counts = {level: sum(1 for f in findings if f.severity == level) for level in ("CRITICAL", "HIGH", "MEDIUM", "LOW")}
    report = {
        "schema": "starship-qa-council/v1",
        "generated_utc": datetime.now(timezone.utc).isoformat(),
        "review_model": "15 deterministic specialist review lenses; not human reviewers or independent AI agents",
        "source_test_files": sorted(tests),
        "runtime_log_supplied": bool(args.runtime_log and args.runtime_log.exists()),
        "summary": {"reviewers": len(findings), "severity_counts": counts,
                    "release_approval": "NOT APPROVED",
                    "reason": "Council findings are advisory; passing CI and handset evidence are separate gates.", "critical_ci_outcomes": critical_outcomes},
        "findings": [asdict(f) for f in findings],
    }
    out = args.out
    if not out.is_absolute():
        out = root / out
    out.mkdir(parents=True, exist_ok=True)
    (out / "qa-council-report.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    lines = ["# Starship Simulator — 15-member QA Council", "",
             f"Generated: {report['generated_utc']}", "",
             "> Deterministic specialist review lenses, not 15 human testers. Findings are tied to source evidence and must be verified.", "",
             f"**Release decision: NOT APPROVED.** Reviewers: 15. Severity counts: {counts}.", ""]
    for f in findings:
        lines += [f"## {f.reviewer}", f"**{f.speciality}** — {f.verdict} · {f.severity} · confidence {f.confidence}", "",
                  f"Evidence: {f.evidence}", "", f"Demand: {f.recommendation}", ""]
    lines += ["## How to use the council", "",
              "1. Run the normal automated suites first; their exit codes remain authoritative.",
              "2. Run this council against the same checkout and attach the generated JSON and Markdown.",
              "3. Convert each confirmed finding into a defect with a reproduction, expected result, observed result and owner.",
              "4. Fixes require a regression test and a fresh run on the exact new commit.",
              "5. Council output cannot override a failing test or approve an Android release without device evidence.", ""]
    (out / "qa-council-report.md").write_text("\n".join(lines), encoding="utf-8")
    print(f"QA_COUNCIL_SUMMARY reviewers=15 critical={counts['CRITICAL']} high={counts['HIGH']} medium={counts['MEDIUM']} low={counts['LOW']} release=NOT_APPROVED")
    for f in findings:
        print(f"QA_COUNCIL [{f.severity}] {f.reviewer}: {f.verdict} — {f.evidence}")
    print(f"QA_COUNCIL_REPORT {out / 'qa-council-report.md'}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
