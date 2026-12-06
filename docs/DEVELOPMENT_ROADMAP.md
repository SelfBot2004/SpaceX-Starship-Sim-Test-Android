# Development Roadmap and Acceptance Gates

**Status:** Active engineering plan  
**Target:** Android-first Godot 4 simulator, initially Galaxy A15 5G  
**Canonical scope:** `docs/GAME_PLAN.md` and the Phase 1 catalogues  
**Rule:** A feature is complete only when implemented, tested, documented, and its platform limitations are stated.

## Product invariants

1. Sandbox-first. No career progression and no replay system.
2. Exactly four persistent Worlds. Each World owns its vehicles, facilities, damage, servicing, mission/flight state, environment, settings and time. No shared mutable simulation state between Worlds.
3. SI units throughout. One Godot world unit equals one metre in local physical scenes. Imported asset transforms and uncertainty are recorded; no silent scale fitting.
4. Ship and Super Heavy are separate vehicles with independent rigid-body state, engines, propellant, guidance, routes, failures, recovery and persistence.
5. Recovery is contact-driven. A catch requires actual collider contact, valid geometry, acceptable relative motion and structural/load limits. No snapping, teleporting, kinematic settling or freezing as a substitute for contact.
6. Historical vehicle/site facts carry evidence labels. Unknowns stay unknown; estimates and gameplay-only facilities are labelled.
7. Third-party assets are not shipped until exact archive/revision, licence, attribution, derivative terms, scale, Android import and performance are verified. NC/SA assets are excluded from the distributable game unless the distribution model and permissions are explicitly compatible.
8. Android is the primary target. Desktop/headless CI is necessary but never presented as physical Galaxy A15 validation.
9. No claim of zero bugs. Release readiness means no known critical/release-blocking defects, all required tests passing, and limitations disclosed.

## Phase sequence

### Phase 0 — Repository and specification control
- Keep development isolated on `phase/01-scale-and-asset-foundation` until a reviewed PR is ready.
- Keep the master plan, catalogues, asset register and implementation status mutually consistent.
- Run data validation and Godot tests on development branches and pull requests.
- Record every claim as PLANNED, IMPLEMENTED, AUTOMATED_TESTED, DEVICE_TESTED, or RELEASED.

**Exit gate:** branch/commit identity verified; plan matches repository reality; CI triggers on development pushes and PRs; all scope invariants are explicit.

### Phase 1 — Data, evidence, scale and licence foundation
- Vehicle and location catalogues define identity, variant, dimensions, evidence quality, operational status and supported gameplay.
- Establish 1 m = 1 world unit; test imported bounds, pivots, axes, contact points and collision envelopes.
- Record exact asset provenance, source hash, licence, attribution, modifications and conversion toolchain.
- Separate real operational capabilities from historic, planned, estimated and gameplay-simulated capabilities.

**Exit gate:** JSON/schema checks pass; all catalogue entries have evidence/status labels; no unverified asset is treated as integrated.

### Phase 2 — Asset intake and physical vehicle foundations
- Inspect candidate asset archives and exact licences before conversion. Prefer CC0, MIT and compatible CC BY sources. Do not import Project StarCraft art under CC BY-NC-SA into a build intended for unrestricted distribution without permission/licence compatibility.
- Build a repeatable offline KSP `.mu` to Blender to GLB pipeline only where a specific asset is useful and legally redistributable. Godot must not depend on KSP/Unity runtime code.
- Implement separate Ship and Super Heavy rigid bodies, independently configured engines, mass/propellant, stage separation, collision envelopes and save/restore.
- Preserve existing single-Ship test path while introducing a two-body integration harness.
- Replace coordinate-only catch success with contact sensors/colliders and measured relative state. Begin with deterministic physics tests before visual polish.

**Exit gate:** imported models pass measured scale/pivot/collider checks; licence/credits complete; both stages are independently simulated and saved; staging conserves momentum within the chosen separation model; catch cannot succeed without real physics contacts; no position snapping or artificial velocity zeroing.

### Phase 3 — Two-stage flight and recovery
- Separate Ship and booster guidance/controls, engine rosters, propellant, aerodynamic state, damage and telemetry.
- Implement launch, separation, Ship mission profile, booster boostback/entry/landing, Ship return/landing and recovery routing.
- Support independent manual/autopilot operation and seamless handover without resetting state.
- Support booster tower catch at demonstrated reference sites and label Ship tower catch as simulator gameplay.
- Model chopstick/carriage motion, collision geometry, relative velocity, alignment, contact forces/impulses, constraint/load limits, failed catches and abort/divert paths.

**Exit gate:** repeatable automated and manual two-stage end-to-end tests; each stage can fail independently; each can be controlled while the other is autonomous; catch outcomes emerge from contacts and constraints.

### Phase 4 — True-scale facilities and locations
- Build Starbase historic/current pads, separate towers, production/Mega Bay, Massey's, McGregor, Kennedy LC-39A, NASA VAB and static Artemis/SLS landmark, plus a distinct simulated Kennedy Starship complex.
- Add documented splashdown/recovery zones and generic offshore assets as scenario objects, not false claims of routine operations.
- Build the separate estimated V4 vehicle/tower study from documented assumptions and uncertainty envelopes.
- Validate clearances, access, pad/tower elevations and vehicle/tower alignment at 1:1 scale.

**Exit gate:** every active facility has a measured scale report; collision geometry matches render geometry; simulated/planned sites are clearly labelled; no vehicle intersects infrastructure at spawn or configured launch/catch positions.

### Phase 5 — Flight systems, mission planning and orbital sandbox
- Atmospheric flight: gravity, density, wind, drag/lift, flap authority, engine thrust/gimbal, propellant depletion, mass/CoM changes, dynamic pressure, thermal/damage abstractions and failures.
- Mission planner: site, heading, profile, altitude, inclination, destination, waypoints, predicted trajectory, fuel/reserve estimates and in-flight replanning.
- Orbital sandbox: Earth-centred state, insertion/circularisation, coast, manoeuvres, rendezvous/docking, refuelling, payload deployment, deorbit and re-entry.
- Distinguish validated mechanics from gameplay approximations; do not imply real flight-software fidelity.

**Exit gate:** regression suite covers atmosphere, staging, engine-out, route prediction, orbital energy/state propagation and re-entry; all approximations are parameterised and documented.

### Phase 6 — Worlds, operations and persistence
- Exactly four Worlds with create, rename, load, reset and delete controls.
- Persist complete independent world state: facilities, vehicles, component condition, damage, servicing, missions, flight computers, routes, orbital objects, payloads, weather, settings, simulation time and random seeds.
- Atomic/checksummed saves, same-slot recovery backups, migration tests and lifecycle-safe autosave.
- Refuel, inspect, repair, engine replacement, service, restack and turnaround loops.

**Exit gate:** four-slot isolation tests cover all persisted object types; restart restores exact state; corrupted save recovery cannot leak another World; lifecycle pause/resume/background tests pass.

### Phase 7 — Mission-control UI, cameras, audio and environment
- Broadcast-inspired original UI: countdown, MET, stage panels, telemetry, event timeline, warnings, route, fuel, engines and catch/recovery state.
- Manual/autopilot controls remain accessible; no fake/inert controls.
- Orbital camera: full 360° horizontal orbit, broad vertical orbit, smooth pinch zoom, one-finger drag, double-tap recenter and adjustable sensitivity.
- Cinematic presets are interruptible at all times. Engine, flap, tower, fuel-tank inspection and conditional payload-bay cameras are functional views.
- Day/night, clouds, wind, ocean, plume/vent/frost, thermal effects, lighting and audio are quality-scaled.

**Exit gate:** automated control/UI coverage; touch gesture tests; no camera gesture leakage into vehicle inputs; all cameras tested at all relevant flight phases; manual override always available.

### Phase 8 — Android optimisation and release candidate
- Landscape Android UI, adaptive layouts, scalable quality, dynamic resolution, LOD/culling, bounded particles, texture compression and memory controls.
- Benchmark Mobile/Vulkan versus Compatibility/OpenGL ES on the target handset; select from measured results.
- Test lifecycle, incoming calls/background/resume, storage permissions/export, thermal throttling and long sessions.
- Build signed/unsigned test APK as appropriate, verify package/ABI/signature and publish reproducible build metadata.

**Exit gate:** full automated suite green; no known critical or release-blocking issues; sustained performance/memory results measured on a Galaxy A15; all user-facing flows tested on-device; limitations and build provenance documented.

## Cross-phase test policy

- Every new data format receives schema/semantic validation.
- Every physics feature receives deterministic unit/regression tests plus scene-level integration tests.
- Every persistence change receives migration, corruption, backup and four-World isolation tests.
- Every asset receives automated dimensions/pivot/collider checks and manual visual review.
- Every UI control must produce a verified state change or invoke a documented external action; no decorative controls masquerade as functional features.
- CI results, desktop builds and APK export are reported separately from real-device verification.

## Current verified baseline at roadmap creation

- Phase 1 catalogues and licence/scale pipeline are committed on this branch.
- The Godot prototype contains a single Ship rigid body and a coordinate-envelope catch routine that repositions/freezes the Ship on success. This is a prototype approximation, not a physical contact/load catch.
- The prototype does not yet contain a separate fully simulated Super Heavy vehicle.
- Four-World persistence code and scene smoke tests exist, but the complete expanded object graph still requires integration and isolation coverage.
- The CI workflow previously triggered Godot validation only on `main` pushes and pull requests targeting `main`; development-branch push validation is being enabled.
- No Galaxy A15 physical test is claimed by this document.


### Phase 2A — Data-driven vehicle selection and camera adaptation
- Add a vehicle registry independent of scene scripts: vehicle family, role, variant, dimensions, mass/propellant/engine configuration, mesh/collider resources, capture compatibility, camera bounds and evidence labels.
- Selector supports individual Ship, Super Heavy, full stack, HLS, historical articles, V1/V2/V3 and estimated V4, plus Falcon-derived test article. Support active vehicle switching, separate controlled vehicle, and switching between saved instances without losing state.
- Rebuild camera framing from measured imported bounds and plume/fin/flap extents after every swap. Preserve 360° orbit, vertical orbit, pinch zoom, one-finger drag, double-tap recenter and manual camera override.
- HLS uses its own lander geometry and lunar operating context; it is not treated as an Earth-return Starship.

### Phase 2B — Dual capture tower architecture
- Two capture bays on opposite tower sides: wide Starship/Super Heavy arms and a separate narrow Falcon-derived pair.
- Each pair has independent spacing, opening/closing speed, carriage/elevation travel, contact geometry, actuator limits, swept-volume and structural load envelopes.
- Set arm spacing from measured catch-pin span plus clearance, not nominal body diameter alone. Vehicle profiles declare compatible capture systems.
- Validate both systems at travel extremes and test cross-bay interference, arm/tower clearance, vehicle contact, relative velocity, impulses and structural loads.
- The Falcon nose-cone configuration is a clearly labelled simulator-only test article, not a claim about a standard operational Falcon Heavy booster.

**Phase 2A/2B exit gate:** vehicle swaps preserve state; all cameras correctly frame all supported vehicle families; no incompatible vehicle can be assigned to a capture bay; both arm pairs pass swept-volume and physical-contact tests at all configured widths; no capture can succeed without contact and load checks.


### Pre-flight vehicle preview and route-planner handoff
- Every flight-start flow opens a dedicated vehicle selection screen before entering the route planner. This is mandatory for every new flight, not an optional menu shortcut.
- Selecting a vehicle/variant opens a full-vehicle estimation render in the same selection flow. Frame the complete selected configuration from nose to engine bells, with a neutral presentation angle and controls to orbit/zoom where practical. Do not crop tall vehicles or stacks.
- Generate preview framing from the selected profile and imported model bounds, including full height, maximum width, appendages, landing legs, flaps/fins and other geometry that materially changes the silhouette. Recompute immediately when the selection changes; use a safe fallback framing when an imported model is unavailable.
- Show the vehicle name, role/configuration, key dimensions and evidence status (confirmed/published, reconstructed, estimated, inferred or simulator-only). Never present an estimated V4 or custom Falcon-derived test article as confirmed hardware.
- Confirming the selection advances directly to the route planner with the chosen vehicle identity/configuration carried forward. The route planner then configures launch/recovery site, mission profile, destination/waypoints, heading/inclination, target altitude and applicable vehicle-specific constraints. Back navigation returns to the preview without losing the selection.
- For two-stage missions, preview the complete stack and clearly identify Ship and Super Heavy; allow inspection of each stage without changing the selected mission configuration.
- Persist the selected vehicle/configuration and preview-relevant settings in the active World. Do not spawn or start a flight until the route plan is confirmed.

**Acceptance gate:** every flight-start entry point follows Vehicle Select → Full Vehicle Preview → Route Planner → Flight Confirmation/Spawn; all supported profiles frame completely without clipping; switching variants refreshes render, dimensions and evidence labels; Back/Continue preserve selection; route planner receives the exact selected profile; no flight begins from an incomplete or stale selection.


### Payload and satellite planning / physical integration
- Extend the route-planning flow with a payload manifest stage. The player can select a mission-suitable satellite from a catalogue, select multiple satellites for a rideshare deployment, or choose a satellite already stored in the active World. Payload selection is optional for missions that do not carry payloads.
- Catalogue entries are data-driven and include identity, purpose/orbit requirements, dimensions, mass, centre of mass, bounding volume, deployment envelope, power/propulsion state where simulated, mounting interface, separation interface, evidence status and compatible vehicle/payload-bay configurations. Unknown values remain null; estimates are labelled.
- Satellites are physical 3D scene objects with measured render bounds and collision geometry. Provide a procedural placeholder only when a licensed model is unavailable, clearly label it as a placeholder, and keep dimensions/mass/interface data separate from visual fidelity.
- Add a payload integration library: payload stands/cradles, mounting rails, payload adapter plates, separation rings, dispensers, multi-payload carriers, deployment springs/pushers and fairing/door clearance envelopes where applicable. These are separate reusable 3D components with dimensions, mass, attachment points and compatibility rules.
- Validate the full assembled stack: satellite-to-adapter, adapter-to-carrier, carrier-to-vehicle, fastener/mounting-point alignment, payload bay envelope, centre of mass, mass limits, clearance through doors/fairings, access and deployment trajectory. Do not allow geometry overlap or incompatible interfaces to pass silently.
- Support configurable payload placement and orientation, including multiple satellites and rideshare arrangements. Show a 3D payload-bay/stack preview and an external full-vehicle preview; allow inspection and camera framing of the satellite assembly.
- Deployment planning records target orbit/inclination, deployment order, separation direction/velocity, keep-out zones and collision-safe release timing. The route planner must check that the chosen vehicle and payload can achieve the requested mission within the current simplified performance/fuel model; show warnings rather than inventing capability.
- Persist payload ownership, configuration, mounting hardware, deployment state and resulting orbital objects independently in the active World. Deployed satellites become persistent world objects and can be tracked/inspected later.

**Acceptance gate:** catalogue payloads can be selected and physically assembled; all mounting interfaces and envelopes are validated; unsupported combinations are blocked with actionable reasons; multi-satellite manifests preserve identity/order; payload mass and centre-of-mass effects reach the vehicle model; deployment creates persistent independent orbital objects; and the plan survives save/reload and route-planner back navigation.


---

## Immediate build-and-install runway (small, verifiable tasks)

**Snapshot:** 6 December 2026  
**Branch:** `phase/01-scale-and-asset-foundation`  
**Audited HEAD:** `18be54804886cf4f48d657a898f22c29828c0006`

This section is the short operational queue. Work from the top down; keep each task small enough to review and commit independently. The full design remains in `GAME_PLAN.md`; this queue is the practical route from the current prototype to a dependable Android test build.

### Current state — do not overstate it

- [x] Godot 4.4.1 project exists under `godot/`.
- [x] Headless Godot validation passed on the development branch at commit `ed135279` (run 251, 6 December 2026): project import, flight-model tests, scene smoke test, autopilot tests and four-World store tests.
- [x] Simulation-data validation passed on the development branch at `3f23dd77` (run 21, 6 December 2026).
- [x] A standalone Godot ARM64 Android debug APK was exported, signature/package-verified and published as a workflow artifact on the preceding feature branch (run 220, commit `eff351fa`, 5 December 2026).
- [x] Current development branch is 287 commits ahead of `main`, with no commits behind it. The latest changes since the most recent Godot test run are documentation/catalogue changes, not Godot runtime changes.
- [ ] Re-run the full Godot validation and Android APK export against the exact current branch HEAD.
- [ ] Install and launch the APK on the physical Samsung Galaxy A15 5G. No physical-device result is currently claimed.
- [ ] Verify touch controls, landscape/safe areas, camera gestures, pause/resume, debug-log export, thermal behaviour and sustained frame rate on the phone.
- [ ] Replace the coordinate-envelope catch with a true physics-contact/load-based recovery system. Current code checks calculated pin/pad coordinates and then snaps the Ship to a fixed pose, zeros velocity and freezes it. This is not yet a genuine physics catch.
- [ ] Decide and document how the standalone Godot flight test is to be integrated with or replace the separate Kotlin V1 title-screen app. They are currently separate Android applications.

### Queue A — get the current Godot build onto the phone

Each checkbox is a separate small task/commit where practical.

1. [x] **A1 — Make Android build CI follow the development branch.** The Godot Android APK workflow now runs on `main` and `phase/**` pushes, with pull-request coverage for both.
2. [x] **A2 — Put the same headless test gates in the APK workflow.** Project import, flight-model, scene smoke, autopilot and World-store tests now run before export.
3. [x] **A3 — Export and verify the development-branch APK.** Run [47598524550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47598524550) completed successfully for build commit `f099b2b`; all four Godot test suites, ARM64 APK export and signature/package verification passed. Artifact size: 37,891,387 bytes; GitHub artifact SHA-256: `0793d9f3f62e683a717a4fa1947662aff2d372aa6627224e12d9661e67536799`.
4. [x] **A4 — Make the artifact easy to find.** Published as `starship-flight-test-android-arm64-beta`; the artifact is available until 20 December 2026. Keep it as an Actions artifact until stable signing/release management is in place.
5. [ ] **A5 — Install on the Galaxy A15.** Download the artifact ZIP using the phone browser, extract the APK, open it from Downloads and approve Android's install-from-this-source prompt if Android asks. Launch it and record the result.
6. [ ] **A6 — Run the first phone smoke test.** Check cold launch, landscape layout, four World menu, start/stop flight, manual inputs, autopilot, camera orbit/zoom, pause/resume, exit/reopen and debug-log export. Record device model, Android version, build SHA and any issues.
7. [ ] **A7 — Capture performance evidence.** Record average/low frame rate, memory use, device temperature/throttling and any crashes during a repeatable flight session. Do not choose the final renderer/quality preset from desktop CI alone.

**APK identity warning:** the standalone Godot test APK currently uses package ID `com.selfbot.starshipflightsimulator.flighttest`, version `0.3.0-beta`, versionCode `3`, ARM64 only. The separate Kotlin V1 app uses `com.selfbot.starshipflightsimulator`. They are not interchangeable installers. The APK manager's default expected package is the Kotlin ID; pass the Godot package explicitly when using that tool. The Android workflow creates a fresh debug keystore on each run, so a later artifact may not update an earlier installation in place. Do not uninstall a build containing test saves unless those saves can safely be discarded or backed up.

### Queue B — make the current test flight honest and repeatable

1. [ ] **B1 — Add catch regression tests first.** Prove that no catch can occur without actual physics contact, valid alignment, acceptable relative linear/angular velocity and a permitted load envelope.
2. [ ] **B2 — Replace coordinate-envelope success.** Use contact monitoring/physics queries and measured contact points; remove position teleporting, artificial velocity zeroing and freeze-as-catch behaviour.
3. [ ] **B3 — Add catch failure outcomes.** Miss, one-pin contact, excessive speed, misalignment, arm obstruction and overload must reject/abort/divert safely.
4. [ ] **B4 — Validate the complete 6 km Ship-only test flight.** Repeat automated and manual runs; record landing reserve, touchdown/catch state and failure logs. Label this as a solo-Ship demonstration, not a two-stage mission.
5. [ ] **B5 — Fix the test guide/status wording.** Only describe a feature as contact-based or tested when the implementation and tests actually demonstrate it.

### Queue C — build the simulator systems in dependency order

1. [ ] **C1 — Runtime data loader and manifest coverage.** Register the newer historical Ship, vehicle-profile, expanded location and dual-capture catalogues in `data/manifest.json` and `tools/validate_game_data.py`, then load the validated JSON package in Godot, check schema/version and fail visibly on missing or incompatible content. The Android app does not currently load the repository's `data/` package; the satellite/payload catalogue described in the latest commits still needs a real data file.
2. [ ] **C2 — Vehicle registry and selector.** Connect catalogue/profile data to runtime vehicle instances without mutating catalogue definitions.
3. [ ] **C3 — Full vehicle preview and planner handoff.** Implement Vehicle Select → full preview → route planner → flight confirmation before spawning. This is documented but not implemented in the current flight HUD.
4. [ ] **C4 — Independent Super Heavy rigid body.** Add booster mass, engines, propellant, guidance, telemetry, failure state and persistence independently from Ship.
5. [ ] **C5 — Staging and two-stage mission harness.** Add deterministic separation and momentum/state-conservation tests before adding complex recovery.
6. [ ] **C6 — Physical recovery loop.** Implement Ship and booster recovery as separate missions with manual override, real contact, constraints, structural limits and abort/divert outcomes.
7. [ ] **C7 — Complete World object graph.** Extend the existing four-slot checksummed store from one Ship plus settings to facilities, multiple vehicle instances, barges, damage, servicing, missions, weather, payloads and orbital objects. Add migration, corruption and cross-World isolation tests for every new object type.
8. [ ] **C8 — Payload catalogue and integration.** Add the actual satellite/payload data files, physical 3D placeholder/model objects, adapters, mounting validation, mass/CoM effects, deployment and persistent orbital objects. The newest commits specify these requirements in documentation; a satellite catalogue/runtime is not yet present in the repository tree.
9. [ ] **C9 — Mission-control and facility systems.** Add operational sites, launch/recovery infrastructure, telemetry broadcast UI and service/turnaround loops after the underlying simulation objects exist.
10. [ ] **C10 — Release integration.** Resolve the Kotlin/Godot app relationship, stable package/signing identity, save backup policy, permissions and reproducible release pipeline.

### Definition of done for every small task

A task moves through the project statuses in order:

`PLANNED → IN DEVELOPMENT → IMPLEMENTED → AUTOMATED TESTED → DEVICE TESTED → RELEASED`

- **IMPLEMENTED:** code/data exists and the behaviour is wired into the actual runtime.
- **AUTOMATED TESTED:** relevant tests pass in CI on the commit containing the change.
- **DEVICE TESTED:** the behaviour is exercised on the physical Galaxy A15; record build SHA, Android version, steps and outcome.
- **RELEASED:** the tested build is versioned, signed with the intended stable identity, published with checksums/notes and has a documented rollback/update path.

Documentation, a catalogue entry, a passing JSON validator, a desktop test or an exported APK alone must never advance a feature beyond the evidence it actually supports.

### Current next task

**A5 — install the verified development-branch APK on the Galaxy A15.** Download the artifact from [workflow run 47598524550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47598524550), follow `docs/ANDROID_INSTALL_AND_DEVICE_TEST_CHECKLIST.md`, and record the first device smoke test. Do not start the full Super Heavy or payload implementation before the current build/install path is repeatable.


## Flight Test Farm and remote telemetry — new workstream

The Cloudflare receiver scaffold is committed on `feature/flight-test-farm-cloudflare`; it is **not deployed or connected to Godot/Actions yet**.

1. [x] **D0 — Cloudflare service scaffold.** Add Worker ingestion API, R2 object storage binding, D1 batch/run index schema, sample payload, local secret exclusions and account/deployment runbook.
2. [ ] **D1 — Cloudflare account provisioning.** Create the R2 bucket and D1 database, apply schema, configure Worker secret and deploy. Requires the account owner to sign in and approve setup.
3. [ ] **D2 — Ingestion smoke test.** Verify health endpoint, authenticated upload, duplicate retry behaviour, D1 index and R2 object retrieval.
4. [ ] **D3 — Deterministic Godot test harness.** Run the actual Godot scene headlessly with repeatable scenario IDs/seeds; export timestamped telemetry samples and per-flight summaries.
5. [ ] **D4 — 40–80 scenario flight matrix.** Add bounded parallelism, nominal/edge/fault/recovery/performance scenarios and clear timeout/failure classification.
6. [ ] **D5 — Durable dual output.** Always upload local GitHub Actions artifacts first; forward batches to Cloudflare only when secrets exist. Remote errors must never discard local test results.
7. [ ] **D6 — Playability scoring.** Evaluate mission completion, controllability, stability, landing/catch outcomes, recoverability, frame/physics performance and regression thresholds. Keep physics correctness separate from game-feel scores.
8. [ ] **D7 — Results dashboard.** Add run comparison, telemetry plots, scenario filters, failure clustering and build-to-build regression view. Protect non-health routes; do not publish a shared ingest credential to browsers.

**Telemetry sampling rule:** capture dense samples during important flight phases and lower-rate samples during long coast periods. Upload in bounded batches rather than one request per physics frame. R2 stores full sample files; D1 stores only searchable summaries and batch metadata.

**Google Drive note:** Drive is suitable as a secondary export/archive destination for completed CSV/JSON/Parquet reports, but not as the primary live telemetry ingestion/database layer. Google Drive is currently unavailable as a connected plugin in this ChatGPT workspace, so Cloudflare is the active setup path. A Drive export can be revisited later if the connector becomes available.

## Automated QA and bug discovery — Flight Test Farm extension

**Status:** API and D1 schema foundation implemented on `feature/flight-test-farm-cloudflare`; live deployment and runtime integration remain pending.

The 40–80 test agents are not interchangeable repeat loops. Each run is assigned a test role and a deterministic scenario/seed. The initial 40-agent allocation is:

- Agents 01–05: pad, ignition, launch and liftoff.
- Agents 06–10: booster ascent, engine events and stage separation.
- Agents 11–15: Ship ascent, orbital control and mission profile.
- Agents 16–20: re-entry, heating abstractions, flaps and aerodynamic control.
- Agents 21–25: booster return, approach geometry and tower catch.
- Agents 26–30: Ship return, approach geometry and tower catch.
- Agents 31–35: landing precision, servicing and turnaround.
- Agents 36–40: stress, fault injection, edge conditions and performance.

Agents must vary declared parameters (mass, fuel, wind, damage, timing and control mode) around a stable seed. A result must record its build SHA, scenario ID, seed, agent ID, expected outcome, actual outcome and relevant telemetry/evidence references. Agent count is a target configuration, not a claim that 40 workers are running.

### Bug discovery and confirmation loop

1. Detect an anomaly using explicit scenario assertions and telemetry thresholds; do not label every unusual but valid flight as a bug.
2. Submit a structured report with severity, subsystem, scenario, expected/actual behaviour, build SHA, seed, run and evidence references.
3. Group exact matching reports by deterministic fingerprint and count independent occurrences.
4. Assign other agents to reproduce the same seed, then vary one parameter at a time to find the failure boundary.
5. Human triage confirms, rejects or marks the report as duplicate; severity and status remain visible in the index.
6. Create a proposed fix on a separate branch, run the baseline and regression matrix, and require human review before merge.

The Cloudflare schema now includes `test_agents`, `bug_reports`, `bug_occurrences`, `improvement_runs` and `regression_results`. The Worker exposes authenticated `POST /v1/bugs` and `GET /v1/bugs`. Telemetry batches carry a SHA-256 payload digest: identical retries are duplicates; a changed payload reusing a run/sequence is rejected with HTTP 409. If an R2 object exists but D1 indexing was interrupted, an identical retry repairs the missing index rows.

### Guardrails and acceptance gates

- Test agents may report and reproduce defects; they must never silently edit the game, merge a patch or approve their own fix.
- Preserve local GitHub Actions artifacts before optional Cloudflare forwarding.
- Do not expose the ingest token in a browser dashboard. A separate read-only dashboard credential is required before public/shared dashboard access.
- Keep raw time-series and evidence in private R2; keep searchable summaries and indexes in D1.
- Deduplicate exact reports only. Similar-but-not-identical reports remain separate until human or later semantic triage.
- Do not claim agent activity, bug counts, playability scores or improvements until real Godot scenarios have run and results have been ingested.

**QA workstream acceptance:** schema applies to the provisioned D1 database; Worker contract checks pass; authenticated telemetry and bug smoke tests pass; duplicate/conflict behaviour is verified; local artifacts survive remote failure; the deterministic Godot harness runs at least one real scenario before expanding to 40–80; regression results are tied to exact baseline/candidate build SHAs.


## Phase 4A — Boca Chica primary site redesign and authored environment

**Design specification:** [Boca Chica Visual Direction and Site Layout](BOCA_CHICA_VISUAL_DIRECTION_AND_SITE_LAYOUT.md).

Boca Chica is the main/default launch and recovery site. Treat it as a redesigned, game-authored interpretation informed by public references; do not imply the proposed layout is the real facility's exact arrangement.

Implementation order is deliberately groundwork-first:
1. Establish site datum, scale, north/orientation, elevation baseline and playable boundary.
2. Extend the terrain/coastline and ground footprint around the existing playable area.
3. Lay out graded hardstand, roads, turning radii, drainage, berms, pad aprons and marked keep-out zones.
4. Establish surveyed foundations, pad centres and vehicle/tower alignment.
5. Add coherent utility corridors, propellant compounds, production/storage buildings and support facilities.
6. Place the primary full-size Starship tower and a separately located secondary tower.
7. Add small props, surface wear, lighting, markings and vegetation only after the site plan is accepted.

### Configurable tower roster

- Support one or more independently identified tower facilities in the site configuration and persistent World state.
- The primary archetype is a full-size Starship Mechazilla tower.
- Support a second full-size Starship tower where the site-clearance plan supports it.
- Support an alternative compact Falcon-derived Chopstick tower with a deliberately smaller structural design, narrower capture span, its own foundations and compatible vehicle profiles.
- Do not place two complete Mechazilla scenes at the same coordinates or treat duplicate towers as a valid dual-arm design. A future shared dual-bay tower must be engineered and represented as its own explicit archetype.
- The compact tower must reject incompatible Starship/Super Heavy profiles. Any Falcon-derived test article and its facility must be labelled simulator-designed unless supported by evidence.

### Authored-asset quality gate

Every placed asset requires a defined function, deliberate placement, scale/pivot, material rationale, provenance/licence, collision/LOD policy and performance budget. Avoid arbitrary prop scatter, repeated identical clusters, floating/intersecting objects, generic sci-fi decoration and pseudo-text. Intentional negative space and clear operational circulation are part of the visual design.

**Exit gate:** overhead and ground-level site-plan reviews pass; roads and vehicle routes connect; tower foundations and swept volumes clear; no duplicate/intersecting structures; each facility has a unique persistent ID; terrain, utilities and support zones read as one coherent coastal industrial campus; Android LOD and performance budgets are measured.

**Status:** design specified; no new terrain, tower or site scene is claimed as implemented.



### Tower siting and architectural finish (Phase 4A detail)

Tower placement is a constrained site-planning decision, not manual prop placement. Compare candidate positions using operational alignment, plume/keep-out envelopes, arm swept volumes, foundations/terrain, drainage, transport access, utility routing, emergency circulation, camera sightlines and overall visual composition. Safety and collision constraints are hard pass/fail gates; visual quality cannot compensate for a failed clearance. Record the selected location and why alternatives were rejected.

The full-size Starship towers should use an authored, render-inspired cladded industrial architecture: a readable load-bearing frame with selected broad panelled faces, enclosed service/lift cores, aligned panel bays, access doors, vents and maintenance openings. Keep chopsticks, carriage, catch interfaces and essential moving mechanisms exposed and readable. The compact Falcon-derived tower receives a lighter, smaller cladding treatment and distinct silhouette. Cladding is visual architecture only: it must not alter capture geometry or intersect operating systems.

Acceptance adds day/night and multiple-distance visual reviews, separate render/collision/operating-envelope validation, and mobile LOD/draw-call checks. Exact real-world structural clearances must be sourced or explicitly labelled gameplay assumptions.


### Falcon 9 site allocation correction

- Put the dedicated Falcon 9 launch and processing complex in Florida (Kennedy Space Center / Cape Canaveral), as a separate location with a verified pad/layout reference and its own support infrastructure.
- Do not build a Falcon 9 launch site or complete Falcon 9 tower at Boca Chica.
- Boca Chica may contain a standalone, compact Falcon 9 booster catch-arm installation only. Treat it as a simulator-designed experimental recovery feature, not a launch tower or existing operational SpaceX system.
- The Boca Chica catch-arm must have its own foundation, handling apron, vehicle-specific capture geometry, load limits and exclusion envelope, clear of Starship launch/catch operations.
- Keep Florida launch facilities, Boca Chica experimental recovery equipment and NASA's VAB/Artemis landmark as distinct site entities and clearly label their roles.



## New workstream — Mission Flight Planner, Recovery Profiles and Multi-Agent QA

### Delivered on feature branch (code and CI implementation; validation still in progress)

- Added a data-driven flight preset catalogue with stable IDs, descriptions, trajectory settings, coast duration and recovery method.
- Added playable Starship profiles for suborbital tower catch, suborbital water splashdown, orbital coast, orbital water return and orbital tower return.
- Reworked the flight-plan window into a mission profile selector with target altitude, launch site, orbital inclination and coast-duration controls.
- Added plan validation before application and included active profile/recovery data in persistent vehicle state and telemetry.
- Added unpowered broadside water-approach guidance and a simulated splashdown contact endpoint with a hard-impact failure state.
- Added automatic orbital coast completion and automatic re-entry for profiles with a selected recovery destination.
- Added planner/recovery contract tests and expanded the GitHub Actions flight farm to five separate full-scene Godot instances, each assigned a distinct flight plan.
- Test artifacts are retained in GitHub Actions; Cloudflare upload remains optional until credentials are configured.

### Explicit limitation — two-stage staging

The Super Heavy + Starship profile is shown as locked, not playable. The current prototype has a standalone Starship upper-stage vehicle only. Do not implement a cosmetic-only stage separation or claim a two-stage flight. The physical booster, stack assembly, stage coupling, separation dynamics, independent booster control and booster recovery need to be implemented in the vehicle/recovery workstream first.

### Next acceptance gates

1. Pass Godot import, existing regression suite, planner/recovery contract tests and Android APK build.
2. Inspect each flight-agent report and tune test duration/acceptance thresholds from actual observed phase progression; do not mark a profile complete from launch-only telemetry.
3. Validate suborbital catch and splashdown through their terminal states; validate orbital insertion/coast/re-entry separately with adequate simulation duration.
4. Add the physical Super Heavy entity and two-stage mission director; only then unlock stage separation and booster recovery QA.
5. Configure Cloudflare Worker URL/token secrets and verify live D1/R2 ingestion without losing GitHub artifacts.
6. Expand from five mission agents to the planned 40-agent matrix after the profiles and acceptance criteria are stable.
