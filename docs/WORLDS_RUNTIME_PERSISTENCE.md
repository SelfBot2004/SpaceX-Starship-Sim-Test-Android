# Four-World runtime persistence

The Godot flight test now opens on a four-slot World selector. There are exactly four slots: World 1, World 2, World 3 and World 4. An empty slot creates its own persistent World; a saved slot loads only that World's data. A corrupt slot is marked unavailable and can be reset explicitly.

Each World uses the existing `WorldStore` atomic JSON envelope with a SHA-256 checksum, temporary write/readback verification and one previous valid snapshot as same-slot recovery. The runtime does not share a mutable World dictionary between slots.

## Persisted at runtime

- Unique `world_id`, display name, slot index and simulation clock.
- Current Starship V3 state: position, orientation, linear/angular velocity, dry/initial/remaining propellant, engine states, control mode, autopilot phase, selected flight plan, orbital plane/period state, throttle override, engine-out state, target position and event history.
- Atmosphere settings.
- Launch site selection (Starbase or Kennedy/Cape Canaveral).
- Camera mode, orbit yaw/pitch and viewing distance.
- World time acceleration and last-save timestamp.
- A vehicle record in the World's `vehicles` collection.
- The default schema continues to reserve independent fields for facilities, pads/towers, mobile assets, component condition, locations, propellant inventories, orbital objects, depots, payloads, missions, weather, damage, inspections, repairs and continuity history.

## Save triggers

The active World is saved:
- On flight-plan application, launch, reset, engine toggle and atmosphere changes.
- On each new flight-system event (stage/phase/engine/recovery event).
- Every 30 simulation seconds during active play.
- When exiting to the main menu, pausing/backgrounding the Android app and receiving a normal close notification.

A pause or exit to menu preserves the current flight state; it no longer resets the vehicle. Selecting another World first saves the previous World, then restores the selected World. A new World starts from the flight-test pad.

## Current scope boundary

The persistence system now stores the active Starship test vehicle and atmosphere/camera state. Facility placement, barges, multiple vehicles, damage/repair, orbital depots, payload logistics, weather progression and mission state remain schema-ready but do not yet have full interactive gameplay systems in this prototype. The four-World store is not a claim that the entire sandbox network is complete.
