# Orbital, Payload and Space Operations Research

**Status:** research specification; implementation remains subject to the master feature lifecycle.  
**Primary references:** NASA GN&C, RPO/docking, SmallSat launch/deployment, IDSS and conjunction assessment.

## 1. Orbital architecture

Start with a two-body Earth model. Store orbital state as an Earth-centred inertial position/velocity vector or a numerically stable equivalent, with explicit epoch and frame. Derive classical orbital elements for display; do not use orbital elements as the only authoritative state near singular cases such as circular/equatorial orbits.

Required frames:
- ECI: inertial propagation and orbital state.
- ECEF: Earth-fixed location and rotating ground.
- Launch-site ENU/NED: local pad azimuth, elevation and wind.
- LVLH/RTN: relative orbital motion and rendezvous displays.
- Vehicle body: thrust, attitude and sensor axes.

Earth rotation matters: launch-site inertial velocity is not zero. Launch azimuth, inclination, target orbit and site latitude must be treated consistently. Earth rotation and frame transforms need unit tests and reference cases.

### 1.1 Propagation and manoeuvres

Initial feature order:
1. Two-body propagation and orbital element conversion.
2. Ascent target insertion and circularisation.
3. Coast, apoapsis/periapsis and period display.
4. Prograde/retrograde/radial/normal burn nodes.
5. Deorbit and atmospheric entry interface targeting.
6. Rendezvous phasing and relative motion.
7. Approach corridor, keep-out zone and collision avoidance.
8. Docking and station/depot operations.

Use adaptive integration or a stable fixed-step propagator with event detection for burns and close approaches. Time warp must preserve orbital phase and detect threshold crossings. Avoid using a low-rate approximate propagator during close proximity or docking.

### 1.2 Trajectory planning workstation

Inputs: departure state, vehicle/configuration, target orbit or waypoint, burn constraints, payload mass, available propellant, recovery target and desired time window.

Outputs:
- predicted trajectory and ground track;
- apoapsis/periapsis, inclination, eccentricity and period;
- estimated delta-v and propellant budget;
- reserve and uncertainty envelope;
- re-entry corridor and recovery-site feasibility;
- warnings for unsupported or infeasible objectives.

The planner must show assumptions and confidence. The flight computer receives a versioned plan object; it does not directly teleport the vehicle to the predicted path. In-flight replanning updates the plan without resetting physical state.

## 2. Payload and cargo integration

A payload is a physical persistent entity with stable ID, mass, centre of mass, dimensions, bounding volume, mounting interface, separation interface, target orbit and evidence label.

Payload manifest stages:
1. Choose a supported payload from catalogue or active World inventory.
2. Select adapter, rail, carrier or dispenser.
3. Configure position/orientation and deployment order.
4. Validate geometry, envelope, mounting points, load path and mass properties.
5. Validate vehicle capability and target orbit.
6. Confirm mission and persist the manifest.

The validation engine should check satellite-to-adapter, adapter-to-carrier and carrier-to-vehicle interfaces; door/fairing clearance; centre-of-mass shifts; collision geometry; deployment direction; separation velocity; and collision-safe timing. Unsupported interfaces are blocked with actionable messages.

Use simple but explicit deployment physics: release mechanism unlocks, spring/pusher or commanded separation impulse acts, constraints are removed, and the payload becomes an independent World entity. Do not simply spawn a satellite in orbit. Its resulting orbit follows the release state and separation velocity.

Start with simple payload archetypes: small satellite, larger bus, rideshare carrier, cargo pallet and station module. Visual models can be procedural placeholders, but physical dimensions/mass/interface must be independently defined and the placeholder labelled.

NASA SmallSat Institute launch/deployment guidance emphasises early separation-system compatibility and integration; use this as a process reference, not as proof of Starship-specific interfaces.

## 3. Rendezvous and proximity operations

Rendezvous is not just two objects moving toward each other. The game should show relative position, relative velocity, line of sight, closing rate, attitude and keep-out boundaries. Use relative orbital motion models such as Hill/Clohessy-Wiltshire approximations only within their assumptions; switch to full propagated relative state for wider trajectories and nonlinear conditions.

Operational stages:
- target acquisition and orbit determination;
- phasing/transfer;
- far-range approach;
- hold points and relative navigation updates;
- close approach with bounded closure rate;
- collision-avoidance manoeuvre if limits are exceeded;
- final alignment and docking/capture.

Autopilot should stop at hold points and explain why if sensor confidence or target state is insufficient. Manual approach remains available. Relative navigation may use ideal state initially, then add sensor noise/bias as scenario options.

NASA JSC RPO references emphasise manual piloting, collision avoidance, approach planning and separation manoeuvres. Its docking research includes 6-DOF tests, fault injection, contact forces and interface compatibility.

## 4. Docking, berthing and mating

Represent each docking interface as a typed port: position, orientation, capture envelope, approach axis, latch geometry, permitted relative velocity/angular rate, structural limits and compatible counterpart types. Distinguish docking (direct mating) from robotic capture/berthing.

A successful connection requires:
- relative position and orientation inside the capture envelope;
- relative translational and angular rates within limits;
- no collision with non-interface geometry;
- contact at the intended mating surfaces;
- latch/soft-capture state transitions;
- measured impulse and load within structural limits;
- hard capture only after the interface reports valid alignment.

Model compliant contact and constraints. A connection cannot succeed by snapping, teleporting or zeroing relative velocity. Failed capture should permit rebound, abort, hold or retreat.

NASA's International Docking System Standard is a useful reference for interface discipline, but do not claim Starship uses IDSS unless a specific source establishes that configuration. Use an original generic simulator interface for Starship-specific refuelling concepts where public details remain unknown.

## 5. Orbital depots and propellant transfer

Begin only after persistent orbital objects and docking are stable. A depot stores separate propellant inventories and has physical ports, transfer state, temperature/pressure abstractions, transfer rate limits, line conditioning and leak/interlock states.

Transfer sequence:
1. Verify compatible ports and vehicle/depot configuration.
2. Establish stable docked/berthing state.
3. Verify receiving capacity and source inventory.
4. Connect fluid interface and validate seal/interlock.
5. Condition line and perform transfer under bounded flow.
6. Update source and receiver mass, centre of mass and pressure state.
7. Record transferred mass and residual inventory.
8. Disconnect and verify safe separation.

Do not infer real Starship orbital refuelling coupling details or transfer rates. Use explicitly game-designed interfaces until public technical evidence exists. Refuelling must conserve mass and must be testable under partial transfer, leak, abort and save/reload.

## 6. Orbital traffic control

The traffic display should list every persistent object in the active World with orbit, epoch, covariance/uncertainty, owner/type and current operational state. Collision warnings need a conjunction estimate and uncertainty, not a red icon triggered by arbitrary distance alone.

Start with deterministic player-created objects and simplified pairwise screening. Add collision avoidance burns only after state propagation and uncertainty representation are stable. Do not claim operational-grade conjunction assessment.

NASA's 2026 Conjunction Assessment Best Practices Handbook provides useful design principles for orbit selection, trackability, ephemeris and risk mitigation. It is not a substitute for real tracking data.

## 7. Stations and assembly

A station is a collection of persistent modules with mass, centre of mass, ports, power/thermal state (if modelled), structural connections and orbit. Start with a small static test station, then allow module approach, docking and assembly. Keep module geometry simple on mobile. Modules should persist as individual entities even when the station is represented as a combined render group.

## 8. Deorbit and recovery

A return plan should include target state, burn timing, entry interface, attitude, thermal constraints, landing/catch site, wind and reserve. Show an uncertainty corridor. The vehicle remains physical during time warp and atmospheric transition. Re-entry must feed thermal and structural systems, and the chosen recovery site must be compatible with vehicle configuration.

## 9. Moon, Mars and deep space

Do not unlock this work by arbitrary progression. It is an approved future sandbox expansion gated by Earth acceptance.

**Moon:** near-vacuum; no atmospheric entry phase and no aerodynamic deceleration. Landing is retropropulsive, with lunar gravity, terrain slope, dust and surface hazards. HLS is a dedicated lander configuration, not an Earth-return Ship with a different skin.

**Mars:** thin CO2 atmosphere, non-negligible aerodynamic heating, large atmospheric density/wind uncertainty, dust and terrain hazards. Use separate Mars atmosphere and gravity data. Entry/descent/landing must account for uncertainty and site altitude. Earth aerodynamics and heatshield tuning cannot be copied unchanged.

**Deep space:** use patched-conic or other staged transfer models after Earth two-body propagation is reliable. Include communication-delay abstractions, mission time management and destination-specific vehicle/environment compatibility. Avoid n-body complexity until a concrete feature requires it.

## 10. Acceptance tests

- ECI/ECEF conversion and Earth-rotation tests.
- Two-body propagation against analytical circular/elliptical cases.
- Orbital element round-trip tests with singular-case handling.
- Burn impulse and delta-v accounting.
- Time-warp event detection.
- Payload mass/centre-of-mass integration.
- Deployment impulse and persistent object creation.
- Relative-motion and keep-out-zone tests.
- Docking contact, alignment, velocity and load rejection tests.
- Refuelling mass conservation and interrupted-transfer recovery.
- World save/reload for payloads, stations, depots and docking state.
- Collision screening repeatability and uncertainty display.

## Sources

- NASA JSC [Guidance, Navigation & Control](https://www.nasa.gov/reference/jsc-guidance-navigation-control-subsystems/)
- NASA JSC [Spaceflight Operations](https://www.nasa.gov/reference/jsc-spaceflight-operations/)
- NASA JSC [Rendezvous, Proximity Operations & Docking](https://www.nasa.gov/reference/jsc-rendezvous-prox-ops-docking-subsystems/)
- NASA [2026 ISAM State of Play](https://assets.science.nasa.gov/content/dam/science/missions/isam/ISAM_State_of_Play_2026.pdf)
- NASA SmallSat Institute [Integration, Launch and Deployment](https://www.nasa.gov/smallsat-institute/sst-soa/integration-launch-and-deployment/)
- NASA [Architecture Standards / IDSS context](https://www.nasa.gov/architecture-standards/)
- NASA [Conjunction Assessment Best Practices Handbook](https://www.nasa.gov/wp-content/uploads/2026/08/ca-handbook-volume1-nasa-sp-20205011318-rev2-vol1.pdf)
- NASA [Mars EDL Atmospheric Perspective](https://academic.oup.com/edited-volume/62111/chapter-abstract/549097909)
- NASA [2024 ACR White Papers](https://www.nasa.gov/wp-content/uploads/2024/12/acr24-compiled-white-papers.pdf)
