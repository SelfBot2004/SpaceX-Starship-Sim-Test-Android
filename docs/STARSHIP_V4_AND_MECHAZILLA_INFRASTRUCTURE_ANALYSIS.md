# Starship V4 and Mechazilla Infrastructure Analysis

**Document type:** Vehicle-generation research and simulator infrastructure design study  
**Research cut-off:** 5 December 2026  
**Project:** Starship Flight Simulator  
**Status:** V4 is a planned / developing configuration. Values below are not all frozen specifications.

---

## 1. Executive summary

Starship V4 is a substantial scale-up, not a minor V3 revision. The clearest recent public statement, attributed to Elon Musk on 15 November 2026, describes a Ship approximately 70 m long, roughly 40% longer in the wording of the announcement, with more than 60% additional propellant capacity and nine engines: the existing three sea-level engines plus three additional, higher-thrust Raptor Vacuum engines.

The arithmetic comparison with the approximately 52.1 m V3 Ship is an increase of about 17.9 m, or 34.4%. The quoted “roughly 40%” is the public announcement's rounded comparison; the simulator should store the stated dimensions and calculate the percentage rather than hard-code the rounded percentage.

A January 2026 FAA Final Environmental Impact Statement for Starship operations at Kennedy Space Center independently analyses an evolved configuration up to 150 m overall, with nine Ship engines, up to 35 Super Heavy engines, up to 4,100 metric tonnes of booster propellant, up to 2,650 metric tonnes of Ship propellant, and anticipated maximum lift-off thrust of approximately 103 meganewtons. The EIS does not call this configuration “V4”, so it is corroborating design-envelope evidence, not proof that every FAA-described value is a final V4 specification.

**Simulator recommendation:** add V4 as its own provisional vehicle generation and reserve a third Starbase Mechazilla / launch-and-catch complex for it. Keep the existing two Starbase towers available for earlier generations. Make the new tower taller in the game, but label its exact height as a design assumption until SpaceX publishes a final vehicle/tower interface.

A dedicated third tower is a defensible sandbox-world expansion. It is not yet a confirmed real-world SpaceX construction plan, and the available evidence does not prove that V4 physically cannot use an existing tower.

---

## 2. Evidence hierarchy and confidence

Use these evidence labels throughout the game data and documentation:

- **Publicly stated:** a direct statement attributed to SpaceX leadership or official SpaceX material.
- **Government planning envelope:** a value included in an FAA environmental review. It is important engineering and site-planning evidence, but not necessarily a final production specification.
- **Earlier concept:** a value shown in an earlier concept graphic or secondary compilation which may have been superseded.
- **Derived:** arithmetic calculated from stated dimensions.
- **Simulator assumption:** a deliberate game-design value used where no final public engineering drawing exists.

Do not merge these categories into one apparently authoritative V4 specification sheet.

### Main sources

1. Space.com, 16 November 2026, reporting Elon Musk's 15 November 2026 V4 statement and reproducing the quoted details:  
   https://www.space.com/space-exploration/launches-spacecraft/elon-musk-says-spacexs-starship-already-the-largest-rocket-on-earth-will-get-even-bigger-with-next-gen-v4-model
2. FAA, *SpaceX Starship-Super Heavy Launch Vehicle at Launch Complex 39A at the Kennedy Space Center — Final Environmental Impact Statement, Volume I*, January 2026:  
   https://www.faa.gov/space/stakeholder_engagement/spacex_starship_ksc/SpaceX-SSH-LC-39A-Final-EIS-Volume-I.pdf
3. SpaceX Starship overview, current published V3 baseline:  
   https://www.spacex.com/vehicles/starship/
4. National Academies material containing an earlier V1/V2/V3/V4 comparison graphic. Treat its V4 illustration as an earlier concept, not a final specification:  
   https://www.nationalacademies.org/cdn/materials/a1f3af75-9ea8-40f0-a966-3ae70c7112e0

---

## 3. V3 baseline versus V4 direction

| Attribute | V3 baseline | V4 direction | Evidence / confidence |
|---|---:|---:|---|
| Ship length/height | ~52.1 m | ~70 m | V3 SpaceX baseline; V4 public statement |
| Ship diameter | ~9 m | ~9 m assumed | Existing system diameter; no public V4 diameter change identified |
| Ship engine count | 6 | 9 | Publicly stated |
| Sea-level engines | 3 | 3 | Publicly stated configuration description |
| Vacuum engines | 3 | 6 | Publicly stated |
| Ship propellant | ~1,600 t V3 baseline | >60% more than V3; FAA envelope up to 2,650 t | Public statement + government planning envelope |
| Booster engines | 33 | Up to 35 in FAA KSC analysis | Government planning envelope |
| Booster propellant | ~3,650 t V3 baseline | Up to 4,100 t in FAA KSC analysis | SpaceX V3 baseline + government planning envelope |
| Full stack height | ~124.4 m | Up to 150 m in FAA KSC analysis | Government planning envelope |
| Maximum lift-off thrust | ~8,240 tf V3 reference | ~103 MN in FAA KSC analysis | Different configuration baselines; do not compare as exact final rating |

The FAA EIS states that the configuration analysed for LC-39A could have up to 35 Raptor engines on Super Heavy and nine on Starship. It lists up to 4,100 MT of booster propellant, up to 2,650 MT of Ship propellant, approximately 103 MN maximum lift-off thrust, and approximately 28 MN maximum Ship thrust. These values are a useful coherent high-end planning envelope for the simulator's V4-class configuration.

The FAA document does not explicitly identify that vehicle as “V4”. Keep the provenance attached to each value.

### 3.1 Do not use the old 61 m Ship figure as the current V4 target

An earlier V4 concept graphic showed approximately 61 m for Ship and approximately 142 m overall. The November 2026 statement instead gives approximately 70 m for Ship and says the complete vehicle is probably closer to 150 m. The earlier graphic is useful for development history but is superseded for the current provisional game target.

The FAA's “up to 150 m depending on configuration” is a maximum planning envelope, not a guarantee that every V4 stack will be exactly 150 m.

### 3.2 Derived dimensions

Using the latest approximately 70 m Ship figure and the FAA's up-to-150 m total stack envelope gives a rough remaining stacked height of around 80 m for the booster and interstage/stack interfaces combined. This is a derived approximation, not a published booster drawing or an exact booster height.

An earlier concept graphic used approximately 81 m for the booster. It is plausible as a scale reference, but the simulator should not treat it as confirmed.

---

## 4. What the V4 changes mean for vehicle simulation

### 4.1 Vehicle geometry and mass properties

V4 needs a separate vehicle configuration, not a scale multiplier applied to V3.

Store independently:
- Ship overall length and diameter.
- Nose, tank barrel, aft dome and engine-section geometry.
- Forward and aft flap positions, dimensions, hinge locations and actuator limits.
- Catch-interface / hardpoint coordinates, once reliable public geometry exists.
- Main and header tank volumes and positions.
- Engine mount coordinates and thrust-vector limits.
- Dry mass, propellant mass, centre of mass and inertia tensor.
- Heat-shield area, tile zones and aerodynamic reference areas.

A longer Ship changes more than the camera framing. It changes aerodynamic moments, centre-of-mass travel as propellant drains, structural bending loads, rotational inertia, landing attitude response, tower clearance and the position of any catch interface relative to the vehicle's base.

Do not scale the V3 collision mesh and assume the result is physically correct. V4 needs its own mass properties and aerodynamic coefficients, even if the first playable implementation uses approximate values.

### 4.2 Propulsion

The extra three Raptor Vacuum engines materially change the Ship's propulsion layout.

The simulator should model:
- Three sea-level engines and six vacuum engines as separate engine groups.
- Engine-specific thrust, mass flow, throttle limits, gimbal envelope and restart state.
- Different engine-out cases, including loss of one or more vacuum engines.
- Engine-group sequencing for launch, orbital manoeuvres, deorbit and landing.
- The impact of additional engine mass and plumbing on dry mass and centre of gravity.
- V4-specific thrust and mass-flow data as provisional configuration values until reliable final values are published.

Do not simply multiply V3 thrust by 1.5. The added engines are vacuum engines, are described as higher-thrust V4 units, and have different operating roles from sea-level Raptors.

### 4.3 Tanks, feed systems and propellant management

The FAA's 2,650 MT Ship and 4,100 MT booster figures provide useful upper-envelope values for a V4-class sandbox configuration. The public statement's “more than 60%” Ship propellant increase is consistent in scale with a substantial tank-capacity redesign.

The game needs:
- New V4 tank volumes and tank geometry.
- Separate LOX and methane mass tracking.
- Header tank capacity and location.
- Pressurisation and ullage behaviour.
- Feed-line pressure, temperature and flow limits.
- Engine-start propellant conditioning.
- Residual propellant and landing reserves.
- Structural and thermal consequences of tank pressurisation.

A larger propellant load changes launch mass, acceleration history, staging conditions, booster return reserves, Ship orbital capability and landing mass. It must feed directly into the physics and mission planner.

### 4.4 Aerodynamics and entry

The additional Ship length changes the geometry of the belly-flop vehicle. The simulator should not assume V3 flap deflections and aerodynamic coefficients remain valid.

V4 needs its own:
- Reference area and drag model.
- Centre of pressure as a function of angle of attack and Mach number.
- Flap lift and drag effectiveness.
- Aerodynamic damping and control authority.
- Heating distribution and local heat-shield zones.
- Entry guidance envelope and landing-flip control tuning.

Until measured data exists, use a documented approximation model and clearly mark it as a simulator assumption.

---

## 5. Does V4 require a taller Mechazilla?

### 5.1 The height comparison

The existing V3 stack is approximately 124.4 m. The FAA's January 2026 LC-39A EIS describes the fully integrated system as up to 150 m depending on configuration. The same EIS describes a proposed Super Heavy catch tower at LC-39A as approximately 480 ft / 146 m tall.

This creates a legitimate design question: a 150 m vehicle envelope is taller than a 146 m tower envelope.

However, **vehicle height and tower height are not directly interchangeable**. A rocket can extend above the top of a tower. What matters for a catch is the exact vertical position of the vehicle's catch hardpoints relative to the tower's chopstick arms, together with arm travel, vehicle clearance, approach trajectory and the structural loads.

The available public sources do not give a complete V4 catch-interface drawing, final V4 hardpoint coordinates, or a confirmed V4 tower arm elevation. Therefore it would be inaccurate to claim that V4 definitely cannot be caught by a V3-era tower.

### 5.2 Why a dedicated taller tower is still a good simulator decision

A dedicated V4 tower is a strong design choice for the sandbox for four reasons:

1. **Clearance and interface margin:** the longer Ship changes where the catch interface sits relative to the vehicle's bottom and top. A new tower can place the arms at the correct elevation without forcing all existing facilities to be rebuilt.
2. **Vehicle separation:** the existing towers can continue serving V1/V2/V3 vehicles while the new tower is configured and tested for V4.
3. **Operational resilience:** a dedicated facility allows V4 integration, launch, catch and refurbishment without blocking the older launch flow.
4. **Future expansion:** the third tower can be designed around V4-class vehicles and later variants, rather than treating each new generation as a retrofit.

This is a game-world infrastructure proposal, not a claim that SpaceX has announced a third Starbase tower specifically for V4.

### 5.3 Recommended simulator facility: Starbase Tower 3

Add a third Mechazilla complex at Starbase:

**Working name:** Starbase Tower 3 — V4 High-Clearance Complex  
**Role:** V4-class launch, booster recovery and Ship recovery  
**Status in game:** Planned / under construction initially; commissioned after construction and checkout milestones  
**Compatibility:** V4 by default; earlier vehicles can be supported if the player selects a compatible mount/arm configuration.

Suggested design rules:
- Make it visibly taller than Starbase Towers 1 and 2.
- Use a provisional overall height of approximately 160 m as a game-design placeholder only. This is not a published SpaceX tower specification.
- Make the chopstick arm elevation and vertical travel independently configurable in the facility data.
- Define the catch-arm centreline from the selected vehicle's hardpoint coordinates, not from total vehicle height.
- Provide additional arm clearance for the longer V4 upper stage and its flaps.
- Increase tower structural strength, foundation capacity and allowable catch loads as V4-specific parameters.
- Give the tower a launch mount, vehicle integration systems, propellant quick-disconnects, cryogenic lines, electrical/data links, deluge/fire suppression and access platforms sized for V4.
- Include inspection and maintenance states for arms, carriages, actuators, load sensors and tower structure.
- Support a safe abort/divert path if a catch is not authorised or the arm system is unhealthy.

The 160 m concept height gives the game a visible margin over the 150 m planning envelope, but should be treated as an art/level-design decision until a detailed structure and catch-interface model is available.

### 5.4 Why not just raise the arms on Tower 1 or Tower 2?

A retrofit could be represented as a possible sandbox upgrade, but it should not be assumed to be trivial. Raising the arms changes structural load paths, carriage rails, tower bracing, access systems, cable routing and catch geometry. It may also take a tower out of service during construction and commissioning.

The game should offer this as a major infrastructure project only if the player wants to upgrade an existing tower. A purpose-built Tower 3 is the cleaner default path.

---

## 6. Tower operation and catch simulation

A V4 tower should not be a static tall mesh with two animated arms. It should be a functioning ground-system actor.

### 6.1 Tower state machine

Suggested states:
- Offline
- Construction
- Commissioning
- Available
- Vehicle integration
- Pre-launch checkout
- Launch configuration
- Booster catch configuration
- Ship catch configuration
- Catch in progress
- Secured vehicle
- Post-catch inspection
- Maintenance
- Faulted / inhibited
- Emergency safe state

The tower should continuously validate its own readiness. A catch can be inhibited by arm position disagreement, actuator faults, load-cell disagreement, structural-limit exceedance, wind limits, lightning constraints, vehicle trajectory uncertainty or communications loss.

### 6.2 Arm and carriage model

Each arm should have:
- Position and velocity.
- Actuator health and operating temperature.
- Load limits and measured loads.
- Independent position sensors.
- Lock and latch state.
- Structural damage and fatigue state.
- Collision envelope.
- Maintenance requirements.

Catch logic should use a target window and predicted vehicle state. It should not simply teleport the vehicle into the arms.

### 6.3 Vehicle/tower compatibility

Each vehicle configuration should publish a catch-interface definition:
- Catch hardpoint positions in vehicle-local coordinates.
- Permitted contact directions and relative velocity.
- Vehicle attitude and lateral-position tolerance.
- Permitted angular-rate envelope.
- Required arm opening and closing positions.
- Maximum expected catch loads.
- Required tower clearance envelope.

The tower configuration should publish:
- Arm centreline elevation.
- Horizontal arm travel.
- Vertical carriage travel.
- Maximum load and dynamic load envelope.
- Supported vehicle-interface profiles.

A compatibility check should happen before launch and again before recovery. If the selected tower cannot safely catch that vehicle, the game should either prevent the mission from selecting that recovery target or require a different landing site.

---

## 7. Other infrastructure consequences of V4

The taller tower is only one part of the upgrade. V4's higher propellant load and engine count should drive changes throughout the launch complex.

### 7.1 Launch mount and flame management

A V4-capable launch mount needs a larger vehicle interface and must account for higher engine count and thrust. The simulator should model:
- Mount load limits.
- Hold-down and release systems.
- Engine plume and thermal loading.
- Water deluge availability and flow.
- Flame trench / deflector condition.
- Debris and pad damage.
- Inspection and refurbishment time.

The FAA EIS describes static-fire testing and the need to verify engine control and performance. Use those operational patterns in the simulator's test and checkout systems.

### 7.2 Propellant farm and ground fluid systems

A larger vehicle requires the ground complex to support higher total propellant quantities and appropriate loading rates. Model:
- LOX and methane tank capacity.
- Storage pressure and temperature.
- Transfer-line flow and chill-down.
- Pumps, valves and quick disconnects.
- Boil-off and venting.
- Loading sequence and hold points.
- Emergency shutdown and safeing.
- Commodity inventory and servicing time.

Do not infer exact pipe diameters or flow rates from propellant capacity alone. Keep those as tunable engineering parameters.

### 7.3 Power, data and safety systems

The new complex should have:
- Redundant power distribution.
- Vehicle/tower telemetry links.
- Independent safety interlocks.
- Fire detection and suppression.
- Lightning protection.
- Access lifts and work platforms.
- Emergency egress and exclusion zones.
- Tower cameras and remote inspection systems.

### 7.4 Refurbishment

The tower and launch mount should have their own persistent condition state in each World. A hard catch, engine plume incident, storm, lightning event or failed actuator should be capable of taking the facility offline until inspected and repaired.

---

## 8. Starbase layout recommendation

Preserve the two existing Starbase towers as distinct facilities and add Tower 3 as a new facility in the sandbox map.

| Facility | Primary role in the simulator |
|---|---|
| Starbase Tower 1 | Earlier-generation launch and recovery operations; V1/V2/V3 compatibility profiles |
| Starbase Tower 2 | Later-generation launch and recovery operations; V1/V2/V3 compatibility profiles |
| Starbase Tower 3 | Dedicated V4 high-clearance launch and recovery complex |

This is a simulator layout, not a statement of SpaceX's announced real-world tower inventory or future construction schedule.

Tower 3 should have its own launch mount, tank farm connections, access roads, integration area, work platforms, cameras, lighting, safety perimeter and refurbishment zone. It should be visible from the other pads so that the player can see the Starbase network evolving.

Do not remove or replace the original towers when V4 arrives. Keeping all three active creates meaningful facility choice, traffic management, maintenance scheduling and historical compatibility.

---

## 9. Vehicle roster and unlock logic

Add V4 as a new generation after V3:

- V1: historical orbital prototype generation.
- V2: revised Ship generation with mixed booster configuration in the early flight campaign.
- V3: current larger and more capable generation.
- V4: future high-capacity, longer Ship with nine Ship engines and a V4-class ground-infrastructure envelope.

V4 should initially be labelled **planned / provisional** in the vehicle garage. The game may allow it in sandbox mode, but should expose a “provisional configuration” note and allow its dimensions and performance assumptions to be edited.

Do not fabricate a flown V4 flight history. Historical scenarios should stop at the last verified real-world flight and treat V4 operations as future or fictional sandbox activity until a real V4 vehicle flies.

---

## 10. Recommended data model

Keep the vehicle and tower data separate. A tower should support a set of vehicle catch-interface profiles rather than being hardwired to one mesh.

Illustrative schema (not final engine code):

```json
{
  "vehicle_id": "starship_v4",
  "generation": "V4",
  "evidence_status": "provisional",
  "ship": {
    "length_m": 70.0,
    "diameter_m": 9.0,
    "engine_groups": {
      "sea_level": 3,
      "vacuum": 6
    },
    "propellant_mass_kg": 2650000
  },
  "booster": {
    "engine_count": 35,
    "propellant_mass_kg": 4100000
  },
  "stack": {
    "maximum_planning_height_m": 150.0
  }
}
```

The values in this example combine a public Ship-length statement with the FAA planning envelope. They are not a final published SpaceX V4 configuration. Production data should carry a source and confidence label per field.

Illustrative tower record:

```json
{
  "facility_id": "starbase_tower_3",
  "facility_role": "v4_high_clearance_launch_and_catch",
  "status": "planned",
  "overall_height_m": 160.0,
  "height_evidence": "simulator_assumption",
  "supported_vehicle_profiles": [
    "starship_v4"
  ],
  "arm_elevation_mode": "configurable",
  "catch_enabled": true,
  "launch_enabled": true
}
```

Do not use the illustrative 160 m height as a real-world fact. The tower's arm elevation must be set from the vehicle catch-interface geometry.

---

## 11. Implementation plan

### Phase A — V4 vehicle definition
1. Add V4 as a separate data-driven vehicle generation.
2. Store the 70 m Ship length and 9-engine layout as publicly stated provisional values.
3. Store the FAA planning envelope separately: 150 m maximum stack, up to 35 booster engines, 4,100 MT booster propellant, 2,650 MT Ship propellant and 103 MN maximum lift-off thrust.
4. Add provenance and confidence metadata to every value.
5. Create V4-specific geometry, mass properties, propulsion groups, tanks and aerodynamic configuration.

### Phase B — Tower 3 environment
1. Add Starbase Tower 3 as a separate persistent facility.
2. Make it visibly taller than Towers 1 and 2.
3. Use 160 m only as a provisional art/level-design dimension.
4. Build adjustable chopstick arms and a configurable catch-interface height.
5. Add a V4 launch mount and ground-service connections.
6. Keep Towers 1 and 2 operational for legacy generations.

### Phase C — Real recovery mechanics
1. Add tower/vehicle compatibility validation.
2. Add arm position, actuator health, load and interlock systems.
3. Implement catch trajectories using vehicle state, not scripted placement.
4. Add failed-catch diversion logic.
5. Persist tower wear, damage, maintenance and availability separately in each of the four Worlds.

### Phase D — Facility operations
1. Add V4 propellant loading and chill-down procedures.
2. Add static-fire and pre-launch checks.
3. Add pad/arm inspection and refurbishment.
4. Add launch cadence and multi-tower traffic management.

---

## 12. Final recommendation

V4 should be added to the simulator's vehicle-generation plan now, but clearly marked provisional. The latest public statement gives a strong basis for a roughly 70 m Ship with nine engines and more than 60% additional propellant capacity. The FAA's January 2026 LC-39A EIS gives a coherent government planning envelope of up to 150 m overall, nine Ship engines, up to 35 booster engines and significantly larger propellant loads.

Add a third, visibly taller Starbase Mechazilla as a dedicated V4-class complex in the game. Keep its exact 160 m concept height and arm elevation explicitly labelled as simulator assumptions. The key engineering issue is not simply whether the vehicle is taller than the tower: it is whether the V4 catch hardpoints, approach corridor, arm travel and structural load envelope fit the facility.

This gives the player a logical progression from the original Starbase towers to a purpose-built V4 launch-and-recovery complex, while keeping the design honest about what is public fact and what is game-world invention.
