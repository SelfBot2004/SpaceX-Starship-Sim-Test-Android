# Super Heavy and Two-Stage Stack Implementation Guide

## 1. Goal

Add Super Heavy as a separate operational vehicle and make a complete two-stage mission possible. It must not be a decorative booster attached to the Ship. It has independent rigid-body state, propulsion, propellant, guidance, controls, telemetry, failure, recovery and persistence.

## 2. Data and scene model

Create a typed Booster configuration and runtime scene with:
- overall dimensions and collision envelope based on documented public references;
- dry mass, propellant capacity, tank layout, CoM and inertia estimate;
- engine family/count/placement and thrust/mass-flow configuration;
- grid fins, hot-stage/separation hardware and recovery interfaces as applicable to the chosen variant;
- landing legs or catch pins only where the selected booster configuration requires them;
- collision geometry separate from visual meshes;
- evidence/confidence fields and variant revision.

Do not infer exact internal tank, engine or structural details from exterior imagery. Use an explicit simplified model where public data is unavailable.

## 2A. Hot-staging ring and generation-specific hardware

Do not model every generation with the same detachable cylinder.

- V1/V2-style boosters use a separate vented hot-staging ring/interstage. It has an explicit vented-panel layout, attachment/support structure, thermal exposure state and a delayed post-separation jettison event.
- V3 uses an integrated hot stage at the top of the booster. The forward LOX dome is exposed to Ship engine exhaust; the model must distinguish the integrated protective structure from the older single-use ring. V3's integrated hot stage remains attached to the booster after separation.
- Ship ignition begins before mechanical stage separation. When the selected configuration requires hot staging, the stack controller must reject separation until a valid Ship ignition event is registered and the ring is in an acceptable exposed/healthy state.
- Record ring heat flux, peak temperature, dynamic pressure, axial load, thermal/structural damage, lifecycle state and jettison timing.
- The vent and shield geometry is a scale-aware visual reconstruction, not production CAD. Ring material properties, heat-transfer coefficients, pressure limits and allowable loads are gameplay assumptions unless independently evidenced.
- Do not claim that a lumped thermal model reproduces NASA CFD. NASA's published hot-staging work is a qualitative/CFD reference for exhaust flow through the interstage and around the booster.

The active implementation and test boundary is tracked in [SUPER_HEAVY_PHASE_2_IMPLEMENTATION.md](SUPER_HEAVY_PHASE_2_IMPLEMENTATION.md).

## 3. Vehicle independence

Use a common vehicle interface for Ship and Booster, but keep their configurations and state separate. Shared code may implement generic propulsion, telemetry, damage, guidance interfaces and save operations. Do not force both vehicles into a single hard-coded Ship script.

Each vehicle needs its own:
- unique vehicle ID and variant;
- rigid body, mass properties and tanks;
- engine roster and engine health;
- control mode and autopilot phase;
- mission target and recovery plan;
- component condition/damage;
- telemetry stream and event history;
- save/load record.

The World should store a collection of vehicle records, not a single current Ship snapshot. Selecting the active camera/vehicle must not change the other vehicle's simulation.

## 4. Stack and launch sequence

Implement the stack as a parent assembly only while mechanically attached. At liftoff, Ship and Booster must move as a coupled stack with combined mass and coherent rigid-body motion. Do not duplicate gravity/drag or apply full stack thrust twice.

Sequence:
1. Vehicle/site compatibility checks.
2. Tanking/fueling state and ground systems.
3. Countdown, engine chill/ignition and thrust verification.
4. Liftoff and tower clearance.
5. Ascent with combined stack aero and guidance.
6. Hot-stage sequence if selected and supported by the chosen evidence profile.
7. Mechanical separation and independent rigid-body state transfer.
8. Ship ignition/mission continuation.
9. Booster flip/boostback, entry, landing/catch or alternate recovery.
10. Ship payload deployment/orbit or suborbital return.
11. Independent recovery and World persistence for both vehicles.

Staging must conserve momentum within the documented separation impulse. Define the separation impulse in configuration and record its source/assumption. Ensure neither body inherits the other's later forces.

## 5. Booster guidance and recovery

Build the booster state machine separately:
- ascent;
- staging preparation;
- separation;
- boostback (where profile requires);
- entry;
- landing approach;
- landing burn;
- tower catch, landing pad or barge recovery;
- secured, failed or diverted.

Use engine availability and fuel prediction to select a recovery mode. The booster must be able to fail independently while the Ship continues, and vice versa. Implement missed catch and divert/landing outcomes. Do not silently force a successful recovery.

The Ship's tower catch and Super Heavy catch are distinct configurations; public evidence supports different operational history/capability. Label gameplay-only Ship catch mechanics accordingly.

## 6. Player control and autopilot handoff

Expose a vehicle focus selector. Manual/autopilot authority belongs to each vehicle independently. Examples:
- Player manually flies Ship while Booster autopilot executes boostback.
- Player switches to Booster during entry while Ship autopilot completes insertion.
- Player returns control to Ship without losing its state or control mode.

Record focus changes and authority changes in telemetry. Provide clear HUD labels so the player knows which vehicle is being controlled.

## 7. Failure and recovery scenarios

At minimum test:
- one engine fails before liftoff;
- engine-out during ascent;
- failed staging;
- separation impulse error;
- Booster guidance loss;
- booster missed catch;
- Ship guidance loss;
- Ship engine-out during landing;
- independent vehicle collision/near miss;
- one vehicle recovered while the other is lost;
- app save/restore while both vehicles are in flight.

Failure scenario definitions in `data/failures/` are catalogues until connected to runtime behaviour.

## 8. Persistence and telemetry

Store each vehicle as an independently versioned record under its World. Include current physical state, mass/propellant, engine status, damage, flight phase, guidance, recovery target, mission link and last telemetry sequence. Preserve a shared mission/stack ID to relate the two records.

Telemetry must identify vehicle ID and mission ID on every sample. Do not use a single global "ship" channel for both stages.

## 9. Verification and completion

Automated tests must demonstrate:
- coupled stack liftoff;
- correct mass and thrust accounting;
- separation and momentum consistency;
- independent subsequent forces and guidance;
- independent manual/autopilot handoff;
- independent failure and recovery;
- save/load of both vehicles;
- complete two-stage end-to-end mission with outcomes recorded for each vehicle.

Do not call the two-stage system implemented until a complete stack flight runs repeatedly and each vehicle can be controlled, failed, recovered and restored independently.
