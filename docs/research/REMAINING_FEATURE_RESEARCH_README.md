# Remaining Simulator Feature Research — Index

This branch contains a full research expansion for the approved Starship Flight Simulator feature backlog. The research complements, rather than replaces, the canonical approved scope and implementation work order.

## Main research documents

- [Remaining feature research master](STARSHIP_SIMULATOR_REMAINING_FEATURE_RESEARCH.md) — architecture, flight physics, propulsion, guidance, staging, Mechazilla, app architecture, feature dependencies and delivery order.
- [Orbital, payload and space operations](STARSHIP_ORBITAL_PAYLOAD_OPERATIONS_RESEARCH.md) — reference frames, propagation, trajectory planning, payload integration, deployment, RPO, docking, depots, traffic control and beyond-Earth sequence.
- [Earth facilities and ground operations](STARSHIP_EARTH_FACILITIES_GROUND_OPERATIONS_RESEARCH.md) — Starbase, Kennedy, Princess House, pads/towers, tank farm, rollout, umbilicals, launch commit, mobile assets and construction.
- [Environment, terrain and mobile rendering](STARSHIP_ENVIRONMENT_TERRAIN_MOBILE_RESEARCH.md) — weather, atmosphere, ocean, day/night, terrain streaming and Galaxy A15 performance protocol.
- [Damage, maintenance and engineering workflows](STARSHIP_DAMAGE_MAINTENANCE_ENGINEERING_RESEARCH.md) — component health, fault causation, inspection, thermal workstation, refurbishment and investigations.
- [Mission control, controls, cameras and audio](STARSHIP_MISSION_CONTROL_AND_PRESENTATION_RESEARCH.md) — flight deck, telemetry, alerts, touch ergonomics, camera system, sound and accessibility.
- [QA, flight recorder and Flight Test Farm](STARSHIP_QA_FLIGHT_TEST_FARM_RESEARCH.md) — 40–80 flight campaign, 15-specialist review council, telemetry, optional Cloudflare and ten-test device suite.
- [Research source catalogue](STARSHIP_SIMULATOR_RESEARCH_SOURCES.md) — source links and limits.
- [Feature research coverage matrix](../../data/research/simulator_feature_research_matrix.json) — maps all 31 approved categories to their research coverage.

## Asset design programme

- [Group 1 — Starship vehicle asset design](../assets/STARSHIP_VEHICLE_ASSET_DESIGN_GROUP_01.md) — versioned vehicle family, five LOD tiers, material/texture specification, geometry architecture, collision and animation requirements.
- [Group 1 — Starship vehicle photo reference register](../assets/STARSHIP_VEHICLE_PHOTO_REFERENCE_REGISTER.md) — high-detail close-up photo sources for nose, TPS, flap hinges, hull access ports, pipework and generation comparisons.
- [Machine-readable vehicle asset manifest](../../data/assets/starship_vehicle_asset_manifest.json) — variant catalogue, LOD budgets, photo IDs and honest implementation status.

## Heat-shield research carried forward

- [Heat-shield design study](STARSHIP_HEATSHIELD_DESIGN_STUDY.md)
- [Photographic texture reference atlas](STARSHIP_TPS_PHOTOGRAPHIC_REFERENCE_ATLAS.md)
- [Procedural implementation guide](STARSHIP_TPS_PROCEDURAL_IMPLEMENTATION.md)
- [Texture asset production specification](TPS_TEXTURE_ASSET_PRODUCTION_SPEC.md)
- [Machine-readable TPS profiles](../../data/thermal_protection/starship_tps_profiles.json)
- [TPS image/texture manifest](../../data/thermal_protection/tps_texture_reference_manifest.json)

## Important

Research coverage is not implementation completion. Follow `docs/IMPLEMENTATION_WORK_ORDER.md` and the lifecycle in `AGENTS.md`. Existing PRs remain open/unmerged; this branch does not authorise merging them. The first physical-device gate remains the Samsung Galaxy A15 5G.
