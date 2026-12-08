# Asterion Rocket Family Research

**Status:** Research workspace established; technical research to be populated family by family.  
**Scope:** The 19 confirmed rocket families selected for Asterion.  
**Branch:** `research/rocket-family-research` (based on `development`; not merged).

## Research standard

Every family folder uses the same evidence-led structure. Research is for an engineering simulator, not just a historical overview. Each vehicle variant must be treated as its own configuration when geometry, stages, propulsion, mass, guidance, flight profile or recovery behaviour differs.

### Required coverage
1. Family lineage, development chronology, operators, manufacturers and operational status.
2. Variant taxonomy with explicit parent/derivative relationships and vehicle-role classification.
3. Dimensions, dry/propellant/gross masses, stage count, tank volumes where public, propellant combinations and structural arrangement.
4. Engine models, counts, layout, cycle, sea-level/vacuum thrust, specific impulse, mixture ratio, mass flow, throttle/gimbal/restart behaviour and ignition sequence.
5. Payload performance by orbit, inclination, trajectory, launch site and recovery mode. Never use a single generic payload number without conditions.
6. Guidance, navigation, avionics, control authority, aerodynamic configuration, fairings, separation systems and flight software at publicly supportable level.
7. Stage sequencing, coast/restart, engine-out capability, abort modes, booster recovery, fairing recovery and disposal.
8. Launch complexes, pads, towers, umbilicals, transport/erector systems, propellant farms and geographic constraints.
9. Launch and test history, mission profiles, anomalies, failures, root causes, corrective actions and lessons.
10. Production, cadence, retirement, costs and procurement data only where defensibly sourced.
11. Simulator translation: mass properties, thrust curves, staging events, max-Q, drag/lift regimes, engine-out logic, recovery state machines, telemetry channels and suggested 2D abstraction.
12. Source register, evidence confidence, conflicts, uncertainty, rights/licence notes and unresolved data gaps.

## Evidence and data rules

Use the repository data contract in `data/schemas/data_contract.json`. Preserve source values and units; store SI conversions separately. Mark values as primary-published, documented, directly observed, machine-extracted, reconstructed, estimated, inferred, game-design or unknown. Include source IDs and URLs. Unknown values remain `null`; do not invent thrust curves, dry masses, engine maps or proprietary flight-control details. Clearly separate measured facts from game-tuned assumptions.

Prefer official operator/manufacturer manuals, government technical reports, national space agencies, NASA/ESA/JAXA/ISRO/CNSA/Roscosmos archives, FAA/EASA/environmental documents and peer-reviewed technical papers. Secondary sources are cross-checks, not substitutes for primary evidence. Public access does not imply redistribution rights.

## Folder convention

Each family folder will contain:
- `README.md` — research index, scope and status.
- `family_history.md` — lineage, development and programme history.
- `vehicle_variants.md` — variant catalogue and configuration differences.
- `propulsion_and_stages.md` — engines, propellants, tanks, staging and performance.
- `flight_operations.md` — guidance, mission profiles, launch operations and recovery.
- `launch_sites_and_infrastructure.md` — pads, towers, ground systems and site limits.
- `flight_history_and_failures.md` — missions, anomalies, failures and corrective actions.
- `simulation_parameters.md` — normalized 2D-simulation parameters and model recommendations.
- `sources.md` — source register, access date, exact support and licence notes.
- `data/` — validated JSON records ready for ingestion, kept separate from narrative research.

Vehicle-specific deep dives may be added beneath `vehicles/<vehicle-id>/` where a family contains substantially different launchers.

## Confirmed family index

- [Atlas](./atlas/README.md) — Atlas D/E/F and missile-derived launchers; Atlas-Agena; Atlas-Centaur; Atlas I/II/IIA/IIAS; Atlas III; Atlas V (401/411/421/431/501/511/521/531/541/551).
- [Saturn](./saturn/README.md) — Saturn I and IB; Saturn V; S-IB, S-IC, S-II and S-IVB stage configurations; Apollo and Skylab mission stacks.
- [Falcon](./falcon/README.md) — Falcon 1; Falcon 9 v1.0, v1.1, Full Thrust and Block 5; Falcon Heavy core arrangements and recovery configurations.
- [Delta](./delta/README.md) — Thor-Delta lineage; Delta 1000/2000/3000/4000; Delta II; Delta III; Delta IV; Delta IV Heavy; RS-27, RS-27A, RS-68 and upper-stage families.
- [Titan](./titan/README.md) — Titan I; Titan II and Gemini Titan II GLV; Titan III variants; Titan IV and IVB; solid strap-on and upper-stage configurations.
- [Ariane](./ariane/README.md) — Ariane 1–5; Ariane 6 variants; core and upper-stage variants; Vulcain, HM7B, Vinci and solid-booster configurations.
- [R-7](./r-7/README.md) — R-7/Semyorka lineage; Vostok, Voskhod, Soyuz, Molniya and modern Soyuz-2 configurations; RD-107/RD-108 engine families and strap-on boosters.
- [Proton](./proton/README.md) — Proton-K; Proton-M; Briz-M and Block DM upper stages; staging, hypergolic propellants and Baikonur operations.
- [Energia](./energia/README.md) — Energia core and strap-on boosters; Energia-M concepts where documented; Buran launch configuration; RD-170/RD-0120 propulsion.
- [Long March](./long-march/README.md) — Long March family taxonomy by vehicle number: CZ-2/3/4; CZ-5/6/7/8/9; major national variants and upper stages; avoid treating all CZ vehicles as one common design.
- [Kosmos](./kosmos/README.md) — Kosmos-1/2 and later Kosmos launchers; R-12/R-14-derived lineages; solid and liquid variants; historical mission catalogue.
- [Vostok](./vostok/README.md) — Vostok launch vehicle and closely related Vostok-derived configurations; booster/strap-on architecture; Vostok spacecraft treated as payload, not launcher stage.
- [Vulcan](./vulcan/README.md) — Vulcan Centaur VC0/VC2/VC4/VC6 configurations; BE-4 core engines; GEM 63XL solid boosters; Centaur V upper stage; SMART reuse concept status.
- [Firefly Alpha](./firefly-alpha/README.md) — Alpha Block 1 and later Block 2 development where verified; Reaver first-stage engines; Lightning upper-stage engine; payload fairing and launch-site configurations.
- [Terran](./terran/README.md) — Terran 1; Terran R as a distinct in-development vehicle; Aeon propulsion family; status, cancellation/development milestones and reusable architecture claims.
- [Starship](./starship/README.md) — Starship/Super Heavy prototype and operational generations; Ship/Booster variants; Raptor generations; hot staging, tower recovery, orbital refuelling and HLS. Link to existing Starship research; extend rather than duplicate.
- [Space Launch System (SLS)](./sls/README.md) — Block 1; Block 1B; Block 2; Core Stage, ICPS, EUS, RS-25, RSRMV boosters and payload fairing configurations; Artemis mission variants.
- [Thor](./thor/README.md) — Thor IRBM; Thor-Able; Thor-Agena; Thor-Delta transition; Thorad-Agena; distinguish missile lineage from later Delta family configurations.
- [Redstone](./redstone/README.md) — Redstone missile; Jupiter-C; Mercury-Redstone; Juno I lineage; engine, tankage, guidance and historical suborbital/orbital mission profiles.

## Additional vehicle candidates — not confirmed families

These are tracked separately until explicitly approved for the family catalogue:
- New Glenn
- New Shepard
- Neutron
- Electron
- N1 (separately researched Soviet heavy-lift vehicle; classification recommendation required)

Other specific confirmed vehicle targets include Saturn V, Falcon 9, Falcon Heavy, Gemini Titan II GLV and Soyuz. Their family homes are Saturn, Falcon, Titan, Titan and R-7 respectively.

## Existing Starship research

The existing Starship research in `docs/` and the `data/` package remains the reference-depth baseline. The Starship family folder should index and cross-link those materials, not fork or duplicate them. Identify missing coverage and add focused extensions only.

## Progress tracking

A family is not considered complete merely because its folder exists. Mark each research area as `NOT STARTED`, `IN RESEARCH`, `SOURCE-CHECKED`, `DATA-MODELLED`, or `READY FOR INGESTION`. A vehicle is ready for ingestion only when every important numeric value has provenance and uncertainty metadata, JSON validates, and unresolved assumptions are explicitly flagged.
