# Vehicle family and variant architecture

## Core rule

A launch vehicle is assembled from reusable, dimensionally defined components. A family is a taxonomy group, not proof that every member has identical geometry. Each geometry-compatible model branch has a canonical base assembly. A variant inherits from that base only after dimensions, shape and interfaces are verified; otherwise it starts as a separate base model. The resolved runtime vehicle is built from the selected base plus verified patches; the base is never mutated.

## Component identity and reuse

- Reuse a tank, engine, interstage, fairing, skirt, leg, flap or booster model only when its geometry, dimensions, mounting interfaces and construction match.
- Repeated identical parts are instances of one component definition. A count of 4 means four placements/instances of the same model, not four copies of its definition.
- A variant patch can change counts, engine arrangement, propellant capacity, stage order, structural dimensions, performance values or attached components. Never inherit solely because two vehicles share a family label.
- If a tank changes length, diameter, dome profile, material structure or interface, it receives a distinct component ID/model. It can still inherit unchanged engines, avionics, plumbing or other matching components.
- Shared component definitions are immutable. Variant patches are data-only and are validated before use.

## Independent Ship / Booster generation pairing

Starship and Super Heavy are separate vehicle variants with independent component, engine, geometry and performance records. A selectable stack preset resolves one Ship variant and one Booster variant, validates both runtime reports, and records the exact interface used between them. The supported reference pairings are V1 Ship + V1 Booster, V2 Ship + V1 Booster (mixed-generation flights 7–11), and V3 Ship + V3 Booster. The hot-stage interface is a property of the pairing: the earlier pairings use the separate ring, while the V3 pairing uses the integrated interface. Selecting a Booster generation must not silently replace the Ship generation, and vice versa; any pairing not explicitly registered is rejected.

## Content type boundaries

Keep launch vehicles, upper stages, spacecraft, strap-on boosters and launch facilities as separate content types. A vehicle assembly references those records rather than embedding duplicate definitions. This lets the same upper stage or spacecraft be reused by multiple launch vehicles where the real hardware and interfaces permit it.

## Variant patch format

A variant record contains:
- `variant_id`
- `inherits`: canonical family variant ID, or null for the base variant
- `variant_patch`: only fields that differ from the inherited definition
- `component_instances`: component references plus instance count and placement data

Patch operations must be deterministic: deep-copy the parent, apply the patch in a documented order, validate dimensions/interfaces/stage order, then freeze the resolved result for the selected vehicle. Reject missing component references, invalid counts, cycles, incompatible interfaces and non-finite engineering values.

## Accuracy policy

The family index lists the planned vehicle families and variants. It deliberately does not invent missing dimensions, masses, engine counts or performance values. Each variant must be researched against public primary sources where available (operator manuals, user guides, launch service guides, official technical fact sheets and mission documentation). Record source URL, publication date, page/section, units, uncertainty and whether a value is measured, nominal, estimated or derived.

A variant is not marked complete until its geometry, stage/component arrangement, propulsion, propellant, mass properties, guidance-relevant performance and launch configuration have verified data and QA coverage.

## Planned family coverage

The machine-readable family/variant index is `data/vehicle_catalog/vehicle_families.json`. It retains the planned 19 families and the selected variants, excludes Space Shuttle, and keeps Soyuz grouped under R-7, Gemini Titan II GLV under Titan, Atlas V under Atlas, and Falcon 9/Heavy under Falcon.

## Implementation sequence

1. Define and validate the immutable component library.
2. Define canonical family base assemblies and component-instance placement.
3. Add variant inheritance and patch resolution.
4. Migrate the existing Starship/Super Heavy definition first as the reference implementation.
5. Populate the remaining 18 families in research-backed batches, testing every resolved variant.
6. Keep upper stages, spacecraft, strap-on boosters and launch facilities independently selectable/reusable.
