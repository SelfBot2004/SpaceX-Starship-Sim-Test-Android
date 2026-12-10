# Falcon family scaffold

**Status:** documentation and folder scaffold only. Not registered in the runtime content catalogue and not selectable or simulated.

SpaceX Falcon orbital launch-vehicle family.

## Variant coverage

Falcon 1; Falcon 9; Falcon Heavy.

## Existing project relationships

Existing `data/vehicles/falcon_9/` and `data/vehicles/falcon_heavy/` are retained as variant scaffolds. Link to them; do not duplicate them.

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
