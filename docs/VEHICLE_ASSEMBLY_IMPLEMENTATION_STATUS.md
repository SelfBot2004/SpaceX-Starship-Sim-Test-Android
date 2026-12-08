# Vehicle assembly implementation status

## Runtime architecture

The vehicle catalogue is loaded by `ContentRegistry` at startup. `VehicleCatalog` resolves a selected variant into an immutable copy containing its base assembly ID, component-instance list, configuration patch and assembly status. Stage components reference engine component definitions. Repeated physical components are represented by one component ID with an instance count and optional placement metadata. `runtime_readiness()` now checks that every propulsion stage has supported dry mass, propellant mass, thrust, specific impulse and engine count before allowing runtime assembly. Where a source provides fuelled mass and dry mass but not a separate propellant figure, propellant mass is explicitly derived as fuelled mass minus dry mass and recorded in the runtime report. A stage-total thrust reference is accepted only when its sea-level or vacuum reference condition is explicitly identified. `ContentRegistry.resolve_vehicle_variant_runtime()` exposes that report, and `FlightSimulator.configure_catalog_content()` can build a live `VehicleStack` from a complete report; variant identity is persisted in flight snapshots.

The current catalogue contains 24 families, 81 indexed variants and 96 reusable component definitions. Space Shuttle remains excluded.

## First research-backed assembly batch

| Family / configuration | Assembly work | Evidence boundary |
|---|---|---|
| Saturn V / Apollo 16 reference | S-IC, S-II, S-IVB, both interstages, Instrument Unit, Apollo 16 spacecraft payload; F-1 and J-2 engine definitions | Published stage dimensions, masses and stage thrust from the Apollo 16 press kit |
| Saturn I Block I / Block II | Separate S-I revisions and S-IV / S-IVB six-RL10 upper stages | Stage masses and detailed dimensions remain null |
| Saturn IB | Purpose-built S-IB and one-J-2 S-IVB | Does not borrow Saturn V S-IC/S-II geometry |
| Falcon 9 v1.0–Block 5 | Separate first-stage model definitions for historical block geometry; engine generation and recovery hardware are variant-specific | No invented historic stage masses or tank dimensions; Block 5 public headline figures are clearly labelled as current reference data |
| Falcon Heavy Block 5-derived | Two shared Falcon-derived side booster instances, one distinct reinforced centre core, one shared upper stage | Three-core coupling, attachment loads and recovery choices remain mission-level work |
| Soyuz-2.1a / 2.1b | Four identical radial strap-on instances, central core, second stage, distinct RD-0110 / RD-0124 third stages | Engine chamber layout and staging architecture documented; full mass breakdown remains null |
| Soyuz-2.1v | Separate no-strap-on NK-33 first-stage layout | Not treated as a standard four-booster R-7 stack |
| Titan II / Gemini Titan II GLV | Separate missile and GLV assemblies; LR87 twin-chamber and LR91 single-chamber engine assemblies | Exact stage masses, dimensions and engine curves remain unpopulated |
| New Glenn 7x2 / 9x4 | Separate stage engine-count configurations and fairing definitions | 7x2 flown baseline distinguished from announced/unflown 9x4; unpublished stage mass and geometry remain null |
| Neutron 2021 / 2022 / 2025 | Three dated design revisions; seven-engine 2021 concept, nine-engine 2022/2025 redesigns, revision-specific engine and fairing geometry, 6,600 kN / 900 kN stage thrust, 65% throttle floor, restart capability and retained Hungry Hippo fairing | 2025 PUG dimensions and payload figures are manufacturer design targets; stage masses, propellant loads and detailed engine maps remain null |
| Starship V1 / V2 / V3 and Super Heavy V1 / V3 | Generation-specific ship/booster components and Raptor generation references | Existing research evidence classes preserved; unknown masses and engine maps remain unknown |

## Saturn V first end-to-end implementation

Saturn V is the first vehicle being completed as the shared-system validation case; Neutron and the other families remain behind it in the implementation queue. Its S-IC, S-II and S-IVB stage masses now enter runtime readiness from the Apollo 16 reference data. Propellant loads are derived from the published fuelled and dry masses: 2,114,639 kg, 467,930 kg and 106,821 kg respectively. The 2,040 kg Instrument Unit is explicitly attached to the S-IVB host stage and included in its dry mass for the current three-stage simulation model. The published 4,581 kg S-IC/S-II interstage is included with S-II, and the 3,674 kg S-II/S-IVB interstage is included with S-IVB; these masses are retained through the appropriate stage separation. A built-in Saturn content pack pairs the Apollo 16 configuration with Kennedy Space Center LC-39A; the app maps the Saturn V catalogue variant to that rocket/pad/profile combination and blocks mismatched launch configurations. The Apollo 16 spacecraft payload is represented separately as a non-propulsive upper stack element using the mission report's 116,393 lb CSM/LM lift-off mass (52,794.98 kg after unit conversion). This brings the assembled Saturn V launch mass to 2,932,280.98 kg for the current reference configuration. The spacecraft's internal propellant, launch-escape tower jettison, SLA panel jettison and later CSM/LM separation are not yet modelled as independent events.

The F-1 engine definition carries NASA reference values of 265.4 s sea-level and 304.1 s vacuum specific impulse, plus 1,522,000 lbf sea-level and 1,748,200 lbf vacuum thrust per engine. The S-IC retains its Apollo 16 press-kit stage-total sea-level thrust of 34.36 MN; its vacuum stage thrust is derived from the NASA F-1 engine vacuum rating multiplied by five, with the source/rating difference recorded rather than hidden. The J-2 reference carries 421 s vacuum specific impulse; S-II and S-IVB use their published stage-total vacuum thrust references. The 2D flight model now interpolates thrust and specific impulse between sea-level and vacuum references using its atmospheric-density ratio as a simplified ambient-pressure proxy. The runtime bridge and automated tests exercise configuration, Kennedy LC-39A selection, engine counts, total launch mass, S-IC ignition, initial powered liftoff, altitude-dependent propulsion response, S-IC/S-II/S-IVB separation, Apollo payload separation and retention of all detached stage bodies across flight snapshots. Telemetry reports actual effective thrust and specific impulse at the current atmospheric condition.

This remains a 2D engineering simulation rather than full Saturn V flight fidelity. The current altitude interpolation uses the simulator's exponential atmospheric-density ratio as a simplified ambient-pressure proxy; it is not a tabulated F-1/J-2 engine/nozzle performance map. The Saturn V renderer now uses a stage-aware Saturn V/Apollo silhouette with S-IC black-and-white roll-pattern bands, stage panel seams, individual engine-nozzle geometry and animated per-engine exhaust, paired with the Kennedy LC-39A fixed-service-structure scene. The Apollo 16 payload is visually decomposed into a launch-escape tower lattice, command-module cone and windows, service-module radiator panels and engine, and a four-panel SLA adapter enclosing the lunar module. These are 2D envelope proportions derived from the aggregate Apollo payload dimensions, not a detailed engineering CAD reconstruction; the CSM/LM remain one mass-bearing payload element until their mission separation events are implemented.

The Saturn V Apollo 16 profile now loads a dedicated 16-step launch-to-translunar-injection plan: S-IC ignition and ascent, first separation, S-II ascent and separation, S-IVB first burn and parking-orbit insertion, engine cutoff, a 9,217-second parking-orbit coast, the permitted J-2 restart, prograde TLI to a 10,850 m/s horizontal-velocity target, second cutoff and spacecraft payload separation. The Apollo 16 profile is executable through the translunar-injection stage; spacecraft transposition/docking, detailed CSM/LM internal separation, lunar module operations, lunar orbit and full lunar return remain outside the current model. Automated coverage exercises the S-IC/S-II/S-IVB stage order, five/five/one engine counts, researched launch mass, stage separations, detached-stage persistence, S-IVB restart limits, Apollo payload separation and save/restore. Remaining Saturn-specific work is higher-fidelity engine performance maps, more exact stage/interstage and Apollo CSM/LM geometry, a full end-to-end ascent/parking-orbit/TLI flight validation and the later Apollo mission phases.

## Starship / Super Heavy provisional runtime mass baselines

Starship V1/V2 and Super Heavy V1 now have simulator mass baselines drawn from the DLR comparative model: V1 Ship 118 t dry / 1,200 t propellant, V1 Booster 311 t dry / 3,300 t propellant, and V2 Ship 126 t dry / 1,500 t propellant. V3 uses 1,600 t Ship and 3,650 t Booster propellant capacity from the current secondary specification compilation; the Ship dry mass is extrapolated from the V2 dry/propellant ratio (134.4 t), and the Booster carries forward the 319 t V2 research-model dry-mass estimate. These V3 dry masses are explicitly provisional, not manufacturer-published figures. Raptor 2 and Raptor 3 engine definitions now include generation-level sea-level/vacuum specific-impulse baselines; transient, throttle-dependent and full engine performance maps remain unknown. Runtime readiness exposes each stage's mass evidence and estimate basis, so these assumptions are not silently presented as measured data. Replace the provisional inputs when a stronger published or measured mass budget becomes available.

## Starship / Super Heavy generation-matched stacks

The runtime resolves Ship and Super Heavy as independent catalogue variants, then assembles an explicit stack pairing rather than inferring a generation from one side of the vehicle. Three pairings are registered: V1 Ship + V1 Super Heavy, V2 Ship + V1 Super Heavy (the mixed-generation Flights 7–11 configuration), and V3 Ship + V3 Super Heavy. Each pairing carries its own hot-stage interface metadata: separate ring for the V1/V2 pairings and integrated interface for the V3 pairing. The live renderer receives the active Ship or Booster variant independently, draws the configured engine cluster, and applies generation-specific flap/grid-fin details. Automated coverage checks pairing resolution, booster-first/ship-second stage roles, engine counts, shared 9 m diameter, stage envelope ordering, hot-stage interface identity and save/restore.

## Family-bound flight profiles

`FlightProfileCatalog` now carries the exact catalogue variant IDs for all 24 researched vehicle families. Family-specific plans remain `reference_only` until the corresponding runtime vehicle model, staging, propulsion and guidance have been implemented and tested. Neutron's 2021, 2022 and 2025 revisions are explicitly bound; the reusable orbital plan cannot execute yet.

## Geometry reuse decisions

- Falcon Heavy's two side boosters reuse the same Falcon 9 Block 5-derived first-stage component definition. The centre core is a distinct component because its structural role and configuration differ.
- Soyuz uses four instances of the same strap-on booster component, with radial placement and Korolev-cross separation metadata.
- Falcon 9 and Falcon Heavy reference the same upper-stage component where the researched configuration permits it.
- Saturn S-II and S-IVB reference the same J-2 engine definition, but retain separate stage/tank assemblies.
- Starship generations remain distinct where flap, tank, aft-system or engine-generation changes are documented. Matching outer diameter alone is not enough to collapse distinct assemblies.

## Not yet production-complete

The catalogue is now a research-backed assembly foundation, not a complete high-fidelity vehicle pack. The following work remains:
1. Finish geometry dimensions and component placements from primary drawings/manuals.
2. Add stage dry/usable/residual propellant masses and engine curves only where source evidence supports them.
3. Implement coupled three-core Falcon Heavy flight dynamics and multi-body Soyuz strap-on separation.
4. Add actual vehicle-specific 2D/2.5D visual assemblies and hook them to the flight planner selection. The planner now exposes catalogue family and variant selectors, and a selected variant is routed through the runtime readiness gate and simulator stack builder; incomplete variants are explicitly blocked.
5. Complete all remaining indexed families and upper-stage/spacecraft/facility records.
6. Add family-by-family automated flight profiles and QA; only mark a vehicle complete after simulation and visual tests pass.
7. Integrate Neutron's dated fairing mechanism and first-stage recovery state machine. Published stage thrust, throttle floor, restart capability, gimbal/control architecture and the October 2026 schedule update are now encoded. Neutron remains blocked from runtime assembly until stage dry masses, propellant loads and specific-impulse data are supported by sources; the new readiness gate prevents placeholder values from silently entering simulation.

## Provenance

See `assembly_sources.json`. Source IDs are stored on individual component records. Unknown values remain null, and provisional or estimated values retain their evidence labels.
