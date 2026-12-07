# Heat Shield Research Integration

Research branch: research/starship-heatshield-tps

## Files
- docs/research/STARSHIP_HEATSHIELD_DESIGN_STUDY.md — evidence-qualified design and pattern study, damage model, rendering plan and acceptance tests.
- data/thermal_protection/starship_tps_profiles.json — machine-readable IFT-4-era published-estimate profile, tile classes, regions, states, gameplay model and source register.

## Integration rules
1. Do not merge this research branch automatically.
2. Treat the IFT-4 geometry values as configuration-specific published estimates, not universal production data.
3. Keep exact material composition and current attachment geometry unknown unless new authoritative sources establish them.
4. Implement revision-specific coverage masks and tile topology.
5. Use stable tile IDs and persist damage/inspection state in each of the four Worlds.
6. Benchmark instanced tile rendering and sparse thermal simulation on the Galaxy A15.
7. Add original/permission-cleared imagery only; the source list does not grant reuse rights.

## Next engineering tasks
- Build a Blender/Godot procedural reference scene for the windward tile field.
- Implement a deterministic staggered-hex generator with clipping and transition tile classes.
- Add independent nose, barrel, flap and aft-region masks.
- Add thermal/damage debug overlays and save/load tests.
- Add revision profiles only when evidence is sufficient.
