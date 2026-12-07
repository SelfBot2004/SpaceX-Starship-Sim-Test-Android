# Initial Release Scope Reduction — 7 December 2026

**Decision authority:** Project owner-approved scope change  
**Applies to:** Initial playable Earth-based Android release and its active implementation queue  
**Branch:** `assets/full-simulator-asset-design-programme`  
**Status:** APPROVED SCOPE BASELINE  
**Rule:** This document supersedes conflicting older wishlist statements in the game plan, roadmap, feature register and asset design notes. It does not claim that existing code or assets have been deleted.

## Product objective

Deliver one coherent, reliable Starship/Super Heavy simulator loop before expanding the world or adding secondary presentation systems. Development effort is concentrated on vehicle flight, staging, propulsion, guidance, physical recovery, Mechazilla, essential launch infrastructure, telemetry, diagnostics, automated QA and Android stability.

## Approved initial-release scope

- One persistent primary Starbase sandbox world. Save integrity, recovery, migration and restart continuity remain required. Do not build or maintain four independent world slots for the initial release.
- One complete playable Starbase launch/recovery area. Use a simplified, performance-bounded representation of supporting site facilities. A second pad or secondary location is optional only when it directly supports core testing.
- Current Starship and Super Heavy configurations plus a small set of major milestone configurations needed to demonstrate meaningful hardware changes. Historical serial-by-serial catalogues and speculative future variants are archived as research, not active implementation targets.
- Simplified technical cutaways may remain as inspection aids. Detailed interactive internal vehicle systems and fully modelled hidden internals are deferred.
- Basic environment only: controllable surface wind, cloud cover, day/night and simple visibility changes. Advanced dynamic weather, precipitation, turbulence fields and complex weather coupling are deferred.
- Optimised ocean rendering and basic water interaction only where needed for splashdown/offshore scenarios. No high-fidelity wave simulation, fluid solver or advanced vessel dynamics in the initial release.
- Focused, bounded scenery around the playable Starbase area. No detailed procedural terrain, buildings or vegetation across large regions.
- Essential warning sounds and concise optional callouts only. No extensive voice package, mission-control dialogue system or large audio content pipeline.
- Record flight telemetry and essential event history. No full replay editor, cinematic replay timeline or replay authoring system.

## Protected core — do not cut

1. Independently simulated Starship and Super Heavy.
2. Flight dynamics, propulsion, propellant use, mass/centre-of-mass changes and engine state.
3. Launch preparation, ignition, ascent, hot-staging/separation and two-stage flight.
4. Ship mission, orbital/return phases needed by the chosen Earth flight loop, re-entry, belly-flop, landing flip and landing burn.
5. Booster boostback, entry, landing burn and recovery.
6. Mechazilla carriage/chopsticks operation, physical contact, collision/load checks, catch aborts and recovery state.
7. Manual control, autopilot and reliable handoff between both vehicles.
8. Essential launch mount, propellant farm/QD, tower and recovery infrastructure.
9. Telemetry, error diagnostics, deterministic automated tests, regression coverage and Android performance work.
10. One-world save/load integrity and no-loss recovery from app interruption or invalid saves.

## Priority order

**P0 — Required for a playable simulator:** two-vehicle flight loop; propulsion and staging; guidance/manual controls; Ship landing; booster recovery; Mechazilla physical catch; essential Starbase pad/tower; telemetry and diagnostics; save/load; automated QA.

**P1 — Required for a credible first release:** current and milestone vehicle variants; simplified technical cutaways; basic wind/cloud/day-night; optimised water; focused Starbase scenery; essential warnings; scalable rendering/LOD and device profiling.

**P2 — Deferred expansion:** four-world architecture/UI; full Kennedy/VAB; multiple complete launch complexes; historical/speculative variant catalogue; detailed interactive internals; advanced weather; high-fidelity ocean; broad procedural environment; extensive voice/callout system; replay editor/timeline; large-scale site streaming.

## Implementation and asset handling rules

- Do not delete reusable code, assets or documentation solely because their feature is deferred. Remove them from active milestones and disable unnecessary runtime loading.
- Avoid implementing deferred features indirectly through over-generalised architecture. Keep extension points lightweight.
- Existing procedural previews may remain in the developer gallery if they do not increase the shipped runtime footprint or block QA. They are not a requirement to finish every asset family.
- Update the roadmap, feature register, game plan, asset matrix and manifest to use this scope baseline.
- Do not mark a deferred feature as implemented, and do not report a design preview as a production asset.
- No merge to the default branch is authorised by this decision.
