# Master Feature Register — Complete Product Scope

**Decision:** The project owner has approved the complete positive-feature wishlist from the 7 December 2026 planning session for inclusion in the development scope. This register is the canonical backlog for those ideas.
**Status:** Every item below begins as **PLANNED** unless the implementation audit explicitly proves otherwise. Inclusion is approval to design and develop the feature, not a claim that it exists.
**Priority rule:** Build a complete, dependable Earth-based simulator first. Moon/Mars and wider Solar System work remain approved long-term expansion, not a reason to bypass the Earth simulator gates.
**Product constraints:** Exactly four persistent independent Worlds; Android-first with the Galaxy A15 5G as the initial device; sandbox-first; no career progression; no fake physics; no forced online dependency; no subscription/energy gate; no SpaceX logo or false affiliation. Do not introduce excluded business-management/tycoon gameplay or a replay-system product loop.

## How to use this register

- Each numbered item is a development requirement or candidate feature, not a promise of immediate delivery.
- Split large items into small issues/commits with measurable acceptance criteria.
- Mark a feature IMPLEMENTED only when runtime behaviour is wired in; AUTOMATED TESTED only when relevant CI tests pass; DEVICE TESTED only after physical Android validation; RELEASED only after the release gate.
- Keep real-world facts, reconstructed values, estimates, engineering inferences and simulator-designed content visibly distinct.
- If two ideas conflict, preserve the product constraints above and prefer physical consistency, four-World integrity, mobile stability and a complete Earth loop.
- Features that require engineering models must be implemented at the fidelity the available evidence supports. Never fabricate confidential vehicle data or present a game approximation as validated flight software.

## A. Application identity, launch flow and navigation

1. A polished original title screen with the project name, version, build identity and clear entry into the simulator.
2. A concise first-run explanation of the four-World sandbox and the difference between simulation, experimental approximations and cinematic presentation.
3. A World selection screen showing four persistent slots, each with a saved thumbnail, name, location, simulation date, active vehicle and last state.
4. Create, rename, load, reset and delete controls for each World, with destructive-action confirmation and backup awareness.
5. A fast resume option that returns to the last active World without silently changing its simulation state.
6. A main navigation structure for Flight Deck, Mission Planner, Vehicle Hangar, Launch Complex, Recovery/Service, Orbital Operations, Flight Data Centre, Settings and Credits.
7. Context-aware navigation so a user can return from a sub-screen without losing the current vehicle, manifest, route or configuration.
8. Loading screens that show meaningful operation progress rather than arbitrary fake progress.
9. A global notification/event centre for warnings, saves, mission events, facility interlocks and system faults.
10. A consistent visual language across title screen, Android launcher, in-flight UI, facility screens and inspection tools.
11. Original visual identity only; no SpaceX logos, copied corporate branding or implied affiliation.
12. In-app project information, AI-use disclosure, credits, third-party asset notices and licence information.
13. A first-run control calibration/tutorial that can be skipped and revisited without becoming a progression gate.
14. A quick-access pause menu with resume, settings, World save status, diagnostics and exit-to-menu.
15. Clear offline operation; internet-dependent features must be optional and fail-soft.

## B. Four persistent Worlds and sandbox management

1. Exactly four independent persistent Worlds, never an expandable or cloud-only save-slot system.
2. Each World owns its own simulation clock, weather, facilities, vehicles, fuel, component condition, payloads, satellites, missions, orbital objects, settings and history.
3. World switching must unload or isolate mutable state so no vehicle, fuel, damage, weather or facility state leaks between slots.
4. World creation from a clean start, curated scenario seed or copied template without changing the source World.
5. Rename and custom thumbnail support.
6. World location/time/environment presets and editable starting conditions.
7. Persistent spawn locations for vehicles, facilities, mobile assets and orbital objects.
8. World-local inventory of propellant, replacement parts, payloads, adapters and service equipment where those systems are simulated.
9. Autosave at safe state boundaries plus explicit save, with configurable interval and clear save activity.
10. Atomic writes, checksums, rotating backup, interrupted-write recovery and corruption handling.
11. Save schema versions, forward migration and explicit unsupported-version messaging.
12. Export/import of a World package with integrity verification and no hidden network requirement.
13. World-level time controls, pause behaviour and deterministic random seeds for reproducible experiments.
14. World reset must affect only the selected slot and clearly explain what will be lost.
15. A World history/log of launches, recoveries, failures, maintenance, construction and orbital events; this is a persistent world record, not a replay mode.
16. Scenario templates for clean Starbase, Kennedy, recovery practice, orbital operations, engineering tests and custom sandbox starts.
17. Persistent objects remain in the World after leaving the flight scene or restarting the app.
18. A world-state inspector for debugging object ownership, persistence keys and cross-slot isolation.
19. Backup/restore tools that let the user preserve a World before major updates.
20. No career ladder, unlock tree, money grind or artificial progression system.

## C. Vehicle catalogue, configuration and hangar

1. A data-driven vehicle registry for Ship, Super Heavy, complete stacks, historical test articles, HLS and explicitly labelled simulator-only vehicles.
2. Distinguish Ship and booster variants by generation, configuration, role, hardware state and evidence confidence.
3. Support current/published, historical, reconstructed, estimated, inferred and fictional/game-designed variants with clear labels.
4. Vehicle selection before every flight, followed by a full-vehicle preview and then route planning.
5. Full-body preview from nose to engine bells, with orbit/zoom and framing that includes flaps, fins, legs, payload doors and appendages.
6. Full-stack preview with separate inspection of Ship and Super Heavy.
7. Display key dimensions, dry/loaded mass where known, propellant capacity, engine configuration, role and evidence status.
8. Variant-specific geometry, collision, mass properties, propulsion, control authority and recovery compatibility.
9. Spawn multiple independent vehicles in one World and retain their separate identities and state.
10. Hangar storage, vehicle selection, inspection and transfer to launch/recovery sites.
11. Vehicle naming, serial/ship designation and configurable visual markings that do not infringe trademarks.
12. Custom paint/material options using original designs and mobile-safe texture budgets.
13. Vehicle configuration editor for supported engine, flap, payload, landing and recovery arrangements.
14. Compatibility validation between vehicle, launch mount, tower, payload, route and recovery method.
15. Historical vehicle library with dates, major configuration changes, flight/test record and evidence citations.
16. Vehicle comparison view for dimensions, mass estimates, engine layout and operational differences.
17. Vehicle condition and maintenance state visible before dispatch.
18. Safe defaults when an imported model is missing; never let a visual placeholder imply an implemented physical configuration.
19. Camera bounds derived from actual model extents after every vehicle/variant change.
20. Vehicle registry and save migration tests covering every selectable configuration.

## D. Super Heavy and two-stage operations

1. A separate Super Heavy rigid body with independent mass, inertia, propellant, engines, guidance, controls and telemetry.
2. Booster engine roster/configuration, ignition sequence, shutdown, startup transients and engine-out handling.
3. Booster tank state, propellant depletion, pressurisation abstractions and mass/centre-of-mass changes.
4. Grid-fin deployment, authority, limits and aerodynamic effects.
5. Booster RCS and attitude control where supported by evidence or clearly labelled approximation.
6. Full-stack attachment, launch clamps, hold-down/release and ground umbilical interactions.
7. Two-stage ignition and ascent with per-engine telemetry.
8. Hot-staging/separation sequence with interstage geometry, separation impulse and collision clearance.
9. Conservation checks for momentum and energy across staging under the chosen model.
10. Independent Ship and booster autopilots and independent manual control.
11. Seamless player focus switching between stages without resetting either body.
12. Booster boostback, entry, grid-fin guidance, landing burn and tower/barge recovery profiles.
13. Ship ascent, orbital insertion or suborbital trajectory, payload deployment, return and recovery.
14. Independent stage failures, engine-out cases, missed recovery and abort logic.
15. Separate vehicle saves, diagnostics and persistent damage.
16. Full two-stage flight plans with independent predicted trajectories and fuel reserves.
17. Booster catch only through physical contact, constraints and load transfer.
18. Barge/offshore recovery profiles only where the selected scenario and model support them.
19. Test campaigns covering different booster/Ship masses, engine rosters, winds and separation conditions.
20. No scripted stage completion that hides an unmodelled physical transition.

## E. Flight physics, propulsion and vehicle systems

1. A modular simulation architecture separating rigid-body state, mass properties, propulsion, atmosphere, aerodynamics, guidance, thermal state, damage and telemetry.
2. SI units and documented reference frames.
3. Variable mass and centre-of-mass movement as propellant is consumed.
4. Inertia tensor updates or a documented approximation with sensitivity tests.
5. Tank distribution and propellant slosh abstraction with bounded, testable behaviour.
6. Engine startup/shutdown sequences, throttle response, thrust curves and transient limits.
7. Per-engine thrust, specific impulse, mixture/propellant consumption and gimbal limits with evidence labels.
8. Engine-out, partial thrust, delayed ignition, failed restart and shutdown scenarios.
9. Raptor sea-level and vacuum engine configuration differences.
10. Engine thermal state and operating constraints.
11. RCS thruster placement, torque and propellant use.
12. Atmospheric density by altitude, temperature, pressure and composition model.
13. Wind profiles, gusts, shear and crosswind effects.
14. Drag and lift coefficients that vary with configuration, angle of attack and Mach regime where evidence permits.
15. Dynamic pressure, heating rate and aerodynamic load telemetry.
16. Flap hinge geometry, deployment limits, structural loads and aerodynamic authority.
17. Hypersonic and transonic model transitions with explicit uncertainty and test coverage.
18. Convective heating and TPS temperature/damage model with calibrated or clearly estimated parameters.
19. Structural load monitoring for body, flaps, grid fins, engine mounts and recovery pins.
20. Landing fuel prediction that includes uncertainty, reserve and contingency rather than a fixed magic threshold.
21. Engine relight and restart constraints.
22. Pressurisation/feed-system abstractions, cavitation/feed failure scenarios and engine availability where appropriate.
23. Vehicle flexibility/structural response only after a stable rigid-body model; do not fake deformation.
24. Numerical stability, fixed-step physics, deterministic seeds and time-step sensitivity testing.
25. Model validation against public reference data and repeatable known cases.
26. Telemetry must expose the forces and assumptions driving flight outcomes.
27. Failure conditions arise from modelled conditions and configured probabilities, not arbitrary random destruction.
28. Physics quality must not be secretly reduced when the camera changes.
29. Separate simulation fidelity from rendering quality.
30. Every approximation must have an owner, rationale, range, confidence and upgrade path.

## F. Guidance, flight modes and mission execution

1. Manual, assisted and autopilot control modes.
2. Manual input overlay/override during autopilot without losing guidance state.
3. Explicit handoff from manual to autopilot and back, with state continuity.
4. Independent guidance for Ship and Super Heavy.
5. Launch countdown, hold, recycle, abort and launch commit.
6. Ascent guidance with attitude, throttle, engine selection and trajectory targets.
7. Gravity-turn guidance and configurable pitch program.
8. Max-Q management and throttle control.
9. Engine cutoff/MECO logic based on mission state and constraints.
10. Stage separation guidance and clearance monitoring.
11. Booster boostback and entry guidance.
12. Ship coast/orbital insertion and target orbit guidance.
13. Belly-flop orientation, descent guidance and flap control.
14. Flip manoeuvre and landing-burn initiation based on predicted state, not a fixed arbitrary altitude.
15. Landing target selection, divert and go-around where physically possible.
16. Tower approach corridor, keep-out zones and recovery aborts.
17. Splashdown and offshore landing guidance for supported scenarios.
18. Emergency modes for engine failure, guidance loss, sensor disagreement and unsafe approach.
19. Mission pause/time acceleration with safe event boundaries and clear indication of simulation-time changes.
20. Mission event timeline with MET, phase, state and event provenance.
21. In-flight trajectory replanning and manual waypoint/target adjustment.
22. Guidance quality indicators and control saturation warnings.
23. Flight plan validation before launch; unsupported vehicle/site/route combinations are blocked.
24. A safe return-to-menu path that saves or warns about unsaved state without pretending the vehicle stopped physically.

## G. Mission control, flight deck and telemetry interface

1. Original mission-control visual language, not copied broadcast graphics or proprietary marks.
2. Clear flight status, mission elapsed time, simulation time and current phase.
3. Ship and booster status panels with independent engine/propellant/attitude state.
4. Engine-by-engine status, throttle, thrust estimate, gimbal, ignition and fault state.
5. Fuel/oxidiser/propellant bars with units, reserve prediction and confidence.
6. Altitude, vertical speed, horizontal speed, total velocity and air-relative velocity.
7. Pitch, yaw, roll, angular rates and attitude reference.
8. Dynamic pressure, atmospheric density, temperature and heating indicators.
9. Structural loads, flap loads, pin/contact loads and tower load state.
10. Stage separation, engine events, payload events and recovery milestones.
11. Countdown clock, hold/abort reason and launch readiness checklist.
12. Map/trajectory display with ground track, landing target and keep-out areas.
13. Warning, caution and advisory priority hierarchy with actionable explanations.
14. Event log that can be filtered by vehicle, subsystem, time and severity.
15. Telemetry pages for propulsion, guidance, atmosphere, thermal, structural, orbital and ground systems.
16. Compact mode for small screens and expanded engineering mode.
17. User-configurable panel arrangement and telemetry units where practical.
18. Graphs for altitude, velocity, acceleration, propellant, dynamic pressure, temperature and loads.
19. Flight data cursor/inspection for selected timestamps in the current run.
20. Mission director panel showing current objective, blockers and recommended next operational action.
21. Facility telemetry: tank levels, pad status, tower actuators, weather and service state.
22. Data quality indicators distinguishing measured simulation state, estimated values and unavailable data.
23. Alerts remain readable and do not obscure essential flight controls.
24. No decorative controls: every button must change state or perform a real action.

## H. Cockpit, controls and touch ergonomics

1. Landscape-first flight layout with safe-area and varying aspect-ratio support.
2. Configurable touch zones for attitude, throttle, engine selection and staging.
3. One-finger/dual-stick alternatives for pitch, yaw and roll.
4. Throttle slider with numeric readout and fine-control mode.
5. Large, deliberate launch/abort/stage buttons with confirmation for destructive actions.
6. Separate Ship/booster focus and control handoff.
7. Manual override that is immediate, visible and reversible.
8. Adjustable control sensitivity, dead zones, inversion and response curves.
9. Optional simplified control layout without reducing simulation fidelity.
10. Optional virtual cockpit/flight-deck camera with instrument interaction only where controls are genuinely implemented.
11. Camera gestures must not leak into vehicle controls.
12. Haptic feedback for meaningful events, with settings and Android support checks.
13. Controller/gamepad support if it can be added without compromising touch-first use.
14. Accessibility for text size, contrast, colour-blind cues and reduced motion.
15. Input calibration and a test screen.
16. No requirement for external keyboard/mouse or desktop setup.
17. Pause, background/resume and incoming-call lifecycle handling.
18. Button hit targets and touch reach validated on the Galaxy A15.

## I. Camera and cinematography

1. Smooth world-relative 360-degree orbital camera with stable horizon behaviour.
2. Wide vertical orbit without awkward lockups.
3. One-finger orbit and two-finger pinch zoom.
4. Double-tap recenter and reliable return-to-vehicle framing.
5. Smooth camera damping with no lag that hides critical motion.
6. Dynamic framing based on complete vehicle dimensions, appendages and plume.
7. Prevent framing that is uncomfortably close or so far away that the vehicle is unreadable.
8. Cinematic follow, chase, ground tracking and launch-pad cameras.
9. Engine close-up, flap close-up, fuel-tank/vent inspection and heat-shield inspection cameras.
10. Tower/chopstick and landing-contact cameras.
11. Booster and Ship independent tracking cameras.
12. Orbital overview, target/payload tracking and approach cameras.
13. Camera bookmarks and user-defined saved views per World.
14. Smooth transitions that can be interrupted immediately by the player.
15. Manual camera control always takes priority over cinematic automation.
16. Camera shake driven by actual event/force intensity and adjustable or disableable.
17. Time-warp-aware camera interpolation and no camera teleporting.
18. Correct camera framing for all vehicle variants and full stacks.
19. Optional free camera for engineering inspection, bounded to avoid accidental loss of vehicle.
20. Camera performance budget, no expensive post-processing by default.

## J. Launch sites, towers and physical infrastructure

1. A complete layered Starbase environment rather than a single isolated pad.
2. Multiple launch pads and distinct launch/catch towers, with the long-term site layout supporting the planned 5–7 pad scale where performance allows.
3. Original and newer Starbase OLM/OLIT variants, with operational status and date labels.
4. A taller estimated V4 Tower 3 study, explicitly labelled estimated/simulator-designed until reliable evidence supports exact dimensions.
5. Separate catch-only towers and launch-only stands.
6. Tank farm, propellant storage, transfer lines and visible service infrastructure.
7. Production buildings, Mega Bay/Hangar, integration facilities and work areas.
8. Roads, access gates, perimeter, lighting, water, drainage and site landmarks.
9. Pad flame trench/deflector and water deluge where applicable to the selected configuration.
10. Launch mount, clamps, umbilicals, quick disconnect and service interfaces.
11. Tower carriage, chopsticks, service boom, access platforms and elevators.
12. Lightning protection, warning beacons, cameras and safety zones.
13. Kennedy/LC-39A with VAB and separate Starship-specific facilities.
14. Static SLS/Artemis context at Kennedy, clearly separate from Starship operations.
15. Historical/legacy test stands and launch sites, with accurate operational limitations.
16. Princess House/Scunthorpe as a clearly fictionalised landing-only demonstration site, not a real operational launch facility.
17. Facility selection based on vehicle and mission compatibility.
18. Facility damage/repair state and persistent configuration per World.
19. Construction/placement mode for sandbox infrastructure, with scale, clearance and performance checks.
20. Facility lighting and night operations.
21. Facility service vehicles and ground equipment as functional or explicitly visual-only objects.
22. Site weather sensors and local wind/visibility telemetry.
23. Geographically meaningful terrain, coastline and facility orientation.
24. Distinct launch, catch, landing-only and service facility capabilities.

## K. Ground operations, servicing and logistics

1. Pre-launch vehicle rollout from hangar/assembly to pad.
2. Transporter/erector or equivalent ground movement where supported.
3. Stack integration and stage mating.
4. Vehicle lift/placement and alignment checks.
5. Engine inspection and pre-start health checks.
6. Propellant loading, chilldown/conditioning and transfer sequence abstractions.
7. Ground umbilical connect/disconnect and release interlocks.
8. Countdown readiness, weather checks and hold reasons.
9. Pad clearances, keep-out zones and personnel/equipment safety abstractions.
10. Ground support equipment and service arms.
11. Fuel truck/tanker and storage logistics where operationally meaningful.
12. Refurbishment bay, inspection stands and component replacement.
13. Turnaround workflow after landing/catch.
14. Engine swap, flap replacement, tile repair and pin inspection.
15. Consumable inventory for spare parts and propellant where this supports simulation rather than management gameplay.
16. Maintenance records, inspection results and service timestamps.
17. Ground crew as functional service-state indicators, not a population simulation requirement.
18. Launch site readiness dashboard.
19. Weather/lighting restrictions and safe launch windows.
20. Mobile equipment and barges can be repositioned and persist in the World.
21. Ground operations should be skippable/accelerated where they are repetitive, without fabricating physical outcomes.
22. Clear distinction between operational procedures supported by public evidence and game-designed abstractions.

## L. Mechazilla, recovery and capture systems

1. Physically modelled carriage, chopsticks, arms, pads, pivots, actuators and service boom.
2. Independent actuator movement, speed, acceleration, limits and fault states.
3. Real collision geometry and swept-volume checks for the entire arm movement.
4. Contact-driven capture using the actual physics solver.
5. Two-pin/two-pad contact validation with correct geometry and relative motion.
6. Contact force, impulse, load distribution and structural margin telemetry.
7. Compliance/constraint modelling to avoid unstable rigid impacts.
8. Catch alignment and approach corridor with measurable tolerances.
9. Moving carriage/elevation behaviour where the selected tower design supports it.
10. Separate capture profiles for Ship and Super Heavy where applicable.
11. Dual capture bay concepts only where supported by the chosen site design and validated geometry.
12. Tower structural response/load budget and overload outcomes.
13. One-pin contact, arm strike, missed catch, bounce, overload and actuator-failure scenarios.
14. Abort, divert and safe alternative landing outcomes.
15. Catch release, lowering/transfer and vehicle removal operations.
16. Tower inspection and maintenance after high-load events.
17. Capture compatibility tied to vehicle pin geometry and tower configuration.
18. Repeated catch test matrix across mass, wind, velocity, attitude and timing.
19. No snapping, teleportation, velocity-zeroing or freeze-to-win.
20. Catch success only after physical contact and load/constraint criteria are satisfied.

## M. Environment, weather and day/night

1. Dynamic day/night cycle with sun position, moon, ambient light and long shadows.
2. Time/date/season and geographic latitude effects on sun path.
3. Cloud layers with altitude, movement and weather state.
4. Local weather presets and evolving conditions.
5. Wind speed/direction by altitude and gusts.
6. Rain, fog, mist, overcast and storm visibility effects.
7. Lightning and storm effects with safe performance limits.
8. Temperature, pressure, humidity and atmospheric density estimates.
9. Weather impacts on aerodynamic forces, visibility, launch constraints and recovery.
10. Localised weather around launch, landing and offshore recovery zones.
11. Ocean surface, waves, foam and weather-dependent sea state.
12. Cloud shadows and lighting changes.
13. Night lighting for pads, towers, vehicles and roads.
14. Weather forecast/planning screen with uncertainty.
15. Historical or scenario-specific weather presets for repeatable testing.
16. Deterministic weather seeds for QA.
17. Weather persistence within each World.
18. Visual quality scalable independently from the underlying weather simulation.
19. No fake weather warnings that do not connect to the active environment model.
20. Data source/provenance for any real-world weather replay or historical scenario.

## N. Terrain, world construction and exploration

1. Geographically coherent Starbase/Boca Chica terrain and coastline.
2. Kennedy/Cape Canaveral landscape with VAB and launch infrastructure context.
3. Ocean, beaches, marshes, roads, drainage and vegetation where relevant.
4. Terrain collision and vehicle contact surfaces consistent with visuals.
5. LOD, culling and chunk streaming for Android memory/performance.
6. Facility area detail with distant low-cost scenery.
7. Landing pads, concrete, gravel, sand and road surface interaction where supported.
8. Free-fly/inspection camera to explore the built environment.
9. Sandbox placement of compatible facilities and mobile assets.
10. Placement validation for terrain slope, clearance, scale and collision overlap.
11. Custom scenario start locations.
12. Day/night lighting and weather continuity across terrain.
13. Terrain streaming must not unload active vehicles or recovery infrastructure.
14. Ocean and terrain horizon management for high-altitude views.
15. Long-term editable world layout with safe undo/redo and save migration.
16. No dense NPC/crowd simulation requirement; prioritise meaningful facilities and vehicles.

## O. Payloads, satellites and cargo operations

1. Payload manifest integrated into the mission-planning flow.
2. Satellite catalogue with purpose, mass, dimensions, centre of mass, interface and orbit requirements.
3. Physical satellite objects with collision geometry and persistent identity.
4. Payload bay, doors, fairings or other vehicle-specific access envelopes.
5. Adapters, mounting rails, dispensers, separation rings and rideshare carriers.
6. Physical assembly and compatibility validation from satellite to adapter to vehicle.
7. Payload mass and centre-of-mass effects on the vehicle model.
8. Multiple satellites and configurable deployment order.
9. Deployment trajectory, separation velocity and collision-safe timing.
10. Persistent deployed satellites that remain in the active World.
11. Payload inspection camera and internal bay preview.
12. Payload storage and transfer between hangar, vehicle and World inventory.
13. Cargo variants and bulk cargo where vehicle geometry supports them.
14. Cargo mass distribution and securing/attachment checks.
15. Payload mission requirements and target orbit checks.
16. Power/thermal/propulsion state for satellites only as simulation depth is added.
17. Docking ports and berthing adapters for station modules.
18. Payload failure, deployment jam and collision scenarios.
19. Clear evidence status for real payload data versus illustrative placeholders.
20. No catalogue item is selectable as a functional payload until the runtime object and interfaces exist.

## P. Orbital mechanics and space operations

1. Consistent Earth-centred inertial and Earth-fixed reference frames with documented transformations.
2. Earth rotation and launch-site ground velocity.
3. Orbital elements and state-vector display.
4. Two-body propagation as the initial stable baseline.
5. Ascent insertion and circularisation.
6. Coast, orbit period, apoapsis/periapsis and inclination.
7. In-plane and plane-change manoeuvres with fuel estimates.
8. Deorbit planning and re-entry corridor.
9. Orbital camera with full 3D orientation and target tracking.
10. Persistent satellites and orbital objects.
11. Rendezvous with relative position/velocity displays.
12. Approach corridor, keep-out zone and collision avoidance.
13. Docking with contact geometry, port alignment and relative-motion constraints.
14. Station assembly and module attachment.
15. Orbital propellant depots and storage.
16. Refuelling transfer with mass accounting and interface validation.
17. Vehicle inspection and servicing in orbit.
18. Payload deployment and orbital insertion accuracy.
19. Orbital traffic monitoring for player-created objects.
20. Mission planning workstation for burns, transfer windows and target orbit.
21. Time acceleration with stable propagation and event detection.
22. Re-entry heating, attitude control, communications and landing targeting.
23. Recovery after orbital missions with complete vehicle/fuel state.
24. Orbital object persistence through save/reload and scene transitions.
25. No full n-body or high-fidelity celestial mechanics until the simpler model is validated.

## Q. Moon, Mars and deep-space expansion

1. Lunar environment and surface operations after Earth launch/recovery is complete.
2. HLS-specific vehicle and lander configuration with correct role distinction.
3. Lunar transfer, capture, descent, landing and ascent profiles.
4. Lunar surface base, landing pads and cargo placement.
5. Surface rover/equipment as later optional sandbox assets.
6. Mars environment and entry/descent/landing study after lunar systems.
7. Mars transfer, arrival and surface operations as long-term research-backed expansion.
8. Deep-space transfer planning and mission time management.
9. Solar-system map and celestial body selection.
10. Body-specific gravity, atmosphere, terrain and lighting.
11. Resource/propellant availability represented only where the physical scenario requires it, not as a progression economy.
12. Interplanetary navigation and communication delay abstractions.
13. Vehicle/environment compatibility checks for each destination.
14. Clear separation between real mission architecture, proposed concepts and game-designed content.
15. Do not begin this phase ahead of a reliable Earth-based simulator and persistent sandbox.

## R. Damage, failures, inspection and refurbishment

1. Component-level health for engines, tanks, flaps, grid fins, heat shield, structure, landing pins and service interfaces.
2. Damage caused by computed thermal, aerodynamic, impact and structural loads.
3. Damage thresholds tied to material/model assumptions and evidence confidence.
4. Tile-by-tile heat-shield inspection and thermal imagery.
5. Missing, cracked, damaged or detached tiles with visual and thermal consequences where supported.
6. Engine inspection, wear, relight count and maintenance state.
7. Propellant tank and plumbing fault states.
8. Flap/hinge and grid-fin actuator faults.
9. Landing pin, chopstick pad and tower contact damage.
10. Hard landing, excessive vibration and overload outcomes.
11. Engine-out, delayed ignition, sensor failure, guidance loss and control-surface failure scenarios.
12. Leak, pressure anomaly and thermal runaway scenarios only with defensible model logic.
13. Failure injection for controlled engineering tests.
14. Inspection mode with component selection and condition readout.
15. Maintenance workshop with replace/repair actions and before/after condition.
16. Refurbishment turnaround, service checklist and component replacement.
17. Persistent damage and maintenance history per World.
18. Spare-part/consumable use where needed for simulation; avoid turning this into a business-management loop.
19. Repair must not magically restore a component without a defined operation/time/state transition.
20. Failure reports with telemetry evidence and likely contributing factors, clearly labelled as simulator analysis.
21. Safe abort/divert procedures for recoverable failures.
22. Damage/repair regression tests and persistence validation.

## S. Mission planner, scenario editor and training

1. Dedicated vehicle selection and full-vehicle preview before every route plan.
2. Route planner for launch site, destination, heading, inclination, altitude and recovery site.
3. Mission profile library: vertical hop, suborbital, orbital, payload deployment, return, recovery and engineering tests.
4. Route waypoints, target corridors and landing zones.
5. Vehicle/site/payload compatibility and performance checks.
6. Predicted trajectory, propellant use, reserve and uncertainty envelope.
7. Configurable starting mass, fuel, engine state and weather for experiments.
8. Scenario editor for failures, environmental conditions and initial vehicle states.
9. Save/share scenario definitions as data without requiring network access.
10. Training exercises for manual ascent, staging, booster recovery, belly-flop, flip, landing and catch.
11. Guided tutorials with optional hints and no unlock progression.
12. Free-play spawn/configuration mode.
13. Repeatable test scenarios with fixed seeds and documented setup.
14. Mission briefing with objectives, constraints and completion evidence.
15. In-flight replanning and divert selection.
16. Multi-vehicle missions and independent stage objectives.
17. Historical mission/test profiles with clear date and evidence labels.
18. Mission editor validation and clear errors for unsupported combinations.
19. Scenario difficulty can vary physical conditions, not hidden physics or arbitrary player penalties.
20. No career campaign or mandatory progression.

## T. Historical flight library and research browser

1. Chronological public Starship/Super Heavy development and flight-test library.
2. Vehicle article/serial history and configuration timeline.
3. Flight profiles and publicly documented mission objectives.
4. Launch, staging, engine, recovery and anomaly event summaries.
5. Public telemetry archive with source, unit, timebase and extraction method.
6. Broadcast-derived data clearly distinguished from internal vehicle telemetry.
7. Verified, estimated, inferred and game-designed evidence labels.
8. Confidence ranges and provenance for every important numerical parameter.
9. Source snapshots/URLs, publication dates and licence notes.
10. Research comparison view for multiple flights/configurations.
11. Failure and anomaly investigation reports with known/unknown distinction.
12. Flight event timeline that can seed a simulator scenario where data quality permits.
13. Historical weather/site conditions where reliable sources exist.
14. Research change log so revised estimates are traceable.
15. No confidential data claims or fabricated telemetry.
16. In-app references and credits for research incorporated into gameplay.
17. Research mode must remain separate from live simulation truth where assumptions differ.
18. Automated validation for units, impossible values, missing sources and inconsistent timebases.

## U. Flight recorder, analytics and engineering investigation

1. High-resolution simulation telemetry recording with configurable sampling.
2. Event-driven records for engine events, staging, aborts, contacts, failures and mission phases.
3. Separate streams for Ship, booster, facility, payload and environment.
4. Input/control history with timestamps and mode/handoff state.
5. Flight summary with objectives, outcome, reserve, peak loads and notable events.
6. Graphing and comparison of multiple runs.
7. Telemetry export in documented CSV/JSON formats.
8. Build SHA, game version, physics version, scenario seed and configuration recorded with every test.
9. Engineering investigation mode to inspect forces, contacts, joints, collision geometry and thermal state.
10. Thermal inspection mode for heat-shield and hot-structure analysis.
11. Failure timeline and contributing-factor review.
12. Contact/constraint solver data for catch and docking validation.
13. Replayable deterministic test inputs may be used internally for QA/debugging, but do not create a player-facing replay system.
14. Flight Test Farm reporting and regression comparisons.
15. User-controlled export and privacy-conscious local storage.
16. No automatic upload of personal logs; optional telemetry sharing must be explicit.

## V. Communications, audio and sound design

1. Original mission-control callouts for countdown, engine events, staging, warnings, recovery and touchdown.
2. Optional voice/audio cues that can be disabled independently.
3. Vehicle engine audio that responds to throttle, engine count, distance and camera position.
4. RCS, venting, valves, pumps, hydraulic actuators and ground equipment sound.
5. Wind, rain, storm and ocean ambience.
6. Tower/catch contact and structural sounds tied to actual collision/loads.
7. UI alerts with distinct caution/warning/critical priorities.
8. Radio-style mission-control channel with optional text transcript.
9. Spatial audio for engines and facility activity.
10. Audio ducking during critical callouts and user-adjustable mix.
11. Accessibility captions/subtitles for important audio events.
12. Original or properly licensed audio assets with in-app credits.
13. Audio quality scaling and memory budgeting for Android.
14. No copied broadcast audio or unlicensed music.

## W. Visual effects and presentation

1. Engine ignition, plume evolution and shutdown tied to engine state.
2. Venting, condensation, frost and cryogenic servicing effects.
3. Heat-shield thermal glow and re-entry plasma proxy with honest approximation labels.
4. Atmospheric haze, cloud layers and horizon transitions.
5. Dynamic lighting, reflections and material response for stainless steel and heat-shield tiles.
6. Procedural heat-shield tile layout with visible tile boundaries and damage states.
7. Flap movement and actuator detail.
8. Booster grid-fin movement and plume effects.
9. Stage separation debris/particles only when physically justified by the model.
10. Landing dust, spray and surface interaction tied to landing conditions.
11. Water deluge and pad environmental effects.
12. Tower actuator and hydraulic movement.
13. Damage effects for tiles, flaps, engines and structures.
14. Night lighting, beacons and launch illumination.
15. Cinematic camera effects remain optional and never obscure flight-critical telemetry.
16. Scalable particles, shadows, reflections, post-processing and texture resolution.
17. No visual effect may claim an event occurred if the simulation state did not produce it.
18. Visual fidelity must not compromise stable mobile frame time.

## X. UI, accessibility and quality-of-life

1. Consistent typography, spacing, contrast and information hierarchy.
2. Readable telemetry at phone viewing distance.
3. Expandable engineering panels and compact flight mode.
4. Tooltips and concise explanations for specialist terminology.
5. Units and formatting preferences.
6. Colour-blind-safe warnings using symbols/text as well as colour.
7. Text scaling and reduced-motion settings.
8. Haptic/audio controls.
9. Adjustable camera/control sensitivity.
10. Confirmation and undo for destructive World/editor operations.
11. Search/filter/sort for vehicles, sites, payloads and scenarios.
12. Clear loading, saving, error and offline states.
13. Local diagnostics viewer and export.
14. First-run tutorial and accessible help pages.
15. Consistent back navigation and preserved in-progress configuration.
16. No inert menu entries or controls.

## Y. Android performance, device compatibility and release engineering

1. Galaxy A15 5G is the initial physical acceptance device.
2. Target stable 720p/60 FPS where sustainable, with stable lower-frame-rate fallback.
3. Benchmark Mobile/Vulkan and Compatibility/OpenGL ES on the actual handset.
4. Frame-time profiling, thermal soak and memory profiling during complete missions.
5. Dynamic resolution and scalable render quality.
6. LOD, occlusion/culling, instancing and draw-call budgets.
7. Texture compression, mipmaps and bounded texture memory.
8. Particle, shadow, reflection and post-processing budgets.
9. Physics-step and active-body budgets.
10. Scene streaming that preserves active vehicles, facilities and collision-critical objects.
11. Memory-pressure handling and safe cleanup of inactive scenes.
12. Battery and thermal performance monitoring during long sessions.
13. Lifecycle testing for pause, resume, background, incoming call and process death.
14. Touch usability and safe areas on the target screen.
15. Stable Android package ID, signing identity, versioning and upgrade path.
16. Save backup/migration before app updates.
17. APK ABI, signature, package and checksum verification.
18. Reproducible release metadata and release notes.
19. Crash/ANR diagnostics with user-controlled export.
20. Test on additional Android devices only after the A15 baseline is stable.
21. Never mark DEVICE TESTED from desktop CI or an APK export.
22. Keep the app usable offline and avoid subscriptions or forced online checks.

## Z. Simulation architecture, data integrity and engineering standards

1. One authoritative simulation state; UI, camera and effects read state rather than independently inventing outcomes.
2. Separate simulation clock from wall clock and rendering frame rate.
3. Deterministic fixed-step physics and explicit time-warp policy.
4. Reference-frame and coordinate-system contracts for ground, vehicle, orbital and celestial scenes.
5. Floating-origin/large-world precision strategy before large geographic or orbital scales require it.
6. Typed data schemas and runtime validation for every catalogue.
7. Content versioning and migration.
8. Data-driven configuration separated from runtime state.
9. Clear subsystem interfaces and dependency direction.
10. Event bus with ordered, timestamped events and deterministic handling.
11. Save contracts for all persistent object types.
12. Error handling, diagnostics and reproducible bug reports.
13. Unit, integration, scene, property-based and regression tests as appropriate.
14. Performance budgets and profiling checkpoints.
15. Physics validation against known analytical cases.
16. Research provenance and uncertainty propagation.
17. Asset pipeline with source hash, licence, scale, pivot, collider and optimisation checks.
18. No secrets, signing keys or personal data in repository.
19. Code review and small, isolated commits.
20. No feature promoted to complete based only on a document, mock-up, catalogue record or visual proxy.

## AA. Flight Test Farm, automated QA and regression

1. Deterministic headless simulation runner.
2. Godot telemetry exporter with stable schema and build identity.
3. Optional Cloudflare Worker ingestion with authenticated requests.
4. R2 raw telemetry batches and D1 indexed summaries.
5. Immutable batch sequencing, idempotent retries and conflict detection.
6. Bug fingerprints and occurrence/regression aggregation.
7. Automated test campaigns of 40–80 complete flights.
8. Varied seeds, vehicle configurations, mass, wind, weather and failure conditions.
9. Complete ascent, staging, recovery and post-flight validation, not isolated phase transitions.
10. Score mission completion, fuel reserve, stability, loads, contact quality, damage and repeatability.
11. Test both manual and autopilot paths.
12. Test Ship-only and full two-stage missions separately.
13. Test missed catch, one-pin contact, actuator failure, engine-out and abort/divert.
14. Test save/load, World isolation and process interruption.
15. Compare telemetry between builds for regressions.
16. Preserve raw logs and compact summaries.
17. QA dashboard/report with pass/fail distribution and unresolved defects.
18. Automated issue suggestions may be generated, but no unattended code changes or merges.
19. Keep Cloudflare optional and fail-soft; local CI artifacts remain usable without network.
20. Later 10-test focused device/acceptance suite after automated campaigns.
21. Galaxy A15 physical QA with recorded device/build/test evidence.
22. No false claim that 40–80 runs are complete until unique full-flight records exist.

## AB. Modding, custom content and extensibility

1. Data-driven vehicle, facility, payload and scenario definitions.
2. Documented schema and validation tools.
3. Import workflow for user-owned/licensed models and textures.
4. Asset scale/pivot/collider validation.
5. Custom scenario sharing as files, not mandatory cloud accounts.
6. Safe mod isolation and version compatibility.
7. Explicit licence and attribution metadata for imported content.
8. No automatic execution of untrusted scripts.
9. Clear distinction between official project content and user mods.
10. Optional future community content browser only if privacy, moderation, licensing and offline fallback are solved.

## AC. Advanced simulation and specialist tools

1. Digital twin mode comparing a chosen public reference flight with a simulated reconstruction.
2. Trajectory planning workstation with burn nodes, target orbit, constraints and uncertainty.
3. Thermal inspection workstation with tile/component temperature maps.
4. Maintenance workshop with inspection, repair and component replacement.
5. Orbital traffic control for persistent player-created spacecraft.
6. Infrastructure construction/placement mode with scale and clearance validation.
7. Engineering investigation mode with contact forces, loads, telemetry and failure timelines.
8. Live mission director that reads current simulation state and provides contextual operational prompts.
9. Sensor-fusion and navigation experiments with explicit model fidelity.
10. Communications/navigation outages and recovery where supported by scenario design.
11. Structural-load visualisation and safety margins.
12. Vehicle configuration comparison and engineering trade studies.
13. Automated scenario generation for edge-case testing.
14. Test report generation with source data and confidence labels.
15. Optional instructor/training overlays without mandatory career progression.

## AD. Long-term expansion and polish

1. More complete Earth launch and recovery network.
2. Additional launch complexes and historical facilities where data and asset rights permit.
3. Additional vehicle generations and clearly labelled concept variants.
4. Expanded offshore recovery and mobile support assets.
5. Orbital stations, depots and servicing infrastructure.
6. Lunar missions and surface facilities.
7. Mars missions and surface facilities.
8. Deep-space mission planning and solar-system navigation.
9. More advanced atmosphere, ocean and terrain models.
10. Additional Android device profiles and controller support.
11. Performance/visual quality presets based on measured device capability.
12. More historical scenarios and research-based mission reconstructions.
13. Better audio, cinematics and presentation after simulation correctness.
14. Modding and scenario exchange after stable data contracts.
15. Continued QA and regression campaigns for every major release.

## AE. Named cross-system concepts to design as integrated workflows

### Digital twin mode
- Select a documented public flight or event sequence.
- Load its source/evidence record and uncertainty labels.
- Configure a corresponding simulator vehicle, site, weather and mission.
- Compare event timing, trajectory, engine events, staging, recovery and telemetry.
- Display mismatch and confidence rather than silently tuning the model to force a match.

### Trajectory planning workstation
- Define departure state, target orbit/waypoints, burn nodes and mission constraints.
- Show predicted trajectory, fuel budget, reserve and uncertainty.
- Transfer a validated plan into the mission planner and flight computer.
- Update the plan during flight without resetting vehicle state.

### Thermal inspection mode
- Inspect individual heat-shield tiles and selected hot structures.
- Show temperature, peak exposure, estimated damage and evidence confidence.
- Compare pre-flight and post-flight condition.
- Link inspection findings to repair/replace actions and persistent maintenance history.

### Maintenance workshop
- Move a recovered vehicle into an inspection/service state.
- Inspect engines, flaps, TPS, tanks, pins and interfaces.
- Perform supported repairs/replacements with explicit time/state changes.
- Record parts used, component identity, work performed and return-to-service checks.

### Orbital traffic control
- Track persistent satellites, vehicles, stations and depots in the active World.
- Display orbit, relative motion, approach corridors and collision warnings.
- Plan rendezvous/docking and maintain object identity across save/reload.
- Avoid adding full n-body complexity before the two-body baseline is stable.

### Infrastructure construction mode
- Place compatible pads, towers, facilities and service equipment in a World.
- Validate scale, terrain, clearance, collision, vehicle compatibility and mobile performance.
- Preserve construction changes per World and support undo/redo.
- Mark fictional/custom facilities as simulator-designed.

### Engineering investigation mode
- Inspect rigid-body state, forces, impulses, contact manifolds, joints and structural loads.
- Review event/telemetry timeline and compare against acceptance limits.
- Identify likely contributors without presenting correlation as proven cause.
- Export an investigation report with build, scenario, seed and data provenance.

### Live mission director
- Read the authoritative simulation state and current mission plan.
- Present relevant countdown, readiness, hold, warning, recovery and maintenance information.
- Explain why a recommendation is being made and identify uncertainty.
- Never take control or alter vehicle state without explicit player input.

## Delivery sequence and dependencies

### Release train 0 — Product foundation and trustworthy current build
- Confirm current branch/commit and reconcile stale documentation.
- Install the current APK on the Galaxy A15; record baseline performance, thermal behaviour, memory, touch and lifecycle results.
- Stabilise four-World save integrity and diagnostics.
- Establish authoritative simulation state, fixed-step/time-warp rules and physics/data contracts.
- Create the complete feature-status register and acceptance test index.

### Release train 1 — Complete Earth Ship flight and real recovery
- Modularise and validate Ship propulsion, mass properties, atmosphere, aerodynamics, guidance and thermal model.
- Complete repeatable manual/autopilot suborbital flight with fuel accounting.
- Replace coordinate/snap catch with true contact, constraint and load-driven recovery.
- Add failure, abort, divert and post-flight inspection paths.
- Validate complete end-to-end flights on CI and Galaxy A15.

### Release train 2 — Super Heavy and two-stage mission loop
- Implement independent booster rigid body, engines, tanks, grid fins, guidance, damage and persistence.
- Implement full stack, launch, separation, boostback, Ship flight and independent recoveries.
- Validate both vehicles' manual/autopilot handoff and independent failure modes.
- Complete ground operations and turnaround for both stages.

### Release train 3 — Full Earth facilities and persistent sandbox
- Build the Starbase complex, Kennedy and other evidence-backed Earth sites.
- Complete vehicle catalogue runtime, full preview/route planner and facility compatibility.
- Expand all four Worlds to persist vehicles, facilities, mobile assets, inventory, damage, maintenance, weather and missions.
- Add payloads, satellites, deployment and persistent orbital objects.
- Add construction/placement and scenario editing.

### Release train 4 — Orbital operations and engineering depth
- Improve orbital reference frames, Earth rotation, propagation and re-entry.
- Add rendezvous, docking, stations, depots, refuelling and orbital traffic control.
- Add damage/inspection/repair/refurbishment, thermal inspection and engineering investigation.
- Add digital twin and trajectory workstation workflows.
- Complete Flight Test Farm campaigns and regression reporting.

### Release train 5 — Complete application experience and Android release
- Integrate Kotlin/Godot into one clear application entry point.
- Complete mission-control UI, touch ergonomics, cameras, audio, visual effects and accessibility.
- Optimise and validate sustained Galaxy A15 performance and lifecycle.
- Stabilise package/signing identity, backups, upgrades, diagnostics, credits and release process.
- Release only after all required automated and physical-device gates pass.

### Release train 6 — Beyond Earth
- Lunar/HLS systems and surface operations.
- Mars systems and surface operations.
- Deep-space transfer, solar-system navigation and later advanced celestial mechanics.
- These remain approved long-term expansions and must not displace unfinished Earth simulator requirements.

## Master acceptance principles

- A feature has a defined owner subsystem, data contract, dependencies, acceptance tests and lifecycle status.
- Physical events emerge from physical state and contacts; no cinematic shortcut can substitute for simulation.
- All persistent entities are World-owned and survive scene transitions and app restarts.
- All mission and vehicle choices are checked for physical/site/payload compatibility.
- UI, audio and visual effects reflect the authoritative simulation state.
- All numerical claims carry evidence provenance and uncertainty.
- Android performance is measured on physical devices; Galaxy A15 is the initial gate.
- Optional cloud services never prevent local play or local QA.
- The project remains a sandbox, not a career/tycoon economy or replay-centred product.
