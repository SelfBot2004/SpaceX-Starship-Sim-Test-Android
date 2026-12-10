# Starship Vehicle Development, Prototype History & Version Comparison

**Research cut-off:** 5 December 2026  
**Project:** Starship Flight Simulator — independent, unofficial fan project  
**Purpose:** Define a historically grounded vehicle roster, explain how Starship evolved, and recommend which individual prototypes and production generations should be playable.

---

## 1. Executive summary

Starship did not appear as one finished rocket. It evolved through a sequence of experimental articles, low-altitude prototypes, high-altitude prototypes, integrated orbital test vehicles and progressively redesigned ship/booster generations.

The simulator should represent that development as a **vehicle family**, not one generic Starship mesh with different paint jobs.

Recommended playable roster:

1. **Starhopper** — the squat, stainless-steel Raptor test vehicle; tethered tests and two free hops.
2. **SN5 / SN6** — early full-diameter, single-engine short-hop Starships.
3. **SN8 / SN9 / SN10 / SN11 / SN15** — high-altitude prototype generation, with different engine and hardware configurations and distinct flight outcomes.
4. **Integrated Starship V1 / Block 1** — first orbital-scale ship and Super Heavy generation, Flights 1–6.
5. **Starship V2 / Block 2** — revised ship flown with the older booster generation, Flights 7–11.
6. **Starship V3 / Block 3** — redesigned ship and booster with Raptor 3, Pad 2 and later orbital/recovery capabilities, beginning Flight 12.
7. **Future V4 / later development** — reserve a data/configuration slot only. Do not present speculative future hardware as a historically flown vehicle.

**Important distinction:** ship generation, booster generation, engine generation and launch-site generation are separate configuration tracks. They did not all change at the same time. Flights 7–11 used a V2 ship with a first-generation Super Heavy booster; Flight 12 introduced V3 on both stages and Raptor 3. This mixed pairing is historically important and should be available in the simulator.

## 2. Evidence and naming conventions

Use the following labels:
- **Official:** directly stated in SpaceX, FAA or NASA public material.
- **Documented:** supported by government documents or reliable historical reporting.
- **Estimated:** dimensions or details measured from imagery or secondary technical analysis.
- **Unconfirmed / future:** not a completed, publicly documented flight configuration by the research cut-off.
- **Simulator interpretation:** an implementation choice, not a claim about SpaceX hardware.

The programme's naming is confusing:
- **Mk / Mark** refers to early full-scale development articles, especially Mk1 and Mk2.
- **SN** means serial-numbered prototype hardware, e.g. SN5 and SN15.
- **V1 / V2 / V3** or **Block 1 / Block 2 / Block 3** describes broad integrated vehicle generations.
- **Booster B-numbers** and **Ship/SN-numbers** identify individual hardware articles, not a generation by themselves.
- **Raptor generations** are a separate engine track.
- **Pad 1 / Pad 2** is ground infrastructure, not a vehicle generation.

Do not rename every early prototype “V1”. The early SN vehicles were development articles and not the same thing as the V1 integrated orbital vehicle.

## 3. Development chronology

### 3.1 Starhopper — 2019

**Role:** Low-altitude propulsion, flight-control and landing demonstrator. It was not a scaled-down orbital Starship and did not have the final aerodynamic shape.

**Appearance and construction:** Short, squat stainless-steel cylindrical tank-like body with a simple nose, landing legs and one Raptor engine. Its unusual proportions are a defining part of the programme's history.

**Test sequence:**
- Ground tests and static fires.
- Tethered hop tests, including a very short lift.
- First untethered hop, approximately 20 metres (about 65 feet), in July 2019.
- Final free hop, approximately 150 metres (about 500 feet), in August 2019.

**What it proved:** Raptor-powered vertical take-off, controlled low-altitude flight, landing and the basic vehicle-control concept.

**What it did not prove:** Orbital ascent, staging, heat-shield performance, belly-flop re-entry, vacuum operations, full-scale propellant capacity or Super Heavy integration.

**Simulator version:** A dedicated tutorial/test vehicle with one engine, very limited propellant, low maximum altitude, simple flight controls and landing legs. Include tethered and free-hop scenarios. It should not be able to fly an orbital mission.

### 3.2 Mk1 and Mk2 — early full-size development articles (2019)

**Role:** First full-height Starship-shaped prototypes intended to mature the full-scale stainless-steel construction and vehicle architecture.

**Design:** Approximately 50 m / 164 ft tall class and 9 m diameter, with three sea-level Raptor engines planned for the early test configuration. The FAA's 2019 documentation describes Mk1 and Mk2 as similar in appearance and capability, but serving separate development efforts.

**Outcome:**
- Mk1 was destroyed during a cryogenic pressurisation/proof test in November 2019.
- Mk2 was not flown; it was abandoned as the programme moved to the Boca Chica serial-numbered prototype line.
- The planned Mk1/Mk2 medium-altitude hop programme did not happen in the form originally proposed.

**Simulator treatment:** Include both as non-flight or ground-test historical exhibits, not as fully flight-certified craft. A sandbox user may spawn them for static inspection or a pressure-test scenario, but the UI should label the planned flights as cancelled/not flown. Do not invent a successful Mk1 or Mk2 hop.

### 3.3 SN1–SN4 and early ground-test articles — 2020

This phase is important because the design was being matured through tank construction, cryogenic proof tests, thrust-structure tests and static fires.

- **SN1:** destroyed during a cryogenic pressure test in February 2020.
- **SN2:** a test tank/article used to validate a revised thrust-puck/weld approach; it was not a complete flight vehicle.
- **SN3:** collapsed during a cryogenic pressure test in April 2020 after a test configuration/procedure issue.
- **SN4:** completed multiple pressure/static-fire tests but was destroyed after a static-fire test in May 2020, following a ground-side propellant-system incident.

**Simulator treatment:** These should be optional ground-test scenarios or museum/yard props, not all presented as flyable Starships. A pressure-test sandbox could teach tank pressure, structural loading and test stand safety without pretending they flew.

### 3.4 SN5 and SN6 — first full-size low-altitude flight articles (2020)

**SN5:** Single-Raptor prototype that completed a roughly 150 m / 500 ft hop in August 2020. It lifted vertically, translated and landed.

**SN6:** Similar single-Raptor short-hop article, completing a roughly 150 m / 500 ft hop in September 2020.

**What changed from Starhopper:** Much closer to the full-diameter Starship body, taller cylindrical tank structure and more representative full-scale vehicle geometry. Still a stripped-down prototype without the later full three-engine high-altitude configuration.

**Simulator treatment:** Both are worthwhile playable variants. Model a single engine, simple flight computer, basic landing configuration and low-altitude envelope. Their missions should be short hops, translation tests and precision landing exercises.

### 3.5 SN8 — first high-altitude, multi-engine prototype (December 2020)

**Role:** First Starship prototype to attempt the complex high-altitude flight profile.

**Configuration:** Full-height prototype with three sea-level Raptor engines, aerodynamic flaps, header tanks and a nose section. It was designed to climb to high altitude, transition to horizontal/belly-flop descent, then flip upright and land propulsively.

**Flight:** Reached about 12.5 km (7.8 miles), performed the belly-flop descent and landing flip, but was lost on landing because low methane header-tank pressure caused engine underperformance.

**Importance:** It introduced the signature Starship high-altitude flight sequence. It was a major success in flight-profile development despite the landing failure.

**Simulator treatment:** First vehicle with the full belly-flop and landing-flip gameplay loop. Reproduce the low-header-pressure scenario as a historical challenge.

### 3.6 SN9 — high-altitude prototype (February 2021)

**Configuration:** Three-engine high-altitude Starship prototype, closely related to SN8 but with hardware and process changes.

**Flight:** Reached roughly 10 km, performed the descent and flip, but one engine failed to reignite for the landing burn. It impacted hard.

**Importance:** Demonstrated that successful ascent and aerodynamic descent do not guarantee landing; engine relight and sufficient landing thrust are separate critical systems.

**Simulator treatment:** A distinct vehicle entry with a landing-burn relight challenge. Allow a successful alternative outcome in free sandbox, but label the historical scenario accurately.

### 3.7 SN10 — high-altitude prototype (March 2021)

**Flight:** Completed the high-altitude profile and landed, but the touchdown was hard. The vehicle remained upright and then developed a fire and was lost several minutes later.

**Importance:** First prototype to complete the landing sequence, though not a clean or reusable landing. It shows that touchdown, safing and post-landing survival are separate.

**Simulator treatment:** Include impact loads, landing-leg/contact state, residual propellant hazards, fire detection and post-landing safing. A player can land and still lose the vehicle after touchdown.

### 3.8 SN11 — high-altitude prototype (March 2021)

**Flight:** Flew in poor visibility and was lost during the landing sequence. Public retrospective material describes a small in-flight fire damaging engine-controller avionics, followed by a hard start during landing-burn ignition.

**Importance:** Shows how a relatively small earlier fault can create a later failure. It is a useful avionics/propulsion cascade scenario.

**Simulator treatment:** Model latent avionics damage and ignition transient faults; do not make every failed engine start an identical no-start.

### 3.9 SN15 — upgraded high-altitude prototype (May 2021)

**Configuration:** A substantially upgraded prototype with hundreds of changes relative to earlier SN vehicles, including improved Raptor engines and thrust-structure changes.

**Flight:** Completed the high-altitude profile and achieved the first successful soft landing of a Starship prototype after a high-altitude flight. A small post-landing fire was observed and extinguished.

**Importance:** The high-altitude ascent, belly-flop, flip and landing sequence was demonstrated end-to-end.

**Simulator treatment:** The best first full-profile tutorial vehicle. Provide an authentic historical scenario and an alternate free-flight mode.

### 3.10 SN15 and the end of the early prototype era

SN15 was the high point of the short high-altitude prototype campaign. SN16 and later serial-numbered articles existed in the hardware programme, but did not become a comparable series of high-altitude flight tests. Do not create fictional SN16–SN19 flights. The programme moved toward orbital-scale Ship and Super Heavy prototypes.

## 4. Transition to integrated Starship and Super Heavy

The next phase was no longer just a single Starship prototype hopping from a pad. It was a two-stage launch system:
- **Starship / Ship:** upper stage, spacecraft and payload carrier.
- **Super Heavy / Booster:** first stage with a large engine cluster.
- **Hot-staging interface:** permits upper-stage ignition around separation.
- **Ground system:** orbital launch mount, tower, propellant farm and recovery/catch infrastructure.

The first integrated vehicles used the V1/Block 1 ship and first-generation booster. Later flights introduced a V2 ship while retaining the earlier booster, then V3 ship and booster together.

## 5. V1 / Block 1 — first integrated orbital generation (Flights 1–6)

**Flight period:** April 2023 to November 2024.  
**Ship height:** approximately 50.3 m.  
**Booster height:** approximately 71 m including the separate hot-staging ring; about 69 m without it.  
**Full stack:** approximately 121.3 m.  
**Diameter:** 9 m.  
**Engine generation:** pre-Raptor-3 engines; commonly described as Raptor 2-era hardware, but use “pre-Raptor 3” where exact engine subvariant is not confirmed by the source.

**Design identity:**
- First integrated orbital-scale Starship/Super Heavy system.
- Four grid fins on the first-generation booster.
- Separate vented hot-staging interstage ring added after Flight 1.
- Early engine-bay and aft-section architecture.
- First-generation ship flaps and tank layout.
- Initial launch operations from the first orbital launch site configuration.

**Development story:**
- Flight 1 tested the first full stack but exposed major engine, leak, fire, flight-control and pad-damage issues.
- Flight 2 demonstrated hot staging.
- Flight 3 added important in-space objectives including propellant transfer work.
- Flight 4 achieved controlled ocean splashdowns of both stages.
- Flight 5 achieved the first Super Heavy tower catch.
- Flight 6 demonstrated an intentional catch abort and in-space ship engine relight.

**Simulator recommendation:** Make V1 the first full orbital-class vehicle. Include early and late V1 sub-configurations rather than silently giving every V1 flight the same hardware:
- V1 early / Flight 1 configuration: no separate hot-staging ring.
- V1 later / Flights 2–6: hot-staging ring and subsequent updates.
- Distinguish ship and booster hardware condition/configuration.

## 6. V2 / Block 2 — revised Starship ship, earlier booster (Flights 7–11)

**Flight period:** January to October 2025.  
**Ship height:** approximately 52.1 m.  
**Booster height:** approximately 71 m including hot-staging ring.  
**Full stack:** approximately 123.1 m.  
**Diameter:** 9 m.  
**Engine generation:** pre-Raptor-3 hardware; first-generation booster continued.

**Critical pairing:** Flights 7–11 flew a V2 ship with the first-generation Super Heavy booster. Do not model V2 as a complete simultaneous redesign of both stages.

**Known design changes and development themes:**
- Revised ship structure and tank/propellant arrangements.
- Updated aft section and propulsion plumbing.
- Changed forward-flap placement: V2 forward flaps were moved closer together / shifted toward the leeward side compared with the earlier V1 arrangement.
- Improvements to propulsion-system robustness, venting, purge and engine-bay management followed the early V2 losses.
- Updated payload and in-space test capability.

**Flight-test development:**
- Flights 7, 8 and 9 each ended in ship loss, with distinct propulsion/pressurisation failure investigations.
- Flight 10 achieved major objectives, including payload deployment and in-space engine testing.
- Flight 11 achieved its major objectives and marked the end of the V2 ship test campaign and first-generation booster campaign.

**Simulator recommendation:** V2 should feel like a refinement, not simply a taller V1 skin. Include revised flap geometry, tank capacity/mass properties, aft engine-bay layout, plumbing and control tuning. Provide the correct first-generation booster pairing for historical missions.

## 7. V3 / Block 3 — major redesign (from Flight 12, 2026)

**First flight:** Flight 12, May 2026.  
**Ship height:** approximately 52.1 m.  
**Booster height:** approximately 72.3 m.  
**Full stack:** approximately 124.4 m.  
**Diameter:** 9 m.  
**Engine generation:** Raptor 3.  
**Launch site:** Pad 2 at Starbase for the first V3 flight.

### 7.1 Super Heavy V3 changes

SpaceX's public V3 development update describes:
- Three grid fins instead of four; each is larger/stronger, with revised placement and catch features.
- Grid-fin shafts, actuators and supporting structure moved inside the main fuel tank for protection.
- Integrated hot-stage structure replaces the earlier separate single-use interstage.
- Redesigned propellant transfer/feed architecture to support the engine-start sequence.
- Revised aft thermal protection and engine-bay layout.
- Simplified/reworked engine installation and vehicle-side systems.
- Separate methane and oxygen propellant connections at the pad interface.
- New thrust-structure and engine arrangement.

### 7.2 Starship V3 changes

SpaceX's public development update describes:
- Clean-sheet propulsion-system redesign and a new Raptor startup method.
- Increased propellant tank volume.
- Improved reaction-control system.
- Reduced aft contained volume and rerouted fluid/electrical systems to reduce trapped propellant hazards.
- Removal of individual engine shrouds and the large aft close-out volume.
- Aft flap actuation changed to one actuator with three motors per flap, rather than two actuators per flap.
- Improved long-duration flight systems, including cryogenic propellant management.
- Four docking drogues and ship-to-ship propellant transfer connections for future in-space operations.
- Improved payload deployment hardware.

### 7.3 Raptor 3

SpaceX's public V3 update gives headline thrust figures of approximately:
- Sea-level Raptor 3: 250 metric-ton-force (tf).
- Vacuum Raptor 3: 275 tf.

The same update describes reduced engine mass, integrated sensors/controllers, redesigned ignition and engine thermal protection. These are published headline figures; do not extrapolate them into unverified detailed performance curves.

### 7.4 V3 mission development

- Flight 12: first V3 ship and booster, first Raptor 3 flight and Pad 2 launch. Some mission objectives succeeded despite engine/booster recovery problems.
- Flight 13: payload deployment and ship return objectives advanced.
- Flight 14: first orbital mission in the integrated test campaign.
- Flight 15: first Starship upper-stage tower catch, demonstrating a major step toward full two-stage recovery.

**Simulator recommendation:** V3 should have different engine performance, startup sequence, tank capacity, RCS behaviour, flap actuation, booster grid-fin configuration, hot-stage geometry, pad interfaces and recovery parameters. It should be the most capable and complex version in the initial roster.

## 8. Version comparison table

Approximate published/compiled dimensions; not every value is a SpaceX-published specification.

| Configuration | Ship height | Booster height | Stack height | Main identity |
|---|---:|---:|---:|---|
| Starhopper | Short squat prototype | — | — | One-engine hop demonstrator |
| Mk1 / Mk2 | ~50 m class | — | — | Early full-height development articles; no flight |
| SN5 / SN6 | Full-diameter prototype | — | — | One-engine short-hop vehicles |
| SN8–SN15 | Full-height prototype | — | — | Three-engine high-altitude flight articles |
| V1 / Block 1 | ~50.3 m | ~71 m | ~121.3 m | First integrated orbital system |
| V2 / Block 2 | ~52.1 m | ~71 m | ~123.1 m | Revised ship; older booster |
| V3 / Block 3 | ~52.1 m | ~72.3 m | ~124.4 m | Raptor 3, redesigned ship and booster |

All orbital-scale generations retain a nominal 9 m diameter in the sources reviewed. Prototype measurements and configurations vary by article.

## 9. Should one of each version be playable?

**Yes — but one representative of each meaningful configuration, not every serial number by default.**

Recommended first release vehicle selection:

| Playable vehicle | Why it earns a place | Flight envelope / role |
|---|---|---|
| Starhopper | Historically unique and mechanically simple | Tethered / 20 m / 150 m hops |
| SN5 | First full-diameter single-engine hop milestone | 150 m hop |
| SN8 | First full high-altitude profile | ~12.5 km, belly-flop and flip |
| SN9 | Distinct engine-relight challenge | ~10 km, landing failure scenario |
| SN10 | Touchdown and post-landing hazard | ~10 km, hard landing/fire scenario |
| SN11 | Avionics/engine hard-start chain | ~10 km, failure scenario |
| SN15 | First successful high-altitude landing | ~10 km, full prototype profile |
| V1 Ship + Booster | First integrated orbital generation | Full stack, early/later configurations |
| V2 Ship + Gen-1 Booster | Historically correct mixed generation | Full stack, revised ship |
| V3 Ship + Booster | Current advanced generation | Full stack, orbital and catch capability |

**Optional additions:**
- SN6 as an alternate SN5-like single-engine hop article.
- Mk1 and Mk2 as ground-only museum/test articles.
- SN2/SN3/SN4 as test-stand scenarios, not flight vehicles.
- A generic future-generation placeholder, clearly marked unbuilt/unflown.

This gives the player a meaningful progression through the engineering history without creating a bloated list of nearly identical vehicles.

## 10. Historical authenticity versus sandbox freedom

The simulator should support two ways to use the vehicle roster:

### Historical configuration
- Correct prototype or generation.
- Correct engine count and broad hardware arrangement.
- Appropriate launch site and ground equipment.
- Historical mission envelope and objectives.
- Historical failure scenario available as a selectable challenge.
- Do not silently give an early prototype V3 capabilities.

### Sandbox configuration
- Allow vehicles to be spawned at any compatible location.
- Allow manual configuration of engines, payload and mission profile where plausible.
- Allow non-historical combinations only when explicitly labelled custom.
- Allow the player to attempt more than the real prototype achieved, but do not rewrite the historical record.
- Keep damage, maintenance and flight history attached to each individual vehicle and saved within its World.

A Starhopper attempting orbit should be an intentionally unsupported/custom experiment, not a normal mission selection.

## 11. Vehicle data architecture

Do not hard-code all vehicle differences into one giant conditional block. Use a data-driven vehicle configuration.

Each vehicle definition should contain:

**Identity**
- vehicle ID and display name
- family: Starhopper / early prototype / SN / V1 / V2 / V3 / future
- ship or booster role
- serial number, if applicable
- historical status: flown, ground-test-only, planned, unflown, fictional/custom
- first and last flight dates where known

**Geometry**
- height, diameter, dry mass estimate where defensible
- tank and nose geometry
- flap count, locations and dimensions
- grid-fin count, placement and actuator layout
- landing legs / catch interfaces
- heat-shield coverage and material zones

**Propulsion**
- engine family and version
- engine count and type (sea-level/vacuum)
- gimballed/fixed arrangement
- thrust figures and throttle limits only where sourced
- start/relight profile
- tank/feed layout
- propellant capacity and usable reserves, with confidence tags

**Flight systems**
- avionics generation
- navigation and attitude-control capability
- RCS configuration
- flap and grid-fin control
- thermal protection
- payload bay and deployment hardware
- docking/propellant-transfer hardware

**Operations**
- supported launch sites/pads
- compatible booster or ship pairing
- historical mission profiles
- recovery modes: legs, ocean splashdown, booster catch, ship catch
- inspection and service requirements

**Evidence metadata**
- source URL/title
- last verified date
- confidence: official / documented / estimated / game-tuned
- notes explaining uncertainty

### Configuration inheritance

Use shared base definitions only where the hardware genuinely matches. A V2 ship must not inherit all V1 geometry unchanged, and a V2 ship flown on a Gen-1 booster must use two distinct configuration records. V3 should be its own configuration, not a collection of V2 overrides.

Individual serial-numbered vehicles can inherit a generation definition and override specific hardware or damage state.

## 12. Vehicle selection and progression UI

Suggested garage structure:

1. **Early development**
   - Starhopper
   - Mk1 / Mk2 (ground-test-only)
   - SN5 / SN6

2. **High-altitude prototypes**
   - SN8
   - SN9
   - SN10
   - SN11
   - SN15

3. **Integrated orbital generations**
   - V1 / Block 1
   - V2 / Block 2
   - V3 / Block 3

Every vehicle card should show:
- model image/silhouette
- generation and serial number
- flown/unflown status
- engine count and configuration
- height and diameter
- available flight modes
- recovery method
- historical scenario availability

Avoid implying a vehicle can perform a mission beyond its hardware envelope.

## 13. Suggested development order

**Phase A — visual roster**
- Create the silhouette and broad geometry for Starhopper, SN5/SN8/SN15, V1, V2 and V3.
- Build distinct engine-bay, flap and grid-fin configurations.
- Create a generation/vehicle selection screen.

**Phase B — flight envelope**
- Single-engine short-hop flight model for Starhopper and SN5/SN6.
- Three-engine high-altitude prototype flight model for SN8–SN15.
- Integrated two-stage flight model for V1–V3.
- Generation-specific mass, thrust, tank and aerodynamic parameters.

**Phase C — systems differences**
- Header tank and landing-burn behaviour on early SN vehicles.
- V1 hot-staging and early booster recovery.
- V2 ship / Gen-1 booster mixed pairing.
- V3 Raptor 3 start logic, revised flaps, RCS, integrated hot-stage and catch systems.

**Phase D — historical missions**
- Starhopper 20 m and 150 m hops.
- SN5/SN6 150 m hops.
- SN8 high-altitude flight.
- SN15 successful high-altitude landing.
- Flights 1–15 selectable as integrated mission scenarios, using the separate flight-history document.

## 14. Important accuracy cautions

1. Mk1 and Mk2 must not be shown as vehicles that completed their planned hops.
2. The FAA's proposed Mk1/Mk2 medium-altitude programme changed before execution; the original 20–30 km plan should not be represented as a flown test.
3. Starhopper's free hops were approximately 20 m and 150 m. The SN5/SN6 hops were around 150 m.
4. SN8's high-altitude flight reached approximately 12.5 km; later high-altitude prototype flights were generally around 10 km.
5. Do not confuse the 2019 Mk3/Mk4 naming in some early planning material with the later V1/V2/V3 Block generations.
6. The ship and booster generations did not change simultaneously. V2 ship + Gen-1 booster is a real historical configuration.
7. “Pre-Raptor-3” is safer for older integrated flights when an exact engine subvariant is not confirmed by the source being used.
8. SpaceX does not publish every mass, dimension, tank volume, flap dimension or performance curve. Use estimates only with explicit confidence labels.
9. Future V4 illustrations or performance tables are not proof that a V4 vehicle has flown. Keep future designs out of the historical playable roster until confirmed.
10. Vehicle availability in the game is not a statement that the real article remains operational or could be flown today.

## 15. Sources

### Primary / government sources

1. **SpaceX — Introducing Starship V3 (2 February 2026).** Detailed public description of V3 Starship, Super Heavy, Raptor 3, avionics and Pad 2 changes.  
   https://www.spacex.com/updates/

2. **FAA — November 2019 Addendum to the Starship Reusable Launch Vehicle Experimental Test Program.** Explains planned Mk1/Mk2 test programme, vehicle scale and revised altitude plan.  
   https://www.faa.gov/sites/faa.gov/files/space/environmental/nepa_docs/spacex_texas_eis/November_2019_Addendum.pdf

3. **FAA — June 2020 Addendum to the Starship Reusable Launch Vehicle Experimental Test Program.** Describes Starhopper, Mk1/Mk2 test phases and changes to the planned programme.  
   https://www.faa.gov/sites/faa.gov/files/space/environmental/nepa_docs/spacex_texas_eis/June_2020_Addendum_to_May_2019.pdf

4. **USTRANSCOM FOIA — Summary of Starship High-Altitude Tests.** Retrospective technical summary of SN8–SN11 outcomes and failure mechanisms.  
   https://www.ustranscom.mil/foia/docs/USTRANSCOM%20update--SpaceX___Redacted.pdf

5. **NASA Office of Inspector General — NASA's Management of the Human Landing System Contracts, IG-26-004 (2026).** Summarises integrated flight-test generations and milestones.  
   https://oig.nasa.gov/wp-content/uploads/2026/03/final-report-ig-26-004-nasas-management-of-the-human-landing-system-contracts.pdf

### Secondary technical and historical cross-checks

6. **Space.com — SpaceX Starship: Key milestones for the world's most powerful rocket.** Historical chronology of Starhopper, SN5/SN6 and high-altitude prototypes.  
   https://www.space.com/spacex-starship-key-milestones

7. **Next Spaceflight — SN15 hardware record.** Vehicle-specific test and flight chronology.  
   https://nextspaceflight.com/starship/hardware/16/

8. **Starship — Versions.** Secondary version-by-version technical history, including the distinction between ship, booster and engine generations.  
   https://starship-drab.vercel.app/versions/

9. **Starship dimensions — version comparison.** Secondary compilation of V1/V2/V3 dimensions, with some values explicitly estimated from photographs.  
   https://github.com/spacecraft-models/starship/blob/main/dimensions.md

10. **Gunter's Space Page — Starship family.** Historical hardware and flight listing cross-check.  
    https://space.skyrocket.de/doc_lau_fam/starship.htm

### Source limitations

- FAA documents describe planned test envelopes as well as actual completed events. Planned tests must not be mistaken for flown tests.
- SpaceX's V3 update is the best source for V3 design changes, but does not provide every engineering dimension or complete performance curve.
- Some dimensions and hardware details are secondary estimates, not SpaceX specifications.
- The future V4 concept shown in some public presentations is not treated here as a flown operational version.
- This document is a simulator design reference, not an engineering certification document.

---

## 16. Final recommendation

Build the vehicle roster around **one representative of each meaningful development step**: Starhopper, SN5/SN6, SN8, SN9, SN10, SN11, SN15, V1, V2 and V3.

The most important implementation rule is to separate ship generation, booster generation, engine generation and pad generation. This allows historically accurate mixed configurations, especially V2 ship on Gen-1 booster, and avoids the common mistake of treating Starship as a single mesh that simply gets taller or more powerful.

The early prototypes should have their own restricted flight envelopes. The orbital generations should have increasingly advanced staging, payload, entry and recovery systems. The future-generation slot should remain clearly marked as unconfirmed until a real vehicle and its capabilities are publicly established.

This gives the player a playable history of the Starship programme: from a one-engine steel hopper to a reusable two-stage orbital launch system.
