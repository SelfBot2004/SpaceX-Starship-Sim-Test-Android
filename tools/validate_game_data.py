#!/usr/bin/env python3
"""Validate the Starship Flight Simulator JSON content package.

Run from the repository root:
    python tools/validate_game_data.py
Uses only the Python standard library.
"""
from __future__ import annotations
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"

def load(relative: str):
    path = DATA / relative
    with path.open("r", encoding="utf-8") as handle:
        return json.load(handle)

def fail(message: str):
    print(f"ERROR: {message}")
    return False

def main() -> int:
    manifest = load("manifest.json")
    contract = load(manifest["files"]["data_contract"])
    vehicles = load(manifest["files"]["vehicles"])
    engines = load(manifest["files"]["engines"])
    facilities = load(manifest["files"]["facilities"])
    recovery = load(manifest["files"]["recovery"])
    flights = load(manifest["files"]["flight_manifest"])
    failures = load(manifest["files"]["failures"])
    orbital = load(manifest["files"]["orbital_operations"])
    worlds = load(manifest["files"]["worlds"])
    systems = load(manifest["files"]["simulation_systems"])

    errors: list[str] = []
    source_ids = set(contract["sources"])
    evidence_classes = set(contract["evidence_classes"])
    vehicle_ids = {item["id"] for item in vehicles["entries"]}

    def walk(value, location="$"):
        if isinstance(value, dict):
            if "source_ids" in value:
                for source_id in value["source_ids"]:
                    if source_id not in source_ids:
                        errors.append(f"{location}: unknown source_id {source_id}")
            if "vehicle_ids" in value:
                for vehicle_id in value["vehicle_ids"]:
                    if vehicle_id not in vehicle_ids:
                        errors.append(f"{location}: unknown vehicle_id {vehicle_id}")
            if "evidence_class" in value and value["evidence_class"] not in evidence_classes:
                errors.append(f"{location}: unknown evidence_class {value['evidence_class']}")
            for key, child in value.items():
                walk(child, f"{location}.{key}")
        elif isinstance(value, list):
            for index, child in enumerate(value):
                walk(child, f"{location}[{index}]")

    package = {
        "vehicles": vehicles, "engines": engines, "facilities": facilities,
        "recovery": recovery, "flights": flights, "failures": failures,
        "orbital": orbital, "worlds": worlds, "systems": systems,
    }
    for name, value in package.items():
        walk(value, name)

    if len(vehicle_ids) != len(vehicles["entries"]):
        errors.append("vehicle catalog contains duplicate IDs")
    if worlds.get("slot_count") != 4 or len(worlds.get("slots", [])) != 4:
        errors.append("World contract must contain exactly four slots")
    if len({item["id"] for item in recovery["profiles"]}) != len(recovery["profiles"]):
        errors.append("recovery catalog contains duplicate IDs")
    if len({item["id"] for item in flights["records"]}) != len(flights["records"]):
        errors.append("flight manifest contains duplicate IDs")

    if errors:
        for error in errors:
            fail(error)
        return 1

    print("Content package validation passed.")
    print(f"Vehicles: {len(vehicles['entries'])}")
    print(f"Engine families: {len(engines['entries'])}")
    print(f"Sites: {len(facilities['sites'])}")
    print(f"Flight/prototype records: {len(flights['records'])}")
    print(f"Recovery profiles: {len(recovery['profiles'])}")
    print(f"Failure scenarios: {len(failures['scenarios'])}")
    print(f"World slots: {worlds['slot_count']}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
