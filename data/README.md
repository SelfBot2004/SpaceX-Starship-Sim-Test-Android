# Runtime Data Package

This directory contains machine-readable, versioned content definitions for Starship Flight Simulator. It is intended to become the source of truth for game content; Markdown research in `docs/` remains the explanatory evidence record.

## Files

- `manifest.json` — package entry point, file registry and expected record counts.
- `schemas/data_contract.json` — shared schema conventions, provenance, units and validation rules.
- `vehicles/vehicle_catalog.json` — prototype, Ship, booster and mission-role vehicle configurations.
- `vehicles/vehicle_profiles.json` — selectable runtime geometry/role profiles, camera-bound and capture-system compatibility contracts.
- `vehicles/historical_ship_catalog.json` — historical Ship variants, article directories and test-flight presets.
- `engines/engine_catalog.json` — engine-family data and explicit unknown performance fields.
- `facilities/launch_complexes.json` — Starbase, Florida complexes, tower systems and legacy test areas.
- `facilities/starship_location_catalog.json` — selectable destination/location catalogue, including historical, operational-reference and explicitly simulated locations.
- `facilities/dual_capture_systems.json` — independent wide Starship and narrow Falcon-derived capture-system contracts.
- `recovery/recovery_profiles.json` — ocean, tower catch, divert and prototype landing profiles.
- `flight_profiles/flight_manifest.json` — historical flight index and sourced high-level stage outcomes.
- `failures/failure_scenarios.json` — component-level fault scenarios and propagation chains.
- `orbital/orbital_operations.json` — tanker/depot/HLS and cryogenic transfer operations.
- `payloads/payload_catalog.json` — initial gameplay-only training payloads with SI mass/dimensions and deployment envelopes.
- `worlds/world_schema.json` — exactly four isolated persistent World slots.
- `simulation/simulation_systems.json` — GNC modes, stage autonomy, simulation/render fidelity and mission-control events.

## Data contract

Every record has a stable ID and schema version. Runtime and derived numeric values use SI units. Original source-reported units may be retained when explicitly labelled, with a separate SI conversion for simulation use. Values that are not known are omitted or `null`; they are never filled with plausible-looking invented values. Each value that matters to vehicle or facility behaviour has an evidence class and source references. Real-world facts, derived estimates and game-tuned assumptions remain distinct.

The catalogues deliberately have different scopes:
- The vehicle configuration catalogue describes engineering/configuration records and mission-role variants.
- Vehicle profiles describe selectable runtime geometry/role presets. A profile ID is not a vehicle-configuration ID.
- The historical Ship catalogue is a chronology/reference index; it is not a complete per-serial-number 3D asset library.
- Launch complexes describe site-level infrastructure; the location catalogue describes scene destinations and activity locations.
- Capture-system profiles define compatibility and constraints; they are not proof that the Godot prototype currently simulates those mechanisms.

Do not merge IDs across these domains or infer equivalence from similar names. Add explicit cross-catalogue references when runtime integration needs them.

## Integration notes

The Android app is currently a native Kotlin title-screen shell and the Godot project is a separate flight-test prototype. The repository content package is validated by `tools/validate_game_data.py`. The Godot prototype now has a small bundled runtime manifest and payload catalogue under `godot/data/`; `RuntimeContentPackageLoader` validates that runtime slice and normalises dimensions to SI Vector3 values. The main scene loads the payload catalogue and saves its deployment-controller snapshot inside the active World. The wider repository catalogue is not yet fully mirrored into the APK runtime.

All third-party datasets, imagery, models and code require a separate licence check before redistribution. A public URL is not permission to bundle the material.

## Validation

Run `python tools/validate_game_data.py` from the repository root. GitHub Actions runs this validator when data files or the validator change. It checks registered manifest paths and counts, JSON parsing, source IDs, vehicle/engine/capture-system references, profile-family compatibility, historical preset references, evidence vocabulary, unique IDs across catalogues, ordered flight-event indices and the exactly-four-World invariant.

## Known integration gaps
- The first three payload records are explicitly GAME_DESIGN training placeholders, not recreations or performance claims for real spacecraft.
- Runtime loading currently covers the payload catalogue only; the wider vehicle, engine, facility, historical and orbital catalogues still need staged integration.

See [the full content-library audit](../docs/CONTENT_LIBRARY_AUDIT_2026-12-06.md). In particular, current runtime selection still uses a single prototype configuration; the location entries do not yet provide a complete coordinate/scene binding; item-level provenance and cross-catalogue IDs need strengthening; and the live catch implementation still uses a coordinate-envelope snap/freeze path rather than contact-driven physics.
