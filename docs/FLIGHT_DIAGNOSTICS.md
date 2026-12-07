# Flight Diagnostics and Error Management

## Purpose

The simulator uses a structured, World-scoped diagnostic registry rather than relying on unstructured console messages. A diagnostic record explains what failed, where it failed, what the simulator was doing, the measured evidence available at the time, and what a user or developer should check next.

The system is local-first. It does not upload logs automatically and it does not include account identifiers, contacts, or location history.

## Severity model

| Severity | Meaning | Expected response |
|---|---|---|
| INFO | A noteworthy state transition or diagnostic event | No intervention required |
| WARNING | Degraded capability or a condition likely to become a fault | Inspect at a convenient safe point |
| ERROR | A requested operation was rejected or a subsystem cannot complete its task | Correct the stated condition before retrying |
| CRITICAL | A vehicle or mission safety-critical model has entered a failed state | Prioritise safe abort/recovery; do not bypass interlocks |

Severity describes the reported condition, not the certainty of the root-cause theory. A suggested action is a troubleshooting lead, not a guarantee that it will repair the fault.

## Diagnostic record

Every issue contains a stable session/World-local ID (FD-000001 onward), fault code, subsystem, severity and lifecycle status, human-readable summary, corrective-action hint, World ID, flight phase, simulation time, first/last UTC timestamps, occurrence count, structured evidence, and optional resolution metadata.

Open issues are deduplicated by World + subsystem + fault code. Repeated observations update the same issue and increment its occurrence count instead of flooding history with duplicates.

## Lifecycle

OPEN → ACKNOWLEDGED → RESOLVED

Acknowledging means the issue has been noticed; it does not mean the underlying fault has been fixed. Resolution is a separate action in the diagnostics API. A resolved issue remains in history for audit and troubleshooting. Reoccurrence after resolution creates a new issue ID.

The in-memory history is bounded to 300 records. The active World stores its diagnostic snapshot alongside other persistent World data. A snapshot cannot be restored into a different World ID.

## Current runtime coverage

- CONTENT_PACKAGE_INVALID — bundled runtime catalogue could not be loaded.
- DEBUG_LOG_UNAVAILABLE — the text debug log could not be opened.
- DIAGNOSTICS_SAVE_INVALID — the saved diagnostics snapshot failed validation.
- VEHICLE_STRUCTURAL_FAILURE — the Ship structural model entered a failed state; captures damage, load, peak load, axial-g and dynamic-pressure evidence.
- HOT_STAGE_RING_FAILED — the hot-staging ring reached its modelled damage threshold.
- TPS_DAMAGE_HIGH / TPS_DAMAGE_LIMIT — heat-shield damage crossed inspection or modelled failure thresholds; captures surface and zone temperatures.
- LANDING_GEAR_DAMAGE_HIGH — landing-leg damage crossed the inspection threshold.
- RCS_AUTHORITY_UNAVAILABLE — attitude-control demand exists while RCS authority is unavailable.
- ORBITAL_PERIOD_INVALID — orbital insertion is marked complete with an invalid computed period.
- MECHAZILLA_OPERATION_FAULT — the active ground-recovery controller reports a fault; captures facility state, alignment and estimated catch load.
- HOT_STAGE_ARM_REJECTED — the hot-stage arming interlock rejected the request.
- SHIP_ENGINE_START_PARTIAL — one or more Ship engines rejected the staging ignition request.
- STAGE_SEPARATION_REJECTED — the separation interlock rejected the command.

Runtime monitoring is sampled once per second. Repeated faults are deduplicated and debug-log event emission is throttled to the first occurrence and each tenth repeat.

## In-simulator interface

The DIAGNOSTICS control opens the report window. It displays the active World, number of active issues and highest active severity. Severity and lifecycle filters narrow the report. Entering an issue ID enables ACKNOWLEDGE and RESOLVE actions; acknowledgement records that the issue has been seen, while resolution records that it has been dealt with. COPY REPORT copies the visible report as plain text; REFRESH requests a fresh view.

The existing flight debug log remains available and continues to carry high-rate telemetry and chronological events. The diagnostics report is appended when the debug log is exported.

## Developer API

Use res://scripts/flight_diagnostics.gd (FlightDiagnostics).

- bind_world(world_id, restore_state = {})
- set_flight_context(phase, simulation_time_s)
- report_issue(code, subsystem, severity, summary, details = {}, suggested_action = "")
- acknowledge_issue(issue_id)
- resolve_issue(issue_id, resolution_note = "")
- resolve_code(code, subsystem = "")
- get_issue(issue_id), get_open_issues(), get_summary()
- snapshot(), restore(state, expected_world_id = "")
- build_report(severity_filter = "ALL", status_filter = "ALL")

Always report observed values as evidence. Do not insert guessed root causes into details. Use suggested_action for a cautious next diagnostic step. Never bypass physical interlocks merely to silence an error.

## Verification

The test_flight_diagnostics.gd contract suite covers stable IDs, repeated-fault deduplication, severity summary, acknowledge/resolve lifecycle, vector evidence normalisation, snapshot restore, report generation and filtering, invalid input rejection and World isolation. It is included in the Godot prototype validation workflow.