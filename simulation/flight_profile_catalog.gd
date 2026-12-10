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
		"variants": ["base.starship_super_heavy", "starship.starship", "starship.super_heavy", "starship.ship_v1", "starship.booster_v1", "starship.ship_v2", "starship.ship_v3", "starship.booster_v3"],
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
		"variants": ["saturn.saturn_i", "saturn.saturn_ib", "saturn.saturn_v", "saturn.saturn_i_block_i", "saturn.saturn_i_block_ii"],
		"plans": {
			"lunar_injection": {"display_name": "Apollo 16 lunar mission — parking orbit and TLI", "runtime_status": "prototype", "phases": ["prelaunch", "s_ic_ascent", "s_ic_separation", "s_ii_ascent", "s_ii_separation", "s_ivb_insertion", "parking_orbit", "parking_orbit_coast", "s_ivb_restart", "tli", "spacecraft_separation"]},
			"earth_orbit": {"display_name": "Earth-orbit mission", "runtime_status": "reference_only", "phases": ["prelaunch", "multi_stage_ascent", "parking_orbit", "payload_deployment"]},
			"earth_orbit_test": {"display_name": "Saturn V staged ascent and Earth-orbit insertion", "runtime_status": "prototype", "phases": ["s_ic_ignition", "s_ic_ascent", "s_ic_separation", "s_ii_ignition", "s_ii_ascent", "s_ii_separation", "s_ivb_ignition", "orbital_insertion", "s_ivb_cutoff"]}
		}
	},
	"falcon": {
		"display_name": "Falcon",
		"runtime_status": "reference_only",
		"variants": ["falcon.falcon_1", "falcon.falcon_9", "falcon.falcon_heavy", "falcon.falcon9_v10", "falcon.falcon9_v11", "falcon.falcon9_ft", "falcon.falcon9_b3", "falcon.falcon9_b4"],
		"plans": {
			"orbital_recovery": {"display_name": "Orbital launch and booster recovery", "runtime_status": "reference_only", "phases": ["prelaunch", "ascent", "meco", "stage_separation", "second_stage_insertion", "boostback", "entry_burn", "grid_fin_guidance", "landing_burn", "landing_or_catch"]},
			"expendable": {"display_name": "Expendable launch", "runtime_status": "reference_only", "phases": ["prelaunch", "ascent", "meco", "stage_separation", "second_stage_insertion", "payload_deployment"]}
		}
	},
	"titan": {
		"display_name": "Titan",
		"runtime_status": "reference_only",
		"variants": ["titan.titan_ii", "titan.titan_iii", "titan.titan_iv", "titan.gemini_titan_ii_glv", "titan.titan_ii_missile"],
		"plans": {
			"ballistic_test": {"display_name": "Titan II ballistic test", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_burn", "reentry_test"]},
			"gemini": {"display_name": "Titan II GLV Gemini mission", "runtime_status": "reference_only", "phases": ["prelaunch", "launch_escape_ready", "two_stage_ascent", "orbital_insertion", "spacecraft_separation", "retrofire", "reentry", "parachute_descent", "splashdown"]}
		}
	},
	"r7": {
		"display_name": "R-7 / Soyuz",
		"runtime_status": "reference_only",
		"variants": ["r7.sputnik", "r7.vostok_derived", "r7.soyuz", "r7.soyuz_2_1b", "r7.soyuz_2_1v"],
		"plans": {
			"orbital": {"display_name": "Orbital payload mission", "runtime_status": "reference_only", "phases": ["prelaunch", "strap_on_booster_ascent", "strap_on_separation", "core_stage_burn", "third_stage_ignition", "fairing_jettison", "orbital_insertion", "payload_separation"]},
			"crewed_return": {"display_name": "Crewed mission and capsule return", "runtime_status": "reference_only", "phases": ["prelaunch", "staged_ascent", "orbital_insertion", "spacecraft_operations", "deorbit", "module_separation", "reentry", "parachute_descent", "landing"]}
		}
	},
	"n1": {
		"display_name": "N1",
		"runtime_status": "reference_only",
		"variants": ["n1.n1_test_article_3l", "n1.n1_test_article_5l", "n1.n1_test_article_6l", "n1.n1_test_article_7l", "n1.n1_l3_lunar_stack"],
		"plans": {
			"historical_test": {"display_name": "Historical N1 test flight", "runtime_status": "reference_only", "phases": ["prelaunch", "stage_one_cluster_ignition", "stage_one_ascent", "kord_engine_monitoring", "stage_separation", "upper_stage_sequence", "flight_outcome"]}
		}
	},
	"new_shepard": {
		"display_name": "New Shepard",
		"runtime_status": "reference_only",
		"variants": ["new_shepard.new_shepard_reusable"],
		"plans": {
			"suborbital_recovery": {"display_name": "Suborbital flight and dual recovery", "runtime_status": "reference_only", "phases": ["prelaunch", "vertical_ascent", "capsule_separation", "booster_coast", "booster_flip", "booster_landing_burn", "capsule_reentry", "capsule_parachutes", "capsule_landing"]}
		}
	},
	"new_glenn": {
		"display_name": "New Glenn",
		"runtime_status": "reference_only",
		"variants": ["new_glenn.7x2", "new_glenn.9x4"],
		"plans": {
			"orbital_booster_recovery": {"display_name": "Orbital launch and booster ship recovery", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_insertion", "payload_deployment", "booster_boostback", "entry", "landing_burn", "landing_ship_recovery"]}
		}
	},
	"electron": {
		"display_name": "Electron",
		"runtime_status": "reference_only",
		"variants": ["electron.electron_standard", "electron.electron_kick_stage", "electron.electron_recovery_test", "electron.haste"],
		"plans": {
			"orbital": {"display_name": "Orbital payload mission", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_insertion", "kick_stage_operations", "payload_deployment"]},
			"recovery_test": {"display_name": "First-stage recovery experiment", "runtime_status": "reference_only", "phases": ["first_stage_ascent", "stage_separation", "first_stage_reentry", "parachute_deployment", "aerial_or_ocean_recovery"]}
		}
	},
	"neutron": {
		"display_name": "Neutron",
		"runtime_status": "reference_only",
		"variants": ["neutron.revision_a_2021", "neutron.revision_b_2022", "neutron.revision_c_2025"],
		"plans": {
			"reusable_orbital": {"display_name": "Planned reusable orbital mission", "runtime_status": "reference_only", "phases": ["prelaunch", "first_stage_ascent", "stage_separation", "second_stage_insertion", "payload_deployment", "first_stage_return", "landing"]}
		}
	},
	"atlas": {
		"display_name": "Atlas",
		"runtime_status": "reference_only",
		"variants": ["atlas.atlas_ii", "atlas.atlas_v"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","booster_ignition","first_stage_ascent","stage_separation","upper_stage_burn","orbital_insertion","payload_deployment"]}}
	},
	"delta": {
		"display_name": "Delta",
		"runtime_status": "reference_only",
		"variants": ["delta.delta_ii", "delta.delta_iii", "delta.delta_iv", "delta.delta_iv_heavy"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","first_stage_ascent","stage_separation","upper_stage_burn","orbital_insertion","payload_deployment"]}}
	},
	"ariane": {
		"display_name": "Ariane",
		"runtime_status": "reference_only",
		"variants": ["ariane.ariane_1", "ariane.ariane_2", "ariane.ariane_3", "ariane.ariane_4", "ariane.ariane_5", "ariane.ariane_6"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","booster_and_core_ascent","booster_separation","core_stage_burn","upper_stage_ignition","orbital_insertion","payload_deployment"]}}
	},
	"proton": {
		"display_name": "Proton",
		"runtime_status": "reference_only",
		"variants": ["proton.proton_k", "proton.proton_m"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","six_engine_first_stage_ascent","stage_separation","second_stage_burn","third_stage_burn","upper_stage_operations","payload_deployment"]}}
	},
	"energia": {
		"display_name": "Energia",
		"runtime_status": "reference_only",
		"variants": ["energia.energia"],
		"plans": {"heavy_lift":{"display_name":"Heavy-lift payload mission","runtime_status":"reference_only","phases":["prelaunch","strap_on_booster_ascent","booster_separation","core_stage_burn","core_stage_cutoff","payload_orbit_insertion"]}}
	},
	"long_march": {
		"display_name": "Long March",
		"runtime_status": "reference_only",
		"variants": ["long_march.long_march_2", "long_march.long_march_3", "long_march.long_march_5", "long_march.long_march_7", "long_march.long_march_8", "long_march.long_march_9"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","multistage_ascent","stage_separation","upper_stage_burn","orbital_insertion","payload_deployment"]}}
	},
	"kosmos": {
		"display_name": "Kosmos",
		"runtime_status": "reference_only",
		"variants": ["kosmos.kosmos_2", "kosmos.kosmos_3m"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","first_stage_ascent","stage_separation","upper_stage_burn","orbital_insertion","payload_deployment"]}}
	},
	"vostok": {
		"display_name": "Vostok",
		"runtime_status": "reference_only",
		"variants": ["vostok.vostok"],
		"plans": {"crewed_orbital":{"display_name":"Crewed orbital mission","runtime_status":"reference_only","phases":["prelaunch","strap_on_booster_ascent","strap_on_separation","core_stage_burn","upper_stage_burn","orbital_insertion","spacecraft_separation"]}}
	},
	"vulcan": {
		"display_name": "Vulcan",
		"runtime_status": "reference_only",
		"variants": ["vulcan.vulcan_centaur"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","booster_assisted_ascent","booster_separation","core_stage_burn","centaur_ignition","multi_burn_orbital_insertion","payload_deployment"]}}
	},
	"firefly": {
		"display_name": "Firefly",
		"runtime_status": "reference_only",
		"variants": ["firefly.firefly_alpha"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","first_stage_ascent","stage_separation","second_stage_insertion","payload_deployment"]}}
	},
	"terran": {
		"display_name": "Terran",
		"runtime_status": "reference_only",
		"variants": ["terran.terran_1", "terran.terran_r"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","first_stage_ascent","stage_separation","upper_stage_burn","orbital_insertion","payload_deployment"]}}
	},
	"sls": {
		"display_name": "SLS",
		"runtime_status": "reference_only",
		"variants": ["sls.sls_block_1", "sls.sls_block_1b", "sls.sls_block_2"],
		"plans": {"artemis":{"display_name":"Artemis lunar mission","runtime_status":"reference_only","phases":["prelaunch","core_stage_ascent","booster_separation","core_stage_cutoff","upper_stage_operations","trans_lunar_injection","spacecraft_separation"]}}
	},
	"thor": {
		"display_name": "Thor",
		"runtime_status": "reference_only",
		"variants": ["thor.thor_able", "thor.thor_delta"],
		"plans": {"orbital":{"display_name":"Orbital payload mission","runtime_status":"reference_only","phases":["prelaunch","first_stage_ascent","stage_separation","upper_stage_burn","orbital_insertion","payload_deployment"]}}
	},
	"redstone": {
		"display_name": "Redstone",
		"runtime_status": "reference_only",
		"variants": ["redstone.redstone", "redstone.mercury_redstone", "redstone.jupiter_c"],
		"plans": {"suborbital":{"display_name":"Suborbital / Mercury mission","runtime_status":"reference_only","phases":["prelaunch","powered_ascent","engine_cutoff","coast","capsule_separation","reentry","parachute_descent","recovery"]}}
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
