# Official-Source Research Addendum: Starship Systems, HLS Operations and Launch-Site Infrastructure

**Research date:** 5 December 2026  
**Project:** Starship Flight Simulator (unofficial fan project)  
**Purpose:** Supplement the existing flight-history and vehicle-development studies with additional primary-source material from SpaceX, NASA, the FAA, the U.S. Government Accountability Office (GAO), and U.S. Department of the Air Force records.

> **Evidence discipline:** This document separates (1) reported or officially documented facts, (2) programme plans and risk statements, and (3) proposed simulator mechanics. A NASA programme plan is not proof that a capability has flown successfully. An environmental approval is not the same thing as an FAA vehicle-operator launch licence. Where sources are inconsistent or incomplete, the uncertainty is stated.

---

## 1. High-value new findings

The additional official material adds several systems that were not covered in sufficient depth by the earlier flight-history and vehicle-variant documents:

1. **Orbital propellant logistics:** Earlier NASA HLS architecture material described a Starship storage depot, more than ten tanker flights and repeated cryogenic propellant transfer in low Earth orbit (LEO). NASA's 23 October 2026 architecture update changes the mission flow; use the dated current-architecture section below for present planning, and retain the older tanker-count/loiter figures only as historical programme context.
2. **Cryogenic fluid management:** NASA identifies pressure control, thermal management, propellant settling, transfer-line chill-down, measurement and high-fill transfer as important technical challenges.
3. **Long-duration mission operations:** Earlier HLS architecture studies included long-duration lunar-orbit loiter concepts (including a 100-day case). Do not assume that figure is a requirement of NASA's October 2026 revised mission architecture; treat it as historical planning context unless reconfirmed.
4. **Launch-site turnaround:** NASA OIG's 12–24 day pad-turnover discussion belongs to the earlier HLS propellant-aggregation campaign baseline. Keep it as a dated historical planning assumption, not a confirmed cadence requirement for the revised October 2026 architecture.
5. **Cape Canaveral / SLC-37:** The FAA's current project page confirms a proposed Starship/Super Heavy operation at Space Launch Complex 37, with a separate supplemental environmental review and a proposed annual ceiling of 76 launches and 152 landings. The FAA says SpaceX still needs a modified vehicle-operator licence before commercial operations there.
6. **Environmental and airspace operations:** FAA environmental documents cover noise, debris, launch and landing corridors, temporary airspace closures, ocean landing zones and the expansion of operational cadence.
7. **Human-rating and certification:** NASA retains responsibility for certifying HLS system design and flight readiness for crewed missions. The programme's risk model and certification gates provide a basis for advanced mission scenarios.
8. **Recent V3-era flight details:** Flight 12–15 material adds engine-out behaviour, V3 operations, orbital payload deployment, heatshield inspection cameras and revised tile retention. Flight 15 achieved the first Ship upper-stage catch, but the booster catch was aborted and diverted offshore; it was not a successful dual-stage catch.

These findings are especially useful for expanding the simulator from a launch-and-landing experience into a persistent vehicle, ground-operations and orbital-logistics sandbox.

---

## 2. NASA Human Landing System: the wider Starship architecture

### 2.1 Three distinct Starship roles

NASA's Office of Inspector General (OIG) describes three Starship configurations in SpaceX's lunar architecture:

- **Starship lander:** transports crew between lunar orbit and the lunar surface.
- **Starship tanker:** carries propellant to LEO for transfer to a storage depot.
- **Starship storage depot:** remains in LEO and accumulates propellant from multiple tanker vehicles before the lander departs for the Moon.

These are mission-specific roles, not simply three cosmetic skins. They should be represented as separate vehicle configurations with different payload systems, mass properties, thermal/propellant management demands and operational procedures.

**Historical documented concept of operations (NASA OIG, March 2026; superseded as the current mission-flow baseline by NASA's October 2026 update in Section 2.2):**

- A storage depot is launched into LEO.
- More than ten tanker Starships are then planned to rendezvous with and dock to the depot.
- Tankers transfer propellant to the depot as part of a process NASA describes as propellant aggregation.
- The campaign is planned to begin more than 200 days before crew launch to provide schedule margin.
- The concept targets one tanker flight approximately every six days until the required propellant quantity is accumulated.
- Tankers are planned to launch from Starbase in Texas and Kennedy Space Center in Florida; the depot may launch from either location.
- Once the depot contains sufficient propellant, an uncrewed lander launches from Kennedy, rendezvous with and docks to the depot in LEO, and refuels.
- The lander then transfers to near-rectilinear halo orbit (NRHO), where it undergoes a Lunar Orbit Checkout Review before crew transfer.
- NASA OIG describes a planned loiter capability of up to 100 days while awaiting Orion.
- For Artemis IV, the lander concept instead interfaces with Gateway.

**Important qualification:** This is the programme concept described in the March 2026 OIG report. It is not evidence that the complete tanker/depot/lander campaign has already been demonstrated.

### 2.2 Simulator implications

Add three mission-role presets:

| Preset | Main purpose | Distinct simulation systems |
|---|---|---|
| Tanker | Deliver propellant to orbit | Cargo propellant, docking, transfer plumbing, boil-off and thermal management |
| Depot | Accumulate and store propellant | Long-duration storage, pressure control, thermal management, docking ports, inventory and station-keeping |
| Lunar lander | Carry crew to/from lunar surface | Long-duration power, life support, crew safety, lunar descent/ascent, docking and checkout |

Do not make every Starship a universal vehicle with identical payload capacity and mission logic. A shared base vehicle can use configurable mission modules and role-specific mass, tank, engine and avionics settings.

---

## 3. Cryogenic propellant management and transfer

### 3.1 NASA-identified engineering challenges

NASA TechPort's project record, **On-Orbit Large-Scale Cryogenic Propellant Management and Transfer Demonstration (CFM TP - 2020 SpaceX)**, describes a demonstration involving transfer of more than 3 metric tons of liquid oxygen between tanks on a Starship in orbit.

The project description identifies these technical areas:

- Tank pressure control while propellant is stored without active movement.
- Thermal and fluid dynamics during storage and transfer.
- Autogenous pressurisation using warmed propellant vapour.
- Propellant settling before transfer.
- Differential-pressure-based transfer.
- Receiving-tank and transfer-line chill-down.
- High-fill-fraction receiving-tank operations.
- Measurement and management of cryogenic propellant.

NASA TechPort labels the technology project completed and lists an update date of 15 July 2026. That administrative project status should not, by itself, be interpreted as confirmation that every planned operational capability or a complete vehicle-to-vehicle flight demonstration has succeeded.

NASA OIG's March 2026 audit calls large-scale vehicle-to-vehicle cryogenic transfer one of the programme's most significant technical challenges. It records that the planned test had slipped from March 2025 to March 2026 and notes that the relevant technologies and processes had not previously been demonstrated vehicle-to-vehicle. GAO's July 2026 assessment continued to identify cryogenic propellant management as a top programme risk and described the transfer and long-duration flight demonstrations as 2026 milestones.

### 3.2 Proposed simulator subsystem model

Create a dedicated **Cryogenic Fluid Management System (CFMS)** rather than treating fuel as a single static quantity.

Suggested state variables:

- LOX mass and liquid methane mass per tank.
- Tank ullage volume and ullage pressure.
- Liquid temperature and estimated saturation margin.
- Tank wall temperature.
- Boil-off / vapour generation rate.
- Pressurisation-gas or autogenous-pressurisation state.
- Transfer-line temperature and chill-down progress.
- Transfer-line pressure and flow rate.
- Settling state / propellant distribution.
- Receiving-tank fill fraction.
- Sensor confidence and measurement uncertainty.
- Valve, pump or pressure-control component health where applicable.

Suggested operational sequence:

1. Confirm both vehicles are in a suitable relative attitude and orbit.
2. Establish docking and verify the mechanical connection.
3. Confirm transfer interfaces and valve configuration.
4. Settle propellant as required.
5. Chill down the transfer line.
6. Equalise or establish the required pressure differential.
7. Open transfer valves and monitor flow.
8. Stop at the target mass or if pressure, temperature, flow or structural limits are exceeded.
9. Close and isolate the lines.
10. Verify transferred mass and tank pressure; log discrepancies.

Failure cases should include excessive pressure differential, incomplete line chill-down, unexpected vapour formation, low transfer rate, sensor disagreement, valve malfunction, loss of attitude control and premature transfer termination. Failures should be modelled as probabilistic or condition-dependent, not scripted as inevitable.

### 3.3 Gameplay value

This system creates multi-launch missions with meaningful persistence. A player can launch a depot, fly tanker missions, build a propellant reserve, inspect the depot, and then dispatch a lander. A failure in one tanker or a transfer operation can delay or compromise a later mission without requiring a career mode.

It also makes the four independent Worlds valuable: each World can maintain its own orbital depot, tanker fleet, fuel inventory, vehicle condition and mission schedule.

---

## 4. Long-duration operations and human-rating

NASA OIG describes the HLS lander as requiring a Lunar Orbit Checkout Review before crew transfer. NASA's report also explains that human-rating is a life-cycle process concerned with identifying, reducing, controlling and accepting crew-safety risks. NASA remains responsible for certifying system design and flight readiness.

The report's up-to-100-day lunar-orbit loiter case belongs to the earlier NRHO architecture described in Section 2.1; it is not a confirmed requirement of NASA's October 2026 revised Earth-orbit rendezvous architecture. Retain it as a historical stress-test scenario only. It nevertheless illustrates why a future long-duration mission layer may need more than propulsion and flight control.

**Potential systems for a later advanced simulation layer:**

- Electrical power generation, storage and distribution.
- Thermal control and radiator performance.
- Environmental control and life-support state for crewed configurations.
- Radiation and micrometeoroid exposure as simplified risk systems.
- Redundant avionics and fault tolerance.
- Crew-safe mode and emergency power.
- Communications availability and delayed/limited command links.
- Docking interface health and hatch/pressurisation checks.
- System checkout and mission-readiness gates.

For now, these should be designed as optional advanced systems. They should not block the core atmospheric flight and recovery loop.

---

## 5. Manufacturing, integration, testing and turnaround

NASA OIG describes SpaceX as primarily manufacturing, integrating and testing Starship and Super Heavy internally, with a continuous-integration approach in which components, systems and vehicle stages are tested at key points during manufacture and integration.

The same audit identifies a planned 12–24 day launch-pad turnover requirement in the context of the HLS propellant-aggregation campaign. This is a useful reference for a persistent ground-operations simulation.

### Proposed ground-operations loop

- Vehicle arrival and placement in a high bay or integration area.
- Inspection and non-destructive checks.
- Engine installation or replacement.
- Heatshield tile inspection and replacement.
- Flap, actuator and hinge inspection.
- Tank and plumbing leak checks.
- Avionics and sensor checkout.
- Static-fire preparation and test.
- Launch mount / tower / chopstick inspection.
- Tank farm and ground plumbing checks.
- Pad clearance and environmental checks.
- Countdown configuration and propellant loading.
- Post-flight safing, recovery, inspection and refurbishment.

Introduce a configurable turnaround target rather than a fixed timer. Vehicle condition, pad damage, staffing, available spare parts, weather and the depth of inspection should influence turnaround duration.

NASA OIG's 12–24 day figure is a programme planning requirement for the described campaign, not a universal proven turnaround time for every Starship operation.

---

## 6. Kennedy Space Center and Cape Canaveral: official SLC-37 project data

The FAA's **SpaceX Starship-Super Heavy Project at the Cape Canaveral Space Force Station** page is a particularly important primary source for the Florida sandbox location.

It states that SpaceX proposes Starship/Super Heavy launch and landing operations associated with **Space Launch Complex 37 (SLC-37)** at Cape Canaveral Space Force Station.

### 6.1 What the official documents establish

- The Department of the Air Force completed a Final Environmental Impact Statement in 2025 for redevelopment of SLC-37 and proposed Starship/Super Heavy operations.
- The 2025 DAF EIS analysed up to 76 launches and 152 landings per year: up to 76 booster landings and 76 Starship landings.
- The DAF concluded that, with mitigation and adaptive management, the proposal would not cause significant environmental impacts except for noise.
- The Department of the Air Force issued a Record of Decision authorising specified construction and prelaunch activities, as well as the analysed launch/landing cadence, subject to the stated additional airspace and FAA processes.
- SpaceX began developing infrastructure at SLC-37 after the DAF decision.
- The FAA announced a Supplemental Environmental Impact Statement process on 29 September 2026.
- The FAA says SpaceX must still obtain a modification of its vehicle-operator licence before conducting commercial Starship/Super Heavy launch and landing operations associated with SLC-37.
- The FAA's proposed licence action covers up to 76 launches and 152 landings annually, including return-to-launch-site and ocean landings, plus temporary airspace closures.
- The FAA scoping period ended on 14 October 2026; the page said the Draft SEIS was still being prepared.

**Critical distinction:** The DAF environmental decision and construction authorisation do not mean Starship is already licensed to launch commercially from SLC-37. The FAA's separate vehicle-operator licence modification remains a required step according to the FAA page last updated 15 October 2026.

### 6.2 Simulator implementation

Build the Florida location as a distinct operational site, not a copy of Starbase.

Suggested site elements:

- SLC-37 launch mount and integration area.
- Starship/Super Heavy launch tower and catch infrastructure, represented according to the selected development stage.
- Propellant storage and transfer facilities.
- High-bay / vehicle processing buildings.
- Ground support equipment and transporter routes.
- Safety perimeter and controlled access.
- Ocean landing / recovery corridors.
- Launch azimuth and airspace restrictions.
- Nearby Cape Canaveral and Kennedy landmarks, including the NASA Vehicle Assembly Building and static Artemis/SLS scenery.

The FAA page confirms the SLC-37 project; exact final facility layout should be based on released engineering/environmental drawings rather than invented from the project description. Use low-detail or generic geometry where public plans do not establish a precise structure.

---

## 7. FAA environmental, public-safety and airspace material

The FAA's Boca Chica and Cape Canaveral project pages provide a source base for operational restrictions and world simulation.

### 7.1 Boca Chica cadence proposal

The FAA's Boca Chica project page, updated in 2026, describes a proposed two-phase increase in operations:

- Phase 1: up to 100 launches and 200 landings per year.
- Phase 2: up to 456 launches and 912 landings per year.
- Associated temporary airspace closures and expanded landing/expenditure areas.

These are proposed operational limits under environmental review, not a statement that this cadence has already been achieved or licensed.

### 7.2 Safety and environmental systems worth simulating

- Temporary flight restrictions and exclusion zones.
- Maritime hazard areas and ocean recovery zones.
- Weather-related launch constraints.
- Debris response areas and public-safety monitoring.
- Noise zones and local environmental impacts.
- Launch/landing windows coordinated with air and maritime traffic.
- Site-specific limits on launch cadence and recovery operations.

The FAA describes its licensing review as including public safety, national security/foreign policy, insurance and environmental impact. A realistic sandbox can represent these as operational constraints and mission-control warnings without turning the game into a regulatory paperwork simulator.

### 7.3 Environmental effects

The SLC-37 EIS summary identifies noise as the remaining significant environmental impact in the DAF's assessment, even with mitigation and adaptive management. This supports an environmental-effects layer that can track:

- Acoustic impact around the launch site.
- Dust and debris from launch operations.
- Water and shoreline disturbance.
- Wildlife / habitat disturbance as an abstract metric.
- Site damage and cleanup requirements.

Avoid presenting environmental review findings as proof that there are no impacts. The official summary specifically identifies noise as an exception.

---

## 8. Recent SpaceX flight material: new simulator data points

The earlier flight-history study covers Flights 1–15. The following details are additional implementation-level information from SpaceX's own mission pages.

### Flight 10 (26 August 2025)

SpaceX reports that Super Heavy ignited all 33 Raptors, completed hot staging, and performed a boostback toward a planned splashdown zone. During the landing sequence, one centre engine was intentionally disabled and a backup engine from the middle ring was used. This is useful for modelling engine-out landing logic and planned engine substitution.

### Flight 11 (13 October 2025)

SpaceX describes Flight 11 as the final flight of the second-generation Starship and first-generation Super Heavy booster, and the final launch from the then-current Pad 1 configuration.

Its official countdown and timeline are useful reference data for the mission-control UI. Examples include:

- Flight director poll and GO for propellant load.
- Separate ship and booster methane/LOX loading events.
- Engine chill sequence.
- Propellant-load completion.
- Flight director GO.
- Flame deflector activation.
- Raptor ignition sequence.
- Max Q, MECO, hot staging, boostback and landing events.
- Payload deployment and in-space Raptor relight.
- Entry, transonic/subsonic milestones, landing flip and engine shutdown.

SpaceX's page provides approximate mission-relative timestamps. Use them as scenario data, not as universal timings for every vehicle generation.

### Flight 12 (22 May 2026)

SpaceX identifies this as the first flight of the V3 Starship and Super Heavy vehicles, Raptor 3 engines and Pad 2. The mission included 33 Raptor 3 engines on the booster and six on the ship. SpaceX reports one booster engine shutdown during ascent and one ship vacuum-engine shutdown during ascent, while the ship demonstrated engine-out capability.

The booster did not complete its planned return and experienced a hard splashdown after a partial boostback. The ship deployed payload simulators and modified Starlink satellites, tested heatshield and structural performance, intentionally stressed rear-flap structural limits, and completed a controlled ocean splashdown.

Simulator implications:
- Engine-out logic must be vehicle-generation aware.
- Booster return should be able to fail after a successful ascent and staging.
- Flap structural-load tests can be a selectable test objective.
- Heatshield and flap condition should be inspectable after recovery.
- Payload deployment and in-space engine relight should be independent mission objectives.

### Flight 13 (24 July 2026)

SpaceX describes Flight 13 as the second flight of the V3 vehicles and first deployment of next-generation Starlink V3 satellites. The booster startup sequence was modified to be more robust to timing variability during engine startup and the directional flip. SpaceX reports the first completion of the V3 Super Heavy high-thrust boostback segment with all 33 engines before the burn was ended early.

This supports modelling engine-start timing, ignition confirmation, flip sequencing and boostback burn completion as separate events rather than one scripted manoeuvre.

### Flight 14 (28 September 2026)

SpaceX describes Flight 14 as the first orbital Starship flight and first to deliver meaningful payload to orbit, deploying 26 Starlink V3 satellites. The booster ignited all 33 Raptor 3 engines; one shut down during the initial climb. SpaceX reports that 31 of 33 engines relit for boostback. The boostback was deliberately designed to consume the remaining liquid oxygen in the booster main tank to test performance limits ahead of return-to-launch-site missions.

The official launch archive lists Flight 14 as an expended return. This is a useful example of an orbital mission that achieves major objectives without vehicle recovery.

### Flight 15 (13–14 November 2026)

The Ship deployed 26 Starlink V3 satellites, completed approximately 14 orbital revolutions, performed its deorbit and atmospheric return, and was successfully caught by the Starbase tower on 14 November. This was the first Starship upper-stage tower catch.

Super Heavy did not complete its catch. Its boostback ended early after a low-fuel-mass alarm was reported during the webcast as an initial indication. Guidance then detected that the booster was outside the expected catch corridor, automatically aborted the tower catch and diverted offshore; the booster was lost during the divert sequence. Available post-flight reporting said the underlying cause of the low-fuel-mass alarm remained under investigation. Do not convert the alarm into a confirmed hardware root cause.

The dedicated SpaceX Flight 15 page still contains stale pre-launch wording. Its planned timeline and design notes remain useful, but must not be treated as a complete post-flight outcome report. Corroborating post-flight coverage:
- https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/
- https://www.space.com/news/live/spacex-starship-flight-15-live-updates-nov-14-2026-starship-first-double-landing-attempt

The page also describes:
- A 26-satellite Starlink V3 payload.
- Three satellites equipped with cameras to inspect the Starship heatshield.
- Additional tile-retention mechanisms in higher-risk areas.
- Measures to address plasma flow paths behind tiles.
- Curved tile designs intended to reduce heating in tile gaps.
- A return-to-launch-site decision dependent on vehicle health checks.

For the simulator, Flight 15 is a reference scenario for Ship orbital return/catch and an independent booster catch-abort/ocean-divert. Do not label it a complete dual-stage recovery.

---

## 9. Updated mission-control and telemetry design

The official SpaceX countdown timelines support a more structured mission-control event system.

### Recommended event groups

**Prelaunch**
- Flight director poll.
- Range and weather status.
- Propellant farm readiness.
- Booster and ship methane load.
- Booster and ship LOX load.
- Tank pressurisation status.
- Engine chill.
- Ground equipment safing.
- Launch commit / GO.

**Ascent and staging**
- Engine start command.
- Ignition confirmation by engine.
- Liftoff.
- Max Q.
- Engine shutdown / engine-out.
- MECO.
- Hot-stage ignition.
- Stage separation.
- Hot-stage ring separation/jettison where configured.

**Booster recovery**
- Flip manoeuvre.
- Boostback ignition and shutdown.
- Return corridor.
- Entry / aerodynamic braking.
- Landing-burn ignition.
- Engine-out / engine substitution.
- Tower approach.
- Catch-system clearance.
- Catch or divert decision.

**Ship mission**
- Orbit insertion.
- Engine cutoff.
- Payload deployment.
- Raptor relight.
- Coast / orbital operations.
- Deorbit burn.
- Entry interface.
- Peak heating.
- Transonic / subsonic.
- Landing flip.
- Landing-burn engine sequence.
- Catch, splashdown or contingency landing.

Each event should have a timestamp, vehicle identifier, mission phase, severity, telemetry source and confidence level. The broadcast-style UI should show the event stream alongside live state, not replace the actual flight instruments.

---

## 10. Recommended additions to the simulator roadmap

### High priority: core sandbox

1. Add tanker, depot and lunar-lander vehicle roles to the vehicle configuration system.
2. Add persistent propellant inventories and transfer operations.
3. Add rendezvous and docking as a distinct flight-control challenge.
4. Add tank pressure, temperature, ullage and transfer-line chill-down.
5. Add vehicle and launch-pad turnaround / refurbishment.
6. Add site-specific SLC-37 configuration and Florida operational corridors.
7. Expand mission-control event definitions to include detailed loading, engine chill, engine-out and recovery gates.

### Medium priority: advanced simulation

1. Long-duration orbital storage and boil-off.
2. Depot station-keeping and attitude control.
3. Long-duration power and thermal management.
4. Lunar-orbit checkout and crew-transfer readiness.
5. Lunar descent/ascent scenario using a dedicated lander configuration.
6. Environmental and range constraints.
7. Inspection reports and maintenance histories for recovered vehicles.

### Later / optional

- Crew life-support simulation.
- Human-rating certification progression as scenario gates.
- Multi-vehicle propellant aggregation campaigns.
- Automated tanker launch scheduling.
- NASA-style mission reviews and readiness checklists.

Do not introduce career mode or a replay system as part of these additions. They are compatible with the established sandbox-first design and exactly four independent persistent Worlds.

---

## 11. Source register

### SpaceX primary sources

- [Starship's Tenth Flight Test](https://www.spacex.com/launches/starship-flight-10) — engine-out landing-burn test and mission sequence.
- [Starship's Eleventh Flight Test](https://www.spacex.com/launches/starship-flight-11) — final V2 ship / first-generation booster flight, countdown and timeline.
- [Starship's Twelfth Flight Test](https://www.spacex.com/launches/starship-flight-12) — V3 debut, Raptor 3, Pad 2, engine-out, heatshield and flap tests.
- [Starship's Thirteenth Flight Test](https://www.spacex.com/launches/starship-flight-13) — V3 follow-up and revised booster startup/flip sequence.
- [Starship Flight 14](https://www.spacex.com/launches/starship-flight-14) — first orbital flight and Starlink V3 payload.
- [Starship Flight 15](https://www.spacex.com/launches/starship-flight-15) — SpaceX's published planned profile, countdown and heatshield changes; page contains stale pre-launch wording and is not sufficient by itself for the actual post-flight outcome.
- [SpaceX Launches archive](https://www.spacex.com/launches/) — mission archive and launch/landing site listings.

### NASA primary sources

- [NASA OIG IG-26-004: NASA's Management of the Human Landing System Contracts (10 March 2026)](https://oig.nasa.gov/wp-content/uploads/2026/03/final-report-ig-26-004-nasas-management-of-the-human-landing-system-contracts.pdf) — HLS concept of operations, tanker/depot/lander architecture, propellant aggregation, human-rating, schedule and technical risks.
- [NASA TechPort project 116764: On-Orbit Large-Scale Cryogenic Propellant Management and Transfer Demonstration](https://techport.nasa.gov/projects/116764) — more than 3 metric tons of LOX transfer and fluid-management technical challenges.
- [NASA FY2026 Budget Technical Supplement](https://www.nasa.gov/wp-content/uploads/2025/05/fy-2026-budget-technical-supplement-002.pdf) — HLS project context and cryogenic storage/transfer risks.

### U.S. Government sources

- [FAA: Starship-Super Heavy at Cape Canaveral Space Force Station / SLC-37](https://www.faa.gov/space/stakeholder_engagement/spacex_starship_ccsfs) — 2025 DAF EIS summary, proposed cadence, construction context, 2026 FAA supplemental environmental review and licence status.
- [FAA: Starship-Super Heavy at Boca Chica](https://www.faa.gov/space/stakeholder_engagement/spacex_starship) — launch/landing cadence proposal, airspace closures and environmental-review documents.
- [FAA: General statements](https://www.faa.gov/newsroom/statements/general-statements) — official mishap updates, corrective-action and return-to-flight statements.
- [FAA: Closure of Flight 1 mishap investigation](https://www.faa.gov/newsroom/faa-closes-spacex-starship-mishap-investigation) — 63 corrective actions and pad/vehicle safety findings.
- [GAO-26-108556: NASA Assessments of Major Projects (23 July 2026)](https://files.gao.gov/reports/GAO-26-108556/index.html) — HLS risk, cryogenic transfer, engine development and programme status.

---

## 12. Research limitations and follow-up targets

This scan prioritised public primary-source material. Some NASA and FAA pages are dynamically rendered, and some linked environmental documents are hosted on project portals that are not consistently readable through text extraction. The FAA SLC-37 page is currently the best concise official summary, but the underlying 2025 Department of the Air Force EIS and forthcoming FAA Supplemental EIS should be reviewed directly for site diagrams, construction phasing, noise contours, lighting, wildlife, water, emergency response and operational details.

Further high-value research targets:

- The full 2025 Department of the Air Force SLC-37 Final EIS and Record of Decision.
- The FAA SLC-37 Draft Supplemental EIS when published.
- Detailed FAA Boca Chica environmental appendices and public-comment responses.
- NASA technical reports on cryogenic fluid management, zero-gravity propellant settling and transfer.
- NASA HLS interface and verification requirements available in public programme documentation.
- Publicly available launch weather, wind, lightning and range-safety criteria.
- Public technical material on Raptor engine start sequences, thrust levels and engine-out control, while keeping proprietary or unverified parameters out of the simulation.

**Overall conclusion:** The largest new opportunity is to build an orbital logistics and ground-operations layer around the existing launch, flight, damage and recovery systems. NASA's depot/tanker/lander architecture, cryogenic fluid-management research, and the FAA's SLC-37 material provide enough public evidence to define a credible first version without inventing unsupported engineering specifications.
