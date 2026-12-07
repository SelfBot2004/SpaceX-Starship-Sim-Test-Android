extends RefCounted
class_name LaunchFacilityRegistry

# Data-driven launch/recovery facilities. Coordinates are simulator layout
# coordinates, not surveyed property or engineering installation data.
const FACILITIES: Array[Dictionary] = [
	{"id":"STARBASE","label":"STARBASE / ORIGINAL OLM","site_group":"STARBASE","position":Vector3.ZERO,"tower_height_m":146.0,"catch_height_m":75.0,"carriage_max_m":132.0,"has_olm":true,"launch_enabled":true,"catch_enabled":true,"arm_sweep_yaw":0.0},
	{"id":"OLM_COMPLEX_NORTH","label":"STARBASE / OLM NORTH","site_group":"STARBASE","position":Vector3(-980.0,0.0,180.0),"tower_height_m":145.0,"catch_height_m":75.0,"carriage_max_m":132.0,"has_olm":true,"launch_enabled":true,"catch_enabled":true,"arm_sweep_yaw":0.0},
	{"id":"OLM_COMPLEX_EAST","label":"STARBASE / OLM EAST","site_group":"STARBASE","position":Vector3(-420.0,0.0,780.0),"tower_height_m":145.0,"catch_height_m":75.0,"carriage_max_m":132.0,"has_olm":true,"launch_enabled":true,"catch_enabled":true,"arm_sweep_yaw":0.0},
	{"id":"OLM_COMPLEX_SOUTH","label":"STARBASE / OLM SOUTH","site_group":"STARBASE","position":Vector3(420.0,0.0,780.0),"tower_height_m":145.0,"catch_height_m":75.0,"carriage_max_m":132.0,"has_olm":true,"launch_enabled":true,"catch_enabled":true,"arm_sweep_yaw":0.0},
	{"id":"OLM_COMPLEX_COAST","label":"STARBASE / OLM COAST","site_group":"STARBASE","position":Vector3(1030.0,0.0,260.0),"tower_height_m":145.0,"catch_height_m":75.0,"carriage_max_m":132.0,"has_olm":true,"launch_enabled":true,"catch_enabled":true,"arm_sweep_yaw":0.0},
	{"id":"LEGACY_TEST_STAND_A","label":"STARBASE / LEGACY TEST STAND A","site_group":"STARBASE","position":Vector3(-1250.0,0.0,1050.0),"tower_height_m":82.0,"catch_height_m":42.0,"carriage_max_m":76.0,"has_olm":false,"launch_enabled":true,"catch_enabled":false,"arm_sweep_yaw":0.0},
	{"id":"CATCH_TOWER_WEST","label":"STARBASE / CATCH TOWER WEST","site_group":"STARBASE","position":Vector3(-250.0,0.0,1390.0),"tower_height_m":112.0,"catch_height_m":58.0,"carriage_max_m":100.0,"has_olm":false,"launch_enabled":false,"catch_enabled":true,"arm_sweep_yaw":0.0},
	{"id":"CATCH_TOWER_EAST","label":"STARBASE / CATCH TOWER EAST","site_group":"STARBASE","position":Vector3(850.0,0.0,1260.0),"tower_height_m":112.0,"catch_height_m":58.0,"carriage_max_m":100.0,"has_olm":false,"launch_enabled":false,"catch_enabled":true,"arm_sweep_yaw":0.0},
	{"id":"KENNEDY","label":"KENNEDY SPACE CENTER / LC-39","site_group":"KENNEDY","position":Vector3.ZERO,"tower_height_m":146.0,"catch_height_m":75.0,"carriage_max_m":132.0,"has_olm":false,"launch_enabled":true,"catch_enabled":true,"arm_sweep_yaw":0.0}
]

static func all_facilities() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for facility in FACILITIES:
		result.append(facility.duplicate(true))
	return result

static func get_facility(facility_id: String) -> Dictionary:
	for facility in FACILITIES:
		if str(facility.get("id","")) == facility_id:
			return facility.duplicate(true)
	return {}

static func contains(facility_id: String) -> bool:
	return not get_facility(facility_id).is_empty()

static func get_ids() -> Array[String]:
	var ids: Array[String] = []
	for facility in FACILITIES:
		ids.append(str(facility.id))
	return ids
