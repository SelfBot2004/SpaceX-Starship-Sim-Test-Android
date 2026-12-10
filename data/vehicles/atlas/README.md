# Atlas family scaffold

**Status:** documentation and folder scaffold only. Not registered in the runtime content catalogue and not selectable or simulated.

US launch-vehicle family, from early Atlas ICBM-derived launchers through Atlas II, III and Atlas V.

## Variant coverage

Atlas-A/B/C; Atlas LV-3B; Atlas I; Atlas II; Atlas III; Atlas V. Keep crewed Atlas LV-3B and later orbital launchers as distinct configurations.

## Existing project relationships

Atlas V was selected by the user as an individual option; it belongs under this family, not as a duplicate family.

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
