# Implementation Work Order and Completion Gates

# Approved scope expansion — 7 December 2026

The complete positive-feature wishlist has been approved for development planning and is recorded in [MASTER_FEATURE_REGISTER.md](MASTER_FEATURE_REGISTER.md). That register is the canonical scope inventory; this work order remains the dependency-ordered execution plan.

**Scope decision:** include the full application, sandbox, vehicle, Super Heavy, physics, guidance, mission-control, control, camera, Earth infrastructure, ground operations, Mechazilla, environment, terrain, payload, orbital, damage/maintenance, mission/scenario, research, telemetry, audio, visual, accessibility, Android, architecture, QA, modding and advanced engineering feature set. Include lunar, Mars and deep-space expansion as long-term work after the Earth simulator is complete.

**Do not treat scope approval as implementation approval.** All new items are PLANNED until their runtime behaviour and acceptance evidence exist. The project remains exactly four persistent Worlds, Android-first, sandbox-first and physically honest. No career/tycoon/progression loop, no player-facing replay-system product, no fake physics, no forced online dependency and no subscription/energy gate.

## Updated release-train order

1. **Foundation:** reconcile repository status, install and measure the current APK on the Galaxy A15, stabilise World saves, diagnostics, authoritative state and simulation architecture.
2. **Earth Ship loop:** validated Ship flight model, complete manual/autopilot suborbital flight, true contact/load-driven Mechazilla catch, failures, aborts and inspection.
3. **Super Heavy/two-stage loop:** independent booster, stack, staging, boostback, Ship flight and independent recovery.
4. **Earth sandbox:** complete Starbase and Kennedy facilities, vehicle catalogue/runtime, route planner, ground operations, persistent assets, payloads and satellites.
5. **Orbital/engineering depth:** validated orbital frames, rendezvous, docking, stations, depots, refuelling, damage, maintenance, digital twin, trajectory planning and engineering investigation.
6. **Application completion:** integrated Android app, mission-control UI, cameras, audio, accessibility, optimisation, Flight Test Farm and release validation.
7. **Beyond Earth:** Moon/HLS, Mars and deep-space systems only after the Earth simulator and persistent sandbox meet their acceptance gates.


**Baseline:** 7 December 2026 audit, commit `e8dad4792c3bf2909e9adcda832df2cd3b541737`.
**Rule:** this is the ordered plan. Do not skip dependencies because a later feature is more visually exciting.

## Operating sequence

### Gate 0 — Establish a trustworthy baseline
**Work**
- Confirm branch, HEAD, PRs, workflows and exact Godot version.
- Re-run the Godot headless test suite and Android APK workflow from the chosen implementation branch.
- Install the latest matching APK on the Galaxy A15 before adding large features.
- Export logs and record frame-time, memory, temperature, resolution, battery/thermal behaviour, crashes and touch usability.
- Fix only reproducible blockers; keep a known-issues register.

**Exit evidence**
- Build commit SHA and workflow URL.
- A15 model/Android version and test session.
- Cold launch, four Worlds, controls, camera, save/restore, pause/background/resume and log export results.
- Measured 30/60 FPS performance profile and thermal soak results.

### Gate 1 — Stabilise the Ship flight model
**Work**
- Refactor the flight model into testable components: mass properties, propulsion, atmosphere/aero, control surfaces, guidance, thermal state and telemetry.
- Add variable mass, centre-of-mass and inertia handling; tank propellant distribution/slosh abstraction; engine startup/shutdown/transients; thrust and gimbal limits.
- Replace uncalibrated constants with traceable source values or labelled estimates.
- Implement a landing fuel predictor that includes uncertainty and contingency. Retain the existing 18% target/15% floor only as current prototype settings until evidence supports a change.
- Run complete 6 km suborbital ascent, bellyflop, flip, landing burn and recovery, not isolated phase transitions.

**Exit evidence**
- Deterministic flight tests at nominal and perturbed mass, wind, density, engine-out and control conditions.
- Full trajectory telemetry and fuel accounting; no hidden state resets.
- Explicit error bounds and documented approximations.
- Stable repeated flight completion with reserve within the declared target.

### Gate 2 — Replace catch approximation with physical recovery
**Work**
- Use rigid-body collision contacts and contact manifolds from the physics engine.
- Validate both catch pins/pads, approach envelope, orientation, relative velocity, angular velocity, timing and load.
- Model moving carriage/chopsticks with actuator limits, mass/inertia and collision shapes.
- Use compliant contact/constraints and load transfer; avoid numerical impulses that destabilise the tower.
- Implement missed catch, bounce, pin strike, arm interference, overload, abort, divert and safe landing outcomes.
- Support recovery telemetry and event logs.

**Exit evidence**
- Catch cannot pass when colliders do not touch.
- Catch cannot pass outside geometry/speed/load limits.
- Contact forces and impulse are measured from the physics solver.
- Repeated catches across mass, wind, approach offset and timing variants.
- No snapping, teleporting, velocity-zeroing or freeze-to-win code path.

### Gate 3 — Build Super Heavy and two-stage flight
**Work**
- Add booster as an independent vehicle entity with its own mass, tanks, engines, thrust curves, gimbal, grid fins, RCS, guidance, state machine, damage and persistence.
- Implement stack integration, ignition sequence, liftoff, staging and Ship separation.
- Implement booster boostback, entry, landing burn and tower/barge recovery as selected profiles permit.
- Keep Ship and booster independently controllable/autonomous. Player can switch focus without resetting either vehicle.
- Preserve momentum/energy consistently across staging according to a documented separation impulse model.

**Exit evidence**
- Two independent telemetry streams and saved vehicle records.
- Automated full stack mission with Ship and booster independently recovered or explicitly failed.
- Manual/autopilot handoff for each vehicle at each supported phase.
- Engine-out and missed-recovery tests for both vehicles.

### Gate 4 — Connect content catalogues to gameplay
**Work**
- Implement typed data loaders and schema validation for vehicles, engines, sites, facilities, flight profiles, failure scenarios, recovery systems and orbital/payload objects.
- Add selection UI, compatibility validation, spawn/configuration and runtime instantiation.
- Add variant-specific mass/geometry/engine/control data. Never allow a catalogue selection to imply a visual/physics feature that is not implemented.
- Introduce content versioning and migration rules.

**Exit evidence**
- Every selectable entry either instantiates a tested playable object or is explicitly marked non-playable/preview.
- Invalid combinations rejected with actionable reasons.
- Automated tests cover all catalogue entries and migration from prior World saves.

### Gate 5 — Complete four-World sandbox
**Work**
- Persist multiple vehicles, facilities, pads/towers, mobile assets, inventory, damage, repair, fuel, payloads, orbital objects, mission state and world clock.
- Add spawn/edit/remove workflows with safeguards and autosave.
- Add mission planning and launch-site/facility selection based on real compatibility.
- Add persistence tests for app termination, corrupt files, interrupted writes and World isolation.

**Exit evidence**
- Four Worlds can hold independent missions and persistent assets simultaneously.
- Switching Worlds does not mutate the previous World.
- Save migration, backup recovery and data-loss tests pass.

### Gate 6 — Orbital operations and payloads
**Work**
- Implement physical payload adapters, mass/centre-of-mass, deployment constraints, separation and persistent orbital objects.
- Implement orbital state using consistent Earth-centred inertial state and documented Earth rotation/reference frame.
- Add circularisation, coast, plane changes only where intended, deorbit, re-entry, rendezvous/docking and orbital servicing in staged increments.
- Add persistent satellites, station modules and propellant depots. Start with simple two-body orbit; do not jump straight to full n-body complexity.

**Exit evidence**
- Conservation and orbital propagation regression tests.
- Payload deployment persists after leaving flight scene and reloading World.
- Rendezvous/docking tests cover relative velocity, approach corridor and collision avoidance.

### Gate 7 — Sites, infrastructure and maintenance
**Work**
- Build the full Starbase complex in layers: pads, separate catch/launch towers, tank farm, production buildings, roads, water, perimeter, lighting and landmarks.
- Add Kennedy/LC-39A, VAB and separate Starship facilities. Add Princess House as a clearly labelled fictional/landing-only location.
- Add maintenance, inspection, component health, repairs, refurbishment, turnaround and consumable inventories.
- Add barges/mobile landing assets only after basic recovery systems are reliable.

**Exit evidence**
- All structures have scale/pivot/collider/performance checks.
- Launch/catch/landing compatibility is data-driven and testable.
- Damage and servicing state persists per World.

### Gate 8 — Flight Test Farm and automated evidence
**Work**
- Deploy authenticated Cloudflare Worker, D1 schema and R2 storage using the existing separate branch after review.
- Add deterministic headless simulation runner and Godot telemetry exporter.
- Run at least 40–80 complete test flights, with varied seeds and scenario coverage.
- Score flights on mission completion, reserve, loads, contact/catch, damage, stability and repeatability. Do not score a scripted phase transition as a complete flight.
- Store raw telemetry, summary, build SHA, scenario, seed, engine version and test status.

**Exit evidence**
- 40–80 unique completed flight records, replayable from recorded seed/configuration.
- D1 indexes summaries and bug fingerprints; R2 stores raw batch files.
- Duplicate retries are idempotent; conflicts are visible; data can be exported.
- A report identifies pass/fail distribution and unresolved defects.

### Gate 9 — Integrate Android shell and release
**Work**
- Decide whether Kotlin shell becomes the app host or Godot becomes the main app; document architecture before integration.
- Stable package/signing identity and safe World migration/backups.
- Device performance, accessibility, diagnostics, credits/licence screen and settings.
- Release builds, install/update/uninstall tests, crash/ANR review and release notes.

**Exit evidence**
- One clear user-facing app entry point.
- Upgrade preserves Worlds; rollback/recovery documented.
- No known release-blocking defects; CI and A15 acceptance suite pass.

## Parallel work allowed
- Research and licence audits can continue alongside engineering.
- Art blockouts can proceed only against the scale/asset pipeline and performance budgets.
- Cloudflare infrastructure can be prepared separately, but do not claim end-to-end automated testing until the simulator runner and telemetry producer exist.
- Do not build a detailed world before physics, scale and device budgets are stable.

## Project-wide release gates
- Every change has tests and a clear commit.
- No secrets, signing keys or personal logs committed.
- All third-party asset rights are documented.
- All simulation approximations are disclosed.
- Existing PRs stay unmerged unless the project owner explicitly authorises merge.
