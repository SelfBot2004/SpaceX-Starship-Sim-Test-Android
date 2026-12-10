# Earth Facilities and Ground Operations Research

## 1. Facility architecture

A launch site is a set of interacting persistent systems, not a static backdrop. Separate:
- geographic site and terrain;
- launch pad / mount / hold-down;
- tower and chopstick capture system;
- catch-only tower or launch-only stand;
- tank farm and transfer equipment;
- service arms, umbilicals and access systems;
- production / integration buildings;
- roads, gates, perimeter and safety zones;
- weather sensors, lighting and power;
- mobile service equipment, transporter and barges.

Each facility has a profile with geometry, scale, collision assets, operating capabilities, vehicle compatibility, operational state, maintenance state and evidence class. A facility may be visible but not operational; the UI must state that clearly.

## 2. Starbase site layers

Build Starbase in performance-conscious layers:
1. Active launch/catch complex and immediate pad collision geometry.
2. Tank farm, pipes, service lines and nearby support structures.
3. Production buildings, Mega Bay / integration halls and work areas.
4. Roads, access gates, perimeter, lighting, drainage, water and coastline.
5. Distant industrial/landscape context.

Support the long-term 5–7 pad scale requested in the feature register, but do not instantiate every high-detail collider and dynamic light simultaneously. Pads, launch towers, catch towers and legacy stands are separate typed objects with capability flags and operational dates. The taller V4 tower study remains estimated/simulator-designed unless reliable public dimensions emerge.

A selected vehicle must be compatible with pad load path, mount, tower clearance, service umbilicals and recovery method. A catch-only tower cannot be used as a launch pad. Historical stands should carry explicit restrictions.

## 3. Kennedy / Cape Canaveral

Represent Kennedy/LC-39A as a separate operational site with its own geography, VAB landmark, access roads and Starship-specific facilities. Static SLS/Artemis context is visual context only and must not be confused with Starship launch operations. Site selection must influence launch azimuth, latitude, Earth-rotation velocity, weather and recovery availability.

## 4. Princess House / Scunthorpe

The approved idea is a clearly fictionalised landing-only demonstration location. It is not a real Starship launch complex. Mark it as simulator-designed, do not imply SpaceX activity, and disable takeoff/launch functions. It can be a small landing pad / demonstration target with local terrain and safety boundaries.

## 5. Ground operations as a state machine

Ground operation sequence:
- vehicle transfer / rollout;
- position and alignment;
- stage mating / stack integration;
- structural and electrical interface verification;
- umbilical connection and continuity checks;
- cryogenic line connection / conditioning abstraction;
- tank loading and inventory accounting;
- engine and avionics checks;
- weather and range constraints;
- countdown and launch commit;
- umbilical release / retraction;
- hold, recycle or abort path.

Each step must have entry criteria, action, timeout, sensor/telemetry result, abort condition and persistent outcome. The user may accelerate or skip routine animations, but the underlying state transitions and interlocks must still be evaluated. Do not fake propellant loading by instantly filling tanks unless the scenario explicitly selects a quick-start sandbox preset.

Launch commit criteria should be a data-driven checklist. Typical game checks: vehicle health, correct stack configuration, tanks in required state, engines available, launch mount/hold-down ready, umbilicals connected and healthy, tower/vehicle clearance, weather envelope, range/safety state and flight computer ready. Each hold reason should name the failed criterion.

## 6. Launch mount, tower and service equipment

Model interfaces as typed connections with position/orientation, permitted state, clearance envelope and release behaviour. Umbilicals have connect, latched, pressurised/active, safe-to-release and retracted states. A release animation cannot start until the state machine allows it.

Tower moving parts need actuator state, speed, travel limits, collision geometry and fault conditions. The tower should not be a decorative animated mesh if a vehicle can collide with it or depend on its position. Service boom and access platforms may be visual-only until their physical interactions are required, but label them.

## 7. Tank farm and propellant logistics

Represent storage tanks as persistent inventories with fluid type, usable mass, pressure/temperature abstractions and transfer state. Transfer lines have connection state, flow capacity, leak/fault flags and isolation valves. Vehicle tanks receive mass only through a valid transfer operation. Use simple accounting before adding detailed thermodynamics.

Keep logistics simulation shallow: inventory and transfer are present to support physical operations, not a business/tycoon economy. No money, profit, workforce management or unlock system.

## 8. Recovery and mobile assets

Barges and mobile landing assets must have independent World identity and position. If recovery depends on a barge, its motion is physical at least at a simplified six-degree-of-freedom level. Include deck geometry, edge clearance, sea state and dynamic positioning error. Weather and waves should affect approach and contact; a static deck with decorative waves is insufficient for a moving-deck recovery feature.

## 9. Construction / placement mode

Infrastructure construction is a sandbox editor:
- select a compatible facility asset;
- place/rotate/scale only within allowed bounds (normally scale fixed to validated asset scale);
- validate terrain slope, clearance, collision overlap, vehicle envelope, service reach and catch approach corridor;
- show ghost preview and clear failure reason;
- commit placement to the active World;
- support undo/redo and save/load.

Construction changes should be World-local. Custom/fictional sites carry an explicit simulator-designed label. Avoid unrestricted deformation or user-provided script execution.

## 10. Assets, licensing and scale

For every third-party mesh/texture: record original source, creator, licence/version, asset revision/hash, edits, scale, pivot, collider source and optimisation. Do not ship reference photos as game textures without redistribution rights. Prefer licensed public-domain/CC assets or original procedural reconstruction. Keep the no-SpaceX-logo/no-affiliation constraint.

All models use metres and consistent origin conventions. Vehicle/pad/tower dimensions should be sourced or labelled estimates. Validate mesh bounds, pivots, collision dimensions, catch clearances and mobile LODs automatically.

## 11. Performance strategy

- Keep high-detail collision only around active pads, towers and nearby vehicles.
- Use static batching/instancing where supported and group repeated pipes/rails/lamps.
- Stream terrain and distant structures by region.
- Use impostors/low-poly silhouettes for far buildings and towers.
- Limit shadow-casting lights; use baked or simplified lighting for inactive structures.
- Do not simulate service crew as agents; represent their operational state through equipment and checklist status.
- Never unload active vehicles, contact partners or safety-critical colliders during streaming.

## 12. Acceptance tests

- Vehicle/site/launch-mount/tower/recovery compatibility matrix.
- Umbilical connect/release interlocks.
- Launch hold/recycle/abort state transitions.
- Propellant transfer mass conservation.
- Rollout alignment and stack-mating tolerance tests.
- Tower actuator limits and swept-volume collision tests.
- Construction placement, overlap and slope validation.
- World persistence for facilities, mobile assets and damage.
- Performance budget at active pad and distant site scales.
- Confirm Princess House is landing-only and labelled fictional.
