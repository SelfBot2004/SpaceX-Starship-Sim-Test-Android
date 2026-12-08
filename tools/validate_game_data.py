#!/usr/bin/env python3
"""Validate the Starship Flight Simulator JSON content package.

Run from the repository root:
    python tools/validate_game_data.py
Uses only the Python standard library.
"""
from __future__ import annotations

import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"


def fail(errors: list[str], message: str) -> None:
    errors.append(message)


def load(relative: str) -> Any:
    candidate = Path(relative)
    if candidate.is_absolute() or ".." in candidate.parts:
        raise ValueError(f"Unsafe manifest path: {relative}")
    path = (DATA / candidate).resolve()
    if DATA.resolve() not in path.parents:
        raise ValueError(f"Manifest path escapes data directory: {relative}")
    with path.open("r", encoding="utf-8") as handle:
        return json.load(handle)


def unique_ids(items: list[dict[str, Any]], label: str, errors: list[str]) -> set[str]:
    values = [item.get("id") for item in items]
    if any(not isinstance(value, str) or not value for value in values):
        fail(errors, f"{label}: every entry must have a non-empty string id")
    valid = [value for value in values if isinstance(value, str) and value]
    if len(set(valid)) != len(valid):
        fail(errors, f"{label}: duplicate IDs found")
    return set(valid)


def main() -> int:
    errors: list[str] = []
    try:
        manifest = load("manifest.json")
        files = manifest["files"]
        contract = load(files["data_contract"])
        vehicles = load(files["vehicles"])
        engines = load(files["engines"])
        facilities = load(files["facilities"])
        recovery = load(files["recovery"])
        flights = load(files["flight_manifest"])
        failures = load(files["failures"])
        orbital = load(files["orbital_operations"])
        worlds = load(files["worlds"])
        systems = load(files["simulation_systems"])
        historical_ships = load(files["historical_ships"])
        vehicle_profiles = load(files["vehicle_profiles"])
        locations = load(files["locations"])
        capture_systems = load(files["capture_systems"])\n        vehicle_baselines = load(files["vehicle_baselines"])
    except (OSError, json.JSONDecodeError, KeyError, TypeError, ValueError) as exc:
        print(f"ERROR: package could not be loaded: {exc}")
        return 1

    source_ids = set(contract.get("sources", {}))
    evidence_classes = set(contract.get("evidence_classes", []))
    vehicle_ids = unique_ids(vehicles.get("entries", []), "vehicle catalog", errors)
    engine_ids = unique_ids(engines.get("entries", []), "engine catalog", errors)
    site_ids = unique_ids(facilities.get("sites", []), "site catalog", errors)
    recovery_ids = unique_ids(recovery.get("profiles", []), "recovery catalog", errors)
    flight_ids = unique_ids(flights.get("records", []), "flight manifest", errors)
    failure_ids = unique_ids(failures.get("scenarios", []), "failure catalog", errors)
    historical_variant_ids = unique_ids(
        historical_ships.get("variants", []), "historical ship variants", errors
    )
    historical_preset_ids = unique_ids(
        historical_ships.get("test_flight_presets", []), "historical test-flight presets", errors
    )
    profile_ids = unique_ids(vehicle_profiles.get("profiles", []), "vehicle profiles", errors)
    location_ids = unique_ids(locations.get("locations", []), "location catalog", errors)
    capture_ids = unique_ids(capture_systems.get("systems", []), "capture systems", errors)
    baseline_entries = vehicle_baselines.get("vehicles", [])
    baseline_ids = unique_ids(baseline_entries, "vehicle baselines index", errors)
    baseline_records: list[dict[str, Any]] = []
    for entry in baseline_entries:
        relative_path = entry.get("path")
        if not isinstance(relative_path, str) or not relative_path:
            fail(errors, f"vehicle baseline {entry.get('id')}: missing path")
            continue
        try:
            baseline = load(relative_path)
            baseline_records.append(baseline)
            if baseline.get("id") != entry.get("id"):
                fail(errors, f"vehicle baseline {relative_path}: index ID does not match record ID")
            if baseline.get("units") != "SI":
                fail(errors, f"vehicle baseline {relative_path}: units must be SI")
            if not baseline.get("family") or not baseline.get("status"):
                fail(errors, f"vehicle baseline {relative_path}: family and status are required")
            if not baseline.get("source_research_path") or not baseline.get("source_documents"):
                fail(errors, f"vehicle baseline {relative_path}: research provenance is required")
            stages = baseline.get("stages", [])
            if not isinstance(stages, list):
                fail(errors, f"vehicle baseline {relative_path}: stages must be an array")
            else:
                for stage in stages:
                    if not isinstance(stage, dict) or not stage.get("id"):
                        fail(errors, f"vehicle baseline {relative_path}: each stage needs an ID")
                    if isinstance(stage, dict) and stage.get("engine_count") is not None and stage["engine_count"] < 1:
                        fail(errors, f"vehicle baseline {relative_path}: engine_count must be positive or null")
        except (OSError, json.JSONDecodeError, KeyError, TypeError, ValueError) as exc:
            fail(errors, f"vehicle baseline {relative_path}: could not load: {exc}")

    facility_entries = [
        facility
        for site in facilities.get("sites", [])
        for facility in site.get("facilities", [])
    ]
    facility_ids = unique_ids(facility_entries, "facility catalog", errors)

    package = {
        "data_contract": contract,
        "vehicles": vehicles,
        "engines": engines,
        "facilities": facilities,
        "recovery": recovery,
        "flights": flights,
        "failures": failures,
        "orbital": orbital,
        "worlds": worlds,
        "systems": systems,
        "historical_ships": historical_ships,
        "vehicle_profiles": vehicle_profiles,
        "locations": locations,
        "capture_systems": capture_systems,\n        "vehicle_baselines": vehicle_baselines,\n        "vehicle_baseline_records": baseline_records,
    }

    def walk(value: Any, location: str = "$") -> None:
        if isinstance(value, dict):
            source_refs = value.get("source_ids")
            if source_refs is not None:
                if not isinstance(source_refs, list):
                    fail(errors, f"{location}.source_ids must be an array")
                else:
                    for source_id in source_refs:
                        if source_id not in source_ids:
                            fail(errors, f"{location}: unknown source_id {source_id}")

            vehicle_refs = value.get("vehicle_ids")
            if vehicle_refs is not None:
                if not isinstance(vehicle_refs, list):
                    fail(errors, f"{location}.vehicle_ids must be an array")
                else:
                    for vehicle_id in vehicle_refs:
                        if vehicle_id not in vehicle_ids:
                            fail(errors, f"{location}: unknown vehicle_id {vehicle_id}")

            if "evidence_class" in value and value["evidence_class"] not in evidence_classes:
                fail(errors, f"{location}: unknown evidence_class {value['evidence_class']}")
            if "evidence" in value and value["evidence"] not in evidence_classes:
                fail(errors, f"{location}: unknown evidence {value['evidence']}")

            for key, child in value.items():
                walk(child, f"{location}.{key}")
        elif isinstance(value, list):
            for index, child in enumerate(value):
                walk(child, f"{location}[{index}]")

    for name, value in package.items():
        walk(value, name)

    for vehicle in vehicles.get("entries", []):
        propulsion = vehicle.get("propulsion") or {}
        engine_family = propulsion.get("engine_family")
        if engine_family and engine_family not in engine_ids:
            fail(errors, f"vehicle {vehicle.get('id')}: unknown engine_family {engine_family}")
        for key in ("parent_configuration_id", "ship_configuration_id", "booster_configuration_id"):
            reference = vehicle.get(key)
            if reference and reference not in vehicle_ids:
                fail(errors, f"vehicle {vehicle.get('id')}: unknown {key} {reference}")

    capture_by_id = {
        item.get("id"): item for item in capture_systems.get("systems", [])
    }
    profile_families = {
        profile.get("family") for profile in vehicle_profiles.get("profiles", [])
        if profile.get("family")
    }
    for profile in vehicle_profiles.get("profiles", []):
        capture_id = profile.get("capture_system")
        if capture_id:
            capture = capture_by_id.get(capture_id)
            if capture is None:
                fail(errors, f"vehicle profile {profile.get('id')}: unknown capture_system {capture_id}")
            elif profile.get("family") not in capture.get("supported_families", []):
                fail(
                    errors,
                    f"vehicle profile {profile.get('id')}: family {profile.get('family')} "
                    f"is not supported by capture system {capture_id}",
                )

    for capture in capture_systems.get("systems", []):
        supported = capture.get("supported_families", [])
        if not isinstance(supported, list) or not supported:
            fail(errors, f"capture system {capture.get('id')}: supported_families must be a non-empty array")
        else:
            for family in supported:
                if family not in profile_families:
                    fail(errors, f"capture system {capture.get('id')}: no vehicle profile uses family {family}")

    historical_vehicle_names = {
        variant.get("name") for variant in historical_ships.get("variants", [])
    }
    for key, values in historical_ships.get("ship_articles", {}).items():
        if isinstance(values, list):
            historical_vehicle_names.update(values)
    for preset in historical_ships.get("test_flight_presets", []):
        vehicle_name = preset.get("vehicle")
        if vehicle_name and vehicle_name not in historical_vehicle_names:
            fail(errors, f"historical preset {preset.get('id')}: unknown vehicle/article {vehicle_name}")

    for record in flights.get("records", []):
        events = record.get("events", [])
        indices = [event.get("sequence_index") for event in events]
        if indices != list(range(len(events))):
            fail(errors, f"flight {record.get('id')}: event sequence_index values must be contiguous and ordered")
        for event in events:
            if not isinstance(event.get("event_id"), str) or not event["event_id"]:
                fail(errors, f"flight {record.get('id')}: event is missing event_id")
            if event.get("mission_time_s") is not None and event.get("time_precision") in (None, "not_digitised"):
                fail(errors, f"flight {record.get('id')}: numeric mission time lacks precision metadata")

    if worlds.get("slot_count") != 4:
        fail(errors, "World contract slot_count must be exactly 4")
    slots = worlds.get("slots", [])
    if len(slots) != 4 or len(set(slots)) != 4:
        fail(errors, "World contract must contain exactly four uniquely named slots")

    expected_counts = {
        "vehicle_configurations": len(vehicles.get("entries", [])),
        "engine_families": len(engines.get("entries", [])),
        "sites": len(facilities.get("sites", [])),
        "facility_records": len(facility_ids),
        "flight_and_prototype_records": len(flights.get("records", [])),
        "recovery_profiles": len(recovery.get("profiles", [])),
        "failure_scenarios": len(failures.get("scenarios", [])),
        "world_slots": len(slots),
        "historical_ship_variants": len(historical_ships.get("variants", [])),
        "historical_test_flight_presets": len(historical_ships.get("test_flight_presets", [])),
        "vehicle_profiles": len(vehicle_profiles.get("profiles", [])),
        "locations": len(locations.get("locations", [])),
        "capture_systems": len(capture_ids),\n        "vehicle_baseline_configurations": len(baseline_ids),
    }
    for key, actual in expected_counts.items():
        declared = manifest.get("counts", {}).get(key)
        if declared != actual:
            fail(errors, f"manifest count mismatch for {key}: declares {declared}, actual {actual}")

    if errors:
        for error in errors:
            print(f"ERROR: {error}")
        return 1

    print("Content package validation passed.")
    for label, count in expected_counts.items():
        print(f"{label}: {count}")
    print(f"Source records: {len(source_ids)}")
    print(f"Historical ship variants: {len(historical_variant_ids)}")
    print(f"Historical test-flight presets: {len(historical_preset_ids)}")
    print(f"Vehicle profiles: {len(profile_ids)}")
    print(f"Locations: {len(location_ids)}")
    print(f"Capture systems: {len(capture_ids)}")\n    print(f"Vehicle baseline configurations: {len(baseline_ids)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
