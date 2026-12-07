# Four Worlds, Payloads and Sandbox Content Guide

## 1. Four persistent Worlds

The game has exactly four persistent Worlds. This is a fixed product rule, not a save-slot placeholder. Each World is an isolated simulation sandbox with its own clock, vehicles, sites, facilities, missions, orbital objects, inventories, damage, maintenance, weather and history.

The existing WorldStore already provides checksummed JSON, temporary write/readback and previous-snapshot recovery for the current Ship test state. Extend the data model without breaking existing saves. Add schema versions and explicit migrations.

A World must never share mutable vehicle/facility dictionaries with another World. Switching Worlds saves the active one and restores the selected one. Test isolation with intentionally different vehicle, time, damage and orbital states in all four slots.

## 2. World data model

Design typed/versioned records for:
- World metadata, ID, name, slot, clock and environment;
- vehicles (Ship, Super Heavy, later support vehicles);
- sites, launch pads, towers, barges and movable infrastructure;
- component condition, damage, inspections and repairs;
- fuel inventories, propellant transfer and servicing;
- mission plans, flight history and event log;
- payloads, deployed orbital objects, stations and depots;
- camera/UI settings and player control focus.

Keep transient simulation caches out of durable saves. Save stable physical state and enough information to reconstruct runtime nodes.

## 3. Runtime content catalogues

The repository has JSON catalogues for vehicles, engines, locations, launch complexes, facilities, failures, flight profiles, recovery profiles and orbital operations. They are data assets, not automatically playable systems.

Build a typed loader with:
- schema/version validation;
- unique IDs and reference integrity;
- units and value bounds;
- evidence status and confidence;
- supported runtime capabilities;
- asset references and licence metadata;
- compatibility constraints.

Then build a registry and selection UI. Every item must have a clear availability state: playable, preview-only, historical record, planned, unavailable or unsupported. Reject unsupported combinations with a useful reason. Do not present a catalogue item as playable until a runtime scene/configuration and tests exist.

## 4. Vehicle variants

Support distinct configuration records for:
- PEZ dispenser;
- large-flap cargo;
- crew transport;
- tanker;
- orbital depot delivery;
- lunar lander;
- other documented test/development variants where the evidence is adequate.

A variant may share a common base mesh, but it must have correct variant-specific payload bay, doors, mass, centre of mass, engine configuration, control surfaces and mission constraints where known. A label change alone is not a new playable variant.

## 5. Payload system

Payloads must be physical objects with mass, dimensions, attachment interface, deployment envelope and persistent identity. A manifest must validate payload fit, adapter compatibility, total mass and centre of mass. Do not use a UI-only "deployed" toggle.

Initial payload catalogue goals:
- Starlink-style satellite batches;
- GPS/navigation satellite;
- Earth observation satellite;
- Hubble-style space telescope;
- JWST-style telescope;
- Voyager-style deep-space probe;
- station module;
- orbital propellant depot;
- fictional payloads clearly labelled as fictional.

For copyright/trademark reasons, use generic names and original models where necessary; do not imply endorsement or reproduce protected marks without permission. Historical inspiration should be identified as such.

## 6. Deployment and orbital persistence

Deployment sequence:
1. Confirm vehicle and payload compatibility.
2. Verify orbit/mission conditions and deployment envelope.
3. Open payload bay/door or deploy adapter where configured.
4. Release physical payload with defined separation impulse.
5. Record payload state and orbital initial conditions.
6. Transfer payload from vehicle scene to the World orbital-object registry.
7. Persist it independently of the Ship.
8. Reconstruct and display it after scene change, app restart and World reload.

A payload must not disappear when the player exits the flight scene. The orbital object should retain its ID, mass, orbit state, condition, mission history and owner/mission association.

## 7. Orbital mechanics increments

Start with a documented two-body Earth model. Define inertial/body-fixed frames, Earth rotation, gravitational parameter, units and time standard. Validate circular orbit speed, orbital period, energy/angular momentum behaviour and propagation error.

Then add, in staged increments:
- orbital insertion and circularisation;
- coast and time acceleration;
- deorbit and re-entry;
- rendezvous with relative-state guidance;
- docking with contact/relative-velocity constraints;
- depot approach and propellant transfer;
- station assembly/servicing.

Do not implement a fake "docked" state that teleports vehicles together. Docking must be contact/constraint based with collision and relative-velocity limits. Do not attempt full n-body perturbations before the basic model is validated.

## 8. Mission planner and sandbox tools

Provide a mission planner for launch site, vehicle/stack, payload manifest, target orbit, recovery plan and control preferences. Validate site/vehicle/mission compatibility before countdown. Allow free spawn and sandbox editing, but show warnings and preserve an undoable or confirmable action history for destructive edits.

## 9. Verification

Test:
- four-World isolation;
- save migration from current schema;
- interrupted write/corrupt backup recovery;
- multi-vehicle persistence;
- payload mass/fit and compatibility;
- physical separation and orbital transfer;
- orbital propagation against analytic two-body checks;
- persistent object after flight scene exit/restart;
- docking contact and relative velocity;
- mission planner rejection of invalid combinations.

Completion requires runtime integration, tests, persistent state and a usable selection/planning flow—not merely catalogue entries.
