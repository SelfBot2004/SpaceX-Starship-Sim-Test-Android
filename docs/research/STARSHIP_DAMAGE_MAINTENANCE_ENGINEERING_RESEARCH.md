# Damage, Maintenance and Engineering Workflows Research

## 1. Component health model

Every component needs a stable ID, type, vehicle/facility owner, nominal capability, current condition, accumulated exposure, damage events, inspection state and maintenance history. Suggested condition states: nominal, degraded, limited, failed, critical, removed and replaced. Keep condition separate from a generic vehicle health percentage.

Components include engines, gimbals, tanks, feed lines, RCS, flaps, hinges, grid fins, actuators, TPS tiles/zones, structural frames, hot-stage ring, interstage, landing pins, tower arms, sensors, umbilicals and payload interfaces.

## 2. Damage causation

Damage should be computed from modelled exposure:
- thermal: heat flux/temperature-time exposure and insulation condition;
- aerodynamic: dynamic pressure, local load, angle of attack and actuator state;
- structural: stress/load proxies, fatigue accumulation and overload;
- impact: relative velocity, effective mass, contact geometry and impulse;
- vibration: bounded fatigue proxy driven by measured simulated vibration exposure;
- operational: wear/cycle counts where a defensible mechanism exists.

Avoid arbitrary random destruction. Randomness may vary a configured defect scenario but must use a seed and explain the probability model. Do not propagate failures without a plausible causal chain.

## 3. Sensor degradation and failure diagnosis

Sensor faults should degrade estimated state: bias, noise, drift, dropout, delay or stuck reading. The navigation system compares independent sources, tracks uncertainty and raises disagreement warnings. Autopilot may use a backup estimator or safe mode; it must not silently substitute perfect ground truth when a sensor is damaged.

The error system should retain initiating fault, observed symptom, affected subsystem, event timeline, evidence and possible contributing factors. Present diagnosis as likely cause, not proven root cause, unless the causal chain is explicit in the simulation.

## 4. Inspection and thermal workstation

Inspection is an interactive selection tool. Select tile/zone/component and display:
- component identity and location;
- current condition and confidence;
- temperature/peak exposure if modelled;
- damage state and visible evidence;
- attachment/structural interface state;
- recommended inspection/repair action;
- source/assumption provenance.

The thermal workstation should show per-zone or per-tile state derived from the heat model. Visual heatmap is a display of the computed field, not a hand-painted animation. It should compare pre-flight and post-flight states and link to a maintenance record.

## 5. Maintenance workshop and reuse loop

After recovery, a vehicle enters a secured/service state only if the physical operation supports it. A catch does not automatically mean the vehicle is ready for flight. A workflow may include:
1. secure vehicle / move to service stand;
2. inspect exterior and TPS;
3. inspect engines and feed systems;
4. inspect flaps, actuators, tanks and structure;
5. identify replace/repair tasks;
6. perform service operation with explicit duration/state;
7. consume replacement parts where inventory is modelled;
8. run post-maintenance checks;
9. clear only the faults actually repaired;
10. return to service or remain grounded.

No money or workforce management. Consumables exist only to support simulation. A repair cannot magically restore a component; it must specify the operation and resulting condition.

## 6. Structural safety and investigation

For catches, docking and tower operations record contact point, impulse, force estimate, load distribution, constraint state and structural margin. Use measured solver contact/constraint data where available. NASA structural test references highlight load, vibration, strain and fatigue measurement; the simulator can borrow this measurement discipline without pretending to run finite-element analysis.

Engineering Investigation should combine:
- event timeline;
- rigid-body forces and moments;
- actuator and engine commands;
- contact manifolds and impulses;
- thermal exposure and damage;
- component/sensor state;
- build, configuration, seed and model version.

Export CSV/JSON plus a human-readable report. The report should identify correlation and likely contributors, not overclaim root cause.

## 7. Vehicle lifecycle and soft-lock prevention

The four Worlds must remain playable after catastrophic damage. Support sandbox replacement/respawn or a defined scrapping workflow that does not delete unrelated World state. This is a recovery utility, not a progression mechanic. A destroyed vehicle may remain as a persistent wreck until the user removes/replaces it.

## 8. Acceptance tests

- Damage increases only when relevant load/exposure crosses configured limits.
- Local fault does not damage unrelated components absent a causal path.
- Sensor faults change estimates and uncertainty, not authoritative physical truth.
- Inspection reads the same component state used by physics.
- Repair changes only targeted components and records work performed.
- Damage, parts, inspection and service history survive save/reload and World switching.
- A totalled vehicle cannot soft-lock the World.
- Reports reproduce from stored telemetry/build/scenario/seed.
