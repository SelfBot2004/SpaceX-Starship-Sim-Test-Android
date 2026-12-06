extends SceneTree

const Registry = preload("res://scripts/launch_facility_registry.gd")
const MechazillaScript = preload("res://scripts/mechazilla_operations.gd")
const VehicleScript = preload("res://scripts/flight_vehicle.gd")

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var facilities := Registry.all_facilities()
	if facilities.size() != 9:
		push_error("Expected original Starbase, seven added Starbase facilities and Kennedy.")
		quit(1)
		return
	var seen_ids: Dictionary = {}
	var olm_count := 0
	var non_olm_count := 0
	for facility in facilities:
		var facility_id := str(facility.get("id",""))
		if facility_id.is_empty() or seen_ids.has(facility_id):
			push_error("Facility IDs must be non-empty and unique: %s" % facility_id)
			quit(1)
			return
		seen_ids[facility_id] = true
		if bool(facility.get("has_olm",false)):
			olm_count += 1
		else:
			non_olm_count += 1
		if not facility.has("position") or not facility.has("tower_height_m") or not facility.has("catch_height_m"):
			push_error("Facility %s is missing its physical configuration." % facility_id)
			quit(1)
			return
	if olm_count != 5 or non_olm_count != 4:
		push_error("Expected original pad plus four additional OLM facilities, and four no-OLM facilities including Kennedy.")
		quit(1)
		return
	for facility_id in ["OLM_COMPLEX_NORTH","OLM_COMPLEX_EAST","OLM_COMPLEX_SOUTH","OLM_COMPLEX_COAST"]:
		var facility := Registry.get_facility(facility_id)
		if not bool(facility.get("launch_enabled",false)) or not bool(facility.get("catch_enabled",false)):
			push_error("%s must support launch and recovery." % facility_id)
			quit(1)
			return
	var legacy := Registry.get_facility("LEGACY_TEST_STAND_A")
	if bool(legacy.get("has_olm",true)) or not bool(legacy.get("launch_enabled",false)) or bool(legacy.get("catch_enabled",true)):
		push_error("Legacy test stand must remain no-OLM, launch-capable and non-catch.")
		quit(1)
		return
	for facility_id in ["CATCH_TOWER_WEST","CATCH_TOWER_EAST"]:
		var facility := Registry.get_facility(facility_id)
		if bool(facility.get("has_olm",true)) or bool(facility.get("launch_enabled",true)) or not bool(facility.get("catch_enabled",false)):
			push_error("%s must be a no-OLM, catch-only installation." % facility_id)
			quit(1)
			return
	if Registry.contains("PRINCESS_HOUSE"):
		push_error("Princess House is a landing destination, not a launch facility.")
		quit(1)
		return
	var catch_only := Registry.get_facility("CATCH_TOWER_WEST")
	var operations := MechazillaScript.new() as MechazillaOperations
	var parent := Node3D.new()
	root.add_child(parent)
	operations.configure(parent,null,"CATCH_TOWER_WEST",catch_only.position,0.0,false,catch_only)
	if operations.launch_enabled or not operations.catch_enabled or operations.has_olm:
		push_error("Operational controller did not receive the catch-only facility configuration.")
		quit(1)
		return
	if operations.begin_countdown() or operations.command("PREPARE"):
		push_error("Catch-only tower must reject launch countdown and servicing commands.")
		quit(1)
		return
	var leg_collision_count := 0
	for child in operations.get_children():
		if child is StaticBody3D and str(child.name).begins_with("TowerLegCollisionBody_"):
			leg_collision_count += 1
			if child.get_child_count() == 0 or not child.get_child(0) is CollisionShape3D:
				push_error("Every active tower leg must have a collision shape.")
				quit(1)
				return
	if leg_collision_count != 4:
		push_error("Active Mechazilla must expose four physical tower-leg collision bodies.")
		quit(1)
		return
	if not is_equal_approx(operations.tower_height_m,112.0) or not is_equal_approx(operations.carriage_max_m,100.0):
		push_error("Facility-specific tower and carriage heights were not applied.")
		quit(1)
		return
	var launch_facility := Registry.get_facility("OLM_COMPLEX_NORTH")
	var launch_vehicle := VehicleScript.new() as FlightVehicle
	parent.add_child(launch_vehicle)
	var full_fuel_telemetry := launch_vehicle.telemetry()
	if str(full_fuel_telemetry.get("fuel_reserve_status","")) != "ON TARGET" or float(full_fuel_telemetry.get("fuel_reserve_margin_kg",0.0)) <= 0.0:
		push_error("Full tanks must report a positive reserve margin.")
		quit(1)
		return
	launch_vehicle.current_thrust_n = 1000000.0
	if float(launch_vehicle.telemetry().get("fuel_time_to_empty_s",-1.0)) <= 0.0:
		push_error("Active thrust must report a positive estimated time to empty.")
		quit(1)
		return
	launch_vehicle.current_thrust_n = 0.0
	launch_vehicle.propellant_remaining_kg = launch_vehicle.initial_propellant_kg*0.14
	if str(launch_vehicle.telemetry().get("fuel_reserve_status","")) != "LOW":
		push_error("Propellant below the reserve floor must be flagged as LOW.")
		quit(1)
		return
	var launch_operations := MechazillaScript.new() as MechazillaOperations
	launch_operations.configure(parent,launch_vehicle,"OLM_COMPLEX_NORTH",launch_facility.position,0.0,false,launch_facility)
	launch_vehicle.propellant_remaining_kg = launch_vehicle.initial_propellant_kg*0.94
	if launch_operations.begin_countdown() or not launch_operations.fault_reason.contains("95%"):
		push_error("Countdown must reject a vehicle below the 95 percent propellant interlock.")
		quit(1)
		return
	launch_vehicle.propellant_remaining_kg = launch_vehicle.initial_propellant_kg*0.95
	launch_vehicle.mass = launch_vehicle.dry_mass_kg+launch_vehicle.propellant_remaining_kg
	if not launch_operations.begin_countdown():
		push_error("Countdown should accept a secured vehicle at the 95 percent propellant threshold.")
		quit(1)
		return
	launch_operations.command("ABORT")
	launch_vehicle.free()
	parent.free()
	print("PASS: 9 facility profiles, four added OLM sites, legacy no-OLM test stand, two catch-only towers, Kennedy, Princess House exclusion, tower-leg colliders, live fuel telemetry and 95 percent countdown interlock.")
	quit(0)
