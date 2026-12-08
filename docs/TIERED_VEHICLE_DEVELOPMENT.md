# Tiered Vehicle Development — Saturn V and Starship

**Working branch:** `phase/02-tiered-saturn-starship-development`  
**Baseline:** `phase/01-scale-and-asset-foundation`  
**Status:** Active development

## Binding decisions

- Saturn V is the first non-Starship vehicle to be brought through the complete vehicle-development and QA path. It is the test vehicle, not Neutron.
- Starship development continues in parallel with Saturn V. Neither vehicle is to be treated as finished while the other is left behind.
- Both vehicles must reach their first complete implementation gate together, then enter the paired QA campaign.
- Work proceeds in tiered waves. Each wave advances the common vehicle framework and both vehicle implementations in parallel.
- Reuse a component only where dimensions, geometry, interfaces and physical behaviour are genuinely compatible. Shared code is preferred; false physical equivalence is not.
- Vehicle variants inherit from family baselines and use explicit configuration differences. Historical source configurations remain immutable.
- Keep changes on phase branches. Do not merge into the baseline branch without explicit approval.

## Existing foundation — preserve, do not duplicate

The active Phase 1 branch already contains:
- A 41-entry runtime vehicle variant catalogue, including the Apollo 11 Saturn V configuration.
- Saturn V Apollo 11 / AS-506 stage data for S-IC, S-II and S-IVB.
- Apollo 11 sequence templates with two stage transitions, engine cutoffs, ignition events, ullage, parking-orbit insertion and S-IVB restart / translunar injection.
- Starship V3 solo belly-flop test configuration and its existing flight/landing sequence.
- Generic multi-stage runtime configuration and staging support.

The Saturn V baseline in `data/vehicles/baselines/saturn-v.json` remains a research baseline. The runtime Saturn V configuration is `saturn_v_apollo` in `godot/config/vehicle_variants.json`; its sequence is `SATURN_V_APOLLO11` in `godot/config/flight_sequence_profiles.json`. Do not create a second competing Saturn V record.

## Tiered waves

### Wave 1 — paired configuration and sequence regression
**Shared:** verify variant loading, stage ordering, per-stage propulsion/mass configuration, sequence-profile binding and repeatable state transitions.

**Saturn V:** prove the five-engine F-1 S-IC, five-engine J-2 S-II, single-engine restartable J-2 S-IVB, sourced mass jettison, both stage transitions and upper-stage restart.

**Starship:** preserve the V3 test envelope, six-engine roster, sea-level/vacuum engine split, four flaps, belly-flop/flip/landing sequence and optional autopilot.

**Exit gate:** a single CI test suite passes for both vehicles; no Neutron substitution; existing Starship flight and recovery tests remain green.

### Wave 2 — propulsion, mass properties and staging dynamics
- Saturn V: stage-specific propellant depletion, thrust/Isp use, cutoff sequencing, interstage/component jettison, ullage and S-IVB coast/restart timing.
- Starship: Ship/Super Heavy independent propulsion, hot staging, engine transients, fuel use, centre-of-mass/inertia updates and stage separation.
- Shared: consistent fixed-step integration, telemetry, engine state machines and explicit uncertainty handling.

### Wave 3 — guidance and mission completion
- Saturn V: Apollo 11 ascent guidance, pitch/roll programme, Max-Q, staging, parking orbit and translunar injection.
- Starship: ascent, hot staging, booster boostback/entry/catch, Ship entry, belly-flop, terminal flip and landing/catch.
- Manual control must remain available. Autopilot is an optional mode and must support handover without resetting vehicle state.

### Wave 4 — visual and audio completion
- Saturn V: distinct stage silhouettes, correct engine clusters, interstage separation, ignition and exhaust presentation.
- Starship: accurate V3 silhouette, animated flaps, engine/plume flicker, heat/entry presentation and physical catch visuals.
- Reuse sprite/model resources only where the actual part is shared; retain vehicle-specific artwork and mobile performance budgets.

### Wave 5 — paired acceptance and QA
Both vehicles enter the same QA window only after their implementation gates are complete:
- Data/catalogue and sequence validation.
- Deterministic ascent, engine, fuel and stage-transition tests.
- Saturn V Apollo 11 mission-sequence and S-IVB restart tests.
- Starship ascent, belly-flop, flip, landing and booster/catch tests.
- Manual/assist/autopilot switching and failure injection.
- Save/load, Android ARM64 build, installation and launch.
- Galaxy A15 5G touch, frame-time, memory, thermal and stability testing.
- Report each scenario separately as passed, failed, blocked or not run.

## Completion definition

A vehicle is not complete because its catalogue entry or model exists. It must have:
1. Correct source-labelled configuration and vehicle-specific geometry.
2. Working stage/engine configuration and propellant depletion.
3. Functional mission sequence and staging/separation.
4. Guidance and manual controls appropriate to its flight phases.
5. Correct telemetry and state transitions.
6. Automated regression tests passing.
7. Android build and target-device verification recorded separately.

Never mark a device test as passed based on desktop CI. Never claim an unrun test passed.
