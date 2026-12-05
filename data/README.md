# Runtime Data Package

This directory contains machine-readable, versioned content definitions for Starship Flight Simulator. It is intended to become the source of truth for game content; Markdown research in `docs/` remains the explanatory evidence record.

## Files

- `schemas/data_contract.json` — shared schema conventions, provenance, units and validation rules.
- `vehicles/vehicle_catalog.json` — prototype, Ship, booster and mission-role vehicle configurations.
- `engines/engine_catalog.json` — engine-family data and explicit unknown performance fields.
- `facilities/launch_complexes.json` — Starbase, Florida complexes, tower systems and legacy test areas.
- `recovery/recovery_profiles.json` — ocean, tower catch, divert and prototype landing profiles.
- `flight_profiles/flight_manifest.json` — historical flight index and sourced high-level stage outcomes.
- `failures/failure_scenarios.json` — component-level fault scenarios and propagation chains.
- `orbital/orbital_operations.json` — tanker/depot/HLS and cryogenic transfer operations.
- `worlds/world_schema.json` — exactly four isolated persistent World slots.
- `simulation/simulation_systems.json` — GNC modes, stage autonomy, simulation/render fidelity and mission-control events.

## Data contract

Every record has a stable ID and schema version. Runtime and derived numeric values use SI units. Original source-reported units may be retained when explicitly labelled, with a separate SI conversion for simulation use. Values that are not known are omitted or `null`; they are never filled with plausible-looking invented values. Each value that matters to vehicle or facility behaviour has an evidence class and source references. Real-world facts, derived estimates and game-tuned assumptions remain distinct.

## Integration notes

The Android app is currently a native Kotlin title-screen shell; the repository does not yet contain an integrated Godot runtime or game data loader. These JSON files are content contracts and initial content, not proof that the app currently loads them. The next code task is to add parsers, schema validation and tests, then connect the data to simulation systems once the Godot/Android architecture is established.

All third-party datasets, imagery, models and code require a separate licence check before redistribution. A public URL is not permission to bundle the material.

- `manifest.json` — package entry point and record counts.

## Validation

Run `python tools/validate_game_data.py` from the repository root. GitHub Actions also runs this validator when data files or the validator change. The validator checks manifest paths and counts, JSON parsing, source IDs, vehicle and engine-family references, parent-configuration references, evidence-class vocabulary, unique vehicle/engine/site/facility/recovery/flight/failure IDs, ordered flight-event indices and the exactly-four-World invariant.

