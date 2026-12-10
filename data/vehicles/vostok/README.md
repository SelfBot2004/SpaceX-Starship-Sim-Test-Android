# Vostok family scaffold

**Status:** documentation/folder scaffold only. Not registered in the runtime content catalogue and not selectable or simulated.

Soviet Vostok crew and satellite launch-vehicle configuration derived from R-7.

## Variant coverage
Vostok-L; Vostok-K; Vostok-2; Vostok-2M. Treat spacecraft/payload separately.

## Folder layout
- `definition/`: family-level data contract and stable identifiers.
- `variants/`: generation-specific definitions and configurations.
- `sprites/`: original, licence-cleared 2D sprite assets and atlas metadata.
- `references/`: source register, reference images/URLs, evidence class and rights notes.
- `flight_profiles/`: sourced or explicitly game-tuned flight profiles.

## Data rules
Use SI units, stable IDs, schema versions and provenance. Separate source-confirmed values, observations, engineering estimates and game-tuned values. Unknown values remain unknown. Record operational, retired, cancelled, proposed and in-development status accurately.

## Runtime boundary
Do not add this family to the base content registry until definitions, compatibility, asset licensing and automated validation are complete. This scaffold adds no physics, guidance, artwork or in-game functionality.
