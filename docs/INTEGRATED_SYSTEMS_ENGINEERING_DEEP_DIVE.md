# Starship Flight Simulator — Integrated Systems Engineering Deep Dive

**Document type:** Research synthesis, systems-engineering analysis and implementation blueprint  
**Research cut-off:** 5 December 2026  
**Project:** Starship Flight Simulator — independent, unofficial Android fan project  
**Repository:** `SelfBot2004/SpaceX-Starship-Sim-Test-Android`  
**Status:** Design and engineering specification. Nothing in this document should be read as implemented or device-tested unless a later change explicitly records that evidence.

---

## 0. Purpose and how to use this document

Three substantial research documents now exist in this repository:

1. `STARSHIP_FLIGHT_HISTORY_AND_FAILURE_ANALYSIS.md`
2. `STARSHIP_VEHICLE_DEVELOPMENT_AND_VARIANT_ANALYSIS.md`
3. `OFFICIAL_SOURCE_RESEARCH_ADDENDUM_HLS_CRYOGENICS_AND_LAUNCH_SITES.md`

This document does not merely summarise those documents again. It tears the material down into the systems, state variables, interfaces, data structures, algorithms, gameplay loops, validation requirements and development order needed to build the simulator.

The central engineering conclusion is that Starship cannot credibly be represented as one rigid body with a fuel bar, a generic engine sound and a scripted landing animation. It is a coupled system:

- Vehicle configuration determines geometry, mass, engines, tanks, aerodynamic surfaces and available operations.
- Flight dynamics determine the forces and moments acting on the vehicle.
- Propulsion and propellant systems determine available thrust and remaining energy.
- Guidance, navigation and control determine whether the vehicle can follow a trajectory.
- Thermal and structural systems determine whether it survives ascent, staging and entry.
- Faults propagate through real connections and can degrade several systems.
- Ground facilities constrain launch, recovery, inspection and turnaround.
- Orbital logistics connect multiple launches into one long-running operation.
- The World save system preserves the consequences of all of this.

The implementation must be staged. The first playable version should be a convincing Earth flight-and-recovery simulator. Orbital refuelling, lunar operations and extensive ground logistics should be built on top of that foundation, not used as a reason to postpone a working flight loop.

### Evidence labels used in this document

- **Official fact:** explicitly stated in a primary SpaceX, NASA, FAA, GAO or other government source.
- **Official programme plan:** an intended architecture, target, requirement or proposal; not necessarily demonstrated.
- **Observed:** visible in public footage or mission reporting.
- **Engineering inference:** a defensible interpretation of known system behaviour, not a disclosed internal design fact.
- **Game model:** a deliberately simplified implementation chosen for playability and performance.
- **Open question:** requires further research or a design decision.

Never convert a programme plan into a claim of flight heritage. Never present an inferred threshold, internal component specification or game coefficient as a real SpaceX engineering value.

---

# PART I — RESEARCH AUDIT AND CORRECTIONS

## 1. What the research actually gives us

The combined material supports four different classes of simulator content.

### 1.1 Flight-proven and historically testable behaviours

The early SN campaign and integrated flights provide historical scenarios for:

- Single-engine vertical hops.
- Three-engine high-altitude ascent and belly-flop descent.
- Landing flip and propulsive landing.
- Header-tank pressure shortfall.
- Engine relight failure.
- Hard touchdown and post-landing fire.
- Hot staging.
- Booster flip and boostback.
- Engine-out ascent and recovery attempts.
- Controlled ocean splashdown.
- Autonomous tower catch and catch abort.
- Payload-door and payload-deployment operations.
- In-space engine relight.
- Orbital insertion and deorbit.
- Heatshield inspection and tile-retention development.
- Independent booster and ship outcomes.

Historical missions must be represented as scenario configurations with their own vehicle, pad, mission objectives, failure conditions and recovery options. They should not be approximated by changing the paint on a single generic rocket.

### 1.2 Publicly described hardware evolution

The research supports separate configuration tracks for:

- Individual Ship article and generation.
- Individual Super Heavy booster article and generation.
- Raptor generation and engine variant.
- Hot-staging hardware.
- Flap and grid-fin geometry.
- Tank and propulsion-system architecture.
- Avionics and navigation generation.
- Launch mount, tower, pad and ground-system generation.

This separation is essential. Flights 7–11 are the key historical example: a V2 Ship flew with a first-generation Super Heavy booster. A single `vehicle_version = V2` flag is therefore insufficient.

### 1.3 Programme architecture and planned operations

NASA HLS and public regulatory material support the design of:

- Tanker, depot and lander mission roles.
- LEO rendezvous and docking.
- Cryogenic propellant aggregation.
- Long-duration cryogenic storage.
- Transfer-line chill-down and transfer operations.
- Multi-launch scheduling.
- Ground turnaround and pad availability.
- Florida launch infrastructure and ocean corridors.
- Human-rating and readiness gates for optional crewed scenarios.

These should be labelled as programme architecture and operational concepts. The simulator can allow players to conduct them, but must not imply that every operation has already been flight-demonstrated.

### 1.4 Engineering abstractions that we must create ourselves

Public information does not provide enough detail to reproduce SpaceX's internal flight software, full aerodynamic database, Raptor transient model, thermal-protection material properties, structural finite-element model or proprietary control laws.

We therefore need documented game models for:

- Aerodynamic coefficients and control response.
- Engine transient and failure probabilities.
- Tank pressure and fluid-flow behaviour.
- Thermal heating and heatshield degradation.
- Structural fatigue and damage propagation.
- Autopilot and emergency guidance.
- Tower catch envelope and actuator dynamics.
- Orbital propellant transfer.
- Environmental and weather effects.

These are not weaknesses if they are implemented consistently, labelled honestly and validated against public outcomes. A coherent model is better than fake precision.

## 2. Corrections and caveats to carry forward

### 2.1 NASA HLS architecture: October 2026 update supersedes the older concept

The March 2026 NASA OIG report described the earlier plan in which the HLS lander would refuel in LEO, travel to near-rectilinear halo orbit (NRHO), wait for Orion for up to 100 days, and then conduct the lunar mission.

NASA's 23 October 2026 update describes a revised architecture:

- Propellant aggregation in LEO remains part of the SpaceX approach.
- Starship HLS is now described as waiting for Orion in Earth orbit.
- HLS and Orion rendezvous and dock in Earth orbit.
- The Starship lander performs a trans-lunar injection burn to send the combined stack toward low lunar orbit.
- The lander carries two crew members to the lunar surface while two remain aboard Orion.
- The lander returns the crew to Orion in lunar orbit.
- NASA says the revised approach reduces the amount of propellant that must be aggregated and reduces the time for the crew to return to Orion.
- NASA describes an uncrewed demonstration before crewed operations and added crew-cabin demonstrations.

**Implementation rule:** Keep the earlier NRHO/100-day concept in the historical research archive, but use the October 2026 NASA concept as the current HLS scenario baseline. Build lunar operations as data-driven mission profiles so the architecture can change without rewriting the vehicle simulation.

Source: https://www.nasa.gov/missions/artemis/nasa-partners-accelerate-lander-development-for-2028-moon-missions/

### 2.2 HLS mission assignment is not fixed in the same way as the earlier report

NASA's October 2026 update says both SpaceX and Blue Origin are participating in the revised Artemis III demonstration effort and neither provider has been assigned to a specific lunar landing mission under the realigned contract structure described there. Do not hard-code the old Artemis III/IV assignment as a permanent fact.

### 2.3 NASA OIG and NASA TechPort are different evidence types

The NASA OIG report is an audit snapshot with programme status, schedule risks and the architecture current at its publication date. NASA TechPort's cryogenic project page lists a completed technology project, a project end date of 31 December 2024 and an update date of 15 July 2026. A completed administrative project record is not proof that all operational propellant aggregation, tanker/depot servicing and full HLS transfer campaigns have been demonstrated in flight.

NASA TechPort project 116764 describes a large-scale demonstration target of more than three metric tons of LOX transferred between tanks on a Starship in orbit. Its identified challenges include pressure control, thermal/fluid behaviour, autogenous pressurisation, propellant settling, differential-pressure transfer, transfer-line chill-down and high-fill receiving-tank operation.

Source: https://techport.nasa.gov/projects/116764

### 2.4 SLC-37 and LC-39A are separate Florida projects

Do not combine their approval status or infrastructure into one generic “Kennedy pad”.

- **SLC-37, Cape Canaveral Space Force Station:** the Department of the Air Force's 2025 EIS/ROD addressed redevelopment and analysed up to 76 launches and 152 landings per year. The FAA announced a supplemental EIS process in September 2026 for its licence action and temporary airspace closures. The FAA states a modified vehicle-operator licence is required before commercial operations there.
- **LC-39A, Kennedy Space Center:** the FAA's separate final EIS/ROD was published in February 2026. Its analysed scope includes up to 44 launches and up to 44 booster and 44 ship landings annually, plus infrastructure and ocean recovery options. Environmental review completion does not itself guarantee issuance of the vehicle-operator licence.

Build them as separate locations, each with a distinct site definition, layout, operational limits, construction state and regulatory status.

Sources:
- https://www.faa.gov/space/stakeholder_engagement/spacex_starship_ccsfs
- https://www.faa.gov/space/stakeholder_engagement/spacex_starship_ksc

### 2.5 Flight 15 source-status discipline

SpaceX's dedicated Flight 15 page still contains stale pre-launch language. Corroborated post-flight reporting establishes that the Ship deployed 26 Starlink V3 satellites, completed its orbital return and was caught at Starbase; the Super Heavy booster ended boostback early after a low-fuel-mass alarm was reported as an initial indication, then correctly aborted the catch after it was outside the expected corridor and diverted offshore. The precise root cause of the booster fuel alarm remained under investigation in the available reports. Do not copy the page's planned dual-catch profile as the actual outcome.

Sources:
- https://www.spacex.com/launches/starship-flight-15
- https://www.spacex.com/launches/

### 2.6 The repository is not yet a 3D simulator

The current Android V1 is a native Kotlin title-screen shell. It does not yet contain a 3D scene, vehicle, physics, flight controls, Worlds or a simulation save system. The master plan identifies Godot 4 as the engine direction, but renderer selection is deliberately open pending Mobile-versus-Compatibility benchmarking on the Galaxy A15 5G. The current Android app module is not yet a Godot project.

**Architecture decision required before substantive game coding:** establish the Godot project and Android export pipeline, or explicitly choose another 3D engine. Do not try to grow the flight simulator as a large custom Android Canvas application. Keep the native Android shell only if there is a deliberate, tested plan for integrating or hosting the game engine.

## 3. What we must not infer from the research

- A successful splashdown does not prove the vehicle is certified for reuse.
- A tower catch does not prove that all post-catch inspections or turnaround operations are complete.
- A vehicle's public flight success does not disclose internal component margins.
- An engine shutdown does not automatically mean the engine is physically destroyed.
- A failed engine relight does not always have the same root cause.
- A public countdown timestamp is not a universal timeline for every vehicle or launch site.
- A regulator's environmental analysis is not the same as an operational licence.
- A proposed annual launch cadence is not proof that the cadence has been achieved.
- A NASA programme risk is not a deterministic failure probability for the game.
- A public 3D model or repository is not automatically licensed for reuse.

---

# PART II — SYSTEMS ARCHITECTURE

## 4. The correct top-level architecture

Build the simulator as a set of interacting but independently testable systems. The Godot scene tree should not become the only place where simulation truth exists.

Recommended high-level layers:

1. **Core simulation model:** authoritative vehicle, environment, facility, mission and World state.
2. **Physics and dynamics:** rigid-body motion, gravity, atmosphere, thrust, aero, thermal loads and contact.
3. **Subsystem models:** engines, tanks, feed systems, RCS, flaps, grid fins, avionics, heatshield and structure.
4. **Guidance, navigation and control (GNC):** state estimation, autopilot, trajectory guidance and actuator commands.
5. **Mission orchestration:** phases, events, staging, payload, return, docking and recovery.
6. **Facilities and ground systems:** pads, towers, chopsticks, tank farms, transporters, barges and service equipment.
7. **World persistence:** four isolated saves, event history, component condition and simulation settings.
8. **Presentation:** 3D scenes, camera, sound, telemetry, mission-control UI, controls and menus.
9. **Content definitions:** versioned vehicle configurations, scenarios, locations, missions and historical data.
10. **Validation and diagnostics:** test scenarios, state logs, telemetry capture, performance counters and save-integrity checks.

### 4.1 One authoritative state, multiple views

The flight HUD, broadcast overlay, external camera, vehicle status screen and autopilot must all read the same authoritative simulation state. Do not maintain separate UI-only fuel, altitude or engine values.

The UI must not be able to change physics state directly except through validated player commands. A throttle slider submits a command; the propulsion model determines delivered thrust. A catch button requests authorisation; the catch system decides whether the interlocks permit it.

### 4.2 Suggested project modules

These are logical modules, not a requirement to create one script per bullet:

- `core/simulation_clock`
- `core/world_state`
- `core/event_bus`
- `core/units`
- `content/vehicle_definitions`
- `content/engine_definitions`
- `content/facility_definitions`
- `content/scenario_definitions`
- `physics/rigid_body`
- `physics/atmosphere`
- `physics/aerodynamics`
- `physics/propulsion`
- `physics/thermal`
- `physics/orbital`
- `systems/tanks`
- `systems/feed_and_pressurisation`
- `systems/engines`
- `systems/actuators`
- `systems/avionics`
- `systems/navigation`
- `systems/heatshield`
- `systems/structure`
- `systems/damage`
- `gnc/state_estimator`
- `gnc/guidance`
- `gnc/autopilot`
- `missions/mission_director`
- `missions/flight_phase`
- `recovery/tower`
- `recovery/catch_controller`
- `ground/pad`
- `ground/turnaround`
- `ground/inspection`
- `orbital/rendezvous`
- `orbital/docking`
- `orbital/propellant_transfer`
- `persistence/world_repository`
- `ui/telemetry`
- `ui/mission_control`
- `diagnostics/scenario_runner`

Avoid hard-coded cross-references between arbitrary scene nodes. Systems should communicate through typed state, commands and events.

## 5. Simulation update rates and mobile performance

The target is a Samsung Galaxy A15 5G with Dimensity 6100+, Mali-G57 MC2 and 4 GB RAM. The existing master plan sets 60 FPS as a target and 30 FPS as a fallback. These are aspirations until measured on the actual device.

### 5.1 Separate render rate from simulation rate

- Render at a variable 30–60 FPS according to quality and thermal state.
- Run the authoritative local flight simulation at a fixed step, initially targeting 60 Hz.
- Use bounded substeps only for high-speed entry, contact, engine transients and catch alignment.
- Run distant inactive objects at lower update rates.
- Use interpolation for rendering; never feed interpolated visual transforms back into the authoritative physics state.

### 5.2 Simulation fidelity tiers

**Tier 1 — active local bubble**
- Player-controlled vehicle.
- Nearby launch tower, pad, landing surface, vessel or recovery equipment.
- Full rigid-body state and local contact.
- Individual engine and actuator state.
- Detailed local wind, plume and thermal effects where relevant.

**Tier 2 — mission-critical second vehicle**
- Booster or Ship after staging when the player is flying the other.
- Independent propulsion, fuel, guidance, autopilot, damage and recovery.
- High-rate integration sufficient to preserve its flight envelope and event timing.
- Promote to Tier 1 when the player switches control or it approaches a complex local interaction.

**Tier 3 — remote / background**
- Distant vehicles, payloads, orbital depots, inactive barges and remote facilities.
- Keplerian or simplified propagation.
- Low-rate state updates.
- Promote when a rendezvous, encounter, landing or player interaction becomes imminent.

### 5.3 Practical budgets

Treat these as initial profiling targets, not verified device capabilities:

- 16.6 ms total frame budget at 60 FPS.
- 33.3 ms at 30 FPS.
- Keep application memory around or below the existing 1.2–1.5 GB target, leaving headroom for Android and drivers.
- Use LODs, frustum/occlusion culling, limited dynamic shadows, simple ocean shaders and bounded particle counts.
- Avoid expensive real-time reflections and high-resolution shadows over the entire world.
- Stream location assets. Do not keep every launch site and all high-detail vehicles resident.
- Keep simulation logic independent of rendering so quality reductions do not change flight outcomes.

### 5.4 Determinism and reproducibility

For repeatable scenario tests, use a seeded random-number generator per World and record the seed. A given vehicle configuration, scenario, seed and player input sequence should produce repeatable results within the limits of the engine/platform. This makes bug reports and physics tuning much easier.

Do not use frame delta as the only source of simulation time. Store simulation time explicitly and handle pause, time acceleration and save boundaries deliberately.

---

# PART III — VEHICLE CONFIGURATION AND FLIGHT DYNAMICS

## 6. Vehicle family and configuration data

A vehicle is a composition of separately versioned subsystems. It is not a single version label.

### 6.1 Vehicle identity fields

Each spawned vehicle should contain:

- Unique vehicle instance ID.
- Vehicle family: Starship, Super Heavy, Starhopper or test article.
- Article identifier: SN number, Ship number, Booster number or generic sandbox ID.
- Ship/booster generation.
- Engine family and variant.
- Propulsion layout.
- Tank and plumbing configuration.
- Aerodynamic configuration.
- Avionics/navigation generation.
- Hot-stage configuration.
- Recovery compatibility.
- Mission role.
- Historical evidence references.
- Current component condition and flight-cycle history.

### 6.2 Recommended vehicle roster

**Early development**
- Starhopper: one-engine, squat hop demonstrator; tethered/free-hop scenarios.
- Mk1/Mk2: ground/test articles; no invented successful flights.
- SN1/SN3/SN4: ground-test and pressure/static-fire scenarios, with historically accurate outcomes.
- SN5/SN6: single-engine, full-diameter low-altitude hop craft.
- SN8/SN9/SN10/SN11/SN15: high-altitude prototype craft with distinct engine, tank, control and landing histories.

**Integrated orbital programme**
- V1/Block 1 Ship and first-generation Super Heavy.
- V2/Block 2 Ship paired with first-generation Super Heavy for the historically appropriate flights.
- V3/Block 3 Ship and Super Heavy with Raptor 3 and the new pad/vehicle architecture.

Do not invent a flown V4. Provide a clearly marked experimental configuration slot for future user-authored designs if desired.

### 6.3 Separate configuration assets

Recommended data structure (illustrative JSON-like schema):

```json
{
  "vehicle_id": "starship_v3_ship",
  "family": "starship",
  "generation": "v3",
  "geometry": {
    "height_m": 52.1,
    "diameter_m": 9.0,
    "reference_area_m2": 0.0
  },
  "mass_model": {
    "dry_mass_kg": 0.0,
    "propellant_capacity_kg": 0.0,
    "payload_capacity_kg": 0.0,
    "centre_of_mass_model": "tank_state_dependent"
  },
  "propulsion": {
    "engine_set_id": "raptor3_ship",
    "sea_level_engine_count": 3,
    "vacuum_engine_count": 3
  },
  "aero": {
    "flap_layout": "v3",
    "control_surface_profile": "starship_v3"
  },
  "systems": {
    "rcs_profile": "v3",
    "avionics_profile": "v3",
    "heatshield_profile": "v3"
  },
  "recovery": {
    "catch_compatible": true,
    "ocean_recovery": true
  },
  "evidence": {
    "classification": "publicly_documented_with_game_estimates",
    "sources": []
  }
}
```

Zero values above are deliberate placeholders where the project has not approved a public, reliable numerical input. Do not ship these as a working vehicle until the values are sourced or explicitly game-tuned.

### 6.4 Historical configuration is immutable

A historical scenario should point to a versioned configuration snapshot. Later improvements to the sandbox V3 model must not silently alter the SN8 or Flight 5 configuration. If an estimate is revised, record the configuration revision and source change.

The player may create a modified sandbox craft, but it must be labelled custom/experimental rather than historical.

## 7. Flight dynamics model

The simulator needs a coherent 6-degree-of-freedom (6-DOF) model for the active vehicle:

- Three translational degrees: position and velocity.
- Three rotational degrees: attitude and angular velocity.

### 7.1 Translational state

Store authoritative position and velocity in a coordinate frame suitable for the current simulation zone. Store mass and propellant state separately.

At the simplest level:

[
mathbf{F}_{net} =
mathbf{F}_{thrust}+
mathbf{F}_{aero}+
mathbf{F}_{gravity}+
mathbf{F}_{contact}+
mathbf{F}_{other}
]

[
mathbf{a} = rac{mathbf{F}_{net}}{m}
]

Integrate acceleration to velocity and position with a stable fixed-step method. Use a tested integrator; do not hand-roll a large collection of Euler updates with inconsistent time steps.

### 7.2 Rotational state

Calculate net torque from:

- Engine gimbal / thrust-vector offset.
- RCS thrusters.
- Aerodynamic force centres and control surfaces.
- Contact forces.
- External disturbances.

A simplified rigid-body relation is:

[
oldsymbol{	au} = mathbf{I}dot{oldsymbol{omega}}+
oldsymbol{omega}	imes(mathbf{I}oldsymbol{omega})
]

The inertia tensor changes as propellant drains and the centre of mass moves. For an early game model, use configuration-specific inertia estimates and update them with tank fill state rather than calculating full slosh-dependent inertia every frame.

### 7.3 Coordinate frames

Use explicit frames:
- World/inertial frame.
- Planet-fixed frame.
- Local launch-site frame.
- Vehicle body frame.
- Engine and control-surface local frames.
- Relative docking/catch frame.

Every vector and rotation should have a documented frame. Many flight bugs are actually frame-conversion bugs.

### 7.4 Gravity and atmospheric models

For Earth:
- Use a spherical or ellipsoidal Earth approximation consistently.
- Use altitude-dependent gravity.
- Use a documented standard-atmosphere approximation for density, pressure and temperature.
- Add weather and winds as perturbations over the baseline atmosphere.

For a first Earth simulator, a standard atmosphere table with interpolation is sufficient. Do not attempt a full global weather model.

### 7.5 Aerodynamics

At minimum calculate:
- Dynamic pressure.
- Drag.
- Lift / normal force.
- Side force.
- Pitch, yaw and roll moments.
- Control-surface authority.
- Centre-of-pressure effects.
- Angle-of-attack and sideslip effects.

A simplified drag relation:

[
D = rac{1}{2}ho V^2 C_D A
]

A similar dynamic-pressure relation drives aerodynamic loading. Coefficients should be functions of Mach, angle of attack, configuration and flap state where practical. Public data is not enough to create a validated CFD model; tune the game model against broad flight envelopes and known milestones.

### 7.6 Control surfaces

Starship flaps and Super Heavy grid fins should have:
- Position and rate limits.
- Commanded vs measured angle.
- Actuator health.
- Motor/drive condition.
- Response delay.
- Jam, slow-response and partial-authority faults.
- Load and thermal exposure.

The V3 aft flap description is a single actuator with three motors, replacing two actuators per flap. Model the documented redundancy concept at a functional level; do not invent the exact motor control architecture.

### 7.7 Engine thrust and vehicle control

Delivered thrust is not just the throttle value. It depends on:
- Engine state.
- Startup or shutdown transient.
- Throttle command and response.
- Propellant availability and feed pressure.
- Engine condition.
- Ambient pressure / engine variant.
- Gimbal availability.
- Engine-out state.

Use engine-specific thrust curves or simplified thrust maps. Keep engine count, engine type and engine health data-driven.

### 7.8 Propellant mass and centre of mass

Mass must change as propellant is consumed. Track separate tanks and header tanks. Each tank has a location, capacity, fluid mass, ullage and temperature/pressure state. The total vehicle centre of mass changes as the tank contents change.

This matters for:
- Pitch stability.
- Aerodynamic control.
- Engine gimbal authority.
- Flip manoeuvres.
- Catch alignment.
- Propellant reserve and landing feasibility.

### 7.9 Atmospheric entry and heating

Use a game-grade thermal model, not a claim of CFD accuracy.

A useful structure:
1. Calculate local atmospheric density and relative velocity.
2. Estimate convective heating using a calibrated relation.
3. Distribute heat across shield zones according to exposure, orientation and local-flow factors.
4. Integrate heat load over time.
5. Estimate tile temperature, substrate temperature and accumulated damage.
6. Update local protection effectiveness and structural risk.

A velocity-cubed dependency can be used as an initial gameplay approximation, but its coefficient and applicability must be documented and calibrated. Do not apply one global temperature to the entire ship.

### 7.10 Orbital mechanics

Orbit is a position-and-velocity condition, not a fixed altitude. Implement:
- Inertial position and velocity.
- Two-body gravitational propagation for basic orbits.
- Orbital elements for display and planning.
- Prograde/retrograde and normal/radial manoeuvre controls.
- Engine burn integration.
- Coast propagation.
- Deorbit targeting.
- Relative motion for rendezvous.

Use high precision for logical orbital state, even if local 3D rendering uses floating-origin coordinates.

Do not compress orbital distances without defining how velocity, time, gravity, heating and propellant budgets change. The preferred design remains real-scale orbital mechanics with local coordinate rebasing.

## 8. Propulsion and Raptor subsystem

### 8.1 Individual engine state machine

Every engine should have an explicit state:

- OFF
- CHILLING
- START_COMMAND
- IGNITION_TRANSIENT
- STABILISING
- RUNNING
- THROTTLING
- SHUTDOWN_COMMAND
- SHUTDOWN_TRANSIENT
- FAILED
- DAMAGED
- UNAVAILABLE

Transitions depend on the vehicle configuration and system conditions. The simulator must distinguish:
- Start command sent.
- Ignition detected.
- Stable combustion confirmed.
- Target thrust achieved.
- Engine shutdown confirmed.

This distinction is essential for SN9-style no-relight, SN11-style hard-start and V3-era ignition/thermal issues.

### 8.2 Engine condition model

Use component sub-health:
- Ignition system.
- Chamber / hot gas path.
- Turbomachinery / rotating assembly abstraction.
- Valves.
- Sensors and controller.
- Electrical/power interface.
- Feed interface.
- Gimbal and mount.

Do not model hidden internal Raptor geometry beyond public evidence. The subcomponents are functional game abstractions.

### 8.3 Engine failure types

- No-start.
- Delayed start.
- Ignition transient outside expected envelope.
- Unstable combustion / reduced thrust.
- Over-temperature.
- High vibration.
- Feed starvation.
- Sensor/controller disagreement.
- Valve malfunction.
- Gimbal fault.
- Shutdown failure.
- Post-shutdown residual hazard.

A fault should have a cause, an observable symptom and a set of consequences. Random failures should be configurable and disabled by default in a deterministic training scenario.

### 8.4 Engine-out decision logic

The flight computer evaluates:
- Required thrust for current trajectory.
- Available engine thrust.
- Remaining propellant.
- Vehicle mass.
- Attitude-control authority.
- Engine distribution / asymmetric torque.
- Current dynamic pressure and aerodynamic control.
- Remaining altitude/time margin.
- Recovery options.

Do not use a rule such as “two engines failed = vehicle lost”. A vehicle may survive an engine outage in one phase and fail in another.

### 8.5 Generation differences

The V1/V2 and V3 engine systems must not share identical assumptions. SpaceX's V3 public update describes Raptor 3 thrust figures of 250 metric-ton-force sea-level and 275 metric-ton-force vacuum, compared with 230 and 258 tf respectively in the cited earlier generation. These are public headline figures, not a complete thrust map.

The same update describes integrated engine sensors/controllers and thermal protection, a redesigned ignition system, and removal of individual engine shrouds. Store engine performance values and subsystem differences in versioned engine definitions.

Source: https://www.spacex.com/updates/

---

# PART IV — TANKS, CRYOGENICS AND PROPULSANT LOGISTICS

## 9. Propellant architecture

A single “fuel percentage” is not enough.

### 9.1 Required tank state

Each tank should store:
- Fluid type (LOX or liquid methane).
- Tank identifier and role.
- Total internal volume.
- Usable liquid mass.
- Ullage volume.
- Liquid temperature.
- Gas/ullage temperature.
- Tank pressure.
- Tank wall temperature.
- Pressurisation state.
- Sensor estimates and confidence.
- Valve and line connectivity.
- Damage and leak state.

Tank capacity and mass values must come from the selected vehicle configuration. Do not reuse one capacity for Starhopper, SN prototypes, V1, V2 and V3.

### 9.2 Main tanks and header tanks

Main tanks and header tanks must be separate inventories. The SN8 landing failure makes this particularly important: propellant can remain in the vehicle while the landing system cannot deliver the required flow or pressure from the relevant header system.

### 9.3 Feed system

Model the path from tank to engine as connected components:
- Tank outlet.
- Isolation valve.
- Filter / restriction.
- Feed line.
- Pressurisation source.
- Engine inlet.
- Sensors and controller.

The system should calculate a delivered-flow limit based on pressure, valve opening, restriction and component condition. For performance, use a simplified network solver rather than full CFD.

### 9.4 Pressurisation

Use a simplified gas-mass/pressure model. The important gameplay behaviour is:
- Tank pressure changes as liquid is consumed.
- Pressurisation adds gas mass/energy.
- Venting removes gas.
- Temperature changes pressure.
- A regulator or valve fault can cause pressure to drift.
- Tank pressure influences feed availability and structural risk.

Do not invent proprietary gas-system plumbing. Expose generic functional components.

### 9.5 Slosh and propellant settling

A full multiphase fluid simulation is unnecessary for the first version. Implement a bounded slosh approximation:
- Tank fill fraction.
- Vehicle acceleration and angular rate.
- Estimated fluid-centroid offset.
- Damping.
- A settling state for orbital transfer and engine-start readiness.

This can influence centre of mass, sensor estimates and feed availability. It should be stable and computationally cheap.

## 10. Cryogenic fluid management system (CFMS)

This is one of the most technically valuable additions from the NASA material.

### 10.1 Required capabilities

- Cryogenic storage.
- Pressure control.
- Thermal management.
- Boil-off estimation.
- Autogenous pressurisation abstraction.
- Propellant settling.
- Transfer-line chill-down.
- Differential-pressure transfer.
- Receiving-tank fill management.
- Propellant mass measurement and sensor confidence.
- Long-duration coast management.

### 10.2 Transfer-line chill-down

The transfer system should not allow an instant full-rate transfer from a warm line.

Track:
- Line temperature.
- Target operating temperature.
- Thermal mass / effective heat capacity.
- Coolant/propellant flow through the line.
- Estimated vapour fraction or chill-down penalty.
- Valve and line condition.

Use a simple first-order thermal response. A transfer command first enters CHILLDOWN, then READY when the line is within the configured operating band. If the user opens the transfer path too early, the system can generate a vapour/flow penalty or abort.

The actual thresholds are game parameters, not claimed SpaceX specifications.

### 10.3 Transfer flow

A simplified transfer rate can depend on:
- Source tank pressure.
- Receiving tank pressure.
- Available pressure differential.
- Valve opening.
- Line temperature.
- Line restriction.
- Fluid state.
- Source and receiver ullage.
- Settling and attitude state.

Use a bounded flow model. It should conserve mass: what leaves the source enters the receiver, less any explicitly modelled loss or venting. Never allow propellant to appear from nowhere.

### 10.4 Propellant measurement

The V3 public update describes precision RF sensors for measuring propellant levels in microgravity. Model:
- True propellant mass.
- Estimated mass.
- Sensor noise and bias.
- Measurement confidence.
- Reconciliation after transfer.

This creates realistic uncertainty: the operator may have a range estimate rather than a perfect number.

### 10.5 Long-duration storage

Boil-off and thermal state should evolve during orbital coast and while the player is not actively viewing the depot. Use low-rate integration and store elapsed simulation time.

Include:
- Passive heat leak.
- Insulation condition.
- Tank temperature.
- Pressure rise.
- Active thermal/recirculation system state.
- Venting or management actions.
- Remaining usable propellant.

Do not model cryogenic storage as a perfect freezer. Conversely, do not make boil-off so severe that every long-duration mission becomes impossible without evidence-based tuning.

### 10.6 V3-specific public system features

SpaceX's V3 update describes:
- More efficient RCS.
- Isolation valves for high-pressure gases.
- Full vacuum jacketing coverage of the header feed system.
- High-voltage electrically actuated cryogenic recirculation.
- Dedicated management of cryogenic propellant interactions with engines during extended coasts.
- Four docking drogues on the leeward side.
- Ship-to-ship propellant feed connections.
- Precision RF propellant-level sensing.

Represent these as configurable system capabilities. Avoid copying proprietary implementation detail beyond the public functional description.

## 11. Orbital tanker/depot operations

### 11.1 Mission roles

**Tanker**
- Delivers LOX and methane to a depot.
- Has docking and transfer interfaces.
- Prioritises cargo propellant and transfer systems.
- Can be recovered or expended according to scenario.

**Depot**
- Long-duration orbital storage.
- Multiple docking operations.
- Propellant inventory and transfer management.
- Thermal and pressure management.
- Attitude/orbit maintenance.
- Can support a campaign involving multiple tankers.

**Lander**
- Mission-specific vehicle configuration.
- Refuels in Earth orbit.
- Performs trans-lunar injection.
- Rendezvous with Orion in the revised NASA concept.
- Conducts lunar descent/ascent and crew transfer as a later-stage module.

### 11.2 Rendezvous and docking

Implement in stages:
1. Target selection.
2. Orbit phasing.
3. Relative position/velocity display.
4. Coarse approach.
5. Hold points.
6. Relative navigation.
7. Final approach corridor.
8. Contact-speed control.
9. Docking capture.
10. Hard-dock verification.

The player should be able to fly manually or use an assisted rendezvous autopilot. Do not make docking a button that teleports vehicles together.

### 11.3 Docking hardware

SpaceX's V3 update describes four docking drogues and propellant connections. Model:
- Drogue/port position and orientation.
- Capture alignment.
- Relative contact velocity.
- Latch state.
- Seal/connection state.
- Transfer-line connection state.
- Failed/partial capture.
- Safe undocking.

The simulator can use simplified docking geometry and contact physics, but it should expose alignment and relative velocity as meaningful constraints.

### 11.4 Campaign scheduling

The NASA OIG March 2026 report described a plan for more than ten tanker flights, one about every six days, beginning more than 200 days before crew launch. NASA's October 2026 update retains propellant aggregation but revises the crew/lander rendezvous architecture. Treat the old precise cadence and 200-day lead as a historical programme planning snapshot, not a permanent hard-coded rule.

Build a campaign planner with:
- Target depot inventory.
- Tanker payload inventory.
- Number of launches.
- Launch-site availability.
- Vehicle turnaround.
- Weather and range windows.
- Tanker failures and missed transfer opportunities.
- Propellant losses and measurement uncertainty.
- Target readiness date.

The user should be able to accelerate time while background assets continue evolving.

---

# PART V — GNC, AUTOPILOT AND RECOVERY

## 12. Guidance, navigation and control architecture

Do not write one giant autopilot function. Split it into three jobs.

### 12.1 Guidance

Guidance determines the desired path:
- Target trajectory.
- Desired attitude.
- Desired velocity.
- Burn timing.
- Entry corridor.
- Landing target.
- Catch approach corridor.
- Divert location.

### 12.2 Navigation

Navigation estimates the current state from sensors:
- Position.
- Velocity.
- Attitude.
- Angular rate.
- Acceleration.
- Relative position/velocity to target.
- Propellant estimate.
- Sensor confidence.

Maintain the true simulated state separately from the estimated state. This allows sensor faults to degrade navigation without magically changing the physical truth.

### 12.3 Control

Control converts desired attitude/rates/trajectory into:
- Engine throttle.
- Gimbal.
- RCS commands.
- Flap deflection.
- Grid-fin commands.
- Valve and actuator commands where appropriate.

Use rate limits, saturation and actuator lag. The autopilot must not have perfect instantaneous control.

## 13. Autopilot and manual override

### 13.1 Explicit modes

- MANUAL
- STABILISE
- ATTITUDE_HOLD
- ASCENT_GUIDANCE
- STAGING
- BOOSTBACK
- ENTRY
- BELLYFLOP
- LANDING_FLIP
- LANDING_BURN
- ORBIT_INSERTION
- DEORBIT
- RENDEZVOUS
- DOCKING_APPROACH
- TOWER_APPROACH
- CATCH
- DIVERT
- SAFE_MODE

Mode changes are triggered by state and mission conditions, not only by UI buttons.

### 13.2 Control handoff

When the player switches from Ship to Booster:
- Capture current measured state.
- Transfer actuator authority to the Booster autopilot.
- Stabilise if required.
- Recompute the trajectory from the current state.
- Display a concise “AUTOPILOT ENGAGED” status.
- Continue independent simulation of both stages.

When the player switches back:
- Cancel autopilot control authority immediately.
- Preserve physical state and actuator state.
- Do not reset trajectory, fuel or damage.
- Avoid a sudden command discontinuity.

### 13.3 Emergency decision-making

Emergency autopilot must consider:
- Remaining propellant.
- Engine availability.
- Vehicle attitude and rates.
- Structural integrity.
- Thermal state.
- Aerodynamic control authority.
- Remaining altitude and energy.
- Weather.
- Landing sites and recovery options.
- Tower readiness and interlocks.

Possible decisions:
- Continue nominal mission.
- Change trajectory.
- Shut down a damaged system.
- Divert to ocean.
- Wave off a catch.
- Attempt a controlled emergency landing.
- Enter a safe coast or safe attitude.
- Accept vehicle loss if no survivable option remains.

Do not promise a successful recovery if the vehicle lacks energy, thrust or control authority.

## 14. Two-stage recovery as two independent missions

The booster and ship each need their own:
- Mission phase.
- Propellant inventory.
- Engine state.
- Damage state.
- Navigation solution.
- Autopilot.
- Target.
- Recovery decision.
- Landing/catch outcome.

The overall mission result is a vector, not one pass/fail flag. Example:
- Ascent: success.
- Staging: success.
- Ship payload: success.
- Ship catch: success.
- Booster boostback: degraded.
- Booster catch: aborted.
- Booster ocean recovery: success.

This is important for both historical accuracy and player feedback.

## 15. Mechazilla and catch system

### 15.1 Tower state

Track:
- Tower identity and configuration.
- Chopstick arm positions.
- Arm opening and closing.
- Vertical position.
- Actuator health.
- Tower structural condition.
- Catch-system readiness.
- Sensor health.
- Wind limits (game-tuned).
- Vehicle compatibility.
- Interlock states.
- Post-catch load/settling state.

### 15.2 Catch eligibility

Before committing to a catch, evaluate:
- Vehicle health.
- Flight-control and navigation confidence.
- Propellant reserve.
- Engine availability.
- Trajectory feasibility.
- Vehicle attitude and angular rate.
- Relative position and velocity.
- Tower readiness.
- Chopstick state.
- Weather.
- Abort/divert feasibility.

A catch abort is a safe decision, not automatically a mission failure. Flight 6 is the essential historical scenario for this behaviour.

### 15.3 Catch envelope

The catch envelope should be a configurable game model based on:
- Lateral offset.
- Vertical speed.
- Horizontal relative speed.
- Pitch, roll and yaw error.
- Angular rates.
- Vehicle geometry.
- Arm position and velocity.
- Structural/actuator limits.

Do not use a snap-to-target animation. The vehicle must physically enter a valid relative-motion envelope.

### 15.4 Contact and load transfer

At contact:
- Detect collision with the correct structural catch points.
- Calculate relative contact velocity.
- Apply forces and moments.
- Determine whether both sides capture.
- Check for asymmetric capture.
- Transfer load into the tower.
- Stabilise the vehicle.
- Secure and release the arms as appropriate.

A catch can be missed, aborted, partial or damaging. These outcomes should be readable and logged.

### 15.5 Recovery fallback

If a catch is not authorised:
- Divert to a designated ocean zone if reachable.
- Use a secondary pad if configured and reachable.
- Perform a controlled splashdown if that is the least hazardous available option.
- If no safe option exists, communicate the predicted outcome.

A divert is a trajectory and energy problem, not a free teleport.

---

# PART VI — DAMAGE, INSPECTION AND REUSE

## 16. Component-level damage model

The historical tests show why one “vehicle health” number is inadequate.

### 16.1 Component condition

Each component stores:
- Component ID.
- Component type.
- Parent subsystem.
- Location/zone.
- Health or condition metric.
- Operating cycles.
- Accumulated load/fatigue.
- Thermal exposure.
- Fault state.
- Damage severity.
- Inspection status.
- Repairability.
- Evidence source / game model classification.

### 16.2 Damage categories

- Mechanical wear.
- Structural deformation.
- Thermal degradation.
- Electrical damage.
- Sensor degradation.
- Fluid leak.
- Valve/actuator malfunction.
- Engine degradation.
- Impact damage.
- Contamination.
- Unknown/latent fault.

### 16.3 Causal fault propagation

Use an explicit causal graph. Example:
1. Vibration exceeds a component's game-defined endurance envelope.
2. A joint's fatigue state increases.
3. Joint integrity falls below a threshold.
4. A leak develops.
5. Propellant enters an unintended volume.
6. A flammable condition or ignition occurs if conditions permit.
7. Local heat damages nearby wiring or plumbing.
8. Sensor disagreement or actuator failure develops.
9. Flight-control authority is reduced.
10. Autopilot revises the recovery plan.

This is a game-design chain inspired by documented failure classes, not a claim that one historical flight followed every step.

A fault must only propagate along a plausible connection: physical proximity, shared fluid line, electrical path, common power supply, structural load path or control dependency.

### 16.4 Damage should have different time scales

- Immediate: impact, rupture, engine shutdown, actuator jam.
- Short-term: fire growth, thermal soak, leak progression.
- Cumulative: fatigue, thermal cycles, corrosion/contamination abstraction, wear.
- Latent: sensor drift, weakened joint, degraded insulation, intermittent connector.

### 16.5 Heatshield model

Partition the vehicle into zones rather than thousands of individual simulated tiles on the target phone. A zone may contain a group of tiles.

Track:
- Tile coverage fraction.
- Missing/displaced/cracked/damaged state.
- Retention condition.
- Local thermal exposure.
- Substrate temperature.
- Gap/plasma-flow vulnerability.
- Inspection camera visibility.
- Repair/replacement requirement.

The Flight 14/15 public descriptions support tile retention improvements, attention to plasma flow paths behind tiles, curved tile designs to reduce heating in gaps, and camera-based inspection. These should be separate heatshield configuration attributes, not a single generic “better heatshield” bonus.

### 16.6 Fire and post-landing hazards

A vehicle may survive flight and touchdown but remain unsafe:
- Residual propellant.
- Hot engine hardware.
- Leak.
- Local fire.
- Electrical power hazard.
- Pressurised system hazard.
- Structural instability.

Provide safing actions, hazard warnings and a post-flight inspection state. SN10 and SN15 are useful contrast scenarios.

## 17. Inspection, repair and refurbishment

### 17.1 Inspection

After recovery, provide:
- Automated health report.
- Visual inspection.
- Heatshield scan.
- Engine diagnostics.
- Tank pressure/leak check.
- Avionics/sensor check.
- Flap/grid-fin actuator check.
- Structural check.
- Catch-point and vehicle-interface check.

Inspection quality depends on available tools, facility and time. Do not make every hidden fault instantly visible.

### 17.2 Repair

Repair is component-specific:
- Replace damaged tile zones.
- Repair/replace a line or valve.
- Replace engine or engine subassembly.
- Repair actuator or control surface.
- Repair avionics/sensor.
- Patch/replace structural component.
- Re-test and clear fault.

Repair must consume time and possibly spare parts. A sandbox game can keep costs optional or absent; do not turn it into a tycoon game.

### 17.3 Turnaround

NASA OIG's 12–24 day pad-turnover reference is a programme planning requirement for the earlier HLS propellant campaign, not a universal measured turnaround time. Use it as an optional scenario benchmark.

Actual game turnaround should depend on:
- Damage severity.
- Inspection depth.
- Facility capability.
- Available spare components.
- Crew/equipment availability (abstracted).
- Pad condition.
- Ground system readiness.
- Weather and range windows.

### 17.4 Reuse history

A vehicle's record should preserve:
- Flight count.
- Engine cycle count.
- Catch/splashdown history.
- Component replacement history.
- Damage events.
- Inspection results.
- Repairs.
- Current configuration.
- Current propellant and tank condition.

A reflown booster is not automatically damaged; its cycle history informs inspection and condition.

---

# PART VII — GROUND FACILITIES AND WORLD SIMULATION

## 18. Ground operations are part of the flight system

The Flight 1 pad damage, later catch operations and NASA/FAA launch-site documents show that launch infrastructure cannot be decorative scenery only.

### 18.1 Site definition

Each site should contain:
- Site ID and geographic coordinates.
- Terrain and coast/ocean geometry.
- Launch mount(s).
- Tower(s) and chopsticks.
- Propellant storage and transfer.
- Deluge/flame-management systems.
- Integration/high-bay buildings.
- Transport routes.
- Landing and recovery zones.
- Exclusion zones.
- Weather and range constraints.
- Site-specific vehicle compatibility.
- Regulatory/operational status metadata.

### 18.2 Starbase

Starbase should be the first fully playable facility:
- Pad 1 and its historical configurations.
- Pad 2 and its V3-era configuration.
- Integration and production areas.
- Tower and catch systems.
- Tank farms and ground plumbing.
- Transporters and stacking operations.
- Local weather, coast and ocean recovery zones.
- Facility damage and repair state.

Build historical pad configurations separately where they materially changed. Do not allow a Flight 1 vehicle to spawn at a modern pad and call it a faithful historical scenario unless the scenario intentionally mixes configurations.

### 18.3 Florida: SLC-37 and LC-39A

Keep two separate Florida site entries.

**SLC-37 — Cape Canaveral Space Force Station**
- Based on the FAA/DAF SLC-37 project material.
- Distinct redevelopment and proposed operational scope.
- Separate licence and airspace status.
- Proposed up to 76 launches and 152 landings per year in the reviewed action.
- Ocean and return-to-launch-site recovery options.
- Do not claim commercial operational approval solely from the DAF EIS/ROD.

**LC-39A — Kennedy Space Center**
- Separate FAA Final EIS/ROD from February 2026.
- Analysed up to 44 launches and 44 booster plus 44 ship landings annually.
- Separate launch, landing, integration and associated infrastructure.
- The VAB and Artemis/SLS stack should be distant NASA scenery, not a playable SLS vehicle in this project's initial scope.
- The Starship facility is a separate SpaceX operation within the broader Kennedy landscape.

The FAA environmental scope is a source for site planning, not a construction drawing. Use public imagery and documents for visible layout; use neutral low-poly structures where exact geometry is not established.

### 18.4 Environmental and range constraints

Represent:
- Wind and upper-level wind.
- Lightning and storm risk.
- Visibility.
- Temporary airspace closures.
- Maritime exclusion areas.
- Launch and landing corridors.
- Ocean recovery zones.
- Noise and environmental-impact indicators.
- Emergency-response and keep-out zones.

These should be meaningful operational constraints, but the game should not become a licensing bureaucracy simulator.

### 18.5 Ground damage

Launch damage should be localised:
- Pad surface and foundation.
- Mount and clamps.
- Flame trench/deflector or water deluge infrastructure.
- Sensors and cabling.
- Ground propellant lines.
- Tower and catch equipment.

Repairing a pad should be a separate operation from repairing the vehicle. The two states can interact: a healthy vehicle cannot launch from a damaged or unready pad.

## 19. Launch countdown and ground propellant loading

Use the official SpaceX countdowns as event-order references, not universal hard-coded seconds.

A countdown state machine can include:
- Range and weather poll.
- Ground system readiness.
- Flight director GO for loading.
- Booster LOX loading.
- Booster methane loading.
- Ship LOX loading.
- Ship methane loading.
- Tank pressurisation.
- Engine chill.
- Propellant-load complete.
- Final flight director poll.
- Flame-management activation.
- Engine start.
- Liftoff.

The player can:
- Run an automated countdown.
- Pause/hold.
- Abort.
- Resume after a fault is cleared.
- Inspect telemetry.
- Configure simplified or advanced propellant loading.

Countdown events must read actual tank and ground-system state. A “propellant loaded” message cannot appear merely because a timer reached zero.

## 20. Barge and ocean recovery

If barges are included, model them as mobile facilities:
- Position and heading.
- Dynamic-positioning error.
- Heave, pitch and roll.
- Sea state.
- Deck landing/catch equipment.
- Mooring/anchor state where applicable.
- Vehicle recovery condition.
- Servicing and transport status.

A full hydrodynamic ship model is unnecessary initially. A simplified six-degree-of-freedom vessel response with configurable wave conditions is enough for gameplay.

---

# PART VIII — MISSION, UI AND WORLD PERSISTENCE

## 21. Mission system

Missions should be scenario definitions, not a career progression system.

Each mission defines:
- Vehicle configurations.
- Launch site.
- Starting state.
- Objectives.
- Allowed/required phases.
- Payload.
- Weather.
- Failure conditions.
- Recovery options.
- Historical evidence notes.
- Scoring dimensions.
- Expected event sequence.

### 21.1 Multi-objective results

Report each objective independently:
- Launch.
- Ascent.
- Staging.
- Orbit insertion.
- Payload deployment.
- Propellant transfer.
- Relight.
- Entry.
- Booster recovery.
- Ship recovery.
- Catch.
- Post-flight safing.

A mission can be partially successful. Do not collapse it into one red FAIL banner.

### 21.2 Historical scenario library

Recommended initial scenarios:
- Starhopper short hop.
- SN5/SN6 150 m hop.
- SN8 high-altitude flight.
- SN9 relight failure.
- SN10 post-touchdown fire.
- SN11 avionics/engine event.
- SN15 successful high-altitude landing.
- Flight 1 integrated launch and pad damage.
- Flight 2 hot staging.
- Flight 4 controlled ocean recovery.
- Flight 5 booster catch.
- Flight 6 catch abort and ocean divert.
- Flight 7 vibration/propulsion anomaly.
- Flight 8 engine-bay propellant mixing/ignition anomaly.
- Flight 9 reflown booster and separate ship/booster losses.
- Flight 10/11 mature V2 objectives.
- Flight 12 V3 first-flight engine-out and booster recovery failure.
- Flight 14 orbital payload mission and ocean returns.
- Flight 15 V3 split-outcome profile: Ship orbital return and tower catch; Super Heavy catch abort and offshore loss.

For events where public root-cause evidence is incomplete, scenario descriptions must say so. The player may experience a game-designed fault chain, but it must not be labelled the actual historical cause.

## 22. Mission-control / broadcast UI

The UI should be inspired by the information hierarchy of public launch broadcasts but have an original design and visual identity.

### 22.1 Primary HUD

- Vehicle identity and generation.
- Flight phase.
- Mission elapsed time / countdown.
- Altitude.
- Velocity and vertical speed.
- Acceleration / G-load.
- Dynamic pressure.
- Attitude and angular rates.
- Propellant mass by fluid/tank.
- Engine status by engine.
- Control authority / actuator state.
- Navigation confidence.
- Thermal and structural warnings.
- Autopilot/manual state.
- Recovery target and status.

### 22.2 Dual-vehicle panel

When stages are separated:
- Ship and Booster each get independent telemetry.
- Current player-controlled vehicle is obvious.
- Other vehicle's autopilot state is visible.
- Both recovery outcomes remain visible.
- Switching vehicle does not pause the other.

### 22.3 Event timeline

Every event includes:
- Simulation timestamp.
- Vehicle ID.
- Mission phase.
- Event code.
- Severity.
- Short label.
- Source subsystem.
- Evidence class if historical.
- Associated alert/telemetry snapshot.

Events should be data-driven and usable for historical scenario playback, post-flight diagnostics and mission scoring. This is not a replay system; it is a live event log and flight record.

### 22.4 Alerts

Use severity classes:
- INFO
- CAUTION
- WARNING
- CRITICAL
- ABORT / SAFETY ACTION

Avoid alert spam. Group repeating alerts, show first occurrence and current state, and provide a detail view.

### 22.5 Touch interface

On a phone:
- Landscape gameplay.
- Safe-area-aware HUD.
- Left-side attitude/throttle control zone.
- Right-side camera, stage, autopilot and interaction controls.
- Customisable button layout.
- One-thumb assisted mode and two-thumb manual mode.
- Optional gyro.
- Haptic feedback for key transitions if available.
- Keep small text out of critical controls.

The user should be able to read the main telemetry at 720p internal resolution on a 1080p phone display.

## 23. Exactly four independent Worlds

This is a hard project requirement.

There must be exactly four save slots called **Worlds**. Each World is a separate persistent sandbox instance. Do not add a fifth autosave slot, hidden quick-save World or cloud-only World that changes the count.

Each World owns:
- World ID and name.
- Simulation time and time acceleration state.
- Facilities and pad condition.
- Vehicles and individual component condition.
- Barges and mobile assets.
- Locations and unlocked/available sites.
- Propellant inventories.
- Orbital objects, depots and payloads.
- Active mission and phase.
- Weather and environment settings.
- Damage, inspections and repairs.
- User sandbox settings.
- Event/mission history needed for continuity.

### 23.1 Isolation

Loading World 2 must not mutate World 1. Each save must have its own entity IDs, simulation clock, random seed, facility state, inventory and active mission. No shared mutable singleton should hold gameplay state across Worlds.

### 23.2 Continuous saving

Use safe autosave checkpoints:
- After major state transitions.
- After vehicle spawn/configuration.
- After staging.
- After catch/splashdown.
- After repair/refuel.
- At regular intervals during active simulation.
- Before app background/suspension where possible.

Avoid writing the entire World file every frame. Use a transactional snapshot plus event/delta log or another tested strategy.

### 23.3 Crash safety

- Write to a temporary file.
- Flush and validate.
- Replace the previous snapshot atomically where supported.
- Keep a recoverable last-known-good snapshot inside that same World slot.
- Validate schema version and checksums.
- Handle interrupted writes.
- Never restore another World as a fallback for a corrupt World.

### 23.4 Versioning and migration

Each World has a schema version. When the simulation changes, migrate saved data explicitly. Missing fields receive documented defaults. Unknown future fields should not be destructively discarded if forward-compatible storage can preserve them.

### 23.5 Save performance

Large event logs should be bounded or compacted into summaries. Orbital objects should use compact state. Do not store full rendered scene trees or every frame of physics.

---

# PART IX — TESTING AND VALIDATION

## 24. Test strategy

A technically ambitious simulator needs a test harness before it needs a large world.

### 24.1 Unit tests

Test:
- Unit conversions.
- Gravity and atmosphere functions.
- Engine state transitions.
- Tank mass conservation.
- Pressure/temperature bounds.
- Propellant transfer conservation.
- Vehicle mass and centre-of-mass updates.
- Damage propagation graph.
- Autopilot mode transitions.
- Save/load and migration.
- World isolation.

### 24.2 Physics regression tests

For a fixed configuration and seed:
- Vehicle remains stable at rest.
- Engine thrust accelerates in the expected direction.
- Fuel mass decreases monotonically during burn.
- Propellant is conserved through transfer.
- Gravity-only trajectory matches expected numerical behaviour.
- Drag opposes relative airflow.
- Flaps create the expected directional response.
- Stage separation produces two independent bodies.
- Floating-origin shift preserves relative positions and velocities.
- Pause and time acceleration do not corrupt the state.

### 24.3 Historical envelope tests

Do not demand exact reproduction of internal telemetry that is not public. Validate broad observable milestones:
- Starhopper can perform a low hop and land.
- SN8 scenario can reproduce ascent, belly-flop, flip and a pressure-limited landing outcome.
- SN15 scenario can complete a high-altitude profile and landing.
- Flight 2 scenario can execute hot staging.
- Flight 5 scenario can complete a catch.
- Flight 6 scenario can abort catch and divert safely.
- Flight 14 scenario can reach an orbit-like trajectory and deploy payload.
- Flight 15 regression scenario reproduces the observed split outcome: Ship reaches the tower catch; booster independently terminates boostback, detects an off-corridor state, aborts the catch and diverts offshore. Keep the low-fuel-mass alarm's underlying cause unresolved unless new evidence establishes it.

### 24.4 Fault injection tests

Test one fault at a time before chaining faults:
- Engine no-start.
- Engine shutdown.
- Feed restriction.
- Tank pressure loss.
- Propellant leak.
- Sensor bias.
- Flap actuator jam.
- Grid-fin degradation.
- Tile-zone loss.
- Fire.
- Navigation disagreement.
- Tower sensor fault.
- Catch interlock abort.

Then test credible combinations. Avoid random multi-fault chaos before individual causal links work.

### 24.5 World persistence tests

- Create four Worlds.
- Give each distinct vehicle/facility/propellant/weather state.
- Save all four.
- Load each in random order.
- Verify no cross-contamination.
- Simulate in one World and verify the other three remain unchanged.
- Force app interruption during save.
- Verify recovery from a partial write.
- Upgrade schema and test migration.

### 24.6 Device profiling

The target Galaxy A15 5G must be used for real profiling. Record:
- Average and 1% low FPS.
- CPU time per simulation subsystem.
- GPU frame time.
- Peak memory.
- Thermal throttling.
- Battery use.
- Load times.
- Save time.
- Touch latency.
- Long-session stability.

Do not claim the target device runs at 60 FPS until a real build has been profiled under a representative scene.

---

# PART X — IMPLEMENTATION PLAN AND PRIORITIES

## 25. What to build first

The research creates a tempting list of dozens of features. The correct order is to build the smallest system that proves the core architecture and then expand it.

### Phase 0 — engine and project foundation

1. Confirm Godot 4 as the engine and benchmark Mobile versus Compatibility renderer on the target device before selecting one.
2. Create the actual Godot project structure.
3. Establish Android export/build pipeline.
4. Verify landscape input and UI safe areas.
5. Run a minimal 3D scene on the target device.
6. Add performance logging.
7. Preserve the existing Android application identity and signing/update requirements.

**Exit criteria:** a 3D test scene builds and runs on Android; no claim of flight simulation yet.

### Phase 1 — one vehicle, one Earth location

1. Earth/local launch-site coordinate model.
2. One Starship configuration.
3. Rigid-body 6-DOF motion.
4. Gravity and basic atmosphere.
5. One simplified engine.
6. Throttle and attitude controls.
7. Fuel consumption and changing mass.
8. Basic telemetry HUD.
9. One test pad and ground contact.

**Exit criteria:** the player can launch, steer, coast and land a simple vehicle with stable repeatable physics.

### Phase 2 — representative Starship flight profile

1. Three sea-level plus vacuum engine configuration.
2. Flaps and RCS.
3. Belly-flop.
4. Landing flip.
5. Landing burn.
6. Header tanks and feed pressure.
7. Local heatshield zones.
8. Basic damage and post-landing safing.

**Exit criteria:** an SN15-like high-altitude mission can be flown end-to-end in a simplified but coherent model.

### Phase 3 — Super Heavy and staging

1. Booster configuration.
2. Engine cluster.
3. Hot-stage profile by generation.
4. Independent Ship and Booster rigid bodies.
5. Stage separation.
6. Booster flip and boostback.
7. Independent autopilots.
8. Player vehicle switching.
9. Ocean divert.

**Exit criteria:** both stages continue flying independently and can achieve different outcomes.

### Phase 4 — Mechazilla and reuse

1. Tower scene and chopsticks.
2. Relative navigation.
3. Catch envelope.
4. Catch interlocks.
5. Physical contact and load transfer.
6. Catch abort and divert.
7. Post-catch safing and inspection.
8. Refurbishment and restacking.

**Exit criteria:** both stages can autonomously return to the tower and be caught when conditions permit; player can override; unsafe catches are aborted.

### Phase 5 — persistent Worlds and sandbox tools

1. Exactly four World slots.
2. Save schema and isolation.
3. Vehicle spawning and configuration.
4. Location selection.
5. Damage editor.
6. Time/weather controls.
7. Continuous save and crash recovery.
8. Historical scenario selector.

**Exit criteria:** a World can be closed and reopened with vehicle, facility, damage, inventory and mission state intact; the other three Worlds remain independent.

### Phase 6 — orbital mission capability

1. Stable orbital insertion.
2. Coast and attitude/power management.
3. Payload deployment.
4. Deorbit targeting.
5. Entry and return.
6. Orbit display and map.
7. Basic relative motion.

**Exit criteria:** the player can complete an orbital mission and return the vehicle.

### Phase 7 — orbital logistics

1. Tanker and depot configurations.
2. Rendezvous.
3. Docking.
4. Transfer connections.
5. Chill-down.
6. Pressure differential and flow.
7. Propellant inventory.
8. Long-duration storage.
9. Multi-tanker campaign scheduling.

**Exit criteria:** multiple launches can build a depot inventory and a lander can refuel in orbit.

### Phase 8 — locations and advanced mission content

1. Starbase historical/current site configurations.
2. SLC-37.
3. LC-39A.
4. VAB and distant Artemis/SLS scenery.
5. Ocean recovery zones.
6. Barges and offshore operations.
7. Lunar mission profile based on the October 2026 NASA architecture.
8. Advanced crew/HLS readiness systems.

Do not build a detailed Moon, Mars or full Solar System environment before Earth flight, recovery and orbital mechanics work reliably.

## 26. What not to build yet

To protect scope and performance, defer:
- Career mode.
- Replay system.
- Economy/tycoon progression.
- Full crew life-support simulation.
- Full CFD.
- Full finite-element structural simulation.
- Thousands of independently simulated heatshield tiles.
- Full global weather simulation.
- Full hydrodynamic ocean/ship simulation.
- Every historical pad and prototype at once.
- A detailed playable SLS.
- Speculative V4 hardware.
- Multiplayer.
- A huge open-world map before flight physics are stable.

These may be considered later, but they are not required to prove the core simulator.

## 27. Highest-risk engineering problems

Ranked by dependency and technical difficulty:

1. **Engine/project foundation:** the repository currently has a native Android shell, not the planned Godot game. Engine integration must be resolved first.
2. **6-DOF flight dynamics:** the basis for all meaningful control and recovery.
3. **Vehicle mass properties:** tank geometry, changing mass and centre of mass affect every manoeuvre.
4. **GNC and autopilot:** manual control alone is not enough for two-stage autonomous recovery.
5. **Atmospheric entry and thermal protection:** must be stable and spatially localised.
6. **Independent dual-stage simulation:** both vehicles must continue to evolve without pausing.
7. **Catch mechanics:** relative motion, interlocks and physical contact are harder than an animation.
8. **World persistence:** four isolated continuous saves with complex entity state.
9. **Cryogenic transfer:** pressure, temperature, settling, flow and mass conservation.
10. **Android performance:** the combined physics, visuals, UI and persistent world must fit a 4 GB device.

## 28. Open decisions that should be resolved before coding the relevant system

- Exact engine integration route: Godot Android export as the main app, or a deliberate native host integration.
- Whether the first playable flight uses SN5/SN6-style hops or an SN15-style full profile. Recommended: simple hop as a physics test, then SN15-like profile.
- Whether the game uses real-world full scale for all Earth flight distances. Recommended: yes, with floating origin.
- Initial physics integrator and coordinate architecture.
- Which engine parameters are public sourced vs game-tuned.
- How component condition is represented numerically and categorically.
- Whether destroyed vehicles can be scrapped/replaced or repaired at a facility.
- Which historical vehicle meshes are included in the first asset set.
- Which public 3D assets have licences suitable for redistribution.
- Whether orbital time acceleration is capped during rendezvous and docking.
- How save snapshots and event logs are compacted.
- Which location becomes the first fully detailed playable environment. Recommended: Starbase.

---

# PART XI — REQUIRED DATA AND SOURCE PIPELINE

## 29. Data architecture

All vehicle, engine, facility, mission and damage definitions should be external data resources with schema versions. Avoid scattering numerical values through scripts.

Recommended content groups:
- Vehicle definitions.
- Engine definitions.
- Tank definitions.
- Aerodynamic profiles.
- Heatshield profiles.
- Avionics/navigation profiles.
- Control-surface profiles.
- Launch-site definitions.
- Tower/catch definitions.
- Weather presets.
- Mission definitions.
- Failure definitions.
- Historical event records.
- Evidence/source records.

Every numerical value should carry:
- Value.
- Unit.
- Source.
- Evidence classification.
- Confidence or uncertainty range where appropriate.
- Date accessed.
- Whether it is real-world, estimated or game-tuned.

### 29.1 Unit system

Use SI internally:
- metres.
- seconds.
- kilograms.
- newtons.
- pascals.
- kelvin.
- radians.
- kilograms per second.

Convert to ft, mph, lbf, psi and degrees only at UI boundaries. Store unit metadata and test conversions. Do not mix tonnes, metric tons, short tons and pounds without explicit conversion.

### 29.2 Source provenance

For each source, record:
- Publisher.
- Document title.
- URL.
- Publication date.
- Access date.
- Source type.
- Claims supported.
- Limitations.
- Reuse/licensing status.

A source can support factual understanding without granting permission to copy its images, code, data files or 3D assets.

## 30. Primary-source priority list

### NASA
- NASA OIG HLS contract audit, IG-26-004: https://oig.nasa.gov/wp-content/uploads/2026/03/final-report-ig-26-004-nasas-management-of-the-human-landing-system-contracts.pdf
- NASA October 2026 revised lander architecture: https://www.nasa.gov/missions/artemis/nasa-partners-accelerate-lander-development-for-2028-moon-missions/
- NASA TechPort cryogenic transfer project 116764: https://techport.nasa.gov/projects/116764
- NASA Technical Reports Server: https://ntrs.nasa.gov/

### FAA and U.S. Government
- FAA SLC-37 project: https://www.faa.gov/space/stakeholder_engagement/spacex_starship_ccsfs
- FAA LC-39A project: https://www.faa.gov/space/stakeholder_engagement/spacex_starship_ksc
- FAA Boca Chica project: https://www.faa.gov/space/stakeholder_engagement/spacex_starship
- GAO-26-108556: https://files.gao.gov/reports/GAO-26-108556/index.html
- Federal Register SLC-37 SEIS notice: https://www.govinfo.gov/content/pkg/FR-2026-09-29/html/2026-19897.htm

### SpaceX
- Starship launch archive: https://www.spacex.com/launches/
- Starship V3 development update: https://www.spacex.com/updates/
- Flight 12: https://www.spacex.com/launches/starship-flight-12
- Flight 13: https://www.spacex.com/launches/starship-flight-13
- Flight 14: https://www.spacex.com/launches/starship-flight-14
- Flight 15: https://www.spacex.com/launches/starship-flight-15

### Existing project research
- Flight history and failure analysis.
- Vehicle development and variant analysis.
- Official-source research addendum.
- Master game plan.
- Research sources and licensing register.

---

# PART XII — FINAL ENGINEERING CONCLUSIONS

## 31. The minimum credible simulator

The minimum credible product is not “a 3D rocket that goes up”. It is:

- One accurately configured vehicle.
- Stable 6-DOF dynamics.
- Thrust and propellant consumption.
- Basic atmospheric flight.
- Player control and assisted control.
- Flight-phase state machine.
- Telemetry derived from real simulation state.
- A recoverable landing.
- Persistent damage/condition.
- A World save that survives app restart.

Only after that works should the project add the second stage, autonomous recovery and complex facilities.

## 32. The defining simulator

The defining experience is the complete two-stage reusable loop:

1. Configure Ship and Booster.
2. Prepare the pad and load propellant.
3. Launch and fly ascent.
4. Hot-stage according to vehicle configuration.
5. Fly one stage while the other continues under independent autopilot.
6. Return Super Heavy.
7. Return Starship after its mission.
8. Assess both catch decisions.
9. Catch, divert or splash down each stage independently.
10. Secure, inspect, repair, refuel and restack.
11. Preserve every outcome in the current World.

The player's skill should matter at every step, but automation must be credible enough to operate the other vehicle and to make safe decisions.

## 33. The long-term simulator

Once the Earth recovery loop is robust, the research supports a much wider sandbox:

- Historical prototype programme.
- V1/V2/V3 vehicle family.
- Multiple launch facilities.
- Orbital payload missions.
- Tanker and depot operations.
- Cryogenic propellant transfer.
- Multi-launch logistics campaigns.
- Revised Artemis HLS mission profile.
- Lunar operations.
- Long-duration orbital storage.
- Persistent ground and vehicle maintenance.

These systems become possible because the same core vehicle, propulsion, navigation, mission and persistence architecture is reused. They should not be built as disconnected minigames.

## 34. Final recommendation

**Build the simulation core before expanding the content library.**

The first technical milestone should be a Godot 4 Android 3D test build with one vehicle, fixed-step 6-DOF physics, gravity, atmosphere, thrust, fuel use and a telemetry panel. The next milestone should be a controllable SN15-style flight profile. Then add Super Heavy, independent autopilot and the physical catch loop.

Do not begin by modelling every Starship generation, all launch sites, the Moon and a large asset catalogue. Those are content milestones. The hard part is the reusable simulation architecture underneath them.

The three original research documents provide the historical and technical evidence. This deep-dive document turns that evidence into the engineering work required to build the game while preserving the distinction between real-world facts, programme plans, engineering inference and deliberate gameplay abstraction.
