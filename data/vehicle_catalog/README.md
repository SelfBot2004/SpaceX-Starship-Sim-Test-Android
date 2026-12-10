# Vehicle catalog data

- `vehicle_families.json` is the selectable family/variant index for the planned 19 families and 51 requested baseline variants.
- `starship_reference_catalog.json` is an imported reference snapshot from the separate research repository's `asterion_data/vehicles/vehicle_catalog.json`.
- `engine_reference_catalog.json` is an imported reference snapshot from `asterion_data/engines/engine_catalog.json`.

The two reference snapshots are research inputs, not production runtime definitions. Preserve evidence classes, source IDs, provisional labels and explicit unknown values when converting them into simulator records. In particular, do not convert provisional V4 planning envelopes into confirmed specifications or fill early-Raptor unknowns using later engine generations.

The runtime resolver is `simulation/vehicle_catalog.gd`. It deep-copies parent assemblies, applies variant patches and component-instance operations, and rejects unresolved component references, invalid instance counts and inheritance cycles. Repeated identical hardware is represented by a component ID plus instance count; it is not duplicated as separate model definitions.

Do not assign a shared geometry key until the relevant dimensions, shape and interfaces have been checked. The family name alone is not evidence that two vehicles share a physical component.
