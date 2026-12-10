# Saturn family scaffold

**Status:** documentation and folder scaffold only. Not registered in the runtime content catalogue and not selectable or simulated.

US Saturn launch-vehicle family developed for heavy-lift and Apollo-era missions.

## Variant coverage

Saturn I; Saturn IB; Saturn V.

## Existing project relationships

Existing `data/vehicles/saturn_v/` is retained as the Saturn V variant scaffold. Do not recreate it under this family folder.

## Folder layout

- `definition/`: family-level data contract and stable identifiers.
- `variants/`: generation-specific vehicle definitions and configuration records.
- `sprites/`: original, licence-cleared 2D sprite assets and atlas metadata.
- `references/`: source register, reference images/URLs, evidence class and rights notes.
- `flight_profiles/`: sourced or explicitly game-tuned flight profiles.

## Data rules

Use SI units, stable IDs, schema versions and provenance fields. Separate source-confirmed values, observed values, engineering estimates and game-tuned values. Unknown values remain unknown. Record operational, retired, cancelled, proposed and in-development status accurately.

## Runtime boundary

Do not add this family to the base content registry until definitions, compatibility, asset licensing and automated validation are complete. Keep the current Starship base pack separate. This scaffold adds no physics, guidance, artwork or in-game functionality.
