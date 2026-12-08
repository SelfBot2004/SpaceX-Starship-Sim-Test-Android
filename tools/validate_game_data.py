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

            for key, child in value.items():
                walk(child, f"{location}.{key}")
        elif isinstance(value, list):
            for index, child in enumerate(value):
                walk(child, f"{location}[{index}]")

    for name, value in package.items():
        walk(value, name)

    for vehicle in vehicles.get("entries", []):
        engine_family = vehicle.get("propulsion", {}).get("engine_family")
        if engine_family and engine_family not in engine_ids:
            fail(errors, f"vehicle {vehicle.get('id')}: unknown engine_family {engine_family}")
        parent_id = vehicle.get("parent_configuration_id")
        if parent_id and parent_id not in vehicle_ids:
            fail(errors, f"vehicle {vehicle.get('id')}: unknown parent_configuration_id {parent_id}")

        # Multi-stage launch vehicles declare a stable, ordered stage stack.
        stages = vehicle.get("stage_stack", [])
        if stages:
            stage_ids = [stage.get("stage_id") for stage in stages]
            if any(not isinstance(stage_id, str) or not stage_id for stage_id in stage_ids):
                fail(errors, f"vehicle {vehicle.get('id')}: every stage must have a non-empty stage_id")
            elif len(set(stage_ids)) != len(stage_ids):
                fail(errors, f"vehicle {vehicle.get('id')}: duplicate stage_id found")
            sequences = [stage.get("sequence") for stage in stages]
            if sequences != list(range(1, len(stages) + 1)):
                fail(errors, f"vehicle {vehicle.get('id')}: stage sequence values must be contiguous and ordered")
            for stage in stages:
                stage_engine = stage.get("engine_family")
                if not isinstance(stage_engine, str) or stage_engine not in engine_ids:
                    fail(errors, f"vehicle {vehicle.get('id')} stage {stage.get('stage_id')}: unknown engine_family {stage_engine}")
                engine_count = stage.get("engine_count")
                if not isinstance(engine_count, int) or engine_count <= 0:
                    fail(errors, f"vehicle {vehicle.get('id')} stage {stage.get('stage_id')}: engine_count must be a positive integer")
                for dimension in ("height_m", "diameter_m"):
                    value = stage.get(dimension)
                    if not isinstance(value, (int, float)) or value <= 0:
                        fail(errors, f"vehicle {vehicle.get('id')} stage {stage.get('stage_id')}: {dimension} must be positive")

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
        "flight_and_prototype_records": len(flights.get("records", [])),
        "recovery_profiles": len(recovery.get("profiles", [])),
        "failure_scenarios": len(failures.get("scenarios", [])),
        "world_slots": len(slots),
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
    print(f"Facilities: {len(facility_ids)}")
    print(f"Source records: {len(source_ids)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
