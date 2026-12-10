# Quick-Path Asset Groups 07–12

These groups are approved for documentation-first design without additional user checkpoints. All LOD figures are provisional ceilings; model creation/import/device validation are separate lifecycle gates.

## Group 07 — Ground support and transport
Assets: SPMT modules, ship/booster cradles, stands, lifting fixtures, cranes, forklifts, cherry pickers, weld rigs, access platforms, hoses, gas bottles, tool carts, fire/safety equipment and maintenance vehicles. Modular dimensions, attachment points, wheel/steering rigs, suspension proxies and load ratings. LOD0 80k–180k; LOD1 25k–60k; LOD2 6k–18k; LOD3 1.5k–4k; LOD4 300–900 triangles per vehicle/prop assembly.

## Group 08 — Barge, marine and recovery assets
Assets: drone/landing barges where applicable, support vessels, tugboats, workboats, recovery cranes, deck fittings, bollards, fenders, containers, navigation lights, sea-state props and recovery equipment. Separate hull, deck, superstructure, propulsion and deck machinery. Vessel motion reads from ocean/weather state; collision uses simplified hull. Do not imply a particular ship or recovery method was operational unless dated evidence supports it. LOD0 150k–300k; LOD1 50k–100k; LOD2 12k–30k; LOD3 3k–7k; LOD4 500–1.5k.

## Group 09 — Site architecture and interiors
Assets: control rooms, production halls, high-bay interiors, offices, workshops, access corridors, elevators, stairs, lighting, consoles, racks, screens and safety signage. Interior layout is evidence-led externally and fictionalised/labelled internally where no public plans exist. Use modular wall/floor/roof kits and baked lighting for static areas. LOD0 250k–500k; LOD1 80k–160k; LOD2 20k–45k; LOD3 5k–12k; LOD4 1k–3k per interior zone.

## Group 10 — Weather, terrain and vegetation
Assets: coastal terrain, wetlands, graded soil, dunes, concrete, asphalt, drainage, ocean shoreline, vegetation clusters, cloud layers, rain, fog, lightning, frost, condensation, dust and debris. Terrain is streamed in tiles; vegetation is instanced; weather is procedural and simulation-driven, never baked into static asset albedo. Use shader/material LODs and low-cost impostors. LOD0 100k–250k; LOD1 30k–80k; LOD2 8k–20k; LOD3 2k–6k; LOD4 200–1k per tile/cluster.

## Group 11 — Flight effects and damage
Assets: engine plumes, hot-stage venting, cryogenic vapour, condensation, frost, heat glow, re-entry plasma, shock diamonds, water deluge, flame trench exhaust, sparks, fire, smoke, tile loss, dents, soot, leaks and debris. Effects are GPU/CPU budgeted and state-driven; use impostor particles on mobile and reserve high-fidelity effects for replay/inspection. Damage is a layered decal/mesh state tied to structural/thermal faults. LOD0 effect budget is capped by screen-space and active emitter count, not polygon count; lower levels use fewer particles, lower update rates and simpler shader variants.

## Group 12 — UI, instruments and inspection props
Assets: physical cockpit-like panels where required, telemetry monitors, flight recorder terminals, maintenance tablets, handheld tools, inspection cameras, warning beacons, placards, labels and data displays. Keep gameplay HUD independent from world props. Text must remain readable at target screen sizes; avoid tiny illegible labels and excessive bloom. Use vector/SDF text where possible, atlas common icons, and accessibility contrast options.

## Shared quick-path acceptance checklist
- One master scale and pivot convention; no per-asset arbitrary scale hacks.
- Each asset has source, confidence, date/configuration, licence and variant metadata.
- LOD0–4 silhouettes and material response checked in neutral daylight and night.
- Collision is independent from render geometry.
- Mobile texture compression, streaming and memory are measured on device.
- No external photo is packaged without verified rights; procedural material authoring preferred.
