class_name FlightProfileCatalog
extends RefCounted
## Family-bound flight-plan catalogue.
## A profile is never returned for a different vehicle family or variant.
## Reference-only profiles are deliberately not executable by the current simulator.

const CATALOG_SCHEMA_VERSION := 1
const FAMILIES := {
	"starship": {
		"display_name": "Starship",
		"runtime_status": "prototype",
		"variants": ["base.starship_super_heavy"],
		"plans": {
			"full_mission": {
				"display_name": "Launch, staging, orbit and recovery",
				"runtime_status": "prototype",
				"phases": ["prelaunch", "booster_ascent", "hot_staging", "ship_ascent", "orbital_operations", "ship_entry", "ship_landing", "booster_recovery"]
			},
			"ascent_only": {
				"display_name": "Ascent and staging",
				"runtime_status": "prototype",
				"phases": ["prelaunch", "booster_ascent", "hot_staging", "ship_ascent", "engine_cutoff"]
			},
			"ship_recovery": {
				"display_name": "Ship entry and landing",
				"runtime_status": "prototype",
				"phases": ["deorbit", "entry", "bellyflop", "landing_flip", "landing_burn", "touchdown"]
			},
			"booster_recovery": {
				"display_name": "Super Heavy booster recovery",
				"runtime_status": "prototype",
				"phases": ["separation", "boostback", "entry", "landing_burn", "tower_approach", "catch_or_abort"]
			}
		}
	},
	"saturn": {
		"display_name": "Saturn",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"lunar_injection": {"display_name": "Apollo lunar mission", "runtime_status": "reference_only", "phases": ["prelaunch", "s_ic_ascent", "s_ic_separation", "s_ii_ascent", "s_ii_separation", "s_ivb_insertion", "parking_orbit", "tli", "spacecraft_separation"]},
			"earth_orbit": {"display_name": "Earth-orbit mission", "runtime_status": "reference_only", "phases": ["prelaunch", "multi_stage_ascent", "parking_orbit", "payload_deployment"]}
		}
	},
	"falcon": {
		"display_name": "Falcon",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"orbital_recovery": {"display_name": "Orbital launch and booster recovery", "runtime_status": "reference_only", "phases": ["prelaunch", "ascent", "meco", "stage_separation", "second_stage_insertion", "boostback", "entry_burn", "grid_fin_guidance", "landing_burn", "landing_or_catch"]},
			"expendable": {"display_name": "Expendable launch", "runtime_status": "reference_only", "phases": ["prelaunch", "ascent", "meco", "stage_separation", "second_stage_insertion", "payload_deployment"]}
		}
	},
	"titan": {
		"display_name": "Titan",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"ballistic_test": {"display_name": "Titan II ballistic test", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_burn", "reentry_test"]},
			"gemini": {"display_name": "Titan II GLV Gemini mission", "runtime_status": "reference_only", "phases": ["prelaunch", "launch_escape_ready", "two_stage_ascent", "orbital_insertion", "spacecraft_separation", "retrofire", "reentry", "parachute_descent", "splashdown"]}
		}
	},
	"soyuz": {
		"display_name": "Soyuz / R-7",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"orbital": {"display_name": "Orbital payload mission", "runtime_status": "reference_only", "phases": ["prelaunch", "strap_on_booster_ascent", "strap_on_separation", "core_stage_burn", "third_stage_ignition", "fairing_jettison", "orbital_insertion", "payload_separation"]},
			"crewed_return": {"display_name": "Crewed mission and capsule return", "runtime_status": "reference_only", "phases": ["prelaunch", "staged_ascent", "orbital_insertion", "spacecraft_operations", "deorbit", "module_separation", "reentry", "parachute_descent", "landing"]}
		}
	},
	"n1": {
		"display_name": "N1",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"historical_test": {"display_name": "Historical N1 test flight", "runtime_status": "reference_only", "phases": ["prelaunch", "stage_one_cluster_ignition", "stage_one_ascent", "kord_engine_monitoring", "stage_separation", "upper_stage_sequence", "flight_outcome"]}
		}
	},
	"new_shepard": {
		"display_name": "New Shepard",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"suborbital_recovery": {"display_name": "Suborbital flight and dual recovery", "runtime_status": "reference_only", "phases": ["prelaunch", "vertical_ascent", "capsule_separation", "booster_coast", "booster_flip", "booster_landing_burn", "capsule_reentry", "capsule_parachutes", "capsule_landing"]}
		}
	},
	"new_glenn": {
		"display_name": "New Glenn",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"orbital_booster_recovery": {"display_name": "Orbital launch and booster ship recovery", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_insertion", "payload_deployment", "booster_boostback", "entry", "landing_burn", "landing_ship_recovery"]}
		}
	},
	"electron": {
		"display_name": "Electron",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"orbital": {"display_name": "Orbital payload mission", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_insertion", "kick_stage_operations", "payload_deployment"]},
			"recovery_test": {"display_name": "First-stage recovery experiment", "runtime_status": "reference_only", "phases": ["first_stage_ascent", "stage_separation", "first_stage_reentry", "parachute_deployment", "aerial_or_ocean_recovery"]}
		}
	},
	"haste": {
		"display_name": "HASTE",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"suborbital": {"display_name": "Suborbital hypersonic payload delivery", "runtime_status": "reference_only", "phases": ["prelaunch", "ascent", "payload_separation", "suborbital_trajectory", "mission_termination"]}
		}
	},
	"neutron": {
		"display_name": "Neutron",
		"runtime_status": "reference_only",
		"variants": [],
		"plans": {
			"reusable_orbital": {"display_name": "Planned reusable orbital mission", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_insertion", "payload_deployment", "first_stage_return", "landing"]}
		}
	}
}

func family_ids() -> Array[String]:
	var result: Array[String] = []
	for family_id in FAMILIES:
		result.append(str(family_id))
	result.sort()
	return result

func plan_ids_for_family(family_id: String) -> Array[String]:
	var result: Array[String] = []
	if not FAMILIES.has(family_id):
		return result
	for plan_id in FAMILIES[family_id].plans:
		result.append(str(plan_id))
	result.sort()
	return result

func resolve(family_id: String, variant_id: String, plan_id: String) -> Dictionary:
	if not FAMILIES.has(family_id):
		return {"valid": false, "reason": "Unknown vehicle family"}
	var family: Dictionary = FAMILIES[family_id]
	if not family.plans.has(plan_id):
		return {"valid": false, "reason": "Flight plan does not belong to the selected vehicle family"}
	if not family.variants.has(variant_id):
		return {"valid": false, "reason": "Vehicle variant is not registered for this family"}
	var plan: Dictionary = family.plans[plan_id].duplicate(true)
	if str(plan.get("runtime_status", "reference_only")) != "prototype":
		return {"valid": false, "reason": "This family-specific plan is reference-only until its vehicle dynamics and guidance are implemented"}
	return {
			"valid": true,
		"family_id": family_id,
		"variant_id": variant_id,
		"plan_id": plan_id,
		"display_name": str(plan.get("display_name", plan_id)),
		"phases": plan.get("phases", []).duplicate(),
		"runtime_status": str(plan.get("runtime_status", "reference_only")),
		"schema_version": CATALOG_SCHEMA_VERSION
	}
