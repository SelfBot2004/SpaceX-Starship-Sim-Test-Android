# Saturn V

**Status:** Scaffold only — not implemented, not runtime selectable.

**Category:** historical orbital super-heavy launch vehicle

Keep flight-era configurations distinct; do not collapse every Apollo-era Saturn V into one assumed configuration.

## Folder layout

```text
saturn_v/
  definition/
  variants/
  sprites/
  references/
  flight_profiles/
```

## Data rules

- Keep sourced measurements, estimated values and unknown values explicitly distinguished.
- Record units, source URLs/IDs, access dates and the exact vehicle block/variant for every parameter.
- Never overwrite historical configurations with later upgrades.
- Store only this vehicle family's files here; shared engines, launch facilities and common simulation systems belong in their shared data directories.
- Runtime registration will be done through a versioned data-only content pack after its definition passes schema and compatibility validation.
- Do not add executable scripts or scene overrides to a vehicle content folder.


## Apollo 16 SA-511 reference dossier

`references/apollo16_sa511_reference.json` records the NASA Apollo 16 Press Kit stage dimensions, masses, propellant volumes, engine counts and thrust values with evidence classes and source links. It also reconciles the content-pack mass aggregates and explicitly flags an unresolved S-IC thrust discrepancy (runtime 38.882 MN versus 34.357 MN at liftoff in the press kit). Do not silently change the runtime value until the thrust reference condition is established. The mission event sequence is not a digitised telemetry timeline.
