# Starship Flight Simulator — Master Game Plan

**Document type:** Living game design and technical specification  
**Project name:** Starship Flight Simulator  
**Target platform:** Android, initially Samsung Galaxy A15 5G  
**Engine direction:** Godot 4; renderer selection pending Galaxy A15 5G benchmarking (Mobile/Vulkan vs Compatibility/OpenGL ES)  
**Status:** Design specification; features below are planned unless explicitly marked as prototype work  
**Last consolidated:** 6 December 2026 (development-branch audit, small-step Android install runway, APK CI coverage and catch-status correction)

This is the canonical reference for the project's design. Update this file when decisions change. Keep the distinction between confirmed requirements, proposed features, research-backed behaviour and implemented/tested functionality.

## Current Godot prototype implementation snapshot

The active implementation baseline is tracked in `docs/DEVELOPMENT_ROADMAP.md`; the current planning and foundation work is on `phase/01-scale-and-asset-foundation`. The earlier flight-deck implementation is represented by draft PR #5 and must not be treated as the active development branch. The following are now implemented in the standalone Godot Android test scene and pass Godot 4.4.1 CI:

- A 52.1 m by 9 m Ship collision envelope, an ogive profile shaped around the forward flap hinge band, and a fixed eight-point launch mount supporting the aft skirt while leaving the vacuum bells clear of the ground.
- Four independently moving flaps: high swept forward panels with root geometry following the ogive, tiled windward/stainless leeward face treatment, tapered aft panels, longitudinal hinge rotation, four aft hinge stations, static aero strip and visible aft-hinge RCS outlet/manifold/plume proxies. A simplified low-dynamic-pressure RCS attitude-control handover is represented in the flight model.
- A procedural Mechazilla prototype with two chopstick-arm meshes and catch-pin/pad proxies. The current success routine checks coordinate envelopes, then repositions and freezes the Ship; it is not yet a true physics-contact or structural-load simulation.
- Orbital 360-degree drag orbit with pinch zoom, phase-aware Cinematic camera, Flap Cam, Engine Cam and Tower Cam.
- Pause menu with Resume Game, Exit to Menu, Settings and Open Debug Log Folder; an in-app flight-deck menu is available after exiting.
- Append-only app-private text logging across sessions, with app lifecycle, one-second telemetry, pilot/engine/settings controls, camera gestures, pause/menu actions and debug-export events. The pause-menu export writes a timestamped UTF-8 copy to Android Documents.

These are prototype implementations, not final aerospace-validated systems. The flap force coefficients, RCS control abstraction, tower structure, pin/pad contact tolerances and flight guidance remain game-scale approximations. Android MediaStore export and folder navigation still require a real Galaxy A15 test; CI cannot verify the phone's file manager, touch ergonomics, thermal performance, frame rate or a successful full 3D landing/catch.

External V3 mesh, Raptor and plume asset candidates and their licence/performance caveats are recorded in [STARSHIP_V3_VISUAL_AND_CAMERA_REFERENCE.md](STARSHIP_V3_VISUAL_AND_CAMERA_REFERENCE.md). The active implementation status and verified limitations are tracked in `docs/DEVELOPMENT_ROADMAP.md`; Phase 1 catalogue/documentation work does not itself import new model files or change the Godot runtime.

## 1. Project vision

Build a fully 3D, sandbox-first Starship flight simulator centred on flying, landing, catching, reusing and operating Starship and Super Heavy. The experience should combine the freedom of a spaceflight sandbox with the handling and systems depth of a flight simulator, while remaining usable on a mid-range Android phone.

The game is not a career, tycoon or management progression game. Players should be free to spawn vehicles, configure missions, fly, fail, recover, repair, refuel, restack and fly again. The Earth environment and later the wider Solar System should be explorable in 3D.

The defining gameplay loop is:

1. Configure a vehicle and mission.
2. Prepare and launch, or spawn into an existing flight.
3. Fly manually, use assistance, or hand phases to autopilot.
4. Complete the mission or deploy payloads.
5. Recover Starship and Super Heavy independently where applicable.
6. Catch, secure, inspect, service and restack vehicles.
7. Preserve the resulting state in the current World and fly again.

The game should be physically coherent and believable, but need not reproduce confidential SpaceX engineering data. Where exact data is unavailable, use documented evidence, defensible estimates or clearly labelled gameplay abstractions.

## 2. Platform and performance requirements

Initial target device: Samsung Galaxy A15 5G (SM-A156U1), with the following user-provided specifications:

- MediaTek Dimensity 6100+ (6 nm)
- CPU: 2 × Cortex-A76 at 2.2 GHz and 6 × Cortex-A55 at 2.0 GHz
- GPU: Mali-G57 MC2
- 4 GB LPDDR4X RAM
- 128 GB UFS 2.2 storage
- 1080 × 2340 display, 90 Hz
- Gyroscope, accelerometer and compass; no barometer

Performance target: aim for 1280 × 720 internal rendering at 60 FPS while retaining good visual quality. This is a target, not a verified result or guarantee. A stable 30 FPS fallback and dynamic resolution/scalable quality options should be available.

### Frame-time and memory budgets

- 60 FPS target: total frame budget 16.6 ms.
- 30 FPS fallback: total frame budget 33.3 ms.
- Treat these as end-to-end budgets, including simulation, rendering, UI, audio and engine overhead. Profile CPU and GPU separately; avoid allowing one subsystem to consume the entire budget.
- Keep the total application memory footprint comfortably below approximately 1.2–1.5 GB on the 4 GB target device. This is a conservative engineering target, not a guaranteed Android process-kill threshold. Leave substantial headroom for Android, drivers, background services and transient allocations.
- Add runtime quality tiers, dynamic resolution and controlled limits for particles, active entities, textures and cached assets. Record measured memory and frame-time results on the actual device.

### Android renderer selection and Compatibility fallback constraints

For the Galaxy A15 5G Mali-G57 MC2 GPU, benchmark Godot Mobile (Vulkan) and Compatibility (OpenGL ES) on the actual device. If Compatibility is selected:

- Avoid expensive multi-pass post-processing, real-time planar reflections and high-resolution dynamic shadows over large distances.
- Prefer baked lighting where practical, gradient or cubemap skyboxes, limited shadow distance and a small number of important dynamic lights.
- Use shader-based ocean waves with vertex displacement and/or scrolling normal maps rather than a costly FFT ocean simulation.
- Cap GPU particle counts and use simpler distant plume/steam effects.
- Use ETC2 or ASTC texture compression where supported and validated on the target device. Keep vehicle atlases generally at or below 1024×1024, with selective 2048×2048 atlases only where visual testing justifies the memory cost. Keep UI and small props generally at or below 512×512. These are starting limits, not universal requirements.
- Use mipmaps, texture atlases, LOD meshes and streamed/cached assets. Avoid loading every site's highest-detail assets at once.

### Large-world coordinates and precision

Do not simulate the entire Solar System in one high-precision local physics space. Use a floating-origin or camera-relative coordinate strategy for local scenes, shifting the active simulation origin when the player moves beyond a configured radius. Keep authoritative orbital state in double-precision or suitably scaled logical coordinates outside the local Godot physics scene, then convert nearby objects into local coordinates. Use coordinate zones/transitions between pad-scale, regional, planetary and orbital scenes. Rebase all relevant bodies consistently and test that origin shifts do not create visible jumps, collision errors or save-state discontinuities.

Use Godot 4 as the engine direction, but do not lock the renderer before target-device tests. Benchmark Mobile and Compatibility on the Galaxy A15 5G, then select the renderer that meets frame-time, stability, feature and thermal targets. Optimise for Mali-G57 and limited RAM. Use LODs, occlusion/frustum culling, bounded active entity counts, efficient particles, simplified distant terrain and ocean simulation, scalable shadows and lighting, texture budgets and selective simulation fidelity. Preserve core vehicle physics before spending resources on background detail.

Use a landscape 16:9 gameplay viewport, scaled or letterboxed safely on the phone's 19.5:9 screen. Keep HUD controls within safe areas and avoid obstructing the 3D view. Touch controls must be practical for one-thumb and two-thumb play. Optional gyro and external controller support can be added if practical.

## 3. Core simulation and flight model

Both Starship (upper stage) and Super Heavy (booster) must be independently flyable and simulated.

The flight model should include, at a coherent level:

- Gravity, atmospheric density, drag and lift.
- Aerodynamic control surfaces and changing aerodynamic authority.
- Thrust, throttle response, engine state and fuel consumption.
- Changing vehicle mass, centre of mass and inertia as propellant is consumed.
- Angular momentum, attitude response and control authority.
- Wind, turbulence and atmospheric conditions.
- Orbital velocity, insertion, coast, rendezvous and de-orbit.
- Atmospheric entry, heating and planet-specific conditions.
- Planet-specific gravity and atmospheric models where supported.

The model can use simplifications to fit mobile performance, but simplifications must be consistent and should be documented. Do not describe game-scaled or approximate physics as aerospace-validated.

### Simulation fidelity tiers and physics scheduling

Use selective simulation fidelity so distant objects do not consume the same CPU budget as the player's active vehicle:

- **Tier 1 — Active local bubble:** Full 6-DOF rigid-body physics, aerodynamic forces, individual engine/actuator states, local collisions and detailed environment interaction for the player vehicle and nearby infrastructure.
- **Tier 2 — Dual-flight vehicles:** When Starship and Super Heavy are separated and both remain mission-critical, maintain a high-rate flight model, independent autopilots, fuel use, failure state and telemetry for both until safely landed/secured. The player-controlled vehicle may use Tier 1 while the other uses a high-rate flight integration appropriate to its phase.
- **Tier 3 — Distant orbital objects and inactive assets:** Use simplified Keplerian/two-body propagation, patched-conic transitions where needed, or low-rate state updates for distant payloads, stations, inactive barges and remote facilities. Promote an object to a higher tier when it approaches the player or becomes mission-critical.

Use a default physics tick target of 60 Hz. Apply deterministic or bounded sub-stepping only during demanding events such as high-speed re-entry, engine transients, close rendezvous and catch alignment. Do not simply raise the global physics rate for every object. Measure CPU cost on Cortex-A55/A76 cores and ensure tier transitions preserve position, velocity, attitude and save continuity.

### World scale and baseline vehicle data

The final scale strategy remains an explicit architecture decision. The preferred direction is real-world dimensions and local flight distances where feasible, with coordinate zones/floating origin for planetary and orbital distances. If any orbital or planetary scale is compressed, document how time, velocity, gravity, atmospheric entry corridors and fuel budgets are transformed so the simulation remains internally consistent.

Create versioned reference configurations for the initial vehicles. The following are **provisional game-designed / estimated tuning anchors**, not authoritative SpaceX specifications. They must be checked against public sources and revised as the selected vehicle generation is defined:

| Parameter | Starship baseline v0.1 | Super Heavy baseline v0.1 |
|---|---:|---:|
| Diameter | 9 m | 9 m |
| Approximate length | 50 m | 70 m |
| Dry mass starting point | 100 t | 200 t |
| Propellant mass starting point | 1,200 t | 3,400 t |
| Engine configuration | 6 Raptor-class engines (3 sea-level + 3 vacuum) | 33 Raptor-class engines |
| Sea-level engine thrust anchor | 2.3 MN per sea-level engine | 2.3 MN per engine |
| Vacuum engine thrust anchor | 2.5 MN per vacuum engine | Not applicable to baseline booster |
| Specific impulse anchor | 330 s sea-level / 380 s vacuum | 330 s sea-level |

These values are only initial balancing placeholders. Engine counts, thrust, Isp, dry mass, propellant capacity and vehicle dimensions must be data-driven and configuration-specific. Store them in versioned vehicle configuration resources rather than scattering constants through scripts. Do not present these anchors as current real-world vehicle specifications.

### Re-entry heating and thermal damage

Implement a simplified, documented thermal model rather than claiming CFD-level accuracy. Estimate convective heating using a tunable relation driven primarily by atmospheric density and velocity (a velocity-cubed dependence may be used as a game approximation), with optional radiative contribution at high-energy conditions. Integrate heat exposure over time and distribute it across individual heat-shield zones according to local flow/exposure and vehicle attitude. Map tile loss, damage and accumulated thermal load to local temperature, insulation effectiveness and structural integrity. Keep thresholds and coefficients labelled as estimated/game-designed until supported by public data.

### Stage separation configuration

Support a configurable separation profile. Hot-staging should be available as a selectable, research-informed configuration with a hot-stage ring, plume interaction/impingement effects and ring jettison or recovery state where appropriate. Also allow a cold/pneumatic separation profile for historical, experimental or scenario purposes. Do not imply every vehicle version uses both methods. Vehicle configuration determines the selected method; the user can choose a scenario variant where sandbox rules permit it.

### Weather and sea-state variables

Parameterise environment rather than using a single generic wind value. Include surface wind speed and gusts, wind direction, upper-atmosphere wind shear, cloud ceiling/visibility, precipitation and temperature. For barges include significant wave height, wave period/direction, vessel heave, pitch, roll and dynamic-positioning error. These values influence drift, aerodynamic control authority, tower approach, chopstick tolerances and offshore recovery risk.

### Flight phases

Support playable flight phases including:

- Pre-launch preparation and propellant loading.
- Engine start, ignition, hold-down release and ascent.
- Max Q and ascent guidance.
- Stage separation.
- Super Heavy boostback, entry, landing burn and tower approach.
- Starship orbital insertion and mission operations.
- De-orbit and atmospheric re-entry.
- Belly-flop descent, landing flip and landing burn.
- Tower approach, alignment and catch.
- Offshore recovery and emergency landing.

Belly-flop, landing flip, landing burn and catch approaches must be interactive, not merely cinematic scripted sequences.

### Controls

Provide manual pitch, yaw, roll, throttle, engine start/shutdown, relevant flap controls, brakes and camera controls. Make touch controls customisable. Support optional gyro/controller input if feasible.

Offer assistance modes such as attitude stabilisation, heading/speed/altitude hold, orbital insertion and maintenance, boostback, atmospheric descent, belly-flop, landing flip, landing burn, tower approach and autonomous recovery.

Autopilot is an intelligent flight assistant, not just a canned animation. It must respond to current vehicle state, fuel, damage, weather, trajectory and available control authority. Manual override must always be available.

## 4. Dual-vehicle control and autonomy

Starship and Super Heavy continue to exist and simulate simultaneously after separation.

- Each vehicle has its own flight computer, telemetry, fuel state, damage state, trajectory and recovery plan.
- At separation, the vehicle not under direct player control transfers to its own independent autopilot.
- The player can switch between Starship and Super Heavy at practically any point without a loading screen.
- Switching control gives the player direct control of the selected vehicle and hands the previously controlled vehicle back to its autopilot.
- Autopilot reassesses the live state and replans when control is handed back; it must not resume a stale plan.
- Both vehicles continue to consume fuel and respond to gravity, atmosphere, weather, damage and other live conditions while the player controls the other.
- Camera selection and vehicle-control selection are separate systems.

### Autopilot state machine and handoff

Represent autopilot operation as explicit states, for example: MANUAL, HANDOFF_PENDING, STABILISE, NAVIGATE, BOOSTBACK, ENTRY, LANDING, APPROACH, CATCH and ABORT/DIVERT. Transitions must be driven by vehicle phase, mission plan and live state rather than UI selection alone.

When the player switches away from a vehicle, transfer control cleanly to its autopilot using the current measured state, current actuator commands and current trajectory. On handoff, briefly show a small status confirmation such as “BOOSTER: AUTOPILOT ENGAGED — BOOSTBACK”; this is a concise status indicator, not a chat feed or persistent commentary panel. Apply command ramping, deadbands and hysteresis so the autopilot does not fight residual manual inputs or oscillate immediately after takeover. A short stabilisation window (initial tuning target around 0.5 seconds) may be used where appropriate, but must not delay urgent safety actions. Switching back to manual control must immediately cancel autopilot actuator authority and preserve the current physical state.

Provide live dual-vehicle telemetry: altitude, velocity, vertical speed, acceleration, fuel, engine status, orientation, flight phase, autopilot state, destination and recovery progress.

## 5. Damage, failures and vehicle condition

Implement a component-level damage and failure simulation. Failure should not mean instant explosion or automatic mission failure. The player should be able to deliberately trigger failures, encounter random failures in configured modes, or fly with healthy systems.

Example gameplay requirement: during Starship's landing flip, the player can deliberately shut down one landing engine. The flight computer detects the engine-out, assesses remaining thrust and fuel, and attempts to compensate. The vehicle may need a longer hover or altered descent. A successful landing should remain possible if enough thrust, fuel and control authority remain.

### Component systems

Track individual condition for:

- Raptor engines: shutdown, ignition failure, reduced or unstable thrust, overheating and complete failure.
- Engine gimbals and steering actuators.
- Starship flaps: slow movement, jam, partial damage or complete failure.
- Super Heavy grid fins and their actuators.
- Heat-shield tiles and localised re-entry damage.
- Propellant tanks, plumbing, pressure and leaks.
- RCS thrusters and attitude-control systems.
- Landing/navigation sensors and inaccurate measurements.
- Hydraulic/actuator systems and response speed.
- Landing legs, if a vehicle configuration uses them.
- Structural areas and relevant attachment points.

Use condition states such as operational, degraded, failed/inoperative and critical. Model localised damage: a damaged flap should not automatically damage every other flap.

### Failure propagation and sensor degradation

Failures may cascade only where a credible physical or logical pathway exists. For example, a severe propellant leak combined with ignition/fire may damage adjacent plumbing or engines; missing heat-shield tiles during peak heating may increase local thermal loading and weaken nearby structure. A jammed flap or isolated gimbal actuator fault should normally remain local unless secondary loads or impacts provide a plausible propagation path. Record the initiating fault and causal chain so players can inspect what happened.

Damaged sensors should degrade information rather than simply switch the HUD off. Examples include noisy altitude/vertical-speed data, biased radar altitude near the tower, IMU drift, delayed readings or intermittent navigation fixes. Autopilot should identify disagreement between sensors, estimate uncertainty and fall back to backup sensors, inertial estimates or visual/relative-navigation cues. The player should be able to recognise degraded confidence from concise indicators.

### Vehicle write-off and recovery from soft-locks

Severe damage may make a vehicle uneconomical or physically impossible to repair in the field, but a World must not become permanently soft-locked. Decide whether the final game supports scrapping/replacing a totalled vehicle, deep repair at a facility, or both. At minimum, provide a sandbox recovery option to clear/replace a destroyed vehicle while preserving the rest of the World. This policy remains an open decision.

### Failure controls and recovery

Provide a Failure & Damage scenario editor. It should allow selection of vehicle, component, failure type, severity and timing. Timing can be immediate or tied to phases such as ascent, re-entry, landing flip or landing burn. Support multiple simultaneous failures.

Include scenarios such as engine-out landing, damaged-flap re-entry, emergency booster recovery and degraded-control tower approach.

Emergency autopilot should assess available thrust, propellant, trajectory, asymmetric thrust, control authority and landing options. It should decide whether to continue, divert, hold, abort or attempt an emergency landing. Manual override remains available.

Damage, wear, fuel state and vehicle condition persist in each World. Repairs and inspections should be required where appropriate. Include post-flight inspection and localised airframe history/condition, without artificial progression bonuses or vehicle personality stats.

## 6. Reusable recovery loop and Mechazilla

The full reusable two-stage loop is a core requirement. Both Super Heavy and Starship must be capable of autonomous return and Mechazilla catch, with manual override.

### Super Heavy recovery

Model stage separation, reorientation, boostback, atmospheric descent, grid-fin guidance, landing burn, tower approach, position and velocity correction, catch authorisation, chopstick capture, securing, servicing and readiness for reuse.

### Starship recovery

Model mission completion, de-orbit, re-entry, belly-flop, landing flip, landing burn, tower alignment, final approach, chopstick catch, securing, inspection and servicing.

### Physical Mechazilla operation

Mechazilla is an interactive physical system, not a simple animation:

- Two animated chopstick arms with opening/closing, raising/lowering and vehicle lifting.
- Player-adjustable arm position, opening and catch height.
- Tower tracking and vehicle alignment.
- Catch profile options such as soft catch, harder catch or wave-off.
- Live tower readiness, faults and operating limits.
- Approach and capture tolerances based on position, velocity and orientation.
- Missed approaches and failed catches are possible. Define a catch envelope using lateral offset, vertical speed, horizontal drift, pitch/roll error and angular rate. Initial tolerances should be configurable per tower/vehicle and tuned through testing rather than treated as universal real-world limits. The catch controller must evaluate relative motion at the capture point, not just vehicle position.

A wave-off should command a safe climb/translation away from the tower if control authority and propellant permit. It should then select a configured alternate pad, offshore recovery zone or controlled emergency landing/splashdown. If propellant is below a defined reserve or the vehicle cannot climb clear, the system should choose the least hazardous reachable outcome and clearly communicate the risk. Do not promise a successful divert when the vehicle lacks the energy or control authority to perform it.
- Post-catch settling and load transfer.
- Reposition vehicles for servicing, restacking and launch preparation.

The player can operate the system manually or delegate it to automation. Recovery operations should be physically readable from tower, ground and vehicle cameras.

### Reuse and restacking

After catch, vehicles should be inspected and serviced. The chopsticks lift Starship, position it above Super Heavy, align and stack it, secure the stack, move it to the launch mount, connect ground services and prepare for propellant loading. Operations can be manual or automated; routine minor maintenance may be abstracted.

Include alignment tolerances, post-catch settling and load transfer. Refuelling and relaunch should complete the reuse loop.

### Capture and ground-handling physics stability

Avoid keeping a many-hundred-tonne vehicle in a stack of unconstrained high-stiffness rigid-body contacts. During capture, use bounded rigid-body collision and contact response. Once the chopsticks have securely captured the vehicle, transition to a damped constraint/joint or controlled support model that preserves visible settling and load transfer without solver jitter. Once secured for ground handling or locked onto the OLM, use a stable constrained/kinematic attachment with collision checks for surrounding equipment. Transitions must conserve or deliberately settle motion rather than teleporting the vehicle.

### Player-selectable ground-operation modes

Offer three levels of interaction:
1. **Manual crane/chopstick control:** Player controls trolley/arm height, arm movement, opening/closing and alignment.
2. **Assisted alignment:** Visual guides and alignment markers with player fine adjustment and damped control.
3. **Automated ground-crew sequence:** Watchable real-time or time-compressed sequence, with pause and manual abort/override.

The selected mode should apply to catch, lifting and restacking where appropriate.

## 7. Launch infrastructure and locations

Every operational land facility should have a recognisable launch/recovery identity, including catch tower, Mechazilla, modern orbital launch mount (OLM), deluge, servicing, fuel storage, control facilities, vehicle spawn and recovery/restacking support.

### Starbase, Boca Chica, Texas

The primary reference facility. Use a modern Pad 2-style OLM and support structure, not the old raised platform known as the Milk Stool as the active mount. Include steel deck, hold-downs, water-cooled deck/structure, bidirectional flame diverter, exhaust/heat protection, deluge, methane/LOX connections and associated ground infrastructure. Model a realistic lattice tower, platforms, access, piping, lighting and service details. Avoid unsupported claims about exact Pad 2 engineering details; use research-backed or clearly approximate construction.

Older Pad 1 may appear as historical/optional scenery, not as the active modern mount.

### Global fictional land network

The planned simulator network has eight land-based recovery towers:

- Boca Chica, Texas: 2 towers.
- California: 2 towers.
- United Kingdom: 2 towers.
- Australia: 2 towers.

These are fictional simulator facilities, not claims about existing SpaceX sites. Each location should have its own weather, operating conditions, infrastructure condition, availability and service facilities. The player can spawn Starship, Super Heavy or a full stack at a facility, select recovery destinations and fly between locations.

### Kennedy Space Center / Cape Canaveral, Florida

Add a dedicated Florida location with distinct NASA and SpaceX areas:

- Iconic NASA Vehicle Assembly Building (VAB) as a major recognisable landmark.
- Low-poly Artemis/SLS stack visible as distant background scenery or a static activity prop; it is not initially a fully simulated playable vehicle.
- Separate SpaceX-oriented facility for Starship-related operations, with suitable launch/recovery infrastructure.
- Keep NASA VAB/Artemis scenery visually distinct from the fictional Starship facility.

The Starship facility is a fictional game addition and must not be presented as an existing operational Starship launch-and-catch complex at Kennedy.

### Offshore barges

Support two classes of offshore platform:

1. Dedicated catch barges with compact catch tower/Mechazilla-style chopsticks, dynamic positioning, stabilisation, sea-state monitoring, recovery and securing. They do not require launch equipment.
2. Full launch/recovery barges with tower, Mechazilla, modern OLM, flame diverter, deluge, propellant infrastructure, assembly, servicing, launch and recovery.

Fictional network: 9 catch barges plus 1 launch/recovery barge:
- Atlantic: 2 catch barges.
- Pacific: 3 catch barges.
- Indian Ocean: 2 catch barges.
- Southern Ocean: 1 catch barge.
- Gulf of Mexico: 1 launch/recovery barge.

Barges have names/IDs, positions, navigation, weather, waves/sea state, availability, recovery state, fuel and servicing supplies. Players can move and assign them. Offshore recovery is harder because of wind, waves and vessel motion.

The planned network therefore contains 8 land towers and 10 barges, for 18 recovery/launch locations.

## 8. Payloads, satellites and deployment

Payload operations should be a complete physical gameplay system. Payloads are actual objects loaded into Starship, not menu selections that magically appear in orbit. Payload mass, dimensions and centre of gravity affect vehicle performance. Payloads persist in each World after deployment.

### Starship payload hardware and configurations

- **PEZ-style dispenser:** For batches of compact flat-panel satellites. Include internal stacking, release mechanism, individual or batch deployment, configurable timing/spacing and separation direction/velocity.
- **Standard release rack:** For small individual satellites.
- **Large payload opening/flap:** A selectable Starship configuration for larger satellites, telescopes and bulky spacecraft. Include physically animated door, cargo clearance, mounting rails, supports and release systems. Door must not close through obstructing cargo.
- **Heavy-duty cargo rails:** For station modules and heavy equipment.
- **Robotic deployment arm:** For delicate or awkward payloads.
- **Orbital assembly fixtures:** For structures assembled in orbit.

Payload bay cameras should show the cargo and deployment process. Player can orient Starship, open the door, release payload, verify separation, track it and close the bay.

### Recognisable real-world payload catalogue

Use real spacecraft as reference-inspired payload options. Where recreating a specific spacecraft, distinguish a faithful educational recreation from a fictional payload inspired by it.

1. Starlink-style flat-panel communications satellite batches — PEZ dispenser.
2. GPS-style navigation satellites — small payload carrier and constellation deployment.
3. Landsat-style Earth observation satellites — imaging and mapping.
4. Hubble Space Telescope-inspired observatory — large cargo bay.
5. James Webb Space Telescope-inspired observatory — large cargo bay, folded mirror and multi-layer deployable sunshield.
6. Voyager-style deep-space probe — large bay, antenna, science booms and outer Solar System trajectory.
7. ISS-inspired station modules — large cargo bay and orbital assembly.
8. NASA Gateway-inspired lunar station modules — large cargo bay and lunar-orbit assembly.
9. Large communications satellites with deployable solar arrays and antennas.
10. Lunar landers, Mars orbiters, relay satellites and science probes.

### Original fictional payload catalogue

- **Atlas Modular Space Station:** Multiple habitation, laboratory, docking and power modules assembled in orbit.
- **Helios Solar Power Array:** Large deployable solar-energy platform assembled from multiple launches.
- **Orbital Fuel Depot:** Propellant storage, docking, thermal management and transfer systems.
- **DeepSight Observatory:** Large segmented-mirror telescope with deployable instrument booms.
- **Mars Communications Network:** Relay constellation around Mars for landers, rovers and crewed missions.
- **Solar Shield Platform:** Experimental large deployable shade structure; clearly fictional.
- **Expandable Orbital Habitat:** Compact launch configuration that expands into a larger pressurised habitat in orbit.

### Payload loading and processing

Add payload integration facilities at launch sites. The player can select a payload, process/configure it, install mounting hardware, load it into the vehicle and inspect the payload bay. Operations may be manual or automated. This should make launch facilities feel like real spaceflight complexes rather than spawn menus.

### Payload design editor

Allow custom payload construction and configuration:

- Body dimensions, shape, mass and centre of gravity.
- Solar panels and deployment mechanisms.
- Antennas and communications equipment.
- Propulsion, propellant and RCS.
- Batteries and power generation.
- Sensors and scientific instruments.
- Docking ports and deployment interfaces.

The editor should validate payload dimensions, mass limits, mount compatibility and deployment clearance for the selected Starship variant.

## 9. Starship vehicle variants and crew

Starship should support selectable vehicle configurations with different forward sections, internal layouts and mission hardware.

- **Starship PEZ:** High-volume small-satellite deployment.
- **Starship Heavy Cargo:** Large payload opening, increased cargo volume and heavy mounting/deployment equipment.
- **Starship Crew:** Pressurised cabin, seats/restraints, life support, crew stations, displays, windows, emergency systems and docking interfaces.
- **Starship Tanker:** Propellant transfer equipment, docking connections and tanker-specific plumbing.
- **Starship Depot:** Orbital propellant storage, transfer, thermal management and docking infrastructure.
- **Starship Lunar / HLS-inspired configuration:** Distinct lunar mission variant with landing systems, docking equipment and external access arrangements.

Crew systems should include cabin pressure, oxygen, temperature, CO2 monitoring, life support, internal lighting, crew displays, emergency lighting/procedures, docking hatch and optional airlock. Support crewed missions to orbit, rendezvous, station docking, crew transfer and Earth return. Crew capacity and internal arrangement should be configurable within the design.

**Open design decision:** Whether the crew cabin should initially be fully walkable/explorable or begin as a detailed seated cockpit/cabin. Do not silently treat this as decided.

Crew is an optional sandbox mission type, not a career or progression system.

## 10. Orbit and wider Solar System

Earth flight and recovery are the initial core. Expand later to a fully explorable 3D Solar System:

- Earth, Moon, Mars, Phobos, Jupiter, Europa, Saturn and Titan as planned destinations.
- 3D globes/terrain, oceans, atmosphere, clouds, day/night and weather where appropriate.
- Orbital mechanics, transfer windows, planet-specific gravity and atmospheres.
- Lunar/Martian landing and return.
- Orbital refuelling, docking, ship-to-ship transfer and fuel depots.
- Stations, satellite deployment, cargo and lunar/interplanetary infrastructure.

This is a later development phase after Earth flight, recovery, damage and reuse are working reliably.

## 11. Mission-control interface, cameras and audio

Create an original mission-control/broadcast interface inspired by the public Starship livestream presentation, without copying proprietary graphics.

Visual direction: dark, minimal technical HUD; white typography; subtle orange highlights; prominent countdown; concise telemetry; uncluttered 3D view.

Include:
- T-minus countdown and elapsed time.
- Altitude, velocity, acceleration, throttle and fuel.
- Engine indicators and individual engine state.
- Stage and flight-phase status.
- Autopilot state and trajectory.
- Recovery destination and recovery status.
- Tower, Mechazilla and OLM status.
- Customisable telemetry layout.
- Predictive burn calculator and optional ghost trajectory overlay.

### Flight Director audio philosophy

Do not make the game text-heavy or clicky. Flight Director should communicate through optional audio callouts, not chat-like text commentary, scrolling messages or unnecessary popups.

- Optional callouts for major events: ignition, Max Q, separation, boostback, landing burn, catch, warnings and mission milestones.
- Modes: all callouts, critical only, or off.
- Separate volume channels for Flight Director, vehicle alerts, engines and mission-control ambience.
- Context-aware callouts when switching between Starship and Super Heavy.
- No mandatory subtitles or popups.
- Retain concise instrument telemetry, indicators and essential status information.
- Warnings can use concise visual indicators, alarms and optional spoken alerts.
- No constant chatter.

### Camera system

Include free external, chase, cockpit, engine, belly, landing, tower, booster onboard, Starship onboard, ground tracking, orbital and cinematic views. Switch instantly. Add automatic broadcast camera direction and camera feeds for major flight/recovery events.

## 12. Four independent persistent Worlds

The game must have exactly four save slots, named **Worlds**. Each World is a separate persistent Earth/sandbox instance with independent state.

Each World stores:
- Facility locations, tower positions, condition and availability.
- Mechazilla arm positions and condition.
- OLM and launch infrastructure state.
- Vehicle positions, fuel, payload, configuration, damage and condition.
- Barge positions, conditions, availability and supplies.
- Catches, failures, servicing and recovery state.
- Restacking state.
- Deployed satellites, payloads, stations and orbital objects.
- Environment, weather, time and applicable settings.
- Player location and currently selected vehicle.

Loading one World must never alter another. Save continuously/automatically. Vehicles and objects remain where left. Damage, fuel, deployed payloads, barges and facilities persist. Simulation may pause when the player leaves a World rather than running continuously in the background.

World selection UI: exactly World 01–04, with name, save status, thumbnail and last-played information. No additional quick-save slots, replay system or career mode at this stage.

### Save architecture, integrity and object budgets

Use a structured, versioned save format (JSON for inspectable configuration/metadata and/or a compact binary representation for large state collections). Every World save must include a schema_version and migration path for future versions. Write saves atomically: write to a temporary file, flush/validate, then replace the previous save; retain a rotating backup or last-known-good copy to recover from interruption. A failed write must not destroy the last valid World.

Define configurable per-World limits for active debris, deployed payloads, persistent scorch/damage marks and background entities. When limits are reached, use deterministic cleanup/aggregation policies that do not silently delete important player-owned satellites, stations or vehicles. Provide a visible object/World capacity indicator if the limits become relevant.

Allow the player to reset an individual facility, clear selected debris/temporary effects, or spawn a fresh vehicle stack inside an existing World without resetting the whole World. Destructive reset actions require clear confirmation and must state what will be preserved. The four-World limit remains unchanged.

## 13. Sandbox activities and quality of life

Optional sandbox challenges can include hover control, precision landing, belly-flop, landing flip, booster catch, Starship catch, offshore catch, emergency landing and cross-country flight. Scoring may be optional, but there are no unlocks or progression rewards.

Additional useful features:
- Performance presets.
- Configurable telemetry.
- One-thumb/custom touch controls.
- **One-thumb casual/assisted preset:** virtual joystick plus simplified throttle and phase/action triggers.
- **Two-thumb precision preset:** left thumb for attitude/pitch-yaw; right thumb for throttle, roll and flap controls, configurable by the player.
- **Broadcast/autopilot director preset:** minimal flight-control overlay, camera switching and mission/Mechazilla commands.
- Sandbox quick actions: Reset to Pad, Retry Approach and Spawn at Altitude. These create a fresh test setup or reposition the current scenario; they are not a replay system, do not create extra save slots and must not overwrite the World unless the player confirms the resulting state. Keep them clearly separate from persistent World saving.
- Optional gyro/controller support.
- Relative navigation display.
- Autopilot hand-off briefing kept concise.
- Barge dynamic positioning.
- Propellant boil-off where justified and performance allows.
- Ground-effect and plume/surface interaction.
- Ice build-up and shedding where supported by evidence.
- Post-catch settling/load transfer.
- Chopstick compliance/force feedback, simplified appropriately for mobile.
- Site-specific environmental constraints.
- Day/night and time-of-day control, sun angle, lighting, cloud/horizon transitions and night-launch visibility.
- Persistent but performance-bounded pad/barge scorch marks, vehicle dents, local damage decals and deployed payloads/debris within each World.
- Distinct site identity: Boca Chica coastal wind/sea spray; California coastline/terrain; UK overcast and wind; Australian arid/coastal environments; Kennedy's VAB and Artemis/SLS scenery distinct from the fictional Starship area.
- Toggleable haptics/vibration for ignition, staging, control-surface buffeting and catch events where Android hardware supports it.
- Dynamic engine audio: pitch and rumble respond to throttle, altitude and camera distance.
- Visual landing-zone indicator and velocity-vector reticle.
- Large touch targets and one- or two-tap access to vehicle switching, autopilot, cameras and Mechazilla commands.
- Post-flight inspection and airframe condition history.

Avoid multiplayer, career/tycoon progression, replay system and complex background GSE logistics in the initial scope. Do not add unnecessary crew consequence systems before crewed vehicles are implemented.

## 14. Real-world engineering research programme

Maintain a research library to ground the simulator in public evidence. Sources should include:

- FAA mishap investigation records and corrective-action summaries.
- FAA launch licensing, environmental assessments, records of decision and infrastructure filings.
- NASA engineering, technical and investigation reports.
- NTSB reports where relevant.
- SpaceX public flight updates and technical material.
- Public launch/re-entry footage and available telemetry.
- Independent flight reconstructions, clearly identified as independent analysis.

Research topics include flight profiles, engine sequences, staging, trajectories, re-entry attitude, landing manoeuvres, failure modes, damage, wear, inspection, maintenance, refurbishment, launch-pad effects, plume interactions, recovery and corrective actions.

Every research-derived mechanic should have traceability: source, date, evidence type, confidence and implementation notes. Classify claims as:

- **Verified:** explicitly documented by an authoritative source.
- **Measured/estimated:** reconstructed from footage or published telemetry.
- **Inferred:** plausible engineering behaviour derived from evidence.
- **Game-designed:** deliberately simplified or invented for gameplay.

Do not invent confidential internal engineering data or claim access to private telemetry. Public FAA investigation findings may not include raw telemetry or the full underlying technical analysis; describe investigation roles and evidence accurately. Historical events can inspire optional scenarios, but distinguish documented events from fictional variations.

Update the research library as new flights, investigations and technical documents become public.

## 15. Development phases and priorities

The following is a suggested order, not a claim that these systems are implemented.

### Phase 0 — Project foundation
- Maintain Godot 4 project structure; select the Android renderer after target-device benchmarking.
- Establish device performance profiling and touch-control foundation.
- Create the four-World save architecture early.
- Establish vehicle/component data models and versioned save format.

### Phase 1 — Core Earth flight
- Build Starship and Super Heavy 3D models.
- Implement coherent atmospheric flight and basic orbital mechanics.
- Manual controls, HUD, cameras and basic autopilot.
- Implement flight phases, staging and dual-vehicle control.
- Profile and optimise on target Android hardware.

### Phase 2 — Recovery and reuse
- Implement boostback, descent, landing burns and tower approaches.
- Build interactive Mechazilla and catch physics.
- Implement both Starship and Super Heavy catches.
- Add inspection, servicing, restacking, refuelling and relaunch.

### Phase 3 — Damage and persistent sandbox
- Component-level condition, player-triggered and random failures.
- Emergency autopilot and manual recovery.
- Failure scenario editor.
- Persistent facilities, vehicles, damage, barges and weather across four Worlds.

### Phase 4 — Launch network and environments
- Starbase, California, UK and Australia fictional sites.
- Kennedy/Cape Canaveral with VAB and Artemis/SLS scenery plus separate fictional Starship facility.
- Offshore catch and launch/recovery barges.
- Weather, sea state, site conditions and facility availability.

### Phase 5 — Payloads and spacecraft configurations
- PEZ dispenser and standard satellite deployment.
- Large payload door and heavy cargo systems.
- Payload processing/loading.
- Initial real-world-inspired payload catalogue.
- Payload design editor and original fictional payloads.
- Crew, tanker, depot and lunar vehicle variants.

### Phase 6 — Wider Solar System
- Expand orbital operations, lunar/Martian missions and destinations.
- Orbital stations, depots, refuelling and interplanetary payloads.

Prioritise a reliable, playable Earth flight/recovery/reuse loop over breadth. Do not sacrifice core simulation quality or mobile performance to add distant scenery or excessive background systems.

### Definition of Done / phase exit gates

These are acceptance targets, not claims of current completion. A phase is complete only when its features exist in the project and the stated tests have been run.

- **Phase 0:** Android debug/release APK builds cleanly; app boots into a 3D test scene on the Galaxy A15 5G; frame-time and memory profiling is recorded; 4 Worlds can be independently created, saved, loaded and reset without cross-contamination. Aim for 60 FPS in the lightweight test scene, with a documented 30 FPS fallback target under representative load.
- **Phase 1:** Full stack can launch and separate; Starship and Super Heavy remain independently simulated; switching control works without a loading screen; each vehicle can be flown manually and under autopilot; basic ascent and orbit tests complete without state discontinuities.
- **Phase 2:** Both stages can perform their recovery profiles and complete a catch; catch tolerances, wave-off and failure cases are tested; secured vehicles can be serviced, restacked, refuelled and relaunched.
- **Phase 3:** Configured component failures, local damage, sensor degradation and plausible cascades work; emergency autopilot responds to failures; damage and service state survive save/load in all four Worlds.
- **Phase 4:** Each planned land site and barge can be visited/spawned at; weather and sea-state variables affect flight/recovery; Kennedy VAB/Artemis scenery and the separate fictional Starship area are present; site performance remains within the mobile budget.
- **Phase 5:** Payloads can be physically loaded, deployed and tracked; PEZ and large-door systems work; payload mass affects flight; deployed objects persist across World save/load; vehicle variants and crew systems pass their defined tests.
- **Phase 6:** Orbital transfers, selected planetary destinations, docking/refuelling and persistent orbital infrastructure work in the supported simulation scale; performance and save-size limits are validated.

Do not mark a phase done based only on a mock-up, design document or untested source code.

## 16. Existing prototype and implementation status

A basic Godot 4 prototype source archive was previously described as **starship_flight_simulator_source.zip**. That archive is not present in the current repository tree and has not been inspected in this audit. Treat the following as a historical description only; recover the archive from its original location and inspect it before reuse. It reportedly contained:
- project.godot
- scenes/main.tscn
- scripts/main.gd
- scripts/starship.gd
- scripts/hud.gd
- README.md

The prototype included a basic 3D Starship-shaped hull, placeholder celestial bodies, a RigidBody3D, throttle/fuel, pitch/yaw/roll, brake, game-scaled gravity/drag, touch and keyboard controls, a HUD and two camera modes.

This is only a rudimentary prototype. Its physics are game-scaled and not aerospace-validated. It was not verified as an Android APK and was not confirmed tested on the target phone. Do not claim otherwise. Future code changes should build on it where practical, with actual build and device-test status recorded separately.

## 17. Project rules and decision control

1. Sandbox-first; no career mode or tycoon progression.
2. Exactly four persistent Worlds.
3. No replay system for now.
4. Both Starship and Super Heavy must be independently flyable and recoverable.
5. Both stages must be capable of Mechazilla catch.
6. Manual control and immediate manual override remain available.
7. Autopilot must respond to live vehicle conditions.
8. Failures should create recoverable challenges where physically plausible, not automatic game-over states.
9. Flight Director is optional audio, not text-heavy commentary.
10. Kennedy's VAB/Artemis scenery is separate from the fictional Starship facility.
11. Real-world evidence and game-designed abstractions must be clearly distinguished.
12. Mobile performance is a core constraint, not an afterthought.
13. Treat feature ideas as proposals until accepted; mark unresolved decisions as open.
14. Never label a feature implemented until it exists in the project and has been tested to the stated level.

## 18. Open decisions / future specification work

- Whether crew interiors are fully walkable from the first crew release or initially detailed seated spaces.
- Exact initial payload mass/volume limits and deployment mechanics, to be researched and tuned.
- Which fictional land sites receive exact geographic placements and final visual identities.
- Which simulation systems run at full fidelity when distant from the player.
- Detailed satellite orbital lifetime, collision/traffic and debris rules.
- The final balance between physical restacking interaction and one-command automation (three interaction modes are now specified as the design direction).
- Final choice of full-real-scale versus compressed orbital/planetary distances, including time scaling and transfer-window treatment.
- Final numerical catch envelopes for each vehicle/tower/barge combination.
- Exact weather and sea-state ranges and how they map to control/catch penalties.
- Verified baseline dry mass, propellant mass, thrust, Isp and engine configuration for the chosen Starship/Super Heavy generation; provisional v0.1 game anchors are listed in Section 3.
- Whether hot-staging is the default for the initial vehicle configuration and which cold-separation variants are selectable.
- Thermal-model coefficients, tile-zone layout and structural damage thresholds.
- The final physics tick/sub-step policy after profiling on the target phone.
- Exact app memory budget by subsystem and per-World object/debris caps.
- Whether severe vehicle damage supports deep repair, scrapping/replacement, or both.
- Final catch wave-off destinations and low-propellant emergency policy for each facility.
- Which orbital objects receive persistent individual simulation versus aggregation/cleanup at per-World capacity limits.
- Exact haptics patterns and the availability/behaviour of Android vibration APIs on target devices.


## 19. Technical architecture and code organisation

Keep simulation, world persistence, UI, audio and rendering loosely coupled. Avoid putting all game logic in one scene or a single monolithic script. Prefer data-driven vehicle configurations and reusable components.

### Suggested Godot scene structure

A starting scene organisation could be:

- `scenes/app/Main.tscn` — application entry point, menus and active World container.
- `scenes/world/WorldRoot.tscn` — one loaded World, environment and world-local entity registry.
- `scenes/vehicles/Starship.tscn` and `SuperHeavy.tscn` — vehicle scenes assembled from reusable engine, actuator, sensor, tank, flap/grid-fin and damage components.
- `scenes/facilities/` — towers, OLMs, Mechazilla, payload integration buildings and barges.
- `scenes/payloads/` — satellites, probes, station modules and deployment fixtures.
- `scenes/ui/` — HUD, vehicle switcher, World selector, failure editor, payload loader and settings.
- `scripts/simulation/` — flight dynamics, aerodynamics, thermal model, orbital propagation, weather and collision/catch logic.
- `data/vehicles/`, `data/payloads/`, `data/sites/` — versioned resources/configurations, not hard-coded values.

This is a proposed structure and may be adapted to the existing prototype after inspecting its actual files.

### Autoload / manager responsibilities

Use a small number of focused autoloads or service nodes:

- **WorldStateManager:** Owns the four World slots, active World identity, state snapshots, schema versions, atomic save/load, backup and migration.
- **PhysicsTimeManager:** Coordinates simulation tick policy, sub-stepping, time scaling, pause state and simulation LOD promotion/demotion.
- **TelemetryBus:** Publishes typed vehicle/mission telemetry and events to HUD, autopilot diagnostics and optional logging without direct UI dependencies.
- **AudioDirector:** Handles Flight Director callouts, warning audio, engine/ambience channel levels and haptic cues. It must respect the user's callout mode and avoid constant chatter.
- **Vehicle/Flight services:** Own flight computers, vehicle switching, autopilot handoff and mission state. These may be World-local nodes rather than global singletons.

Avoid making every subsystem an autoload. World-specific entities and state should belong to the loaded World, not leak between Worlds.

### Decoupled signalling and data flow

- Simulation systems publish state/events through typed signals or a telemetry/event bus.
- UI reads state and issues commands through explicit interfaces; simulation scripts must not depend on specific HUD nodes.
- Audio listens to meaningful events and user settings; it does not generate its own mission logic.
- Vehicle configuration, payload definitions, damage tables and site parameters are data resources with version identifiers.
- Save/load serialises authoritative simulation state, not transient UI nodes or camera presentation state unless explicitly required.
- Use stable IDs for vehicles, payloads, facilities and orbital objects so references survive save/load and World migration.
- Add automated tests for save migrations, independent World isolation, autopilot handoffs, simulation tier transitions and catch-state transitions.

The architecture must remain compatible with Android memory/performance limits and allow simulation components to be tested independently.

---

**Canonical instruction:** This file is the master design reference. When new decisions are made, update the relevant section, preserve earlier constraints unless explicitly changed, and add a dated entry to the project change history or commit message. Keep implementation status separate from design intent.


---

# 20. Consolidated engineering plan — research integration (5 December 2026)

**Authority:** This section is the latest consolidated implementation direction. It integrates the flight-history, vehicle-generation, integrated-systems and V4/Mechazilla research documents. Where earlier phase wording conflicts with this section, follow this section. It does not claim any listed feature has been implemented.

## 20.1 Product definition

The product is a 3D, Android-first, sandbox Starship and Super Heavy flight simulator. The core experience is not a rocket launch animation: it is the continuous operation of reusable launch vehicles, their ground infrastructure and their persistent consequences.

The player must be able to:
- Spawn, configure, fly, inspect and operate Starship and Super Heavy.
- Control either stage manually while the other continues under its own independent flight computer.
- Hand control between manual, assisted and autonomous modes without discontinuity.
- Fly ascent, staging, orbital missions, entry, landing and recovery.
- Catch either stage at a compatible Mechazilla, divert it safely, or use an ocean/barge recovery option.
- Inspect, repair, service, refuel, restack and relaunch vehicles.
- Build and operate a persistent sandbox in one of exactly four isolated Worlds.
- Choose historical vehicle configurations or provisional sandbox configurations.
- Operate from distinct real and fictional facilities without conflating their regulatory or physical status.

There is no career mode, no tycoon progression and no replay system in the current scope. Sandbox tools, mission setup and optional historical scenarios are allowed; they are not a career progression layer.

## 20.2 Evidence and configuration policy

Every important technical parameter must carry provenance. Use these classes:
- **Verified/public:** directly stated in an official source or regulator document.
- **Observed:** visible in public footage or mission material.
- **Estimated:** extracted or calculated from public telemetry, imagery or secondary analysis.
- **Inferred:** engineering interpretation supported by evidence but not directly published.
- **Game-designed:** an explicit simulation abstraction or balancing choice.
- **Provisional future:** a planned or developing real-world configuration whose final specification is not established.

Never present an inferred catch envelope, estimated dry mass, provisional V4 parameter or game-designed failure threshold as confidential or confirmed SpaceX engineering data. Historical configurations must be immutable records; sandbox variants may be edited and saved as user configurations.

The October 2026 NASA HLS architecture update supersedes older HLS mission descriptions for current planning. Older NASA OIG reports remain valuable evidence of historical programme risks and earlier architecture, but their outdated mission sequence must be date-labelled. Likewise, FAA environmental review, Department of the Air Force approval and an FAA vehicle operator licence are different regulatory states. LC-39A and SLC-37 are separate facilities with separate review and licensing status.

## 20.3 Vehicle family and configuration strategy

Build a data-driven family rather than one generic rocket mesh.

**Prototype / early test roster**
- Starhopper: single-engine low-altitude hopper.
- SN5 and SN6: early single-engine hop vehicles.
- SN8, SN9, SN10 and SN11: high-altitude prototypes with distinct flight envelopes and failure histories.
- SN15: upgraded high-altitude prototype and successful soft-landing milestone.
- Mk1/Mk2 and non-flight test articles: optional static/display or ground-test content, not falsely represented as flown vehicles.

**Integrated orbital generations**
- V1 / Block 1.
- V2 / Block 2, including historically accurate mixed Ship/booster combinations.
- V3 / Block 3, with its own propulsion, grid-fin, hot-stage, tank, RCS, avionics and flap-actuation configuration.
- V4: separate future/provisional generation.

Ship, booster, engine, hot-stage, launch mount and tower generations must be independently selectable configuration tracks. This allows historically correct mixed stacks and prevents a generation change from becoming a paint-swap.

### V4 integration

Use the V4 study as the provisional design baseline:
- Ship length approximately 70 m.
- Nine Ship engines: three sea-level and six vacuum engines, as described in the public announcement.
- More than 60% additional Ship propellant capacity, as publicly described.
- FAA January 2026 LC-39A EIS planning envelope: up to 150 m overall, up to 35 booster engines, up to 4,100 metric tonnes of booster propellant, up to 2,650 metric tonnes of Ship propellant and approximately 103 MN maximum lift-off thrust.

The FAA EIS does not itself call the configuration V4. Store those values as government planning-envelope data, not final V4 specifications. Do not treat the older approximately 61 m Ship concept graphic as the current V4 target. Use source metadata at field level.

V4 must have independent geometry, collision, mass properties, inertia, centre-of-mass travel, tank layout, propulsion groups, aerodynamic coefficients, flap geometry, thermal zones and catch-interface coordinates. Do not scale the V3 mesh and assume the resulting physics are valid.

## 20.4 Starbase Tower 3 and the facility network

Add a third Starbase Mechazilla complex as a planned simulator facility:

**Starbase Tower 3 — V4 High-Clearance Complex**
- Dedicated V4-class launch, booster recovery and Ship recovery.
- Visibly taller than Towers 1 and 2.
- Provisional 160 m overall height for game art and level design only.
- Adjustable chopstick arm elevation and travel.
- Catch compatibility based on the vehicle's actual configured catch hardpoints, not total rocket height.
- V4-capable launch mount, propellant services, deluge, electrical/data systems, access platforms and safety perimeter.
- Independent tower health, inspection, fatigue, actuator, sensor, load and maintenance state.

The 160 m figure is a game-design assumption, not a real-world SpaceX tower announcement. A vehicle may extend above a tower; the critical engineering question is catch-interface height, approach corridor, arm travel, clearance and structural loads. Do not state that V4 cannot use existing towers unless reliable interface data establishes that.

Retain Starbase Towers 1 and 2 as separate persistent facilities for earlier generations. Tower compatibility must be configurable; the new tower is a clean default for V4, not a reason to delete legacy infrastructure.

Facility content must distinguish:
- Starbase / Boca Chica.
- Kennedy Space Center LC-39A and its NASA VAB / distant low-poly Artemis-SLS scenery.
- A separate Starship facility at LC-39A.
- Cape Canaveral SLC-37 as a separate site and regulatory project.
- Offshore platforms and barges, each with their own recovery systems and sea-state constraints.
- Fictional land sites, clearly identified as fictional.

## 20.5 The actual simulation architecture

Use one authoritative simulation state. HUD, cameras, audio, mission displays and save files are views or consumers of that state; they must not invent separate versions of vehicle truth.

Core subsystems:
1. **World and entity state:** stable IDs, World-local object registry and lifecycle.
2. **Vehicle configuration:** data-driven Ship, booster, engine, tank, flap, grid-fin, payload and interface definitions.
3. **Physics:** fixed-step 6-DOF rigid-body dynamics, coordinate frames, gravity, atmosphere, aerodynamic forces/moments, mass depletion, changing centre of mass and inertia.
4. **Propulsion:** per-engine state machines, throttle, gimbal, ignition, shutdown, mass flow, feed conditions, failures and engine-out logic.
5. **Cryogenic systems:** LOX/methane tanks, temperature, pressure, ullage, pressurisation, feed lines, chill-down, settling and transfer.
6. **GNC:** guidance targets, navigation estimates, sensor state, control laws, flight computers and mode transitions.
7. **Thermal and structural:** local heat-shield zones, heating, tile loss, ablation/temperature abstraction, structural loads and fatigue.
8. **Damage and fault propagation:** component-level condition and causal fault chains.
9. **Recovery:** independent stage autopilots, boostback, entry, landing burns, tower approach, wave-off and ocean diversion.
10. **Ground systems:** launch mount, propellant farm, deluge, tower, arms, actuators, sensors, catch loads and service vehicles.
11. **Mission and payload:** launch objectives, deployment, orbit, docking, tanker/depot, transfer and mission events.
12. **Persistence:** four independent World snapshots, schema versioning, atomic writes, backups and migration.

Keep rendering and physics separate. Render at the device's supported frame rate while the authoritative simulation runs on a controlled fixed timestep with bounded substeps. Distant vehicles and orbital objects can use lower-cost simulation tiers, but transitions between tiers must preserve state and momentum.

## 20.6 Damage, failure and reuse model

Do not use one overall health percentage. Model local condition for:
- Each engine and engine controller.
- Propellant tanks, domes, pressurisation and feed lines.
- Electrical harnesses and flight computers.
- Navigation sensors and communications.
- Flap actuators, hinges and control surfaces.
- Grid fins, shafts and actuators.
- Heat-shield tiles and local attachment zones.
- Structural sections, welds, mounts and landing/catch interfaces.
- Ground equipment, launch mount, tower arms and recovery hardware.

Failures should propagate only through explicit causal links and physical consequences. A vibration event may create fatigue; a loosened joint may leak; a leak may create a fire hazard; fire or heat may damage wiring; damaged wiring may produce sensor disagreement or engine shutdown. This is an illustrative gameplay chain, not an assertion about a particular historical flight.

Historical scenarios should use documented outcomes and known findings. Sandbox failures can be probabilistic within documented or deliberately game-designed envelopes. Separate confirmed investigation conclusions from observed footage, inference and fictional failure injection.

After each flight, preserve the actual condition of both stages and the facilities. Inspection, repair, replacement, servicing and refurbishment must change persistent component state and turnaround time. Severe damage should create meaningful recovery decisions, not arbitrary instant destruction.

## 20.7 Two-stage autonomy and the defining gameplay loop

Treat Starship and Super Heavy as two independent vehicles with separate state, sensors, guidance, propulsion and flight computers. On separation:
- The player can continue controlling either stage.
- The other stage continues its own programmed mission.
- Vehicle switching must not pause, teleport or reset the unselected stage.
- Manual override must be available immediately, with clear authority transfer and mode annunciation.
- If a stage loses communications, it should follow its configured lost-link and safety logic.

The full reusable loop is the central feature:
1. Select a compatible Ship, booster, pad and recovery facility.
2. Inspect and configure the stack.
3. Prepare the launch mount, ground systems and propellant.
4. Execute countdown, engine start and liftoff.
5. Fly ascent and stage separation/hot-staging according to the selected configuration.
6. Continue one stage while the other flies autonomously.
7. Recover Super Heavy by boostback, entry, landing burn and tower approach.
8. Fly Starship through its orbital or suborbital mission, entry and landing approach.
9. Independently authorise, inhibit, wave off or complete each catch.
10. Secure both vehicles, inspect, repair, refuel, restack and relaunch.
11. Save every outcome in the active World.

A catch is a physical interaction, not a scripted snap. Validate predicted position, velocity, attitude, angular rate, hardpoint geometry, arm opening, arm travel, structural limits, weather and facility health. If conditions are unsafe, wave off and divert.

## 20.8 Orbital operations and cryogenic logistics

Orbital refuelling is a major system, not a one-button fuel transfer. Build the capability in layers:
- Stable orbital propagation and rendezvous.
- Relative navigation and docking approach.
- Contact capture and docking interface state.
- Propellant settling and tank pressure management.
- Line and receiver chill-down.
- Differential-pressure transfer and flow control.
- Quantity measurement, thermal management and safe disconnect.
- Long-duration storage, boil-off and mission inventory.

NASA TechPort's completed large-scale cryogenic transfer demonstration project is relevant evidence, but it does not prove every element of an operational tanker/depot architecture. GAO and NASA OIG reports identify the complexity and programme risk of cryogenic transfer. Model the challenge honestly.

The October 2026 NASA HLS concept update should inform the later lunar mission architecture: multiple tanker flights aggregate propellant at an Earth-orbit depot; HLS waits for Orion in Earth orbit; the vehicles rendezvous and dock there; the HLS supports trans-lunar injection of the combined stack toward low lunar orbit; two crew descend while two remain aboard Orion. Keep this as a date-labelled NASA programme concept, not a claim that the simulator is reproducing a final operational mission.

## 20.9 Mission-control interface and presentation

Build an original mission-control/broadcast presentation inspired by the information hierarchy of public launch streams, not a copied broadcast skin.

Core displays:
- Large mission clock and countdown.
- Current flight phase and next event.
- Separate Ship and booster status.
- Altitude, velocity, acceleration, attitude, throttle, engine count/state, propellant quantity and estimated reserves.
- Stage-separation and hot-stage event markers.
- Autopilot mode and manual authority state.
- Recovery target, predicted landing/catch state and catch readiness.
- Facility and weather status.
- Alerts ranked by severity with concise recommended actions.
- Event timeline and post-flight summary.

The UI must be touch-first, legible on a phone and configurable between a clean flight HUD and a denser mission-control view. Optional Flight Director voice callouts should be event-driven and suppressible. Telemetry must be derived from the simulation state; do not hard-code decorative numbers.

## 20.10 Four Worlds and persistent sandbox rules

Exactly four save slots, labelled **World 1**, **World 2**, **World 3** and **World 4** (display names may be customisable without creating extra slots).

Each World is an independent persistent sandbox instance. It owns:
- Vehicles, their component condition and flight state.
- Facilities, towers, launch mounts and barges.
- Locations, weather, sea state and environmental settings.
- Payloads, satellites, stations, depots and orbital objects.
- Damage, debris, service state, inventory and mission history/state.
- World-specific settings and time state where required.

Loading, resetting or deleting one World must never mutate another. Autosave should be continuous but throttled and transactional; use snapshots/checkpoints and recover from interrupted writes. Use stable entity IDs, schema versions and migration tests. No shared mutable entity objects across Worlds.

## 20.11 Revised build sequence and release gates

The project should be built in dependency order. Content breadth comes after the simulation foundation.

### Stage 0 — Establish the real Android 3D project
- [x] Preserve the native Kotlin title-screen shell and publish a beta debug APK.
- [x] Create a separate Godot 4.4.1 project, a procedural 3D test environment, a first rigid-body vehicle and a touch flight HUD.
- [x] Add a pinned headless Godot validation workflow and initial flight-model regression tests.
- [ ] Integrate the Godot runtime into the Android application and establish a reproducible Godot Android export pipeline.
- [ ] Benchmark Mobile and Compatibility renderers on the Galaxy A15 5G before selecting the production renderer.
- [ ] Implement and test exactly four independent persistent Worlds in the runtime.
- [ ] Record target-device frame-time, memory and thermal measurements; CI/editor success is not device verification.

The current Godot prototype is a separate project and is not yet part of the Android APK. Its initial rigid-body flight model is a gameplay prototype, not a validated 6-DOF simulator.

**Exit gate:** reproducible Android debug APK; 3D scene boots on target hardware; input works; four Worlds can be created, saved, loaded and reset independently; memory and frame-time measurements recorded.

### Stage 1 — One vehicle and trustworthy physics
- Build one representative Ship configuration first (SN15-style or a simplified V3-derived test vehicle; choose one documented baseline and do not mix specifications).
- Implement 6-DOF state, gravity, atmosphere, aerodynamic forces and moments, mass properties and fixed-step integration.
- Add one engine, throttle, propellant depletion, attitude control and telemetry.
- Add camera modes and mobile flight controls.

**Exit gate:** repeatable powered flight, coast and controlled attitude tests; telemetry agrees with authoritative simulation state; no unexplained state jumps; acceptable mobile performance.

### Stage 2 — Complete single-vehicle flight
- Add full engine cluster, tank/feed model, flight phases and control surfaces.
- Add ascent, shutdown, coast, entry, aerodynamic control, landing burn and landing.
- Add basic thermal load and local heat-shield condition.
- Add manual, assisted and autopilot modes.

**Exit gate:** the vehicle can complete a repeatable suborbital mission and controlled landing; failure cases are observable and diagnosable; state survives app restart in a World.

### Stage 3 — Super Heavy and independent two-stage operation
- Add Super Heavy as a separate vehicle with its own mass, engines, tanks, controls and flight computer.
- Implement integrated stack, launch mount, staging/hot-staging and separation forces.
- Implement independent Ship and booster autopilots, control switching and manual override.
- Keep both vehicles live during control handoff.

**Exit gate:** repeatable ascent and separation; each stage can complete its own mission profile; switching control does not pause or reset the other stage.

### Stage 4 — Recovery and physical Mechazilla
- Implement booster boostback, entry, landing burn and tower approach.
- Implement Ship entry, landing approach and recovery.
- Build tower arms, carriages, actuators, sensors, interlocks, catch loads and secured-vehicle state.
- Add catch eligibility, abort/wave-off, divert and splashdown fallback.
- Add service, inspection, repair, refuel, restack and relaunch.

**Exit gate:** both stages can independently complete a catch or safe divert; successful catches are physical and repeatable; failures and tower damage persist.

### Stage 5 — Persistent component damage and complete sandbox operations
- Expand damage to engines, tanks, lines, avionics, sensors, thermal protection, flaps, grid fins, structures and ground equipment.
- Implement causal failure propagation and emergency response.
- Add weather, wind, sea state, ground hazards, debris and facility maintenance.
- Add scenario setup tools, vehicle spawning, repair controls and sandbox time controls.
- Verify all four Worlds under repeated save/load and crash/interruption tests.

**Exit gate:** damage, servicing and facility states persist independently in all four Worlds; no cross-World contamination; fault injection and recovery tests pass.

### Stage 6 — Vehicle family, sites and V4 infrastructure
- Add data-driven historical vehicle roster and mixed-generation configurations.
- Add V1, V2 and V3 with correct independent vehicle/booster/engine/pad generation records.
- Add V4 as provisional and editable, with field-level evidence labels.
- Add Starbase Towers 1 and 2 as separate facilities and Tower 3 as the proposed V4 high-clearance complex.
- Add Starbase, LC-39A, SLC-37, NASA VAB/Artemis background scenery, separate Florida Starship facilities and barges.
- Add compatible facility selection, catch profiles and site-specific operations.

**Exit gate:** vehicle configurations load without code duplication; incompatible vehicle/facility pairings are prevented or clearly flagged; each location is independently selectable and performs within mobile budgets.

### Stage 7 — Payloads and orbital logistics
- Add payload bay and deployment systems.
- Add payload mass/volume effects, satellite release and persistent orbital tracking.
- Add tanker/depot variants, rendezvous, docking and cryogenic transfer.
- Add multi-launch propellant aggregation and orbital mission planning.

**Exit gate:** payload deployment and orbital logistics can be completed, saved and resumed; mass and propellant state are conserved within documented simulation tolerances.

### Stage 8 — Wider Solar System and advanced mission content
- Add lunar transfer, lunar orbit, HLS mission concepts and surface operations.
- Add stations, long-duration storage, interplanetary destinations and additional vehicle variants.
- Expand the mission library and optional historical scenarios.

**Exit gate:** long-duration mission state, orbital transfers, docking and World persistence are stable at the chosen simulation scale.

## 20.12 Non-negotiable engineering and quality gates

- Never add all vehicle variants before one vehicle flies reliably.
- Never make the second stage a decorative object or pause its simulation when not selected.
- Never make catch success a scripted teleport.
- Never make damage a single health bar.
- Never treat refuelling as instant inventory transfer.
- Never let the HUD become the source of simulation truth.
- Never let one World share mutable state with another.
- Never claim a feature is implemented, built, benchmarked or device-tested without evidence.
- Never copy third-party code, assets, telemetry datasets, models, audio or broadcast graphics without checking their exact licence and permitted use.
- Keep the no-SpaceX-logo/original project identity rule.
- Keep Android memory, thermal behaviour, battery use and touch ergonomics in the design from the first prototype.

## 20.13 Current project status and immediate next task

The repository contains a native Kotlin Android title-screen shell and substantial research/design documentation. The title screen is not the simulator. Godot 4 is the intended 3D engine direction, but the integrated Android Godot build pipeline and target-device test are not yet confirmed. The previously described `starship_flight_simulator_source.zip` is not present in the current repository tree; recover and inspect it before reuse, or proceed with a clean Godot project.

**Immediate next task:** inspect the repository tree and build files, determine whether a usable Godot project already exists, and establish a reproducible Godot 4 Android export. Do not start V4 modelling, orbital logistics or a large asset import before this foundation is verified.

The first playable milestone is deliberately small: one vehicle, one 3D environment, stable physics, touch controls, live telemetry and a controlled landing. The full game is built on top of that working foundation.

## 20.14 Historical flight telemetry and autonomous-flight validation

A dedicated research and data specification now exists at [docs/STARSHIP_FLIGHT_TELEMETRY_DATABASE.md](STARSHIP_FLIGHT_TELEMETRY_DATABASE.md). It defines the evidence-confidence scheme, source register, time/unit/coordinate conventions, public-data limitations, historical flight reference index, telemetry digitisation and photogrammetry work packages, proposed machine-readable schema, and autonomous-controller validation metrics.

The database is intended to inform and validate the independently developed GNC/autopilot. It must not imply access to proprietary SpaceX flight-computer commands or high-rate recorder data. Public event times, visible telemetry, OCR samples and reconstructed attitude/flap estimates must retain their provenance and uncertainty. Unknown values remain null; planned timelines must not be confused with actual flight outcomes.

**Development priority:** digitise SN8–SN15 event profiles and Flight 4–6 stage-specific recovery profiles first, including Flight 6's tower-readiness abort and ocean divert. Then add later configurations and V3 flights, prioritising Flight 13's revised booster flip/boostback sequencing and flap-guided Ship descent. Use these reference cases for reproducible autopilot regression tests. Historical vehicle configurations must remain separate from player-modified configurations.

## 20.15 Machine-readable content package and data integration

The first structured runtime-content package now lives under `data/`. Its manifest is `data/manifest.json`; shared units, evidence classes, coordinate conventions and source IDs are defined in `data/schemas/data_contract.json`. Initial catalogs cover vehicle configurations, engine families/state/fault types, launch complexes, recovery profiles, historical flight outcomes, failure chains, orbital cryogenic operations, the four-World persistence contract and simulation/GNC/performance/UI systems.

The package currently contains 22 vehicle/role configurations, 4 engine-family definitions, 3 site records, 20 prototype/flight records, 7 recovery profiles and 7 failure scenarios. These are initial structured records, not a claim that every flight has been fully digitised. Unknown telemetry remains null or absent. Numeric flight trajectories, attitude histories, angular rates, exact per-engine traces and flap deflection samples still require source extraction and validation.

A standard-library validator is provided at `tools/validate_game_data.py`. It checks JSON parsing, source and vehicle references, evidence-class vocabulary, duplicate IDs and the exactly-four-World invariant. The data package is committed as content and contracts; it is **not yet loaded by the Android application**. The current app remains a native Kotlin title-screen shell and no Godot runtime/data loader has been verified. Next implementation step: run the validator in CI, add automated schema tests, then integrate a runtime loader after the Godot/Android architecture decision is completed.



## 20.16 High-fidelity rendering and performance engineering specification

This section records the visual-quality and efficiency requirements agreed on 5 December 2026. It is a design target and engineering specification, not a statement that these features are already implemented or that the target device has passed performance tests.

### Product visual target and priorities

The intended presentation is between a heavily enhanced Kerbal Space Program-style simulation and the clarity, telemetry presentation and launch atmosphere of a professional launch broadcast. The game should look like a credible, interactive aerospace simulator rather than a simplified mobile arcade game.

Installation size is not a primary constraint. A larger self-contained APK is acceptable if it avoids mandatory post-install downloads and supports offline play. Runtime memory, GPU load, CPU load, battery consumption and thermal throttling remain strict constraints: a large asset library must not mean loading every asset into memory at once.

The primary performance objective is sustained 60 FPS on the Samsung Galaxy A15 5G target device, equivalent to a 16.67 ms frame budget. This is an objective to benchmark, not a guaranteed capability. The most demanding representative case is a launch/recovery scene with detailed vehicles, moving tower machinery, clouds, shadows, smoke/deluge, telemetry and two independently operating flight computers. Measure sustained frame times and thermal behaviour over extended sessions, not just short peak FPS.

Prioritise visual spending in this order:
1. Player-relevant Starship and Super Heavy geometry, materials, moving surfaces, engines and visible damage.
2. Launch/recovery infrastructure and moving Mechazilla mechanisms.
3. Atmospheric appearance, clouds, weather, sunlight and shadows.
4. Ground/terrain detail and launch effects.
5. Distant scenery and decorative objects.

When quality must be reduced, first reduce detail that is distant, off-screen, occluded, visually insignificant or representable more cheaply. Do not compromise authoritative flight simulation merely to preserve graphical effects.

### Atmosphere, clouds, weather and lighting

Atmosphere is a core visual feature, not optional decoration. The rendering design should support:
- A convincing sky and atmospheric scattering, with altitude-dependent colour, haze and a thin atmospheric limb when viewed from space.
- Multiple cloud types/layers, including low cumulus, broad stratiform layers and high cirrus-like formations.
- Animated cloud movement, coherent large-scale cloud coverage and cloud shadows.
- Weather fields including wind, altitude-dependent wind, wind shear, turbulence, cloud cover, visibility, precipitation and storm/lightning conditions.
- Time-of-day and sun-direction changes, with appropriate illumination and shadow direction.
- Dynamic shadows for the active vehicle and important moving infrastructure; baked/static lighting for suitable fixed scenery.
- A camera/altitude-aware representation: clouds overhead near the ground, cloud sides and interiors during ascent/descent, cloud tops and their shadows from above, and economical cloud-map representations from orbit.

Weather must feed the simulation as well as the renderer. Wind, density, turbulence and visibility can affect aerodynamic forces, control authority, launch constraints and landing/recovery decisions. Visual weather and physical weather must derive from the same World-specific weather state. Weather state and relevant evolution parameters persist independently in each World.

Do not require full-resolution volumetric ray marching over the entire sky on the A15. Use a scalable hybrid: layered cloud maps and procedural shading as the baseline; optional lower-resolution volumetric detail or other advanced effects only where supported by measured performance. Godot Forward+ volumetric fog must not be treated as a required feature for the Android renderer path.

### Adaptive visual fidelity and LOD

Adaptive detail applies to the complete rendering workload, not only mesh polygon counts. Every suitable asset/system should have distance-, screen-size- and importance-aware representations:
- Mesh LODs for vehicles, towers, buildings, terrain props and machinery.
- Hierarchical LOD (HLOD) for groups of buildings, industrial pipework, launch infrastructure and distant complexes.
- Impostors or simplified silhouettes for very distant objects.
- Texture mipmaps and suitable texture streaming/residency, with high-resolution source assets retained where useful but only appropriate mip levels resident.
- Simplified materials, reflections, animation and shadow casting at distance.
- Terrain quadtree or equivalent progressive terrain LOD.
- Reduced cloud shading/resolution and simpler cloud representations with altitude and viewing distance.
- Reduced-resolution reflections, smoke, particles and other expensive effects where visually acceptable.
- Audio distance attenuation and sensible prioritisation of important sound sources.

LOD decisions must use projected screen size and visual importance as well as world distance. Camera zoom can make a distant tower occupy a large part of the screen; it should then retain appropriate detail. Prioritisation inputs should include visibility, projected pixel coverage, distance, camera view, object motion, gameplay relevance, active mission relevance and performance budget.

Avoid visible popping and unstable switching:
- Use separate enter/exit thresholds (hysteresis) to prevent rapid LOD oscillation.
- Cross-fade or dither between representations where practical and affordable.
- Use mipmaps and filtering to avoid abrupt texture changes.
- Keep transitions temporally stable; avoid changing cloud, shadow or resolution quality every frame.
- Ensure silhouette, colour and major identifying features remain coherent across LOD levels.

### Dynamic resolution and adaptive quality

Dynamic resolution scaling is required as a candidate technique. It should adjust internal render resolution while retaining the device's output/display resolution. The system may also scale expensive effects independently (clouds, reflections, volumetrics, smoke and shadow maps) rather than lowering the whole frame uniformly.

Use a measured feedback controller with rolling frame-time/GPU-time data, thresholds, hysteresis and cooldowns. Avoid oscillating quality settings. Where reliable GPU timing is unavailable, use conservative frame-time proxies and profile-specific fallbacks. Do not assume a particular Godot renderer or platform automatically provides a complete dynamic-resolution solution; implement and validate the required control path explicitly.

Proposed profiles:
- High Fidelity: highest practical atmosphere/cloud/shadow/lighting quality within sustained device limits.
- Balanced: default profile, retaining strong vehicle detail and convincing atmosphere while adapting expensive effects.
- Performance: preserves simulation fidelity and prioritises active vehicles, but reduces internal resolution, shadow distance/resolution, cloud complexity, particles and distant scenery.

An optional automatic mode should adapt to sustained workload and thermal pressure. Quality changes should be gradual and should not repeatedly alter the image during short transient spikes.

### Rendering and asset efficiency techniques

Use applicable techniques selectively and profile their real benefit:
- Frustum culling and selective occlusion culling.
- Front-to-back ordering where beneficial.
- Static batching/mesh merging only where it improves draw-call cost without destroying useful culling granularity.
- MultiMesh/instancing for repeated pipes, lights, platforms, fasteners, vegetation and other repeated objects.
- Shared materials, shader variants and texture atlases where appropriate.
- Compressed GPU textures in formats supported by the selected Android renderer/device.
- Mesh compression, sensible index/vertex formats and simplified collision meshes.
- Baked lighting for static environments; limited real-time shadow-casting lights.
- Restrict transparent/overdraw-heavy effects and overlapping particles.
- Object pooling for transient effects and debris.
- Avoid per-frame allocations, needless scene-tree churn and duplicate resource instances.
- Stream location, vehicle and effect assets by region/mission rather than loading the complete content library at startup.
- Preload predicted landing sites, recovery infrastructure and terrain/cloud regions along a predicted flight corridor.
- Keep a cheap world overview representation while detailed local regions stream in.

Occlusion culling is valuable around towers, buildings and enclosed infrastructure but should not be assumed to help much across open terrain or open sky. Static merging can also harm culling; choose based on measured scene behaviour.

### Simulation/rendering separation and large-world precision

Rendering frequency and simulation fidelity are separate concerns. The player-visible vehicle can receive full visual detail while an off-screen autonomous stage continues its authoritative simulation. The unselected stage's flight computer must never pause or lose required control updates when the player switches vehicles or cameras.

Keep fixed-step physics and independently scheduled guidance, navigation, control, propulsion, thermal and structural updates. Allocate CPU time according to simulation criticality, not screen visibility. Lower-frequency updates are acceptable for non-critical distant scenery and inactive systems, not for active flight-control loops when that would compromise stability or accuracy.

Use predictive streaming based on vehicle state and predicted trajectory. During launch, prioritise the pad and nearby environment; during ascent, prepare terrain/cloud representations below and ahead; during descent, prepare the landing zone and recovery tower; in orbit, switch to an orbital representation and release unnecessary ground-level detail.

Use a floating-origin/local simulation frame for near-vehicle physics and rendering, while preserving global position in a higher-precision coordinate representation. Define coordinate transforms carefully so origin shifts do not alter velocities, attitude, orbital state, World persistence or inter-stage relative state.

### Performance governor and profiling

Build a dedicated performance manager that distinguishes GPU-bound, CPU-bound, memory-bound and thermally constrained conditions as far as the platform permits. It may adjust internal resolution, cloud/effect resolution, shadow quality/distance, particle budgets, LOD bias, distant update rates and optional post-processing. It must not reduce authoritative active-flight simulation fidelity as a graphics-quality response.

Profile representative stress scenes, not only empty test scenes:
1. Detailed Starship and Super Heavy on a launch mount.
2. Two detailed towers with animated catch arms and service machinery.
3. A dense launch complex with many repeated industrial assets.
4. Layered clouds, atmospheric scattering, cloud shadows and changing sunlight.
5. Engine plumes, deluge, smoke, debris and other overdraw-heavy effects.
6. Two independent autonomous flight simulations, with one stage off-camera.
7. Descent and tower catch with the player camera focused on the active vehicle.
8. Long-duration sessions to expose memory growth, thermal throttling and battery cost.

Record frame-time percentiles and spikes, CPU/GPU time where available, memory use, asset streaming stalls, thermal behaviour and simulation-step overruns. Test both Godot Mobile and Compatibility renderer paths on the actual A15 device before selecting the production renderer. Do not assume renderer names alone predict performance.

### Acceptance principles

- Sustained 60 FPS is the primary target, but must be reported as measured or unverified.
- The game should degrade visual effects gracefully rather than destabilise flight simulation.
- LOD and resolution transitions should be difficult to notice during normal play.
- The active vehicle and important recovery machinery retain visual priority.
- Large installation size is acceptable; uncontrolled runtime memory use is not.
- The game should remain self-contained and playable offline.
- Every optimisation must be validated by profiling; avoid adding complexity for theoretical gains alone.
- Do not claim the Galaxy A15 can meet the full target until the stress-test scene has been built and run on the device for an extended period.

### Research inspiration and implementation caution

The design borrows publicly described principles rather than attempting to reproduce proprietary engine internals:
- Rockstar RAGE: world streaming, asset prioritisation, persistence and scalable open-world representation.
- Guerrilla/Decima and the Nubis cloud work: procedural cloud formation, atmospheric rendering and scalable environmental representation.
- Insomniac: predictive world-tile streaming and temporal rendering/reconstruction techniques.
- Godot: renderer selection, LOD, visibility ranges, instancing, occlusion and mobile profiling.

These are inspiration and research directions, not proof that a particular technique will be optimal on this device. Confirm each technique against the selected Godot version, Android GPU and measured workload. Prefer built-in engine facilities when they are effective; add custom systems only to fill measured gaps.


## 20.17 Resource-efficiency engineering playbook — profile and optimise at every stage

Research cut-off: 5 December 2026. This section converts specific engine, GPU-vendor and Android platform recommendations into an actionable resource-efficiency policy for the simulator. It expands section 20.16. These are candidate techniques with explicit trade-offs; none should be enabled blindly or described as a measured win until profiled in the target build.

### Governing rule: measure, classify, change one thing, measure again

Use the Godot performance workflow: profile, identify the actual bottleneck, optimise that bottleneck, then profile again. Classify each issue as CPU main-thread, CPU worker-thread, GPU vertex, GPU fragment/fill-rate, memory bandwidth, asset-loading/I/O, allocation/garbage collection, physics, thermal or frame-pacing bound. Record representative captures and compare the same scene, camera, device state and quality settings before/after.

Maintain a performance ledger for every stress scene:
- Target and measured FPS; frame-time median, 95th/99th percentile and worst spikes.
- CPU main-thread, physics, script, rendering submission and worker timings.
- GPU frame time and pass costs where hardware tools expose them.
- Draw calls, state changes, visible triangles, overdraw, shader complexity and texture bandwidth indicators.
- Resident CPU/GPU memory, texture residency, allocation rate and loading stalls.
- Device thermal status/headroom, battery/power observations and test duration.
- Visual comparison screenshots and any quality regression.

Do not optimise based only on average FPS. A 60 FPS average can hide disruptive spikes. A frame at 60 FPS has 16.67 ms total wall-clock budget, but CPU and GPU can overlap; measure both pipelines rather than simply adding all subsystem timings. Leave thermal headroom rather than designing for permanent maximum clocks.

### A. CPU, gameplay architecture and data layout

1. **Reduce per-frame scene-tree work.** Do not give every pipe, bolt, light, debris fragment, cloud cell or static prop its own continuously processing Node. Use a small number of manager/system nodes and data arrays for repeated state. Disable processing callbacks on objects that do not need them. For large repeated populations, evaluate MultiMesh, RenderingServer/PhysicsServer APIs or compact custom data structures.
2. **Use data-oriented simulation for high-count systems.** Store homogeneous engine, particle, debris, weather-cell and sensor state in contiguous arrays/packed arrays. Process batches sequentially to improve cache locality and reduce object indirection. Keep authoritative vehicle state compact and explicit.
3. **Avoid per-frame allocation.** Reuse vectors/arrays/buffers where safe, pre-size collections, avoid constructing temporary dictionaries/objects in hot loops, and pool short-lived debris, particles, telemetry samples and UI event records. Pooling has a memory cost; cap pools and measure them.
4. **Use event-driven updates for slow-changing systems.** Do not poll static facility state, inventory, maintenance status, mission rules or UI labels every frame. Update on state changes or at a suitable low cadence. Keep fast control loops independent.
5. **Cache invariant calculations.** Precompute lookup tables or coefficients for atmospheric curves, engine maps, material parameters, weather noise and aerodynamic tables when the source inputs are fixed. Recompute only when configuration/state changes. Validate interpolation error against the source model.
6. **Batch work and minimise API crossings.** Group repeated state changes and render/physics server updates. Avoid thousands of tiny script-to-engine calls where a bulk buffer update is available.
7. **Thread only independent work.** Candidate jobs include terrain generation, cloud/weather field generation, asset decompression, telemetry analysis and independent non-interacting simulation batches. Use immutable snapshots or double-buffered data to avoid race conditions. Do not let worker threads mutate scene-tree objects unsafely.
8. **Use native code selectively.** GDExtension/C++ is a candidate for measured hot loops (for example, large batched numeric integration or mesh generation), not a default rewrite. Native code adds Android ABI/build/debug complexity. First fix algorithms, allocations and data layout in the existing language, then benchmark.
9. **Keep hot data together.** Separate frequently updated flight state from rarely used metadata, descriptions, UI strings and source citations. Avoid pointer-heavy structures in inner loops.
10. **Avoid unnecessary precision.** Use double/high precision for global position, orbital state and numerically sensitive integration where justified; use local floating-point coordinates and lower precision for visual-only values where error bounds allow. Never lower precision in a way that destabilises guidance, navigation or collision.

### B. Flight physics and autonomy without sacrificing correctness

1. **Separate authoritative simulation from presentation.** Store vehicle state in a compact simulation model. Render meshes, particles, HUD and camera from snapshots/interpolated state; do not make scene-node transforms the only source of truth.
2. **Fixed-step integration with interpolation.** Keep a fixed simulation timestep for deterministic/stable numerical behaviour and interpolate visual transforms between completed physics states. A 60 Hz render target does not force every subsystem to run at 60 Hz, nor does reducing render FPS justify skipping required control updates.
3. **Subsystem-specific update rates.** Guidance, attitude control, engine actuation and fast sensor/control dynamics use rates justified by stability and response requirements. Thermal soak, maintenance, inventory, distant weather evolution and slow structural processes can use slower or event-driven updates. Validate multi-rate coupling and aliasing.
4. **Adaptive sub-stepping.** Use additional integration substeps only when dynamics demand them (rapid thrust changes, staging impulses, contact/catch, fast rotations or stiff constraints); use normal steps in benign conditions. Bound the maximum and test convergence against a high-resolution reference.
5. **Simplify collision geometry.** Use purpose-built convex/simple colliders for vehicles and facilities; do not use detailed render meshes as general-purpose collision meshes. Reserve detailed collision/contact geometry for landing legs, catch pins, arms and other critical interfaces.
6. **Use broad-phase spatial partitioning.** Spatial hashes, grids, BVHs or engine broad-phase facilities should eliminate impossible collision pairs. Partition large sites and orbital/local simulation spaces; do not compare every object with every other object.
7. **Sleep or remove irrelevant rigid bodies.** Static scenery should not be a dynamic rigid body. Inactive debris and vehicles can sleep or be detached from active physics when safe. Active autonomous stages must remain simulated at the fidelity needed for their mission even when off-screen.
8. **Independent stage computers.** Super Heavy and Ship have separate authoritative state, guidance/control, fault state and update scheduling. Switching player control changes input authority only; it does not pause or downgrade the unselected active stage.
9. **Deterministic regression tests.** Run the same initial conditions repeatedly and compare trajectories, control outputs, fuel use, contact/catch outcomes and energy/momentum errors. Optimisations to timestep, precision, threading or update rates must pass these tests.
10. **No arbitrary distance-based degradation of active flight physics.** Distance from camera is not a valid reason to reduce an active stage's control fidelity. Only physical relevance and validated multi-rate simulation rules may change update cadence.

### C. GPU, materials, shaders and render passes

1. **Minimise fragment work first when GPU-bound.** Mobile GPUs can be fill-rate and bandwidth constrained. Reduce full-screen passes, large transparent surfaces, overlapping particles, excessive alpha blending, unnecessary shader texture reads and costly per-pixel math.
2. **Use depth efficiently.** Opaque geometry should write/test depth appropriately; render opaque content before transparent effects where the renderer permits. Enable back-face culling for closed surfaces. Avoid rendering hidden interior surfaces and duplicate coplanar geometry.
3. **Keep shader variants controlled.** Use a small set of reusable shader families and material parameter data. Avoid a combinatorial explosion of feature keywords/variants. Strip unused features and prewarm essential shader pipelines to avoid first-use compilation stutters where the engine/platform allows.
4. **Use precision deliberately.** Prefer mediump/half precision for colour, UV and visual-only shader calculations where quality permits. Retain high precision for coordinate transforms and calculations where precision matters. Inspect shader register pressure and validate on Mali hardware.
5. **Reduce texture fetches.** Reuse UVs and samples, pack compatible material channels, precompute expensive expressions, use lookup textures for suitable repeated functions and avoid redundant normal/detail maps on distant objects.
6. **Remove unused render attachments and passes.** Do not allocate or preserve depth/stencil/colour attachments that later passes never use. Use transient/discard semantics where supported by the renderer. Audit every viewport and post-processing pass.
7. **Avoid expensive screen-space effects by default.** Ambient occlusion, bloom, depth of field, motion blur, screen-space reflections and volumetric effects should be optional/scaled. Prefer selective local effects or baked approximations when visually adequate.
8. **Limit dynamic lights.** Use one primary sun/moon directional source and carefully selected local lights for engines and important machinery. Bake/static-light suitable infrastructure. Avoid many overlapping shadow-casting point/spot lights.
9. **Use material and mesh sharing.** Reuse materials and meshes for identical objects. Instance repeated assets; use atlases or packed material channels where this reduces state changes without creating oversized, wasteful textures.
10. **Beware over-batching.** Batching/merging can reduce draw-call overhead but may prevent per-object culling and increase memory or vertex work. Merge by spatial cell/material and retain useful culling boundaries; profile the actual scene.

### D. Texture, geometry and memory bandwidth

1. **GPU block compression is a runtime performance feature.** Use ASTC where the device supports the chosen profile and visual quality is acceptable; retain ETC2 fallback for supported compatibility targets. Confirm the actual A15 GPU format support at runtime/build time. Do not confuse small download files (PNG/JPEG) with efficient GPU-resident textures.
2. **Use per-asset compression settings.** Hero ship close-ups, normal maps, masks, UI typography, alpha textures, sky/cloud maps and distant terrain have different quality requirements. Do not force one compression preset on all assets. Inspect metallic/roughness/normal-map artefacts.
3. **Mipmaps are mandatory for suitable 3D textures.** They reduce minification shimmer and texture bandwidth at distance. Use anisotropic filtering selectively for grazing-angle ground/runway/tower surfaces; measure its cost.
4. **Stream mip levels and assets.** Keep high-resolution source files in the install package if desired, but only keep required mip levels resident. Preload the hero vehicle and immediate mission region; stream other location/vehicle packs on demand. Prevent abrupt texture-residency changes and loading hitches.
5. **Use resolution budgets based on screen-space.** Do not assign 4K textures to small objects. Estimate projected pixel coverage and required texel density; allocate texture resolution to the close vehicle, tower interfaces and HUD first.
6. **Pack compatible maps.** Combine roughness/metallic/ambient-occlusion or other scalar maps into channels when the shader and import pipeline support it. Avoid loading multiple separate textures for tiny scalar values.
7. **Use mesh LOD and HLOD.** Reduce triangles and material slots with distance; combine static groups per region where appropriate. Use impostors for distant towers/ships/terrain silhouettes. Preserve silhouette and identity.
8. **Use compact vertex formats.** Remove unused attributes, use appropriate normal/tangent/UV precision and avoid duplicate vertices where possible. Validate shading seams and deformation before reducing formats.
9. **Use instancing for repetition.** Pipes, lights, platforms, bolts, vegetation and debris clusters are candidates. Partition MultiMeshes spatially because individual instances are not independently frustum-culled; too-large batches can render invisible instances.
10. **Budget runtime memory separately from APK size.** Large offline content is acceptable, but unload inactive location packs, release unused references, cap caches and respond to Android memory pressure. Avoid holding source images, imported textures and duplicate decoded copies simultaneously.

### E. Atmosphere, weather, water and effects

1. **Use multi-representation clouds.** Near-camera clouds may use layered cards/meshes or limited low-resolution volume rendering; regional cloud cover can use weather maps; orbital views should use cloud textures/maps on the globe. Do not render a globally dense 3D cloud volume.
2. **Render clouds below output resolution when useful.** Use a lower-resolution cloud target and upscale with edge-aware/temporal treatment if supported and visually stable. Update cloud lighting/shadow maps less frequently than the main frame where cloud evolution is slow.
3. **Reuse weather fields.** Generate a compact deterministic weather field per World and sample it for cloud appearance, wind, turbulence, visibility and precipitation. Do not run separate unrelated weather systems for graphics and physics.
4. **Use procedural noise economically.** Precompute or tile weather/noise fields at suitable resolutions; avoid many expensive 3D noise evaluations per pixel. Consider weather-map advection and shader-domain warping for motion rather than moving millions of cloud particles.
5. **Approximate distant atmosphere.** Use a physically inspired sky/limb and distance haze with lookup tables or compact analytic approximations. Increase quality near the horizon/vehicle and use a cheaper planetary representation from orbit.
6. **Localise precipitation and storm effects.** Rain, spray, lightning and debris should exist near the active camera/vehicle or relevant weather cell, not across the entire world. Use pooled particles and cap transparent overdraw.
7. **Reuse exhaust effects.** Share plume meshes/materials and scale parameters by engine type/throttle/altitude. Avoid one expensive full volumetric simulation per Raptor; use layered plume representations, animated textures and selective particles.
8. **Use impostor/baked smoke for distant effects.** Far launch plumes and storms can use low-cost sprites or simplified volumes; near-camera exhaust and deluge receive detail.
9. **Update slow-changing effects less often.** Cloud shadow maps, distant weather, far ocean wave fields and sky illumination may update at lower frequency with interpolation, provided visible temporal lag is avoided.
10. **Keep weather simulation authoritative but economical.** A low-resolution spatial wind/density field can be sampled by vehicles; interpolate between cells and refine locally around active flight paths.

### F. Shadows, lighting and reflections

1. **One principal directional light.** Use the sun/moon as the primary shadow source. Avoid many dynamic shadow-casting local lights.
2. **Shadow only what matters.** Active vehicles, moving catch arms and nearby infrastructure cast dynamic shadows. Static buildings can use baked lighting/shadowing; distant objects may use blob/contact approximations or no individual shadow.
3. **Use distance/cascade budgets.** Limit shadow distance and resolution by quality profile and camera. Allocate highest quality around the active vehicle and catch interface. Avoid large shadow maps covering the entire planet.
4. **Update shadow maps selectively.** Static scenery does not need its shadow map regenerated every frame. Where supported, use cached/static shadows and update dynamic regions only when casters or lights move.
5. **Avoid unnecessary shadow casters.** Tiny bolts, internal parts, transparent particles and insignificant distant objects generally should not cast shadows.
6. **Use reflection probes/baked approximations.** Large stainless vehicles benefit from a controlled environment reflection, but do not require expensive screen-space reflections over the whole image. Use a small number of probes or simplified reflection captures where appropriate.
7. **Keep contact detail local.** Use selective contact shadows/AO around the vehicle and tower rather than full-screen high-sample ambient occlusion.
8. **Validate shadow acne and bias.** Poor bias settings can force expensive higher resolutions or extra passes to hide artefacts. Tune shadow bias and normal bias per scene.

### G. World streaming, procedural generation and storage

1. **Spatially partition the world.** Stream local site cells and terrain tiles around the active camera/flight corridor. Keep a coarse global overview and detailed local cells.
2. **Predict streaming from trajectory.** Use predicted vehicle path, landing mode, wind and mission plan to preload the likely recovery zone, tower, terrain and weather tiles. Keep an alternate/divert region at lower priority.
3. **Prioritise by deadline and importance.** Hero vehicle, collision-critical catch geometry and immediate landing assets outrank decorative buildings, distant props and optional effects. Use asynchronous loading and bounded per-frame activation to prevent spikes.
4. **Use deterministic procedural content.** Generate repeatable terrain/detail from World seed and region coordinates. Persist player modifications/damage, not every generated static vertex/prop, unless the player changed it.
5. **Separate immutable definitions from mutable World state.** Shared vehicle/facility definitions are read-only; each of exactly four Worlds stores its own compact changes, vehicle condition, facility state, weather seed/state and mission state.
6. **Use incremental saves and atomic commit.** Persist changed records rather than serialising the entire planet every frame. Write versioned snapshots/journals safely and recover from interrupted writes.
7. **Use stable IDs and schema migration.** Avoid fragile array-index references. Keep data versioning so future content additions do not corrupt existing Worlds.
8. **Cache only what is reusable.** Bound caches by memory budget and unload inactive location packs. Avoid unbounded texture, mesh, audio and procedural caches.
9. **Do not stream critical assets too late.** The active vehicle, cockpit/HUD, immediate pad, landing collider and catch-interface assets should be resident before the relevant mission phase.
10. **Avoid excessive tiny files at runtime.** Package related assets efficiently while retaining independently loadable location/vehicle groups.

### H. Android platform, frame pacing and thermal efficiency

1. **Use Android frame pacing.** Evaluate Android Game SDK Frame Pacing/Swappy for stable presentation and correct VSync behaviour if compatible with the selected Godot Android renderer/export path. Verify actual integration rather than assuming it is present.
2. **Integrate ADPF where supported.** Android Dynamic Performance Framework exposes thermal/performance hints. Use it to scale specific game settings gradually; provide a safe fallback on unsupported devices.
3. **Use thermal headroom carefully.** Query at a conservative interval (Android guidance says not more than once every 10 seconds for the thermal-headroom API) and combine with sustained frame-time measurements. Do not poll every frame.
4. **Scale individual levers.** Reduce cloud resolution, shadow distance/resolution, particles, reflections, view distance or internal resolution in measured order. Avoid abrupt preset switches and preserve active flight simulation.
5. **Respect user preference.** Provide an automatic adjustment toggle and manual graphics profiles. Explain that disabling adaptation may increase heat and throttling.
6. **Avoid runaway background work.** Pause or reduce nonessential simulation, streaming and generation when the app is backgrounded, while saving a consistent World state. Resume without corrupting flight state.
7. **Maintain thermal margin.** Sustained 60 FPS is a goal, but if the A15 cannot sustain it thermally, an explicitly stable lower frame-rate mode is better than severe oscillation and overheating. Do not conceal this limitation.
8. **Keep UI crisp.** Dynamic resolution should affect the 3D scene, not reduce HUD text, buttons, touch targets or telemetry readability. Render UI at native output resolution where possible.
9. **Avoid battery waste.** Do not run uncapped FPS in menus or static views. Use a lower menu frame rate and event-driven updates when the scene is idle.
10. **Test long sessions.** Include 15–50 minute runs, since thermal and memory issues may appear only after extended play.

### I. Loading, shader compilation, audio and UI

1. **Asynchronous loading with budgets.** Load resources off the main thread where supported, then activate a bounded number per frame. Avoid giant synchronous scene instantiation.
2. **Prewarm critical shaders.** Compile/prepare shaders used by the next mission phase during a loading screen or safe idle period. Avoid compiling a large unused shader catalogue at startup.
3. **Avoid shader permutation explosion.** Prefer a small number of parameterised materials to many near-duplicate shader variants.
4. **Pool high-frequency effects.** Engine particles, sparks, debris, UI notifications and audio emitters can reuse bounded pools.
5. **Use audio voice limits.** Prioritise engines, alarms, callouts and player-relevant events; virtualise or drop inaudible distant sources. Use compressed streaming for long audio and resident short clips for critical callouts.
6. **Keep telemetry UI event-driven.** Do not rebuild the entire HUD tree or allocate formatted strings for every sensor every frame. Sample display telemetry at a readable rate, reuse labels/buffers and update changed values only.
7. **Separate data sampling from display refresh.** Flight-control sensors can update at simulation rates; HUD values can be filtered/throttled independently without changing authoritative control data.
8. **Avoid UI overdraw.** Limit full-screen translucent panels and stacked blur layers. Keep mission-control graphics legible with simple shapes and restrained transparency.
9. **Bound telemetry history.** Use ring buffers and downsample old chart history rather than retaining every high-rate sample indefinitely.
10. **Fast startup through staged loading.** Load title/menu essentials first; load world/vehicle packs after World selection and show progress for substantial scene preparation.

### J. Specific test matrix and optimisation order

For every major milestone, test these combinations:
- Launch pad: vehicle, tower, moving arms, deluge, smoke and shadows.
- Atmospheric ascent: clouds, weather, high-speed camera, plume and terrain streaming.
- Belly-flop/landing: aerodynamic surfaces, turbulence, thermal effects, local terrain and landing collider.
- Two-stage separation: both flight computers active, player switching control, independent trajectories.
- Booster catch: high-detail moving tower arms, contact geometry, safety logic and telemetry.
- Orbit: Earth/cloud limb, distant vehicle, starfield and orbital mechanics.
- World switching: unload/reload, save integrity, memory release and no cross-World state leakage.
- Long session: thermal throttling, memory growth, frame pacing and battery impact.

Recommended order:
1. Build a reproducible device profiling harness and representative scenes.
2. Establish baseline renderer, resolution, memory and thermal measurements.
3. Remove architectural waste (unneeded Nodes, per-frame polling/allocations, duplicate resources).
4. Fix CPU/GPU bottlenecks identified by captures.
5. Implement streaming and screen-space LOD.
6. Optimise textures, shaders, render passes, transparency and shadows.
7. Add atmosphere/weather at scalable quality levels.
8. Add ADPF/thermal adaptation and frame pacing where supported.
9. Re-run all stress scenes and regression tests after every major change.

### Primary technical references

- Godot 4.4 GPU optimisation: https://docs.godotengine.org/en/4.4/tutorials/performance/gpu_optimization.html
- Godot 4.4 CPU optimisation: https://docs.godotengine.org/en/4.4/tutorials/performance/cpu_optimization.html
- Godot 4.4 MultiMesh optimisation: https://docs.godotengine.org/en/4.4/tutorials/performance/using_multimesh.html
- Godot 4.4 general optimisation/profiling: https://docs.godotengine.org/en/4.4/tutorials/performance/general_optimization.html
- Android GPU/CPU optimisation: https://developer.android.com/games/optimize/optimization-tips
- Android texture compression: https://developer.android.com/games/optimize/textures
- Android memory reduction: https://developer.android.com/games/optimize/memory-reduction
- Android ADPF best practices: https://developer.android.com/games/optimize/adpf/best-practices-adpf
- Android thermal API: https://developer.android.com/games/optimize/adpf/thermal
- Android frame pacing and slow sessions: https://developer.android.com/games/optimize/vitals/slow-session
- Arm Mali GPU optimisation guide: https://developer.arm.com/-/media/Files/pdf/graphics-and-multimedia/Guides/DUI0555C_mali_optimization_guide.pdf
- Vulkan tile-based rendering best practices: https://vulkan.lunarg.com/doc/view/1.4.350.1/mac/antora/guide/latest/tile_based_rendering_best_practices.html

### Evidence and caveats

The cited documentation describes engine/platform capabilities and general best practices. It does not prove that each technique improves this project's specific scene or Galaxy A15 build. Godot 4.4 documentation is used as a concrete reference baseline; verify APIs and renderer behaviour against the exact Godot version selected for production. ASTC support and quality must be checked on the target device and fallback path. MultiMesh reduces draw submissions but lacks per-instance frustum culling, so partitioning is essential. Batching, multithreading, lower tick rates, lower precision and aggressive caching can all make performance or correctness worse if applied without profiling. The authoritative rule remains: preserve simulation correctness, measure the actual bottleneck, apply the smallest targeted change, and rerun visual, physics, memory and thermal tests.


## 20.18 Self-optimisation, safe runtime patching and update architecture

The proposed self-patching capability lets the game diagnose its own performance, tune configurable systems safely and accept small verified resource/content patches. It must not rewrite its executable, download arbitrary native code or mutate authoritative physics while a World is active.

### Three patch layers

**Layer A — automatic runtime adaptation**
- A performance governor samples frame time, CPU/GPU timings where available, memory pressure, streaming stalls and Android thermal signals.
- It adjusts prevalidated settings: internal resolution, cloud/effect resolution, shadow distance/resolution, particle budgets, LOD bias, reflection quality, streaming radius and non-critical update cadence.
- It changes settings gradually with hysteresis and cooldowns, and records whether a change measurably improved sustained performance.
- It preserves simulation correctness. Active flight computers, propulsion, guidance, control surfaces and collision-critical recovery logic never lose required updates because of camera distance or graphics load.
- It may run a short calibration workload on first launch or after a major renderer update, with user consent and safeguards against unnecessary heat.
- It stores device/profile-specific tuning results and provides reset-to-default and manual graphics controls.

**Layer B — signed resource/configuration patches**
- Godot PCK resource packs or validated data bundles can deliver updated scenes, shaders, textures, meshes, audio, vehicle/facility definitions, weather presets and non-executable tuning tables.
- The base installation remains self-contained and playable offline. Optional patches may be downloaded when connected; core gameplay must not depend on a patch server.
- Each patch manifest records patch ID/version, compatible game build, data schema, renderer/features, file list, sizes, hashes, dependencies, provenance and rollback target.
- Verify publisher authenticity with a public-key signature embedded in the app, and verify each file hash. A checksum alone detects corruption but does not prove who published the patch.
- Download to a staging directory. Validate signature, hashes, schema, references, size limits and compatibility before activation. Never overwrite the active pack in place.
- Activate only at a safe boundary such as the title screen or before loading a World, never during launch, staging, landing, catch, orbital transfer or a save transaction.
- Retain the previous known-good patch set. If validation, startup checks or a stability test fails, deactivate the candidate and restore the previous set.
- Keep pack order deterministic and record active pack versions in save metadata. Never silently replace a resource used by an existing World without a migration plan.
- Prefer modular patches over long delta-patch chains. Godot documents that delta encoding can reduce patch size but can increase load time and depends on exact base-pack ordering; periodically consolidate to a clean baseline.
- PCK packs can contain scripts as well as assets. The production patch channel should allowlist approved resource/data types and reject arbitrary third-party scripts.

**Layer C — official application updates**
- Changes to native libraries, engine binaries, Android permissions, the Godot runtime or embedded plugins ship through a normal signed application update.
- For Google Play distribution, follow its update and executable-code rules. Do not download and replace APK, DEX, JAR or native shared-library code outside the Play update mechanism.
- For direct APK distribution, use the normal signed installer/update flow and require explicit user consent. Never silently install or replace the application.

### Self-diagnostic profiler

An optional diagnostics mode can capture frame-time distributions, missed-frame bursts, CPU main/physics/script/worker timings, GPU pass timings where available, draw calls, geometry/overdraw proxies, resident and peak memory, allocation rates, streaming stalls, thermal status/headroom, session duration, renderer, device/GPU/driver identifiers and active patch versions.

Keep summaries compact and bounded. Do not collect personal information, precise location, account identifiers or unrelated device data. Diagnostic upload is opt-in, discloses exactly what is sent and permits local export/deletion. Diagnostics should identify a repeatable bottleneck, not trigger blind generic optimisation.

### Safe optimisation loop

1. Observe a representative workload and identify the dominant bottleneck.
2. Select a preapproved optimisation action for that bottleneck.
3. Apply it through a reversible configuration layer.
4. Compare equivalent rolling windows or run a short repeatable validation workload.
5. Check performance, visual quality, memory, thermal trend and simulation regression indicators.
6. Keep the change only if it produces a stable measurable improvement within visual and physics limits.
7. Otherwise revert automatically and record the failed experiment.
8. Do not run expensive benchmarks continuously during normal play.

Distinguish "setting changed", "improvement observed" and "improvement confirmed over a sustained test". Never claim a speed-up without measurement.

### World integrity, rollback and simulation safety

- All four Worlds remain isolated. Patching must never delete, reset or merge World data.
- Before a schema/content migration, create a verified backup of affected World data. Migrate with versioned, testable transformations; if migration fails, preserve the original save and restore the prior compatible pack set.
- Use atomic activation: write a new active-set pointer only after full validation; retain a last-known-good pointer.
- Provide a safe mode that starts with optional patches disabled if normal startup fails.
- Flight-critical configuration is immutable during an active mission. Changes to engine maps, aerodynamics, mass properties, control laws, collision geometry or catch interfaces require versioned configuration and regression tests, and should apply to a new mission or explicit sandbox edit.
- Never change an active flight's authoritative state merely to recover performance.
- Reject malformed, oversized or unsupported assets safely.

### What may and may not self-optimise

Allowed automatically: graphics settings within user-selected limits, dynamic resolution, LOD bias, streaming prefetch/cache limits, cloud/shadow/reflection/particle budgets, cosmetic effects, non-critical scenery cadence, cache eviction and display-only HUD refresh cadence.

Requires developer patching, regression suites and safe activation: physics integration parameters, propulsion/aerodynamic data, GNC algorithms, collision/catch geometry, save schemas and World simulation rules.

Never automatic: rewriting native executable code, downloading arbitrary native libraries, changing active-flight physics to recover FPS, deleting World data, bypassing Android's package manager/signature model or installing an update without normal platform/user consent.

### User controls

Provide Automatic Optimisation On/Off; Graphics Adaptation Automatic/Manual; maximum visual-quality preference; Thermal Protection On/Off with a clear warning; Stable patch channel by default with an opt-in test channel; patch history and rollback status; diagnostics Off by default with local-only or opt-in sharing; and reset optimisation profile/clear nonessential caches.

Explain changes plainly, e.g. "Cloud rendering reduced one step because sustained GPU frame time exceeded target." Do not claim the game "repaired itself" when it merely changed a setting.

### Android and Godot implementation notes

- Godot supports loading additional PCK/ZIP resource packs at runtime and exporting patch packs. Test this with the selected engine version and Android export template.
- Load packs early enough that resources/scenes are not already preloaded from the old pack. Isolate resource paths to avoid accidental overrides.
- PCK packs may contain executable scripts; do not treat a PCK as inherently safe. Restrict production patches to allowlisted resources/data and verify publisher signatures.
- Use Android ADPF thermal/performance signals where supported, combined with in-engine profiling. Scale individual settings gradually rather than making drastic preset jumps.
- If Google Play is selected, use its normal application and asset-delivery/update mechanisms as appropriate. Play Asset Delivery is a possible later option; the current product preference remains a self-contained offline installation unless distribution/size needs justify asset packs.
- Confirm Android storage behaviour, app-private patch directories, signature handling and resource-pack loading on the actual target device before implementation.

### Primary technical references

- Godot — PCK packs and patches: https://docs.godotengine.org/en/stable/tutorials/export/exporting_pcks.html
- Godot — runtime file loading: https://docs.godotengine.org/en/stable/tutorials/io/runtime_file_loading_and_saving.html
- Android — ADPF overview: https://developer.android.com/games/optimize/adpf
- Android — ADPF best practices: https://developer.android.com/games/optimize/adpf/best-practices-adpf
- Android — Thermal API: https://developer.android.com/games/optimize/adpf/thermal
- Google Play — Asset Delivery: https://developer.android.com/guide/playcore/asset-delivery
- Google Play — policy on app self-updates/executable code: https://support.google.com/googleplay/android-developer/answer/16559646

### Acceptance criteria

- Automatic graphics adaptation uses measured conditions and remains bounded by player preferences.
- All automatic changes are reversible.
- Resource patches are signed, hash-verified, compatibility-checked, staged and rollback-capable.
- Patches activate only at safe boundaries and cannot corrupt an active World or mission.
- Physics/GNC changes are versioned and regression-tested, not self-tuned opportunistically.
- Native executable updates use the platform's normal signed update mechanism.
- The base game remains playable offline.
- Every claimed optimisation is supported by before/after measurements on representative hardware.


## 20.19 Realism with accelerated ground operations

The game should preserve physically coherent vehicle behaviour while avoiding unnecessary real-time waiting. The governing principle is **Realistic Simulation, Accelerated Operations**: realism belongs in the flight and systems model; routine preparation and mechanical animations must respect the player's time.

### Operation time modes

Provide three user-selectable behaviours for eligible ground operations:
- **Real-time:** full-duration operation and animation.
- **Accelerated:** operation and its visual presentation run at a configurable faster rate.
- **Skip:** resolve the operation immediately to its valid completed state, with a concise status summary.

Apply this consistently to propellant loading, tank conditioning/pressurisation where modelled, chopstick and tower-arm movement, countdown holds/countdowns, vehicle transfer between VAB/integration/launch locations, recovery securing, inspection, servicing and turnaround. Allow a global preference and per-operation override. The default should favour an engaging pace without making important events feel weightless.

Time compression must not bypass state validity. Skipping a refuelling animation does not create propellant if supply, connection, capacity, temperature or pressure conditions are invalid. Skipping a tower movement does not permit collision or an unsafe catch configuration. A damaged vehicle remains damaged after a skipped turnaround. Any operation with a meaningful hazard, failure or player decision can pause for confirmation or resolve as a failed/aborted operation with a clear explanation.

Simulation time and presentation time must be separated. An animation may be accelerated or omitted without fast-forwarding the live flight simulation or changing vehicle physics. If the player explicitly accelerates a safe ground operation, update its underlying operation state consistently and deterministically. Do not allow operation acceleration to skip safety interlocks, consume no resources, or create impossible state transitions.

### VAB-to-pad workflow

The VAB/vehicle design workflow should be a practical sandbox interface, not a mandatory transporter-driving minigame. Players can configure and save a vehicle, choose its integration/launch destination, and issue a transfer command. The vehicle can appear at the destination after a short transition or optional accelerated transport presentation. Preserve meaningful integration compatibility, facility occupancy, servicing state and configuration constraints. Manual transporter driving may be a later optional activity, never a required step for ordinary play.

### Acceptance criteria
- Routine ground tasks can be completed without waiting through every animation.
- Real-time, accelerated and skip options are consistent across supported operations.
- Skipping affects presentation/time-to-completion only; it cannot grant resources, erase damage or bypass constraints.
- VAB-to-pad transfer does not require the player to drive a transporter.
- Flight physics and autonomous stage operation remain independent of ground-operation time settings.

## 20.20 Mobile flight-control interface and autopilot nudging

The primary flight-control UI must be designed for touchscreens first. It should provide precise, predictable control without requiring a physical keyboard or gamepad. The control mapping is **mode-dependent**: the same touch sliders remain familiar, while the selected control mode defines whether they command actuators or adjust autopilot targets.

### Core touch controls

- **Throttle slider:** continuous throttle command with a clearly visible numerical percentage and optional fine-step nudge buttons. Include a distinct engine start/stop or cutoff control; do not hide emergency actions inside a slider gesture.
- **Pitch, yaw and roll controls:** touch sliders or compact directional controls with a visible centre/deadband and configurable sensitivity. Include fine-adjustment nudges and a one-touch return-to-neutral/hold function.
- **Attitude/flight reference:** central attitude indicator or 3D orientation cue, with target versus actual attitude clearly distinguished in Assist mode.
- **Control feedback:** show command value, measured response, active limits and whether an input is being limited by actuator authority, aerodynamic authority, engine gimbal, structural envelope or autopilot constraints.
- **Touch safety:** large targets, spacing, safe-area margins, optional left/right-handed layout, adjustable control scale and no accidental overlap with camera gestures. Critical shutdown controls require deliberate press-and-hold or a clear confirmation.

### Three control modes

1. **Manual:** sliders issue direct pilot commands to the relevant control systems. Stabilisation may be separately enabled as an explicit aid, but the UI must not silently reinterpret direct commands as trajectory targets.
2. **Assist:** autopilot retains stabilisation and constraint management. Slider movement nudges the commanded target or requested control input (for example attitude target, heading, roll target or throttle request) within configured limits. The HUD shows target and actual state, and indicates when the computer is limiting or rejecting a request.
3. **Autopilot:** the flight computer executes the active guidance profile. Player sliders do not directly fight the actuators; they adjust permitted mission targets or setpoints only when the relevant autopilot mode exposes them. Otherwise the controls are visibly inactive with a reason. A clear takeover action returns control to Manual.

### Control architecture and safeguards

- Separate raw touch input, pilot command, autopilot target, guidance output, actuator command and measured vehicle response.
- Use explicit command arbitration so Manual, Assist and Autopilot cannot issue conflicting commands to the same actuator.
- Apply deadbands, sensitivity curves, rate limits, command ramping and anti-windup where appropriate.
- Respect actual control authority and vehicle configuration. An attitude target is not a guarantee that the vehicle can achieve it.
- Assist mode should nudge the target state rather than repeatedly overwrite autopilot output. The autopilot must replan around the new target and current fuel, damage, atmosphere, trajectory and actuator limits.
- Make mode transitions explicit and predictable. Show a short status confirmation when authority changes; never pause the simulation during a handoff.
- Preserve independent control computers for Starship and Super Heavy. Switching the player between stages hands the previous stage back to its own current-state autopilot.
- Provide configurable control profiles and an option to disable individual axes. Gyro/controller support can be added later without changing the command architecture.

### Acceptance criteria
- Identical slider gestures have documented, predictable meanings in each mode.
- Assist nudges alter targets without fighting the stabilisation loop.
- Manual takeover is immediate and does not teleport or reset the vehicle state.
- Autopilot limits and rejected commands are visible to the player.
- Touch controls remain usable during high workload and do not conflict with camera input.

## 20.21 Individual Raptor engine control and visualisation

Provide a configuration-aware engine panel showing each installed engine in its actual position. Do not assume every vehicle or historical configuration has the same engine count or arrangement.

### Engine diagram and state

- Generate the diagram from the active vehicle's engine layout/configuration data, including stable engine IDs and position/orientation.
- Show each engine's state independently: unavailable, ready, starting, running, commanded shutdown, failed to ignite, degraded, flameout or damaged, as applicable to the simulation model.
- Show per-engine commanded throttle and measured/estimated thrust where available. Chamber pressure, temperature, turbomachinery and other values must only appear when the model actually simulates them; do not fabricate detailed telemetry.
- Selecting an engine opens its component detail, condition, fault history, control availability and relevant measurements.
- Display engine-out/asymmetric-thrust effects and any autopilot compensation status.

### Controls and safeguards

- Individual engine cutoff must be available for sandbox experimentation and emergency control.
- Require deliberate press-and-hold or a confirmation step for destructive/mission-critical actions; provide an optional advanced setting for experienced players.
- Provide clearly separated controls for start selected, shut down selected, start available configured sequence and shutdown all. Do not conflate shutdown with permanent failure.
- Engine restart availability depends on vehicle/engine state, ignition limits, propellant/feed conditions and the configured simulation model.
- The flight model must propagate an engine shutdown or failure into total thrust, torque, mass flow, centre-of-mass/inertia evolution, control authority, fuel use, thermal state and autopilot feasibility.
- The autopilot may compensate only within real simulated limits; it must not magically replace lost thrust.

## 20.22 Raptor visual, plume and audio direction

Raptor presentation should feel powerful and mechanically credible. The target is a distinctive, high-energy engine and plume, not a permanently oversized fantasy flame.

### Engine asset direction
- Model recognisable nozzle, chamber, plumbing, actuators, mounts, thermal discolouration and generation-specific details to the level supported by public reference material.
- Separate engine generations/configurations as data-driven visual variants. Do not imply every Raptor generation is visually or mechanically identical.
- Use physically plausible metallic and ceramic materials, controlled reflections and close-up detail LODs.
- Keep engine geometry, animation and shader cost within the Galaxy A15 budget. Use instancing/mesh reuse for repeated components where appropriate.

### Plume and environment
- Plume appearance responds to engine type, throttle, atmosphere, altitude, pressure regime and camera exposure.
- Use layered bright core, expanding exhaust, heat shimmer, atmospheric interaction, ground dust/steam and light contribution where appropriate.
- Shock-cell/diamond structures may appear when physically appropriate to the nozzle/ambient pressure relationship; do not show them as a universal decorative pattern.
- Ground interaction should respond to distance, surface material, water/deluge, structures and wind. Avoid a single generic smoke cloud.
- Protect vehicle detail from exposure clipping. Provide quality tiers for plume particles, volumetrics, reflections and ground effects.

### Audio
- Build a layered engine sound with low-frequency body, broadband roar, combustion/mechanical texture and environment-dependent reflections. Use original recordings or licensed/synthesised sound; do not imply a perfect reproduction of a real Raptor recording unless a verified source and rights exist.
- Mix engine count, throttle, distance, occlusion, camera position and atmospheric propagation. Provide a phone-speaker-safe mix and headphone option.
- Use batched/layered audio and bounded emitters rather than dozens of high-cost full-quality sources on the target phone.
- External engine sound must not travel through vacuum. Internal structure-borne vibration, suit/craft audio and radio communications are separate presentation channels.
- Engine audio and visual effects are presentation systems driven by the authoritative engine state, never the source of engine simulation.

## 20.23 Original brand identity and visual UI system

The project should have the cleanliness, discipline and visual confidence associated with high-quality aerospace interfaces while maintaining a clearly independent identity. The aim is not to imitate SpaceX's logo, wordmark, typography, livestream package or exact layout.

### Identity principles
- Original geometric symbol paired with a custom wordmark/title treatment; the symbol must also work alone as the launcher icon, loading mark and small telemetry glyph.
- Retain the project's heat-shield/tessellating geometric motif as a source of identity, but simplify it into a legible mark rather than relying on a decorative field of tiles everywhere.
- Graphite/near-black surfaces, white/silver typography and a restrained signal-orange accent. Orange indicates selected state, warning or key event; it is not a universal highlight colour.
- Strong typography hierarchy, deliberate spacing, alignment, thin dividers and simple geometry. Monospaced numerals for telemetry; highly legible sans-serif for labels and headings.
- Avoid gratuitous glow, excessive gradients, decorative glass effects, dense borders, oversized branding and unnecessary animation.
- Do not use SpaceX's wordmark/X symbol or NASA insignia. Do not reproduce a proprietary webcast screen. Third-party fonts and graphic assets require licence checks.

### Shared design system
Define reusable tokens for colour, type scale, spacing, corner radius, line weight, icon geometry, animation duration, warning/error states and touch target sizes. The title screen, VAB, flight HUD, engine panel, broadcast overlay, diagnostics and settings must feel like parts of one product.

## 20.24 Cinematography, camera direction and broadcast presentation

A separate research and design specification is maintained in [Cinematography and Camera Direction Study](CINEMATOGRAPHY_AND_CAMERA_DIRECTION_STUDY.md). It studies public launch coverage and feature-film cinematography, including *First Man*, *Apollo 13* and *Gravity*. The key principle is that cinematic presentation observes the simulation; it must never script or alter flight physics.

### Camera modes
- **Adaptive follow (default):** auto-frame the selected vehicle using predicted motion and damped tracking, with immediate manual override.
- **Manual:** full pan/orbit/zoom and target selection.
- **Cinematic director:** optional event-aware shot selection and camera choreography.
- **Broadcast / mission-control:** multi-camera event coverage with telemetry and concise callouts.
- **Engineering review:** fixed camera sources and slow-motion event windows for inspecting what happened; not a career or progression replay system.
- **Vehicle-mounted cameras:** configuration-valid exterior, engine, flap, aft and forward views.

Camera selection is independent of which vehicle the player controls. The player may fly one stage while viewing the other. Manual camera override must always be available.

### Camera network and shot language
- Use fixed pad/tower/landing-zone cameras, long-lens tracking cameras, selected high-speed cameras and vehicle-mounted views.
- Trigger high-speed camera capture around defined events where useful; use slow motion only to clarify short mechanical or aerodynamic events.
- Build event-aware shot grammar for countdown, ignition, liftoff, Max Q, staging, boostback, re-entry, landing flip, tower approach and catch.
- Use wide establishing views for geography, tracking views for trajectory, detail views for mechanisms and an uninterrupted master view for staging and catch.
- Maintain screen direction and spatial orientation across cuts. Automated cuts must add information and must never interrupt active manual control.
- Provide a stable camera feed when a source is obscured, damaged or unavailable; do not pretend every camera can see through structures.

### Film-language influences
- *First Man*: intimate documentary framing and tactile, constrained capsule/ground views contrasted with open, composed planetary imagery.
- *Apollo 13*: procedural realism, credible interior viewpoints and instrumentation integrated into the environment.
- *Gravity*: previsualised continuous camera movement and strong spatial continuity in zero-g/orbital scenes.
- Documentary and large-format traditions: purposeful observation, wide-to-tight shot progression, restrained movement and scale communicated through composition rather than constant effects.

These are technique studies, not instructions to copy any film's exact shots, grade, music or protected imagery.

### Lighting, sound and performance
- Use motivated sunlight, pad floodlights, practical industrial lighting, physically credible stainless reflections and controlled plume exposure.
- Space scenes use a dominant solar direction and hard shadow logic; avoid studio-like omnidirectional fill.
- Cinematic post-effects (shake, motion blur, depth of field, grain, lens flare) are restrained, optional and independently configurable.
- Sound design preserves dynamic range and environmental propagation. Engine roar, alarms and radio callouts have separate priorities. External engine sound does not propagate through vacuum.
- On Galaxy A15, use one active high-quality camera feed and low-cost/sequential alternatives rather than rendering many full-resolution feeds simultaneously. Camera logic is event-driven and separate from physics.
- Provide reduced-motion settings, fixed-horizon option and no-shake mode. HUD and flight controls remain readable and responsive in every camera mode.

### Acceptance criteria
- Cinematic director never changes authoritative vehicle state or flight-control commands.
- Camera override is immediate; critical manual controls cannot be interrupted by automatic cuts.
- Staging and catch can be watched in a continuous master shot.
- Shot selection is event-driven and information-led, not random.
- Cinematic effects are optional and do not obscure vehicle/telemetry.
- Audio propagation follows the environment and remains performant on the target device.



## 20.25 First Godot prototype implementation status (5 December 2026)

The repository now contains a separate Godot 4.4.1 prototype under [godot/](../godot/). This is an implementation milestone, not completion of Stage 0 or Stage 1.

### Implemented in source
- Godot project configuration pinned to a known 4.4.1 release for CI validation; Compatibility/OpenGL renderer selected provisionally for the prototype only.
- Procedural test environment with a ground collision boundary, launch pad, directional sunlight and sky.
- A procedural low-poly cylindrical test vehicle with a capsule rigid-body collision shape, engine nozzle cluster and throttle-driven placeholder plume meshes.
- A gameplay-tuned configuration file separating test mass, engine thrust, aerodynamic coefficients and control tuning from code.
- A basic force model for gravity (Godot physics), exponential atmospheric-density approximation, quadratic drag and summed engine thrust.
- Manual direct-torque controls, Assist angular-rate nudging and an Autopilot vertical-attitude hold demonstration.
- Touchscreen HUD sliders for throttle, pitch, yaw and roll; mode selector; telemetry; guarded master engine shutdown confirmation.
- A damped adaptive follow camera.
- Initial headless regression tests for atmosphere, drag scaling, thrust summation, thrust-to-weight and vertical-hold correction.
- A dedicated GitHub Actions workflow to import/parse the Godot project and run those tests.

### Explicit limitations
- This is a generic gameplay test vehicle, not an accurate historical Starship configuration. Its 1,200,000 kg mass, 2.25 MN per-engine thrust, aerodynamic coefficients, engine positions and control gains are explicitly game-tuned placeholders.
- The first model is not yet a complete six-degree-of-freedom, mass-varying, propellant-fed engine/vehicle simulation. It does not yet model tank/feed dynamics, changing mass/inertia, detailed aerodynamic moments, gimbal geometry, flap aerodynamics, engine transients, thermal loads, failure propagation or orbital mechanics.
- The plume is a low-cost placeholder visual, not a physically calibrated exhaust simulation. Engine audio is not yet implemented.
- The current Android APK is still the native Kotlin title-screen and diagnostics app. The Godot prototype is not yet embedded or exported into that APK.
- No Galaxy A15 device performance or touch usability claim is made until the user installs and tests an integrated build.

### Next engineering gates
1. Get the Godot headless workflow green and fix all parser/test issues.
2. Add deterministic fixed-step model tests and explicit physics/control bounds.
3. Replace the placeholder vehicle with data-driven vehicle/engine configuration and component states.
4. Implement fuel mass flow and changing mass properties before claiming powered-flight fidelity.
5. Integrate Godot Android export/runtime into the existing app and retain diagnostics, title screen and Worlds entry point.
6. Install and profile on the Galaxy A15; do not infer device performance from desktop CI.


## 20.26 First 3D test flight, landing autopilot and atmosphere implementation (5 December 2026)

The Godot test scene now contains a low-poly Starship-inspired test vehicle and a first usable vertical flight-control demonstrator.

### Implemented source features
- Procedural 3D vehicle with hull, nose cone, dark lower heat-shield band, four simplified flaps, tank seams, six generic nozzles and placeholder throttle-driven plumes.
- Manual, Assist and Autopilot flight modes, with touch sliders for throttle, pitch, yaw and roll.
- Assist mode maps attitude slider commands to angular-rate targets with damping.
- Autopilot attitude hold keeps the vehicle upright.
- Automated vertical test profile: powered ascent to approximately 180 m, short altitude hold, then powered descent and low-speed touchdown.
- Independent Auto Land request from an airborne state.
- Individual engine state controls, guarded master engine shutdown and vehicle reset.
- Live atmosphere controls for sea-level density, exponential scale height, gravity, wind speed and wind direction.
- Atmosphere settings affect density/drag, air-relative wind and rigid-body gravity. A basic fog response follows density.
- Telemetry displays altitude, speed, vertical speed, throttle, thrust, propellant, engine count, mode, air density and gravity.

### Verification added
- Flight-model tests cover atmospheric wind and vertical controller/landing profile calculations.
- Scene smoke test checks that the rigid-body vehicle actually lifts under powered thrust in the 3D physics scene.
- Automated flight test exercises ascent, altitude hold, landing state transitions, atmosphere setting application and reset.
- A deterministic closed-loop vertical profile test uses the same autopilot controller and simplified thrust/drag/mass-flow equations to verify that it reaches the configured low-speed touchdown envelope.
- Godot headless CI import, flight-model, scene smoke, automated flight and four-World persistence tests passed at commit `29b71adc1194b0638dbce9d0bcb6dd9c2afc4e28` before the latest Android export workflow changes. Re-run after final changes remains required.

### Explicit scope boundary
This is not yet a complete six-degree-of-freedom Starship flight model. It does not have accurate vehicle inertia/mass distribution, full aerodynamic coefficients and moments, engine transient/gimbal models, tank/feed/slosh physics, hypersonic heating, thermal protection damage, horizontal landing guidance, orbital mechanics or real Starship engine layouts. The test vehicle's mass, propellant, thrust, Isp and engine geometry are gameplay placeholders. The plume remains a placeholder visual and engine audio is not implemented.

### Android test packaging
A separate ARM64 Android debug export preset and GitHub Actions workflow have been added to publish the Godot test scene as a standalone APK. It uses a distinct package ID from the original Kotlin menu/diagnostics APK. The first export workflow attempt exposed a removed Android SDK `tools` package in setup-android v3; the workflow was changed to v4. APK availability is not confirmed until that new run succeeds and publishes its artifact. This is separate from merging Godot into the Kotlin app.


## 20.27 Standalone Android flight-test APK published (5 December 2026)

The separate Godot Android export pipeline has succeeded. The ARM64 debug APK was exported, signed and verified; package metadata was checked with Android build tools.

- Workflow run: [Godot Android Flight Test APK](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47514416403)
- Artifact name: `starship-flight-test-android-arm64-beta`
- Package ID: `com.selfbot.starshipflightsimulator.flighttest`
- Version: `0.2.0-beta`, versionCode 2
- Target SDK: 34
- APK size: 27,014,729 bytes
- APK SHA-256: `e95a65accbeec9cdc03a2dc5864d64f5bfc5d9da5101070007bd252ceae6bf31`

The Android APK is a standalone Godot test app, not a merge into the original Kotlin title-screen/diagnostics app. The build was CI-exported and signature-verified; it has not yet been installed or manually tested on the Galaxy A15 5G. Device performance, touch layout, graphics correctness and real-time autopilot flight/landing remain user/device verification gates.


## 20.28 Flight-deck camera, flight planning, time warp and V3 exterior pass (5 December 2026)

This pass extends the standalone Godot Android flight test. It does not mark the full Starship Flight Simulator or Stage 0/1 complete.

### Implemented in source / CI build pipeline
- Landscape-only Godot Android export configuration.
- Orbital camera offsets and camera-up vector are derived from the Starship body basis, so the camera follows the vehicle's attitude through bellyflop and flip rather than assuming a world-upright ship.
- Double-tap on the unobstructed main screen resets orbital camera yaw, pitch and distance. A minimum orbit distance preserves the complete 52.1 m ship envelope in frame.
- Ship controls are hidden behind a Ship Settings toggle by default; the normal flight view retains telemetry and clear plume visibility.
- Manual throttle override remains live during autopilot; flight guidance still owns the phase and attitude controller. A hand-back control restores automatic throttle.
- Flight planner exposes a suborbital tower-return profile and an experimental orbital insertion/coast profile, target altitude and an inclination/heading input.
- Orbital prototype adds Earth-centred inverse-square gravity, radial ascent, a gradual gravity-turn attitude target, tangential velocity insertion, circular-orbit speed target, one-period coast tracking and a re-entry request.
- Time-warp popup exposes 1×/2×/5×/10× and event fast-forward to MECO, orbital insertion, full orbit, re-entry, flip, landing and catch. Event fast-forward returns to 1× at the target phase.
- Licensed Starship Block 3 exterior model is fetched and simplified during CI rather than stored as a large binary in the source tree. The imported hull is aligned to the 52.1 m × 9 m public envelope; procedural flaps, Raptor assemblies and plume nodes remain independent and animated. A procedural hull fallback remains available.
- Pause menu now includes in-app CC BY 4.0 attribution for the exterior asset.

### Important validation boundary
- The orbital profile is a first point-mass/rigid-body prototype. It has not yet been demonstrated to reach a stable orbit with a realistic fuel margin, complete a full orbit, or perform a safe re-entry/return. It is not a replacement for the missing Super Heavy stage and full launch-stack simulation.
- The 1,200 t orbital propellant load is a public-capacity assumption used for this experiment; the 120 t dry mass, 2.25 MN per-engine thrust, 330 s Isp and several engine/aero parameters remain simplified gameplay inputs.
- The CC BY exterior model is community-made visual reference geometry, not SpaceX CAD. Raptor, flap and booster meshes from that asset are hidden where the simulator has independent procedural assemblies. No final SpaceX broadcast-render fidelity or Galaxy A15 frame rate is claimed.
- Android asset download/import, touch camera reset, pause/settings layout, throttle override, time warp, full orbital flight and the public debug-folder action all require a fresh APK install and device test.

### Next gates
1. Get Godot parsing, scene smoke tests, flight-model tests and Android APK export green with the external model asset included.
2. Inspect the imported exterior at multiple camera angles; fix any GLB hierarchy, scale, texture or flap overlap issues.
3. Test double-tap camera reset, pinch zoom, landscape locking and control visibility on the Galaxy A15.
4. Run repeatable suborbital recovery tests and record full debug logs.
5. Validate orbital insertion/fuel reserve analytically and in integrated flight before presenting it as a successful orbit feature.
6. Build a physically separate Super Heavy booster, hot-staging sequence, booster return and booster/Ship Mechazilla recovery loop.
7. Continue toward the four-World sandbox, historical vehicle configurations, component damage/repair, orbital logistics/refuelling and launch-site network already specified above.

### Four-World runtime integration update

The standalone Godot app now starts at a main-menu selector with exactly four persistent Worlds. Each slot uses the existing checksummed, atomic WorldStore and persists its own current Ship state, propellant/engine status, flight plan/orbit state, atmosphere and camera. Saves occur on major flight events and controls, every 30 simulation seconds, and on pause/menu/background/normal close. Switching Worlds saves the outgoing slot before loading the incoming slot. Exiting to menu preserves the current flight state.

This is the first runtime integration of the four-World architecture, not completion of the full sandbox network. Facility editing, barges, multiple vehicles, damage/refurbishment, logistics, orbital depots, mission systems and historical site activity remain future gameplay gates. See [WORLDS_RUNTIME_PERSISTENCE.md](WORLDS_RUNTIME_PERSISTENCE.md).

### Launch-site runtime selection

The flight planner now selects Starbase or Kennedy/Cape Canaveral. Each World persists its selected site. Kennedy loads a low-poly VAB landmark and a static Artemis/SLS stack as distant scenery, while the active Starship pad and Mechazilla tower remain a separate flight facility. The site switch moves the complete local launch environment and recovery target together. This is a visual/site-selection prototype; it is not a geospatially accurate KSC layout or NASA/SpaceX operations simulation.

## 20.29 Historical vehicle, true-scale site network and V4 tower scope (5 December 2026)

This is an additive scope requirement for the full demo. It does not claim the listed vehicles, facilities or V4 study are already implemented.

### Historical vehicle library
- Include Starhopper; early Mk articles; SN1–SN19; Ship 20 onward; fractional/test articles; and the latest numbered ship/booster articles represented by the maintained catalogue.
- Preserve article identity and historically correct external configuration. Distinguish flight-proven, ground-test-only, incomplete, scrapped, destroyed, retired and unbuilt articles.
- Include individual historical profiles for Starhopper's 20 m and 150 m hops, SN5/SN6 150 m hops, SN8's 12.5 km flight, and the approximately 10 km SN9/SN10/SN11/SN15 profiles.
- Include integrated V1, V2 and V3 ship/booster configurations and the applicable engine, flap, grid-fin, hot-staging and tank geometry differences.
- The initial data foundation is in data/vehicles/historical_ship_catalog.json. It is a catalogue seed and must be reconciled against primary flight records and the current serial directory before each release.

### Actual scale
- Set 1 Godot world unit = 1 metre and use SI internally.
- Measure or validate every ship, booster, engine, flap, grid fin, pad, tower, catch rail, chopstick, VAB landmark, ground support item, payload and recovery vessel against a reference envelope.
- No hidden model scaling to make camera shots, landing or catch geometry easier.
- Keep unknown dimensions null. Explicitly label reconstructed or estimated dimensions and retain uncertainty.
- Collision geometry and catch envelopes must use the same dimensions as visible models.

### Location and recovery network
- Include historic Boca Chica Suborbital Pad A; Starbase orbital Pad A and Pad 2; separate Starbase catch towers; Massey's test site; production/Mega Bay complex; McGregor engine test site; Kennedy LC-39A and VAB; the separate requested Kennedy/Cape Canaveral Starship facility; Cocoa historical construction context; and mission-dependent ocean splashdown/recovery areas.
- Separate launch pads, static-fire/test sites, manufacturing locations, landmarks, booster catch towers, ship catch facilities, splashdown zones and simulated future infrastructure.
- Do not represent a proposed or game-invented facility as operational real-world SpaceX infrastructure.
- Location seed: data/facilities/starship_location_catalog.json.

### V4 future scale study and tower
- Add a separate V4 scale-study vehicle, provisionally 61 m ship + 81 m booster = 142 m stack at 9 m diameter, all marked ESTIMATED and not a confirmed flown/operational configuration.
- Design a distinct taller V4-compatible catch tower. Derive tower height, carriage travel, chopstick elevation/opening envelope, catch-rail geometry, service access and structural clearances from the estimated V4 stack and catch-point locations.
- Do not scale up the existing tower mesh by a visual multiplier. The V4 tower is a separate engineering study with uncertainty, not an asserted accurate SpaceX design.
- A tower/vehicle combination is catch-compatible only after collision, clearance, load-envelope and dynamic tests pass.

### Asset and licence gate
- KSP asset conversion is allowed as an offline pipeline only. A KSP .mu model can be considered for Blender import and GLB/glTF conversion; no Unity/KSP runtime DLL or plugin dependency ships in the Godot app.
- Project StarCraft art is CC BY-NC-SA 4.0 (attribution: Project StarCraft by KAESA) and is usable only if distribution remains non-commercial and complies with ShareAlike. Its plugin code is MIT, but is not a Godot runtime component.
- Starship Launch Expansion is a candidate with MIT metadata; verify the exact release's licence and any bundled third-party assets before use.
- Procedural Tiled Heatshields is a candidate MIT source; verify the exact revision before adaptation.
- SEP art assets are excluded unless explicit permission is obtained.
- Every used item must have creator, source, version/hash, exact licence, modifications, conversion provenance and attribution in the in-game credits and repository.
- See ASSET_LICENSE_AND_SCALE_PIPELINE.md.

### Source notes
- SpaceX launch history and Starbase/LC-39A site context: https://www.spacex.com/launches/starship-flight-1
- SpaceX's official SN9 and SN15 flight descriptions: https://www.youtube.com/watch?v=_zZ7fIkpBgs and https://www.youtube.com/watch?v=z9eoubnO-pE
- Community vehicle dimensions are reconstructed, not official CAD: https://github.com/spacecraft-models/starship/blob/main/dimensions.md
- V4 dimensional comparison is an estimate and must not be promoted to confirmed configuration data: https://www.nationalacademies.org/cdn/materials/a1f3af75-9ea8-40f0-a966-3ae70c7112e0


## 20.30 Multi-vehicle selection, camera adaptation and dual capture bays

The simulator must support swapping between vehicle instances and variants without rebuilding scenes or hard-coding one vehicle silhouette. A data-driven vehicle registry is defined in `data/vehicles/vehicle_profiles.json`. It covers individual Ship/booster profiles, full stacks, HLS and a Falcon-derived narrow recovery test article. The selector must support single-vehicle, two-stage-stack, vehicle-pair and saved-World contexts. Every spawned instance receives a stable identity and its own saved state. Switching a live vehicle must require an explicit store, controlled despawn or active-control handover; no flight state may be silently discarded.

Camera framing is profile- and mesh-bound-driven. On every selection, the camera recomputes framing using measured visual/collision bounds, overall height, maximum width, fin/flap sweep, plume extent and capture-pin span. Preserve full 360-degree horizontal orbit, broad vertical orbit, smooth pinch zoom, one-finger drag, double-tap recenter, sensitivity settings and immediate manual override for every vehicle family. Never assume a single 52 m Starship framing distance works for the 61 m estimated V4 Ship, 142 m estimated V4 stack, 50 m HLS or 42.6 m narrow Falcon-derived booster.

Two independent capture bays are required on opposite sides of a suitable tower: Bay A has a wide Starship/Super Heavy arm pair; Bay B has a smaller Falcon-derived arm pair. Each pair has independently driven opening width, closing speed, elevation/travel, contact pads, swept-volume checks, actuator limits and structural/load envelopes. Vehicle profiles specify compatible capture systems and measured contact geometry. Arm width is calculated from the actual capture-pin span plus clearance and safety margin, not just body diameter. The arms must not collide with each other, the vehicle, tower or moving carriage. A capture is successful only through actual physics contact, acceptable relative velocity/alignment and valid structural loads. No snapping, teleporting or artificial velocity cancellation.

The Falcon-derived narrow booster with nose-cone test article is a simulator-only recovery experiment, not a claim that a standard Falcon Heavy booster has a nose cone in this configuration or is operationally caught by a tower. The real Falcon Heavy side core is based on a Falcon 9 first-stage core; SpaceX publishes a 3.7 m diameter and 42.6 m first-stage length in official vehicle materials. The custom test article's overall dimensions must be taken from its imported model and labelled INFERRED/ESTIMATED until verified.

HLS is a distinct lander configuration, not a Starship Ship skin. NASA material describes it at approximately 50 m tall and 9 m diameter; its lunar landing legs, elevator, crew/cargo geometry and mission systems differ from an Earth-return Ship. It should use dedicated camera bounds and lunar mission/camera presets. Do not offer tower catch by default unless a user deliberately enables a clearly labelled experimental scenario.

**Acceptance tests:** switch among all supported vehicle profiles without stale geometry or lost state; verify camera framing and all gestures on each family; validate 9 m and 3.7 m capture systems at min/max width; prove no cross-bay interference; and demonstrate physical catches with contacts, relative motion and structural loads. V4 remains estimated and HLS/Falcon catch scenarios remain explicitly optional/simulated.


## 20.31 Mandatory pre-flight vehicle preview and route-planner flow

Every flight must start with a dedicated vehicle-selection screen. Once a Ship, booster, stack, lander or test article is selected, the screen presents a full-vehicle estimation render before the player proceeds. The render must show the complete selected configuration—not a cropped thumbnail—with adaptive framing based on the profile dimensions and the imported model's measured bounds. It must accommodate the taller estimated V4, complete two-stage stacks, HLS landing-leg geometry and narrow Falcon-derived test articles. The camera may offer orbit and zoom, but must retain a one-tap full-vehicle recenter/framing action.

The preview panel displays the selected vehicle/variant name, role, principal dimensions and evidence classification. Confirmed/published, reconstructed, estimated, inferred and simulator-only data must remain visibly distinct. If a model has not yet been imported, use a clearly labelled procedural silhouette/estimation render based on the available profile data; never show a blank preview or imply that a placeholder is a finished asset.

The mandatory navigation sequence is:

1. **Vehicle selection:** choose an individual vehicle, a two-stage stack, a vehicle pair or a saved-World vehicle instance, subject to compatibility.
2. **Full-vehicle preview:** inspect the selected configuration and verify its identity, dimensions and evidence status. Changing the selection refreshes the render and all displayed metadata.
3. **Route planner:** configure the launch/recovery location, mission profile, destination, waypoints, heading/inclination, target altitude and vehicle-specific constraints. The exact selected vehicle profile is carried into the planner.
4. **Flight confirmation and spawn:** show the final vehicle/route summary, then spawn only after explicit confirmation.

Back navigation from the route planner returns to the preview while preserving the selected vehicle and its configuration. For a two-stage mission, show the complete stack in the main render and provide a stage-inspection option for Ship and Super Heavy. The player must not accidentally change a stack mission into a single-stage flight while inspecting a component. A selected saved-World vehicle must retain its instance identity and state; selecting a new configuration must not silently overwrite or despawn a live vehicle.

**Acceptance criteria:** all flight-start entry points enforce Vehicle Select → Full Preview → Route Planner → Flight Confirmation; every supported vehicle profile is fully visible without clipping; variant changes refresh geometry and evidence labels; navigation preserves state; route planning receives the exact selected profile; and no vehicle is spawned before final confirmation.


## 20.32 Satellite catalogue, payload manifest and physical 3D integration

The route planner must let the player choose a mission-suitable satellite, carry one or more satellites aboard the selected rocket, or use a satellite already present in the active World. Satellite selection is an explicit payload-manifest stage within mission planning, not a separate decorative menu. The player can also choose a no-payload mission.

### Satellite catalogue and 3D models

Each satellite is a data-driven payload profile with a stable ID, name/type, mission purpose, dimensions, mass, centre of mass, bounding volume, deployment envelope, mounting interface, separation interface, power/propulsion details where simulated, orbit requirements, compatible carriers and evidence status. Examples may include small CubeSats, microsatellites, larger communications/observation spacecraft and multi-satellite rideshare groups. These are catalogue categories, not claims that every real spacecraft is automatically available as a licensed model. Unknown dimensions or performance remain unknown; estimated values are labelled.

Every payload must be represented as a physical 3D object. Use verified, redistributable models where available; otherwise use a clearly identified procedural placeholder with the correct data-driven dimensions and interfaces. Render bounds and collision geometry must be checked independently. Visual models must not determine mass or physical capability implicitly.

### Stands, adapters and deployment hardware

Satellites may require dedicated support and integration hardware. The reusable 3D hardware library must include, as applicable:

- Payload stands, handling cradles and integration fixtures for ground preparation and inspection.
- Payload adapter plates, separation rings and structural interface rings.
- Payload rails, brackets, mounting points and multi-payload carrier structures.
- CubeSat dispensers and other mission-specific deployment canisters.
- Separation springs/pushers and release mechanisms, with defined release direction and impulse model.
- Payload-bay support frames and door/fairing clearance geometry appropriate to the selected vehicle configuration.

These components are independent physical objects with their own dimensions, mass, attachment transforms, collision geometry, interface standards and compatibility declarations. A satellite must not simply float in the bay or be visually placed without a structural mounting path. Ground stands and handling fixtures are distinct from flight hardware and must not accidentally be carried into flight.

### Mission-planning workflow

The full pre-flight sequence becomes:

1. Vehicle selection and full-vehicle estimation render.
2. Payload manifest: select no payload, one satellite, multiple satellites or an existing World payload; choose compatible adapters, stands/carriers and deployment hardware.
3. Payload integration preview: inspect the assembled 3D payload arrangement, mounting interfaces, clearances and mass properties.
4. Route planner: select launch/recovery site, mission profile, target orbit, inclination, destination and deployment sequence. Vehicle and payload constraints feed into route and fuel estimates.
5. Flight confirmation: review vehicle, payload manifest, hardware, mission and warnings before spawning.

The preview must show both the full external vehicle and a useful payload-bay/stack inspection view. Multiple payloads must be independently selectable, orientable and arranged within valid envelopes. The planner should identify incompatibilities with specific reasons—excessive dimensions, mass, unsupported adapter, blocked door, unsuitable deployment path or unachievable target orbit—rather than silently accepting an invalid manifest.

### Deployment and persistent World behaviour

Deployment is a physical event: the release mechanism separates the satellite from its carrier with configured relative velocity and direction. Validate clearances and collision risk against the vehicle and other payloads. Once deployed, each satellite becomes a persistent orbital object with its own identity, state, orbit and inspect/track controls. Payload manifests, adapter/carrier assembly, deployment status and orbital objects must be saved and restored independently within the active World. No cross-World payload leakage is permitted.

**Acceptance criteria:** satellites can be selected and assembled from physical 3D parts; interfaces and clearances are validated; multiple payloads are supported; mass and centre-of-mass changes affect flight; unsupported configurations are blocked or explicitly warned; deployment produces persistent orbital objects; and payload state survives save/reload and route-planner navigation.


## Boca Chica primary launch complex and authored visual direction

Boca Chica / Starbase is the default main launch and recovery location. It receives a redesigned, game-authored site layout informed by public references, with clear separation between factual reference features, estimates and gameplay-only additions. The visual quality bar is intentional placement: every asset has a function, deliberate location, coherent scale/material treatment, provenance/licence and performance/collision policy. Empty space is retained where it supports safe operating envelopes and believable circulation; random prop scatter and arbitrary duplication are prohibited.

The site is built groundwork-first: extend the terrain and coastal ground footprint, establish the local datum and elevation, then construct graded hardstand, roads, drainage, berms, pad aprons, safety zones, utility corridors, propellant compounds, production/storage buildings and support areas. Only after this site plan is coherent should the tower roster and small environmental details be added.

The tower roster is configurable. The primary tower is a full-size Starship Mechazilla. A separately located second full-size tower is supported where clearances and logistics justify it. An alternative compact Falcon-derived Chopstick tower is also supported; it is a distinct archetype with smaller structural massing, narrower capture geometry, its own foundation and explicit compatible vehicle profiles. It must not be created by uniformly shrinking the Starship tower mesh, and it must reject incompatible Starship/Super Heavy assignments. Two complete towers must never be placed at identical coordinates; any future shared dual-bay tower requires its own engineered archetype and clearance/structural validation. Any Falcon-derived test article or non-operational facility is labelled simulator-designed.

See [Boca Chica Visual Direction and Site Layout](BOCA_CHICA_VISUAL_DIRECTION_AND_SITE_LAYOUT.md) for the full zone plan, authoring standards, implementation order and acceptance gates. This is a design decision, not a claim that the redesign or additional towers have already been implemented.



## Falcon 9 location and Boca Chica experimental catch-arm clarification

The dedicated Falcon 9 launch site is in Florida, in the Kennedy Space Center / Cape Canaveral area. It is a separate launch and processing complex with its own pad, transporter/erector, integration facilities, propellant/utilities and support infrastructure, based on verified public references.

Boca Chica is not to receive a dedicated Falcon 9 launch site or full Falcon 9 launch tower. Boca Chica remains the primary Starship/Super Heavy complex. It may include only a separate, compact Falcon 9 booster catch-arm installation as a clearly labelled simulator-designed experimental recovery feature. This is not a launch tower and must be positioned on a dedicated recovery/handling apron without interfering with Starship operations. Its geometry, contact interfaces, load limits and vehicle compatibility must be designed specifically for the selected Falcon 9 booster test article and physically validated. Do not imply this is an existing SpaceX operational recovery method.

The site allocation and acceptance criteria are detailed in [Boca Chica Visual Direction and Site Layout](BOCA_CHICA_VISUAL_DIRECTION_AND_SITE_LAYOUT.md).


## Mission Flight Planner and Automatic Flight Profiles (December 2026)

The flight planner is being expanded from a simple suborbital/orbital selector into a data-driven mission-profile system. Each selectable profile defines trajectory type, target altitude, launch site, coast duration and recovery mode. The selected profile is persisted with the vehicle/World state and reported in mission telemetry.

Initial playable profiles:
- Starship suborbital ascent → belly-flop → flip → powered return → Starbase tower catch.
- Starship suborbital ascent → broadside unpowered water approach → simulated splashdown.
- Starship orbital insertion → orbital coast, remaining in orbit for manual follow-up.
- Starship orbital insertion → timed coast → automatic re-entry → simulated water splashdown.
- Starship orbital insertion → timed coast → automatic re-entry → terminal flip and tower-catch approach.

The planner validates profile IDs and recovery methods before launch. The HUD exposes profile selection, launch site, target altitude, orbital inclination and orbital coast duration. The mission-control telemetry identifies the active profile, recovery mode, flight phase and mission events.

### Two-stage mission sequence and current implementation boundary

The integrated Super Heavy + Starship profile is deliberately visible but locked. The current playable vehicle is a standalone Starship upper-stage prototype; there is not yet a physical Super Heavy vehicle entity, a two-body launch stack, booster engine model, interstage/hot-staging geometry, separation impulse model or independent booster recovery controller. The game must not report stage separation as completed or simulate a fake separation event until those systems exist.

The next two-stage implementation must provide a coordinated mission director with explicit, testable events: pre-launch and propellant readiness; booster and ship ignition sequencing; liftoff; ascent guidance; throttle/engine management; hot-stage preparation; physical separation and independent body/velocity states; Starship engine start and upper-stage continuation; booster boostback, entry, landing burn and tower catch; Starship orbital/suborbital mission, re-entry and selected recovery. Every event needs a timestamp, telemetry marker, abort/hold conditions, vehicle ownership and deterministic QA coverage.

Water splashdown is currently a gameplay-level recovery endpoint, not validated hydrodynamics, flotation, structural impact or a real SpaceX flight profile. Orbital guidance and return remain experimental approximations. Do not label these systems flight-certified or operationally accurate.

### QA expansion

The GitHub flight farm now runs separate headless instances against the actual main scene, with each agent assigned a different mission profile and wind condition. A planner/recovery contract test checks profile availability, stage-stack gating, water approach/contact and timed orbital return. Each agent writes an independent JSON report with flight-plan ID, recovery mode, phase history, vehicle telemetry and events. Local GitHub artifacts remain authoritative; Cloudflare upload is optional and fail-soft until Worker secrets are configured.
