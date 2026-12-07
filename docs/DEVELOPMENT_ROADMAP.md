# Development Roadmap and Acceptance Gates

**Status:** Active engineering plan  
**Target:** Android-first Godot 4 simulator, initially Galaxy A15 5G  
**Canonical scope:** `docs/GAME_PLAN.md` and the Phase 1 catalogues  
**Rule:** A feature is complete only when implemented, tested, documented, and its platform limitations are stated.

## Current implementation status — 7 December 2026

This status overlay supersedes older snapshot statements below where they conflict. It records the research-driven work on draft PR [#20](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/pull/20), branch `feature/research-driven-starship-profiles-and-landings`, stacked on `feature/physical-mechazilla-capture`. PR #20 remains draft and unmerged.

| Area | Current status | Boundary |
|---|---|---|
| V1/V2/V3 and SN8/SN9/SN10/SN11/SN15 profile selection | IMPLEMENTED; AUTOMATED_TESTED | Evidence labels retained; SN dimensions are estimates and early Raptor thrust is game-tuned |
| V1/V2 offshore splashdown | IMPLEMENTED; AUTOMATED_TESTED | Dedicated finite water collider aligned to each selected facility, animated visual-only wave shading, impact classes and simple buoyancy; not a real ship recovery/tow system |
| V3 tower catch / ocean return | IMPLEMENTED; AUTOMATED_TESTED in the current stacked work | Tower catch is inherited from the physical-catch base branch; ocean mode is a separate simplified flotation outcome |
| SN prototype landing-leg touchdown | IMPLEMENTED; AUTOMATED_TESTED | Reconstructed six-support geometry and ground-contact detection, not historical CAD |
| Optional SN8/SN9/SN10/SN11/SN15 failures | IMPLEMENTED; AUTOMATED_TESTED | Default OFF; challenge multipliers, trigger delays and qualitative SN11 fog are game-design settings |
| Research flight-history browser | IMPLEMENTED; AUTOMATED_TESTED | 20 ordered references; not a time-coded replay or a playable IFT mission suite |
| V2 forward-flap variant | IMPLEMENTED; AUTOMATED_TESTED | Reconstructed angular spacing from public imagery, not measured CAD |
| Ship/booster ring courses, welds and prototype weathering | IN DEVELOPMENT | Ship fallback: 21 courses/20 internal joints at 1.83 m; V1 barrel preserved while nose shortens. Booster fallback: 33 standard + four short aft courses, 3/4 grid-fin variants, 33 nozzle visuals and rougher V1/V2 wear. Procedural approximations, not CAD; Android profiling pending |
| Ambient-pressure thrust response | IMPLEMENTED; AUTOMATED_TESTED | Linear interpolation between headline endpoints; not a measured engine thrust curve |
| Planner recovery/trajectory defaults | IMPLEMENTED; AUTOMATED_TESTED | V1/V2 orbital-return and ocean defaults, SN high-altitude presets; user can change them |
| Ocean outcome and loss-state persistence | IMPLEMENTED; AUTOMATED_TESTED | World saves flotation outcome/damage and restores loss-at-sea as frozen |
| Super Heavy V3 booster foundation | IN DEVELOPMENT | 33-engine evidence-labelled profile, per-engine spool/health/gimbal, twin tanks, feed pressure, mass properties and initial boostback/entry/landing guidance; no validated full-stack trajectory yet |
| Hot-staging ring (V1/V2 and V3) | IN DEVELOPMENT | Separate vented/jettisonable V1/V2 ring and retained V3 integrated hot-stage, ignition interlock, lumped thermal/structural damage and persistence; plume CFD and flight calibration outstanding |
| Complete two-stage historical mission suite | IN DEVELOPMENT | Super Heavy/two-stage foundations exist; integrated booster guidance, coupled ascent, repeatable recovery and full-stack mission scenarios remain outstanding |
| Full hydrodynamics, wave/current, flooding and vessel recovery | PLANNED | Not implemented |
| Galaxy A15 physical validation | PLANNED | No device test is claimed |
| Android APK built from this exact research branch head | PLANNED | Previous APK artifacts are not evidence for this latest branch revision |

### Latest validation evidence

- Gameplay QA [47797022110](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47797022110) passed all gameplay scenarios, flight-model/autopilot regressions, research profiles/landings, planner compatibility, ocean impact/flotation, scene smoke, World persistence, two-stage, Super Heavy and runtime contract suites.
- Godot Prototype Validation [47797022041](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47797022041) passed import/parse, licensed model preparation, flight-model, main-scene/powered-vehicle smoke, automated ascent/landing/atmosphere and four-World persistence/isolation.
- The scene smoke test verifies the water material, finite collider dimensions and height, per-facility ocean-zone alignment, and splashdown target offset.
- Exterior visual regression tests now check the Ship's 20 circumferential joints and 1.83 m pitch, V1's 50.3 m envelope without barrel compression, and Super Heavy's 33+4 ring-course detail, 33 nozzles, grid-fin count/lattice and V1/V3 interstage dimensions. Latest visual QA runs [47800255968](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47800255968) and [47800255942](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47800255942) are queued; do not treat these checks as passed until they complete.
- CI is desktop/headless evidence only. No Galaxy A15 frame-rate, thermal, touch, or APK installation result is claimed.


### Phase 2 implementation overlay — 7 December 2026

Development branch: `feature/super-heavy-booster-hot-staging-ring`, stacked on the Phase 1 Starship flight-systems branch. The branch now contains V2/V3 booster profiles, per-engine transient and gimbal state, twin-tank/feed modelling, initial live boostback/entry/landing guidance, generation-specific hot-stage components, and a standalone two-contact booster catch prototype. Coupled full-stack trajectory validation, Mechazilla tower integration, latest automated QA and handset testing remain open. See [SUPER_HEAVY_PHASE_2_IMPLEMENTATION.md](SUPER_HEAVY_PHASE_2_IMPLEMENTATION.md). Phase 2 is not complete; do not begin later phases or merge this work until the documented acceptance gates are met.

## Canonical approved product scope

The full approved wishlist is recorded in [MASTER_FEATURE_REGISTER.md](MASTER_FEATURE_REGISTER.md). This includes the full application experience, four-World sandbox, vehicle and Super Heavy systems, physics/guidance, mission control, controls/cameras, Earth launch/recovery facilities, ground operations, environment, payloads, orbital operations, damage/maintenance, mission/scenario tools, research, telemetry, audio, visual effects, accessibility, Android optimisation, architecture, Flight Test Farm, modding and advanced engineering workflows. Lunar, Mars and deep-space features are approved long-term expansions only after the Earth simulator is complete. The register is a PLANNED backlog, not a status claim.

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


---

## Branch verification addendum — 7 December 2026

This addendum supersedes earlier statements in the historical 6 December runway snapshot where they conflict with the current feature-branch evidence. The earlier snapshot is retained as an audit trail rather than silently rewritten.

- Current working branch at audit start: `feature/cinematic-camera-gameplay-qa-demo`.
- Audited HEAD: `02f200807ab47ab13e0d4eb6682072f179188d20`.
- PR #7 remains open and draft; no merge has been performed.
- The latest exact-HEAD Gameplay QA workflow (run 47719330584) passed all ten gameplay scenarios and its facility/interlock, flight-model, autopilot and scene-smoke suites.
- The latest exact-HEAD Godot Android workflow (run 47719330600) passed all 18 steps and published the ARM64 test APK artifact. CI build/export is verified; physical-device installation and Galaxy A15 performance/touch/thermal testing remain outstanding.
- The current Godot project uses the Mobile renderer. Device benchmarking is still required before treating the renderer and quality settings as final.
- The current implementation still has known scope limits recorded in the Godot prototype status: the content catalogues are not runtime-loaded, the Kotlin shell and Godot test application are separate, the full World object graph is not persisted, and Super Heavy, true actuator/load-based catch mechanics and validated orbital/re-entry physics remain incomplete.
- Next release gate remains physical installation and repeatable device smoke/performance testing. Do not mark a feature DEVICE TESTED or RELEASED on the basis of desktop CI or an APK artifact alone.
