#!/usr/bin/env python3
"""Executable 15-seat specialist QA council. Results are evidence, not simulated opinions."""
import argparse, json, os, re, subprocess, time
from datetime import datetime, timezone
from pathlib import Path

BATTERIES = [
("01","The Propulsion Traditionalist","Engine ignition, thrust, propellant and feed",["test_super_heavy_vehicle.gd","test_qa_physics_forensics.gd"],["Thrust/mass-flow calibration sweep","Feed-pressure starvation response"]),
("02","The Physics Purist","Rigid-body integration and coupled-stack momentum",["test_qa_physics_forensics.gd","test_integrated_two_stage_flight.gd","test_two_stage_stack.gd","test_stack_wrench_integration.gd"],["Bounded per-tick acceleration and velocity","Single gravity and thrust accounting","Momentum-conservation sweep"]),
("03","The Guidance Absolutist","Autopilot and flight-phase control",["test_autopilot.gd","test_starship_flight_systems.gd"],["Guidance state response","Full trajectory cross-track, attitude and dynamic-pressure envelope"]),
("04","The Structural Skeptic","Tank, engine-bay and stack loads",["test_super_heavy_vehicle.gd","test_qa_structural_fault_injection.gd","test_integrated_two_stage_flight.gd"],["Calibrated load injection by component","Damage propagation and safe shutdown"]),
("05","The Staging Hardliner","Hot-stage ignition and separation",["test_hot_staging_ring.gd","test_two_stage_stack.gd","test_qa_staging_fault_matrix.gd"],["Ignition interlocks and lifecycle","Multi-attitude, angular-rate and collision-free separation"]),
("06","The Thermal Alarmist","Plume heating and thermal protection",["test_hot_staging_ring.gd"],["Thermal soak and exposure-duration sweep","Protection-layer failure limits; not CFD"]),
("07","The Aerodynamics Contrarian","Atmosphere, drag, lift and control surfaces",["test_flight_model.gd","test_research_vehicle_profiles.gd"],["Mach/density/wind/angle-of-attack sweep","Grid-fin authority and coefficient boundaries"]),
("08","The Recovery Cynic","Boostback, entry, landing, splashdown and catch",["test_super_heavy_catch.gd","test_ocean_recovery_model.gd","test_flight_planner_recovery_options.gd"],["Contact and catch envelope","Complete booster recovery trajectory and reserve"]),
("09","The Save-Game Auditor","World persistence and in-flight restoration",["test_world_store.gd","test_two_stage_stack.gd"],["Both stages restore with physical state intact","Snapshots across ascent, staging, separation and recovery"]),
("10","The Android Device Snob","Physical handset FPS, memory, thermals and touch",[],["Physical install and cold launch","Sustained frame time, memory, thermal soak, touch and resume"]),
("11","The Reliability Paranoiac","Determinism, hangs and repeatability",["test_hot_staging_ring.gd","test_super_heavy_catch.gd"],["Repeat each suite twice","Compare telemetry hashes and seeded outputs"]),
("12","The Test-Quality Prosecutor","Black-box coverage and false confidence",["test_integrated_two_stage_flight.gd"],["Scene-driven physics-frame test","Pair white-box tests with public-control tests"]),
("13","The Telemetry Stickler","Units, traces and reproducibility",["test_integrated_two_stage_flight.gd","test_gameplay_qa.gd"],["Failure context includes phase, mass, thrust and propellant","Structured per-tick JSONL with units and replay seed"]),
("14","The Adversarial Breaker","Engine-out, relight, feed, sensor and actuator faults",["test_super_heavy_vehicle.gd","test_super_heavy_catch.gd","test_world_store.gd","test_hot_staging_ring.gd","test_qa_physics_forensics.gd","test_qa_structural_fault_injection.gd","test_qa_staging_fault_matrix.gd"],["Injected faults lead to observable safe states","Unified engine/feed/sensor/actuator/save fault matrix"]),
("15","The Release Gatekeeper","Exact-commit evidence and release criteria",["test_scene_smoke.gd"],["All critical suites green on exact commit","No open critical/high defects and separate handset sign-off"])
]
GAPS={
"01":["Dedicated thrust-versus-mass-flow calibration sweep not registered.","Feed-pressure starvation scenario not registered."],
"02":["No full momentum/force accounting sweep registered."],
"03":["Full-envelope trajectory tolerances not registered."],
"04":["Calibrated structural load-to-damage injection not registered."],
"05":["Multi-attitude and non-zero-angular-rate separation matrix not registered."],
"06":["Thermal soak and protection-layer failure sweep not registered; thermal model is not CFD."],
"07":["Mach, density, wind and angle-of-attack envelope sweep not registered."],
"08":["End-to-end boostback-to-entry-to-landing scenario not registered."],
"09":["Save/restore at every powered-flight and recovery phase not independently covered."],
"10":["Desktop CI cannot prove physical Android device performance."],
"11":["Repeated tests do not yet compare full telemetry hashes or seeded trajectory outputs."],
"12":["Some critical paths still rely on white-box helper calls."],
"13":["Common structured per-tick JSONL telemetry contract is not universal."],
"14":["Unified fault-injection matrix is not registered."],
"15":["Council cannot replace human review or physical handset sign-off."]
}
ACTIONS={
"01":"Add throttle-point tests comparing measured thrust with propellant mass flow and effective Isp; inject low feed pressure and verify thrust decay plus safe shutdown.",
"02":"Instrument every physics tick. Assert bounded delta-v, one gravity application and one external thrust impulse. Locate the first discontinuity; never clamp velocity to satisfy a test.",
"03":"Run seeded ascent, coast, entry and landing profiles. Assert phase transition windows, attitude error, cross-track error and dynamic pressure limits.",
"04":"Inject known axial and bending loads into named components. Assert damage increments, propagation path, failure latch and shutdown telemetry.",
"05":"Sweep stage separation across attitude, angular rate and relative velocity. Assert release impulse, no hull overlap and finite post-separation trajectories.",
"06":"Sweep plume heat flux and exposure duration; assert thermal soak, material limits, damage and protection-layer failure. Keep results labelled as a lumped model, not CFD.",
"07":"Sweep density, Mach, angle of attack and wind. Assert coefficient continuity, sign conventions and grid-fin torque authority.",
"08":"Run complete boostback-to-entry-to-landing trajectories; record miss distance, contact speed, reserve propellant and catch envelope margins.",
"09":"Snapshot and restore both stages at ascent, ignition exposure, separation, boostback and recovery; compare mass, fuel, velocity, attitude and controller state.",
"10":"Capture a real handset report with build ID, frame-time samples, peak memory, thermal soak, touch response and suspend/resume results.",
"11":"Repeat fixed seeds and compare structured telemetry hashes, final state vectors and phase timestamps; report first divergence.",
"12":"For every white-box helper test, add a scene-driven counterpart using public controls and physics frames; do not label helper calls as end-to-end coverage.",
"13":"Emit JSONL per tick with scenario seed, timestamp, units, stage mass, thrust, propellant, position, velocity, attitude and active phase.",
"14":"Add controlled engine-out, failed relight, valve/feed restriction, sensor bias, actuator jam, corrupt save and missed-catch injections.",
"15":"Aggregate exact-commit workflow outcomes, require zero failed critical suites, close critical/high defects and keep Android sign-off as a separate gate."
}
def run_one(binary, project, suite, timeout):
    path=project/"tests"/suite
    if not path.is_file(): return {"suite":suite,"status":"MISSING","exit_code":None,"seconds":0,"log":f"Missing {path}"}
    start=time.monotonic()
    try:
        p=subprocess.run([binary,"--headless","--path",str(project),"--script",f"res://tests/{suite}"],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=timeout,check=False)
        return {"suite":suite,"status":"PASS" if p.returncode==0 else "FAIL","exit_code":p.returncode,"seconds":round(time.monotonic()-start,2),"log":(p.stdout or "")[-16000:]}
    except subprocess.TimeoutExpired as e:
        log=e.stdout or ""
        if isinstance(log,bytes): log=log.decode("utf-8","replace")
        return {"suite":suite,"status":"TIMEOUT","exit_code":None,"seconds":round(time.monotonic()-start,2),"log":str(log)[-16000:]}
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--godot",default=os.environ.get("GODOT_BIN",""))
    ap.add_argument("--project",type=Path,default=Path("godot"))
    ap.add_argument("--out",type=Path,default=Path("qa-council-report"))
    ap.add_argument("--suite-timeout",type=int,default=150)
    ap.add_argument("--runtime-log",type=Path)
    ap.add_argument("--android-device-report",type=Path)
    a=ap.parse_args(); project=a.project.resolve(); root=project.parent
    out=a.out if a.out.is_absolute() else root/a.out; out.mkdir(parents=True,exist_ok=True)
    runtime=a.runtime_log.read_text(encoding="utf-8",errors="replace") if a.runtime_log and a.runtime_log.exists() else ""
    results=[]
    for ident,name,speciality,suites,criteria in BATTERIES:
        executions=[]
        if ident=="10":
            report=a.android_device_report
            if report and report.exists():
                try:
                    d=json.loads(report.read_text(encoding="utf-8"))
                    required=["device_model","build_id","cold_launch_s","fps_samples","memory_peak_mb","thermal_result","touch_result","suspend_resume_result"]
                    missing=[k for k in required if k not in d]
                    st="PASS" if not missing and d.get("device_tested") is True else "INCOMPLETE"
                    executions=[{"suite":"android_device_report","status":st,"exit_code":0 if st=="PASS" else 2,"seconds":0,"log":json.dumps({"missing_fields":missing,"device_model":d.get("device_model")})}]
                except Exception as e: executions=[{"suite":"android_device_report","status":"INVALID_REPORT","exit_code":2,"seconds":0,"log":str(e)}]
            else: executions=[{"suite":"physical_android_device","status":"BLOCKED_NO_DEVICE_EVIDENCE","exit_code":None,"seconds":0,"log":"No physical handset evidence supplied."}]
        else:
            for repeat in range(2 if ident=="11" else 1):
                for suite in suites: executions.append(run_one(a.godot,project,suite,a.suite_timeout))
        bad=[x for x in executions if x["status"]!="PASS"]
        gaps=list(GAPS[ident])
        if ident=="02":
            m=re.search(r"ship_v=\([^,]+,\s*([-+0-9.eE]+)",runtime)
            if m and abs(float(m.group(1)))>1000:
                bad.append({"suite":"gameplay-qa.log","status":"EXTREME_VELOCITY","log":f"Observed Ship vertical velocity {float(m.group(1)):.2f} m/s"}); gaps.append(bad[-1]["log"])
        if bad: verdict="BLOCKED" if all(x["status"]=="BLOCKED_NO_DEVICE_EVIDENCE" for x in bad) else "FAIL"
        elif gaps: verdict="PARTIAL_PASS"
        else: verdict="PASS"
        results.append({"id":ident,"reviewer":name,"speciality":speciality,"verdict":verdict,"severity":"CRITICAL" if verdict=="FAIL" else ("HIGH" if verdict in ("BLOCKED","PARTIAL_PASS") else "LOW"),"executions":executions,"acceptance_criteria":criteria,"uncovered_scenarios":gaps,"recommended_actions":ACTIONS[ident]})
        print(f"QA_COUNCIL_BATTERY [{verdict}] {ident} {name}",flush=True)
        for x in executions: print(f"QA_COUNCIL_SCENARIO {ident} {x['suite']} {x['status']} {x['seconds']}s",flush=True)
    failed=[x for x in results if x["verdict"]=="FAIL"]; blocked=[x for x in results if x["verdict"]=="BLOCKED"]; partial=[x for x in results if x["verdict"]=="PARTIAL_PASS"]
    decision="NOT_APPROVED" if failed or blocked or partial else "APPROVED_FOR_NEXT_GATE"
    report={"schema":"starship-qa-council/v2","generated_utc":datetime.now(timezone.utc).isoformat(),"review_model":"15 executable specialist batteries; not 15 human testers","summary":{"reviewers":15,"passed":sum(x["verdict"]=="PASS" for x in results),"partial":len(partial),"failed":len(failed),"blocked":len(blocked),"release_decision":decision},"batteries":results}
    (out/"qa-council-report.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")
    lines=["# Executable 15-battery QA council","",f"Generated: {report['generated_utc']}",f"**Release decision: {decision}.** Pass {report['summary']['passed']}; partial {len(partial)}; fail {len(failed)}; blocked {len(blocked)}.","","PASS means mapped suite(s) exited successfully. PARTIAL_PASS means the tests passed but listed specialist scenarios remain uncovered.",""]
    for b in results:
        lines += [f"## {b['id']} — {b['reviewer']}",f"**{b['speciality']}** — {b['verdict']} ({b['severity']})","","Acceptance criteria:"]+["- "+v for v in b["acceptance_criteria"]]+["","Recommended corrective action:",b["recommended_actions"],"","Executed scenarios:"]
        for x in b["executions"]:
            lines.append(f"- **{x['suite']}**: {x['status']} (exit {x['exit_code']}, {x['seconds']}s)")
            if x.get("log") and x["status"]!="PASS": lines.extend(["","    "+x["log"].replace("\n","\n    ")[:4000]])
        lines += ["","Uncovered scenarios:"]+["- "+v for v in b["uncovered_scenarios"]]+[""]
    lines += ["## Defect handling","","1. FAIL/TIMEOUT is a defect; retain the complete scenario log.","2. PARTIAL_PASS is a coverage task, never a full pass.","3. Reproduce failures and record expected/observed values with units.","4. Fix the cause, add a regression to that battery, then rerun the battery and council.","5. Never claim Android device testing without physical-device evidence."]
    (out/"qa-council-report.md").write_text("\n".join(lines)+"\n",encoding="utf-8")
    print(f"QA_COUNCIL_SUMMARY pass={len(results)-len(partial)-len(failed)-len(blocked)} partial={len(partial)} fail={len(failed)} blocked={len(blocked)} release={decision}")
    return 0
if __name__=="__main__": raise SystemExit(main())
