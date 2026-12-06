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
