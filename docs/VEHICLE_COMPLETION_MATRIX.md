# Vehicle Completion Matrix

This matrix separates catalogue/research scaffolding from implemented simulation and verified behaviour. Update it whenever a vehicle or shared system changes. Do not mark a row complete from documentation or code presence alone.

## Status legend

- NOT STARTED
- RESEARCH / DATA
- IN PROGRESS
- IMPLEMENTED
- AUTOMATED TESTED
- DEVICE TESTED
- RELEASED
- BLOCKED
- REFERENCE ONLY

A vehicle may have different statuses for assembly, propulsion, staging, guidance, flight profile, visuals and recovery. Use evidence links and explicit notes.

## Priority vehicle programmes

| Vehicle / family | Current documented position | Next major acceptance gate | Notes |
|---|---|---|---|
| Starship / Super Heavy V1 | Catalogue, staging, propulsion, entry and recovery-guidance tests passed in CI #1045; integrated default mission **FAILED** at Ship safe-touchdown assertion; booster catch not observed | Diagnose and pass full integrated ascent, staging, orbital/entry/Ship landing and booster catch mission | Powered landing and tower catch; no generic parachutes |
| Starship / Super Heavy V2 | Generation-specific definitions and mixed V2 Ship + V1 Booster pairing documented; runtime/mission verification remains incomplete | Validate variant-specific performance, interfaces, full mission and recovery | Keep mixed-generation pairing explicit |
| Starship / Super Heavy V3 | Generation-specific definitions and V3 pairing documented; some masses are model-derived estimates | Validate source evidence, mass assumptions, propulsion and recovery | Preserve estimated vs manufacturer-published data distinction |
| Saturn V / Apollo 16 | Three-stage assembly, engine references, Apollo payload representation and TLI-oriented plan documented; family/staging/component tests are present, but full mission validation is not established by current CI evidence | Full automated ascent, staging, parking orbit, restart and TLI flight validation; then Apollo spacecraft mission/recovery phases | Saturn V is expendable; Apollo CM parachute recovery belongs to spacecraft subsystem |
| Saturn I / Saturn IB | Catalogue/scaffold and assembly research documented | Variant-specific geometry, mass, propulsion, staging and tests | Do not borrow Saturn V geometry indiscriminately |
| Neutron | Family/variant scaffolds and reference-only flight-profile binding documented | Remains behind Saturn V; research and implementation only after Saturn V validation priority is met | Do not promote to completed runtime vehicle prematurely |

## Additional family catalogue

The repository documents catalogue/research scaffolds for Falcon, Soyuz/R-7, Titan/Gemini, New Glenn, Electron, HASTE, N1, Atlas, Delta, Ariane, Proton, Energia, Long March, Kosmos, Vostok, Vulcan, Firefly Alpha, Terran, SLS, Thor and Redstone. These are not all completed or selectable runtime vehicles. Check `docs/VEHICLE_ASSEMBLY_IMPLEMENTATION_STATUS.md`, family data and runtime registry before changing any status.

## Shared subsystem matrix

| Subsystem | Status at latest evidence checkpoint | Outstanding verification |
|---|---|---|
| Modular content registry | AUTOMATED TESTED in CI #1045 | External pack discovery and Android isolation tests |
| Family-bound flight profiles | AUTOMATED TESTED in CI #1045 for suite assertions | Exact researched profiles and runtime vehicle coverage |
| Starship/Super Heavy staging and propulsion | AUTOMATED TESTED in CI #1045 for focused assertions; integrated mission still failing | End-to-end regression |
| Saturn V staged propulsion and payload | IN PROGRESS; relevant catalogue/component test coverage exists, full Saturn V mission not proven | Full ascent/orbit/TLI validation |
| Autopilot/manual input mixing | Foundation documented; current end-to-end mission still fails | Full CI and physical-device validation |
| Tower catch | Focused dual-catch-tower and booster-recovery guidance tests passed in CI #1045; actual booster catch not observed in mission | Full carriage/contact/load geometry and successful mission integration |
| Parachute recovery framework | NOT STARTED / REQUIRED | Design shared contract, research each supported vehicle, implement staged deployment and tests |
| Other recovery modes | IN PROGRESS | Per-vehicle configuration and full mission validation |
| Android export/device acceptance | BLOCKED / UNVERIFIED; export step skipped in failed CI #1045 | Successful export, install and ten-test Galaxy A15 suite |

## Vehicle recovery configuration rule

For every vehicle variant, explicitly identify one or more real recovery modes:
- expendable / no recovery;
- parachute (vehicle-specific staged system);
- tower catch;
- powered landing;
- runway landing;
- airbag;
- water splashdown;
- other source-supported method.

Record the source, evidence class, canopy/landing geometry and operating envelope for every configured method. A recovery mode that is not used by a vehicle must not be added merely for gameplay convenience. For parachutes, include canopy count/type/diameter or area, pilot/drogue/main sequence, reefing, deployment altitude/velocity limits, opening loads, failure cases, wind drift and landing/splashdown behaviour. Numerical values remain unset until sourced.

## Update rule

Every AI changing vehicle data or shared vehicle systems must update this matrix, cite the relevant source/test evidence and leave unsupported entries explicitly unknown or reference-only.
