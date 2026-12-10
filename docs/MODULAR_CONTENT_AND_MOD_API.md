# Modular Content and Extension Architecture

**Status:** Base-game content registry and flight-planner selection are implemented as a first pass. No third-party mods or DLC are being developed in this phase.

## Design goal

The game is a stable simulation platform. Rockets, launch pads, mission feature sets, scenarios, visual assets and later expansion packs are content, not hard-coded branches in the flight simulator.

The base game owns:
- authoritative 2D physics and fixed-step simulation;
- vehicle stage accounting, staging and engine interfaces;
- flight planning, guidance contracts and telemetry;
- catch-tower interfaces and launch-site interaction contracts;
- sprite rendering, UI, save/load and diagnostics;
- content validation, compatibility checks and version migrations.

A content pack contributes definitions through stable IDs and versioned data contracts. It must not replace the simulation loop, patch base files, or modify another pack's data.

## Current implementation

- Registry: `simulation/content_registry.gd`
- Base pack: `data/content_packs/base/manifest.json`
- Simulator configuration entry point: `FlightSimulator.configure_content()`
- Planner UI: rocket, launch-pad and mission-feature-profile selectors in `app/bootstrap.gd`
- QA: `qa/test_content_registry.gd`

The initial base catalogue includes the Starship + Super Heavy two-stage stack and two compatible launch sites: Starbase Pad 1/Tower 1 and Pad 2/Tower 2. Selecting a pad sets the initial Ship and Booster catch-tower target to that pad's tower. The existing independent Ship/Booster tower selectors can then override those return targets.

The flight planner filters mission profiles against the selected rocket, pad and supported feature set. Mission profiles currently provide:
- Full mission — ascent, flight plan, hot staging, entry, landing, booster recovery, tower catch, engine failures and axial roll.
- Core ascent — manual/autopilot ascent, hot staging and axial-roll presentation; recovery and full-mission automation are omitted.
- Recovery test — entry, landing and booster recovery/catch systems.

Profiles are data-driven feature selections. The base simulator currently recognises the built-in feature IDs; a future extension API is required before third-party packs can add genuinely new executable behaviours.

## Pack format and loading

A pack is a directory containing a `manifest.json`. The base pack is loaded from `res://data/content_packs/base/`. Optional user packs are discovered under `user://mods/<pack-folder>/manifest.json`.

Manifest contract:
- `schema_version`: content manifest schema.
- `api_version`: base-game content API version.
- `pack_id`: stable, unique pack namespace.
- `version`: semantic version string.
- `dependencies` and `conflicts`: pack-level compatibility.
- `rockets`, `launchpads`, `features`, `mission_profiles`: data definitions.
- IDs must be namespaced, for example `example.rocket.heavy_lift`.
- Stage masses, thrust, specific impulse and engine counts use SI-compatible numeric values and pass simulation contract validation.

The registry validates a pack before committing any of its entries. Duplicate pack/content IDs, missing dependencies, declared conflicts, malformed records, unsupported API versions and incompatible feature requirements disable that pack. A failed pack is skipped; it must not invalidate already loaded packs or the base game.

## Isolation and compatibility rules

- A rocket explicitly declares compatible launch-pad IDs.
- A launch pad explicitly declares compatible rocket IDs and its supported catch interfaces.
- Features may declare compatible rocket/pad filters, required features and conflicts.
- A mission loadout is validated before it can be applied to the simulator.
- Content IDs are namespaced to avoid collisions.
- The selected rocket, launch pad, profile, enabled feature IDs and versions of their transitive content-pack dependencies are saved with the flight snapshot.
- Existing flight snapshots retain their resolved stage state; missing optional content must be reported rather than silently substituted with a different vehicle.

## Security boundary — important

The first mod/DLC system is **data-only**. It does not execute mod scripts. Manifests containing executable extension fields such as GDScript, autoloads, native libraries or scene overrides are rejected. This prevents an ordinary vehicle or pad pack from running arbitrary code inside the game.

Do not weaken this restriction merely to make a mod feature work. Godot scripts are not a secure sandbox by themselves. A later executable extension system would need a deliberately narrow, versioned API, strict resource/permission boundaries, failure isolation and dedicated compatibility tests. Until then, packs can add validated data content and select supported base-game capabilities, not arbitrary new simulation code.

## Future extension points

These are architectural targets, not implemented mod APIs:
- vehicle/stage definition providers;
- engine performance and ignition profiles;
- launch-pad and launch-site definitions;
- guidance and mission action providers;
- scenario and challenge definitions;
- telemetry channels and flight events;
- sprite/material/animation bundles;
- optional HUD panels and presentation layers.

A future extension must use documented input/output contracts and must not mutate another pack's resources or the authoritative simulation state directly.

## Versioning and save compatibility

- Content API versions change only when a documented contract changes.
- Pack versions and content IDs are stable and distinct from display names.
- Save snapshots record selected IDs, pack provenance and resolved simulation state.
- When a required pack is absent, show a missing-content warning and preserve the save; never silently load a different rocket or pad.
- Breaking data migrations are explicit and tested.
- Each pack can be disabled independently; removing a pack must not rewrite unrelated pack files.

## Acceptance gates

- [x] Base content pack loads from a manifest.
- [x] Rocket and launch-pad compatibility is checked.
- [x] Feature dependencies and conflicts are validated.
- [x] Pack IDs and content IDs are namespaced.
- [x] Invalid executable content is rejected.
- [x] Rocket, launch pad and mission profile are selectable in the flight planner.
- [x] Selected content is applied to the simulator and saved with the flight snapshot.
- [x] Registry and loadout tests are part of Android CI.
- [ ] External user-pack discovery and invalid-pack isolation pass on Android.
- [ ] Missing-pack save recovery and explicit migration UI are implemented.
- [ ] Visual asset bundles are loaded from pack resources with path and size limits.
- [ ] A documented, restricted extension API exists before any script-based feature mods.
- [ ] Performance and memory budgets are enforced per loaded pack.

## Current limitations

This is a foundation, not a finished mod manager. No downloadable mod browser, installer, signing system, user-facing enable/disable screen, arbitrary custom feature execution, custom mission action runtime or DLC purchase flow exists yet. The two Starbase pads and current Starship stack are the only base catalogue entries. No mods are being authored now.
