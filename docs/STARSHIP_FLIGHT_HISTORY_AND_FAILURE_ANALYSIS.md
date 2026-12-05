# Starship Flight-Test History, Mishap Analysis & Simulator Systems Research

**Research cut-off:** 5 December 2026  
**Project:** Starship Flight Simulator — independent, unofficial fan project  
**Purpose:** Convert public flight-test evidence into a technically credible simulator design reference.

## 1. Scope and evidence rules

This study covers the SN8–SN15 high-altitude prototype campaign and integrated Starship/Super Heavy Flights 1–15. It examines failures, successful milestones, recovery, propulsion, tanks, avionics, thermal protection, structures, ground infrastructure, maintenance and simulator implementation.

Evidence labels used throughout:
- **Confirmed:** stated by an official regulator, NASA or SpaceX public material.
- **Observed:** visible in public footage or mission reporting, but not necessarily a complete diagnosis.
- **Inferred:** reasonable engineering interpretation, not a published root-cause finding.
- **Game design:** proposed simulation behaviour, not a claim about the real vehicle.

Public broadcasts are not raw engineering telemetry. FAA summaries do not disclose every detail in the underlying operator reports. Never invent internal thresholds, exact component limits or proprietary engineering data. Historical findings and game tuning must remain separate.

## 2. Executive findings

The flight-test programme suggests ten core design principles:

1. Failures are chains. A leak can cause a fire; fire can damage wiring; damaged wiring can degrade control; loss of control can lead to vehicle loss or flight termination.
2. Engine-out capability depends on flight phase, remaining thrust, control authority, propellant feed and vehicle condition. An engine count alone does not determine survivability.
3. The same fault has different consequences during ascent, coast, boostback, entry and landing.
4. A safe abort is a successful safety outcome. Flight 6's tower catch was called off after automated checks; the booster diverted to water recovery.
5. Recovery is a system: vehicle condition, trajectory, engine availability, navigation, weather, tower readiness and interlocks all matter.
6. Landing and post-landing survival are separate objectives. SN10 reached the pad but was later lost to fire.
7. Reuse requires inspection and servicing. A recovered vehicle must retain its history and component condition.
8. Ground infrastructure is part of the simulation. Flight 1 demonstrated that launch-pad robustness and water/energy management matter.
9. A mission can achieve some objectives and fail later ones. Score staging, payload, relight, entry and recovery separately.
10. Component-level damage and causal fault propagation are far more useful than a single vehicle health percentage.

## 3. Early prototype campaign: SN8–SN15

These were high-altitude Starship prototype tests, not integrated orbital missions. They are essential references for belly-flop descent, header tanks, engine relight, landing flip and post-touchdown safing.

### SN8 — first high-altitude flight and landing-burn failure (December 2020)

**Result:** Completed ascent, transition to horizontal/belly-flop descent and landing-flip sequence, but was lost during landing.

**Reported mechanism:** Low pressure in the methane header tank caused inadequate engine performance during the landing burn.

**Simulator lessons:** Model header tanks separately from main tanks; distinguish propellant quantity from feed pressure; simulate pressure/flow shortfall; make landing-burn thrust margin phase-dependent. A vehicle can have propellant remaining yet be unable to deliver enough flow or pressure. A commanded engine ignition is not proof of stable thrust.

### SN9 — engine relight failure (February 2021)

**Result:** Completed high-altitude flight and belly-flop descent but did not achieve a successful landing.

**Reported mechanism:** An engine failed to reignite for the landing burn, leaving insufficient thrust and causing a hard impact.

**Simulator lessons:** Engine relight is a real state transition with startup conditions and failure modes. A no-start may be survivable if enough thrust and altitude remain; at low altitude it can close the landing envelope. Track commanded starts separately from stable-running engines.

### SN10 — touchdown followed by fire (March 2021)

**Result:** Reached the landing pad and remained standing after touchdown, but the landing was harder than desired. A fire developed around the aft/engine section and the vehicle was lost several minutes later.

**Evidence caution:** Public summaries associate the loss with post-landing fire; do not claim a definitive internal root cause beyond the public evidence.

**Simulator lessons:** Touchdown survival and post-landing survival are separate. Residual propellant leaks, hot hardware and damaged plumbing can remain hazards after shutdown. Fire detection, isolation, suppression and post-flight keep-out procedures matter. A vehicle can appear landed but still be unsafe to approach or reuse.

### SN11 — engine-controller damage and hard-start event (March 2021)

**Result:** Lost during the landing sequence in poor visibility.

**Reported mechanism:** A small in-flight fire damaged engine-controller avionics; an engine then experienced a hard start during landing-burn ignition.

**Simulator lessons:** Fire can damage electrical/control equipment, not just external skin. A hard start differs from a simple no-start: the ignition transient itself can damage connected hardware. Latent damage may only become apparent on a later command.

### SN15 — first successful high-altitude prototype landing (May 2021)

**Result:** Completed the high-altitude flight, belly-flop descent, landing flip and landing. A small post-touchdown fire was observed and extinguished.

**Simulator lessons:** A complete profile can succeed while leaving damage or post-landing hazards. Fire suppression can prevent a local event from becoming a vehicle loss. This is a useful tutorial scenario for flight, landing and safing.

### Prototype summary

| Vehicle | Historical lesson | Simulator system |
|---|---|---|
| SN8 | Header-tank pressure / landing thrust shortfall | Cryogenic feed pressure, header tank |
| SN9 | Engine relight failure | Independent engine start states |
| SN10 | Hard touchdown then fire | Impact damage; possible residual leak/fire (mechanism unconfirmed) |
| SN11 | Fire damage then hard start | Secondary damage, avionics, ignition transient |
| SN15 | Successful profile with post-landing fire response | Safing, detection and suppression |

## 4. Integrated flight-test campaign: Flights 1–15

### Flight 1 — first integrated launch (20 April 2023)

**Result:** The stack lifted off but did not complete the planned ascent or stage separation. It lost control and was terminated.

**Confirmed investigation themes:** The FAA reported multiple root causes and 63 corrective actions. These included vehicle hardware redesigns to prevent leaks and fires, launch-pad robustness improvements, additional design reviews, analysis/testing of safety-critical systems including the Autonomous Flight Safety System, and stronger change-control practices.

**Publicly described chain:** Multiple engine problems and propellant leakage contributed to aft-section fires. Fire damaged or severed connections associated with flight computers. Control was lost and flight termination ended the flight.

**Ground-system lesson:** The launch pad suffered substantial damage. Pad structure, foundation, flame/energy management and water-deluge equipment belong in the simulator.

**Game implementation:** Individual engine start/shutdown states; engine-out ascent; leaks; fire propagation; electrical and computer damage; redundant control paths; flight termination logic; pad damage, inspection and repair downtime.

### Flight 2 — hot staging demonstrated; both stages lost (18 November 2023)

**Result:** Successful ascent and stage separation. The booster was lost during boostback. The ship continued ascent but was later lost after aft-section fires and loss of communication between forward and aft flight computers, followed by commanded engine shutdown and flight termination.

**Confirmed FAA corrective-action themes:** Booster actions included increased tank filtration, reduced propellant slosh, updated thrust-vector-control modelling, engine-analysis reassessment and engine-control algorithm changes. Ship actions included greater hardware robustness, leak reduction, removal of a pre-second-engine-cutoff propellant dump, flammability-analysis updates, added fire protection, transient-load analysis and modelling updates.

**Game implementation:** Hot staging as a coordinated sequence; booster feed restrictions and slosh; TVC response/actuator limits; configurable venting/dump events; leak/fire propagation; computer communications and safe shutdown logic.

**Important:** Stage separation worked. Preserve that as a successful milestone even though both stages were later lost.

### Flight 3 — extended mission and propellant-transfer demonstration (14 March 2024)

**Result:** Starship completed a major ascent profile and demonstrated in-space propellant transfer between tanks. The mission also exercised payload-door operations and other in-space objectives. The stages did not complete a fully successful controlled recovery.

**Game lessons:** Propellant transfer is a system involving source/destination tanks, valves, pressure management, flow measurement and residuals. A transfer can succeed even if a later phase fails. Payload-door operation is an independently testable mechanism. Re-entry requires attitude, heating, control and communications.

Do not reduce the mission to a generic failure; record the successful transfer milestone.

### Flight 4 — first controlled soft splashdowns of both stages (6 June 2024)

**Result:** Both Super Heavy and Starship completed controlled descents and soft splashdowns in designated ocean regions. The ship demonstrated controlled atmospheric entry. Public footage showed severe local heating/damage around a flap area while the vehicle retained sufficient control to complete the planned splashdown.

**Game lessons:** Entry heating is spatially distributed; one global temperature is inadequate. Flaps experience different loads depending on position and local flow. Local damage need not mean immediate loss of control. Ocean landing includes impact, waves, buoyancy, flooding and post-landing recovery state.

### Flight 5 — first Super Heavy tower catch (13 October 2024)

**Result:** Super Heavy completed its return and was caught by the launch tower arms. Starship completed its flight and controlled splashdown.

**Game lessons:** A catch needs a go/no-go decision. Eligibility depends on vehicle health, trajectory, navigation, engine performance, communications and ground readiness. Tower arms are moving machinery with position, speed, actuator health and interlocks. Contact geometry and relative velocity matter; a catch should not be a snap-to-point animation. A successful catch unlocks inspection and servicing, not automatic reuse.

### Flight 6 — catch aborted; in-space ship relight (19 November 2024)

**Result:** The booster catch was called off after automated checks did not clear the tower/launch site. The booster diverted to a planned ocean splashdown. The ship demonstrated an in-space Raptor relight and completed a controlled splashdown.

**Game lessons:** Support intentional catch aborts without treating them as vehicle failure. Ground readiness is a live state with sensors and interlocks. Provide an alternate recovery plan. In-space relight requires its own startup logic. Safe outcomes should take priority over forcing a player-requested catch.

### Flight 7 — booster catch; ship lost after propulsion event (16 January 2025)

**Result:** Booster recovery/catch succeeded. The upgraded ship was lost during ascent.

**Confirmed FAA finding:** Stronger-than-anticipated vibrations increased stress on propulsion hardware and caused hardware failure. The FAA reported 11 corrective actions.

**Game lessons:** Vibration is a time-varying load and diagnostic signal, not just camera shake. Fatigue should depend on severity and duration. Mounts, pipes, brackets, valves, connectors and engine hardware can have different vulnerabilities. Vibration may trigger leaks, sensor faults or engine shutdown. Booster and ship outcomes must be independent.

### Flight 8 — booster catch; ship lost after engine-bay event (6 March 2025)

**Result:** Booster catch succeeded. The ship was lost during ascent after a propulsion-system event.

**Confirmed FAA finding:** Hardware failure in a Raptor engine resulted in inadvertent propellant mixing and ignition. The FAA reported eight corrective actions.

**SpaceX public explanation:** SpaceX described a center Raptor engine hardware failure, propellant mixing and ignition. Publicly described corrective measures included additional preload on key joints, a nitrogen purge system, propellant-drain improvements and later Raptor 3 reliability improvements.

**Game lessons:** Fuel and oxidiser circuits must be distinct but can interact after a boundary failure. A seal or joint failure can create unintended cross-feed. Model the chain: component fault → leak/mixing → ignition or pressure transient → nearby damage → engine/vehicle response. Not every engine fault should create the same explosion effect.

### Flight 9 — first reflown booster; both stages lost (27 May 2025)

**Result:** First Super Heavy booster reflight. The booster was lost during its return/landing sequence. The ship was lost before completing its planned mission.

**Confirmed FAA finding for ship loss:** Probable root cause was failure of a fuel component. FAA distinguished the ship investigation from the booster loss, which was covered under approved test-induced-damage exceptions.

**Game lessons:** Reuse history affects condition and inspection requirements. Reflown hardware is not automatically damaged, but must retain cycle and inspection history. A component can fail without the whole tank or engine failing. Keep ship and booster fault trees separate. Test-induced-damage exceptions are not proof that the same outcome is acceptable in ordinary operations.

### Flight 10 — major objectives achieved (26 August 2025)

**Result:** Public mission material reports major objectives achieved, including payload deployment tests, in-space engine relight work and controlled ocean recovery of both stages.

**Game lessons:** Payload deployment has door, release, clearance and confirmation states. In-space relight and controlled return can coexist. Score mission objectives separately. Splashdown is not the same as tower catch or reuse certification.

### Flight 11 — final second-generation ship / first-generation booster flight (13 October 2025)

**Result:** SpaceX reported every major objective achieved. The flight exercised ascent, hot staging, booster return, ship entry and controlled splashdowns. Public reporting described a booster engine that did not relight during boostback but was available for the later landing-burn sequence.

**Game lessons:** Engine availability depends on fault type and subsystem state. Do not assume all faults are permanent or all transient. Recovery profiles can change between flights. A clean mission still produces useful component-performance data.

### Flight 12 — V3 / Raptor 3 / Pad 2 debut (22 May 2026)

**Result:** Public flight histories describe the V3 generation and Pad 2 debut. The booster experienced an engine shutdown and did not complete the planned return, ending in a hard ocean impact. The ship completed major mission objectives despite an engine-out condition before its planned splashdown.

**Game lessons:** Vehicle variants need configuration data: engine type/count, tank capacity, mass properties, aerodynamic geometry, avionics and recovery compatibility. A new generation must not inherit every reliability statistic from an earlier version. Engine-out performance depends on remaining configuration and flight phase. Pad 2 is a distinct facility configuration.

**Evidence caution:** Public summaries are less detailed than FAA closeout documents for Flights 1, 2, 7, 8 and 9. Do not assert an undisclosed internal root cause.

### Flight 13 — payload deployment and ship return (24 July 2026)

**Result:** Public histories report Starlink V3 payload deployment and a successful ship return/splashdown. The booster did not complete its planned return/landing sequence.

**Game lessons:** Ship success and booster recovery are independent. Payload deployment can succeed despite booster recovery failure. Diagnose return faults using propellant margin, engine state, attitude, trajectory and control authority.

### Flight 14 — first orbital mission in the campaign (28 September 2026)

**Result:** Public histories report the first orbital mission and deployment of 26 Starlink V3 satellites. The ship completed its planned return/splashdown; the booster completed a controlled ocean return, not a tower catch.

**Game lessons:** Distinguish suborbital trajectories from orbital insertion. Orbit is a position/velocity state, not an altitude threshold. Long coast requires power, thermal, attitude and propellant management. Deorbit planning, entry targeting and ocean splashdown are distinct from tower recovery.

### Flight 15 — first Starship upper-stage tower catch (13 November 2026)

**Result:** The Ship deployed 26 Starlink V3 satellites, completed its orbital coast and return, and achieved the first Starship upper-stage tower catch at Starbase. Super Heavy ended boostback early after a low-fuel-mass alarm was reported as an initial indication; its guidance system then detected that the booster was outside the expected catch corridor, automatically aborted the catch and diverted offshore. The booster was lost during the ocean-divert sequence. The underlying cause of the low-fuel alarm was still under investigation in the available post-flight reporting; do not present it as a confirmed hardware root cause.

**Game lessons:** Both stages need independent return trajectories and resource budgets. Ship catch requires entry targeting, aerodynamic control, landing-burn execution, tower readiness and contact management. The booster case is a useful chain for low-propellant warning, boostback termination, trajectory-state validation, autonomous catch abort and offshore divert. Keep the reported alarm as an observed indication, not a proven root cause. Successful Ship catch does not mean booster success. Preserve contingency propellant instead of optimising only for nominal return.

**Post-flight sources:** https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/ and https://www.space.com/news/live/spacex-starship-flight-15-live-updates-nov-14-2026-starship-first-double-landing-attempt. SpaceX's dedicated page remains a planned-profile source and contains stale pre-launch wording.

## 5. Cross-flight failure taxonomy

### 5.1 Engines and propulsion

Track each engine independently:
- States: off, chill, start sequence, ignition transient, stable, throttling, shutdown, failed, damaged, unavailable.
- Condition: chamber, turbomachinery, ignition hardware, valves, sensors, actuators, plumbing and electrical interfaces.
- Performance: commanded versus delivered thrust, throttle response, startup time and shutdown transient.
- Faults: no-start, delayed start, hard start, unstable operation, reduced thrust, high vibration, over-temperature, sensor disagreement, valve fault, feed starvation and shutdown.

The flight computer must evaluate remaining thrust and control authority for the current phase. One engine failure may be manageable in ascent but catastrophic during a low-altitude landing burn. Thrust vectoring, centre of mass, propellant and control moment matter as much as engine count.

### 5.2 Tanks, pressurisation and feed

Model separate methane and liquid oxygen systems; main and header tanks; tank pressure, temperature, usable mass and ullage; pressurisation supply/regulators; feed-line flow, filters, valves and pumps; slosh; venting; transfer; and cross-leaks.

Plausible fault chains:
- Filter restriction → reduced flow → pump starvation/engine performance loss.
- Leak → released propellant → local hazard depending on fluid and environment.
- Pressure-control fault → insufficient feed pressure or tank stress.
- Slosh → centre-of-mass/control disturbance.
- Joint failure → unintended mixing → ignition/pressure event.
- Incorrect valve sequencing → failed transfer or unusable propellant.

Cryogenic propellant is not an ordinary fuel bar. Temperature and pressure affect whether propellant can be delivered.

### 5.3 Fire and thermal propagation

Track ignition source, leak source, local environment, detection delay, intensity/duration, affected components, isolation valves, purge and suppression. Fire can damage insulation, cables, sensors, actuators, plumbing and structures. A local fire may be survivable; a fire near critical control or feed hardware may not be.

### 5.4 Avionics and communications

Model redundant flight computers, independent power/data paths, sensor disagreement, wiring/connectors, navigation, attitude estimation, engine controllers, actuator controllers and telemetry downlink. A lost telemetry link does not necessarily mean loss of onboard control. A vehicle may transmit telemetry while an internal control path is degraded. Keep ground display, onboard autonomy and vehicle control distinct.

### 5.5 Aerodynamics and flight control

Model centre of mass/pressure changes, attitude and angular rates, aerodynamic loads, flap position, hinge/actuator condition, grid-fin authority, RCS availability, sensor failure, control saturation and asymmetric thrust/surface response. A damaged flap should reduce local control authority; the effect depends on which flap, deflection, dynamic pressure, angle of attack and available alternative controls.

### 5.6 Thermal protection and structure

Track heat-shield condition by tile/region: missing, cracked, displaced or damaged tile; gap/seal degradation; local heating; substrate temperature; heat soak; flap leading-edge and hinge heating; panel deformation, buckling and joint damage; thermal-cycle history.

Damage is local. A defect may be benign in one region and serious in another. Do not invent exact real-world tile limits.

### 5.7 Separation and hot staging

Model separation command/interlocks, relative position and velocity, upper-stage ignition timing, structural loads, plume interaction, separation-system health, booster attitude and clearance. Hot staging is a coordinated sequence, not simply separating two meshes.

### 5.8 Ground systems

Persistent facility condition should include pad deck/foundation, flame and energy management, deluge equipment, tank farm, propellant lines, quick-disconnects, umbilicals, tower structure/arms/actuators/sensors, catch-zone exclusion, communications, power, emergency systems, weather and post-launch inspection. Launching from a damaged pad should have consequences until it is inspected and repaired.

### 5.9 Recovery

**Booster:** boostback trajectory and propellant margin; grid-fin deployment/control; entry loads; engine relight; landing-burn sequencing; terminal approach; tower catch or ocean diversion.

**Ship:** deorbit burn/targeting; entry attitude and bank; flap control; thermal protection; RCS; transonic/subsonic transition; landing-burn ignition, flip and thrust modulation; catch or splashdown.

**Catch system:** tower sensor health and clearance; arm position/speed/synchronisation; vehicle navigation and approach corridor; relative position/velocity/attitude/contact point; abort triggers and alternate recovery; post-catch stabilisation and safing.

A catch must be cancellable late if unsafe. The UI should explain why using a clear fault flag/reason code.

## 6. Component-level damage architecture

Do not use a single vehicle health percentage. Each component should have:
- Stable component and vehicle IDs.
- Subsystem and physical location.
- Current condition state.
- Accumulated cycles and operating hours.
- Temperature, load and vibration exposure history.
- Active and latent faults.
- Inspection status.
- Repairability and required service action.
- Evidence label for the model.

Suggested states: nominal, warm/stressed, degraded, faulted, failed, destroyed, inspected, repaired/replaced. A component can function while degraded or carry a latent fault while appearing nominal.

### Damage event record

Each event should record initiating fault, trigger, start/duration, severity, affected area, secondary components, performance change, reversibility/repairability and evidence class.

Example **game-design** chain:

Vibration exceedance → mount fatigue → line joint loosening → propellant leak → local ignition → cable damage → sensor disagreement → engine shutdown → reduced thrust margin.

This is an illustrative causal chain, not a claim about a specific historical flight.

### Four independent Worlds

Each of the exactly four persistent Worlds must store its own vehicle identities/configurations/component condition, flight history, damage, inspection and repair state, pad/tower condition, recovery assets, propellant/service state, weather/settings and active mission state where applicable. Loading or changing one World must never affect another. Damage must survive app restarts and save/load. Recovered vehicles remain in that World's state.

### Inspection and maintenance loop

1. Secure and safe the vehicle.
2. Inspect external structure and heat shield.
3. Inspect engines, plumbing and feed systems.
4. Review flight data and fault logs.
5. Repair or replace failed components.
6. Replenish consumables and propellant.
7. Run functional checks and engine/actuator tests.
8. Clear or retain open maintenance items.
9. Authorise the next flight.

Sandbox mode may allow skipping inspection, but should make consequences legible: latent faults, lower reliability and unexpected failures. No career-mode progression is required.

## 7. Reliability and fault probability

Historical mishap counts cannot establish real component failure rates. The programme used changing hardware, objectives and operating envelopes. Do not turn “failures per flight” into a statistically valid engine reliability figure.

Recommended approach:
- Deterministic failure injection for historical scenarios.
- Configurable random faults for sandbox variety.
- Component-specific wear/exposure.
- Environmental and operational stress modifiers.
- Version-specific reliability parameters.
- Player-selected fault frequency.
- Clear telemetry and post-flight explanation.

Random failures should not be arbitrary. Save the random seed and event log per World so an event can be reproduced. Historical scenarios should reproduce documented outcomes only at a high level; sandbox alternatives must be labelled simulated.

## 8. Mission-control telemetry and UI

Use an original visual design inspired by the clarity of public launch telemetry, not copied broadcast graphics.

**Vehicle telemetry:** mission elapsed time and phase; attitude/angular rates/acceleration; altitude/velocity/dynamic pressure; engine-by-engine command and actual state; propellant mass; tank pressure/temperature; feed pressure/flow/valves; flap/grid-fin position and health; RCS availability; structural load/vibration; thermal-protection regions; electrical buses/computers; navigation and communications.

**Mission events:** chill/start/ignition; liftoff/max-Q; MECO/hot staging; boostback/entry; ship cutoff/coast; payload door/deployment; in-space relight; deorbit/entry interface; flap/attitude transitions; landing burn/engine count changes/shutdown; catch, catch abort or splashdown; safing and inspection.

**Alert levels**
- Advisory: outside nominal, mission can continue.
- Caution: degraded capability; action or replanning recommended.
- Warning: imminent risk to a major objective.
- Critical: loss of control, imminent vehicle loss or flight-safety action.

Each alert should state detected condition, affected subsystem, likely consequence and recommended response. Avoid false precision when the model is approximate.

## 9. Historical scenario library

1. SN8-style header-pressure shortfall during landing.
2. SN9-style landing engine relight failure.
3. SN10-style touchdown followed by residual aft fire.
4. SN11-style latent engine-controller damage.
5. Flight 1-style multi-engine/leak/fire/pad-damage emergency.
6. Flight 2-style hot staging followed by booster feed/control and ship fire faults.
7. Flight 4-style controlled splashdown despite local thermal damage.
8. Flight 5-style normal booster tower catch.
9. Flight 6-style catch abort and safe ocean diversion.
10. Flight 7-style vibration/propulsion hardware fault.
11. Flight 8-style engine-bay mixing/ignition chain.
12. Flight 9-style reflown booster inspection and recovery attempt.
13. Flight 10/11-style payload, relight and splashdown objectives.
14. V3 engine-out ascent.
15. Orbital mission with long coast, payload deployment and deorbit.
16. Ship tower catch with late abort capability.
17. Booster fuel-margin diversion to alternate recovery.
18. Cumulative reuse campaign with inspection, repairs and component cycles.

## 10. Implementation priority

**Tier 1 — essential flight loop:** per-engine states/thrust; propellant mass and basic tank pressure; attitude/control; staging/hot staging; landing-burn engine availability; landing/splashdown outcomes; World persistence.

**Tier 2 — meaningful damage:** component health/faults; relight and engine-out response; feed restrictions/leaks; fire/secondary damage; flap/grid-fin actuator damage; heat-shield regions; inspection/repair.

**Tier 3 — advanced systems:** vibration/fatigue; slosh and transfer; avionics redundancy/electrical damage; pad damage/servicing; tower interlocks/catch aborts; weather-driven recovery constraints.

**Tier 4 — campaign tools:** historical scenarios; version/configuration management; long orbital coast and thermal management; payload deployment; maintenance records and fault logs; configurable reliability/fault injection.

This is a proposed development sequence, not a claim that real vehicle systems are simple.

## 11. Accuracy, legal and data-handling rules

1. Public sources are evidence, not permission to copy assets.
2. Do not redistribute broadcast footage, telemetry graphics, proprietary images, third-party models or datasets without checking rights.
3. Keep original project UI/models/textures/sounds distinct from SpaceX branding.
4. Do not claim affiliation with or endorsement by SpaceX or NASA.
5. Record source, date accessed, claim and evidence label for each technical statement.
6. Distinguish official findings from media reporting and community interpretation.
7. Treat later flight summaries as lower confidence when official technical detail is unavailable.
8. Do not publish invented engineering thresholds as real specifications.
9. Keep game-tuning constants in separate data and label them simulated.
10. Revisit this document when new official reports appear.

## 12. Source register

### Official regulatory and government sources

1. **FAA — FAA Closes SpaceX Starship Mishap Investigation (8 September 2023).** Flight 1 investigation closure and 63 corrective actions: leak/fire prevention, pad robustness, safety-critical system analysis and change control.  
   https://www.faa.gov/newsroom/faa-closes-spacex-starship-mishap-investigation

2. **FAA — Flight 2 mishap investigation closeout letter (26 February 2024).** Booster and ship outcomes; 17 corrective actions including filtration, slosh, thrust-vector-control modelling, leak reduction, fire protection and transient-load analysis.  
   https://krgv.s3.amazonaws.com/files/spacex_oft-2_mishap_investigation_closeout_letter_final_02_26_24.pdf

3. **FAA — General Statements / Starship mishap updates.** Official summaries of Flight 7, 8 and 9 findings and investigation closures.  
   https://www.faa.gov/newsroom/statements/general-statements

4. **NASA Office of Inspector General — NASA's Management of the Human Landing System Contracts, IG-26-004 (10 March 2026).** Government audit summarising the integrated flight-test campaign through Flight 11 and programme milestones.  
   https://oig.nasa.gov/wp-content/uploads/2026/03/final-report-ig-26-004-nasas-management-of-the-human-landing-system-contracts.pdf

### SpaceX public mission material

5. **SpaceX — Starship Flight 11.** Public mission overview and objectives.  
   https://www.spacex.com/launches/starship-flight-11

6. **SpaceX — Starship Flight 15.** Published planned mission overview and timeline; page contains stale pre-launch wording and is not sufficient as a post-flight outcome report.  
   https://www.spacex.com/launches/starship-flight-15/

7. **Spaceflight Now — Flight 15 post-flight coverage.** Reports the Ship catch and booster offshore divert/loss.  
   https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/

8. **Space.com — Flight 15 live updates.** Includes quoted SpaceX webcast updates on the low-fuel-mass alarm, autonomous catch abort and successful Ship catch.  
   https://www.space.com/news/live/spacex-starship-flight-15-live-updates-nov-14-2026-starship-first-double-landing-attempt

9. **SpaceX — Starship development update (March 2025).** Public explanation of the Flight 8 engine-bay failure and corrective work.  
   https://www.spacex.com/updates/starship-mars-2025

10. **SpaceX — Launches archive.** Official mission index; consult individual Starship flight pages.  
   https://www.spacex.com/launches/

### Secondary historical cross-checks

9. **OrbitalIntel — Starship Flight Test History: Every Flight and Result.** Secondary timeline covering 15 integrated flights; use as a navigation aid, not authority for root causes.  
   https://www.orbitalintel.org/launch/starship-flight-test-history/

10. **Starship — All Test Flights.** Secondary flight archive with references to SpaceX mission pages.  
    https://starship-drab.vercel.app/flights/

11. **USTRANSCOM FOIA document — Summary of Starship High-Altitude Tests.** Retrospective summary of early SN8–SN11 outcomes.  
    https://www.ustranscom.mil/foia/docs/USTRANSCOM%20update--SpaceX___Redacted.pdf

### Source limitations

- FAA closeout summaries do not disclose every detail in the underlying operator reports.
- NASA OIG's March 2026 report summarises the first 11 integrated flights; it is not a complete technical history of Flights 12–15.
- Public mission pages and broadcasts are not raw engineering telemetry.
- Some 2026 details rely on public mission pages and secondary cross-checks; revisit when fuller official reports are available.
- Early prototype mechanisms rely on retrospective public material and are not as strong evidentially as FAA final findings.

## 13. Final design conclusion

Starship should be simulated as interacting systems operating through changing flight phases. Outcomes depend on fault propagation, remaining redundancy, flight phase, onboard control capability, ground readiness and alternate recovery options.

The recommended foundation is component-level condition; per-engine state/performance; separate propellant/pressure/temperature/feed models; local thermal and structural damage; causal fault logs; independent ship and booster outcomes; abort/alternate recovery; persistent inspection, repair and reuse; four independent persistent Worlds; and strict separation of public evidence, engineering inference and game-designed behaviour.

This foundation supports everything from a high-altitude landing challenge to orbital missions with reusable booster and ship recovery.
