extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const FlightPlanCatalog = preload("res://scripts/flight_plan_catalog.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var presets := FlightPlanCatalog.get_presets()
	_expect(presets.size() >= 6,"Planner should expose five playable profiles and the locked two-stage profile.")
	var seen_ids: Dictionary = {}
	for preset in presets:
		var preset_id := str(preset.get("id",""))
		_expect(not preset_id.is_empty(),"Every flight preset must have a stable ID.")
		_expect(not seen_ids.has(preset_id),"Flight preset IDs must be unique: %s" % preset_id)
		seen_ids[preset_id] = true
		_expect(not str(preset.get("description","")).is_empty(),"Every flight preset must explain its sequence: %s" % preset_id)

	var catch_plan := FlightPlanCatalog.build_plan("STARSHIP_SUBORBITAL_CATCH")
	_expect(not catch_plan.is_empty(),"Suborbital tower-catch profile should be selectable.")
	_expect(str(catch_plan.get("recovery_mode","")) == "TOWER_CATCH","Tower-catch profile must select tower recovery.")
	var water_plan := FlightPlanCatalog.build_plan("STARSHIP_SUBORBITAL_SPLASHDOWN")
	_expect(str(water_plan.get("recovery_mode","")) == "WATER_SPLASHDOWN","Water profile must select water recovery.")
	var orbital_return := FlightPlanCatalog.build_plan("STARSHIP_ORBITAL_SPLASHDOWN")
	_expect(str(orbital_return.get("type","")) == "ORBITAL","Orbital return profile must use orbital guidance.")
	_expect(float(orbital_return.get("coast_duration_s",0.0)) > 0.0,"Orbital return must specify a coast duration.")
	var locked_plan := FlightPlanCatalog.build_plan("INTEGRATED_SUPER_HEAVY_STARSHIP")
	_expect(locked_plan.is_empty(),"Two-stage profile must remain locked until a physical booster stack exists.")
	_expect(not bool(FlightPlanCatalog.validate_plan({"preset_id":"INTEGRATED_SUPER_HEAVY_STARSHIP"}).get("valid",true)),"Planner validation must reject unsupported two-stage plans.")
	_expect(not bool(FlightPlanCatalog.validate_plan({"type":"ORBITAL","stage_count":2}).get("valid",true)),"Custom scripted plans must not bypass the missing Super Heavy stack gate.")

	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame
	await physics_frame
	vehicle.start_planned_flight(water_plan)
	_expect(vehicle.flight_plan_id == "STARSHIP_SUBORBITAL_SPLASHDOWN","Vehicle should retain the selected preset ID.")
	_expect(vehicle.recovery_mode == "WATER_SPLASHDOWN","Vehicle should receive the recovery method.")
	_expect(vehicle.control_mode == "AUTOPILOT","Applying a valid plan should engage the autopilot.")
	_expect(vehicle.autopilot_phase == "PRELAUNCH_CHECKS","Planned flights should begin with automatic preflight checks.")
	_expect(vehicle.get_running_engine_count() == 3,"Three sea-level engines should be armed during suborbital preflight, with zero commanded thrust.")
	vehicle._update_automated_flight(2.1,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "COUNTDOWN","Successful preflight should enter the ten-second countdown.")
	vehicle._update_automated_flight(10.1,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "IGNITION","Countdown completion should start engine ignition.")
	_expect(vehicle.get_running_engine_count() == 3,"Suborbital ignition should start the three sea-level engines only.")
	vehicle._update_automated_flight(3.1,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "ASCENT","Ignition sequence should hand over to ascent guidance.")
	vehicle.reset_flight_test()
	vehicle.recovery_mode = "WATER_SPLASHDOWN"
	vehicle.control_mode = "AUTOPILOT"
	vehicle.autopilot_phase = "BELLYFLOP"
	vehicle.global_position.y = 25.0 + 1190.0
	vehicle.linear_velocity = Vector3(0.0,-12.0,0.0)
	vehicle._update_automated_flight(1.0/60.0,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "WATER_APPROACH","Suborbital water profile should skip the powered flip and enter water approach.")

	vehicle.global_basis = Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP)
	vehicle.global_position.y = 25.2
	vehicle.linear_velocity = Vector3(0.0,-10.0,0.0)
	vehicle._update_autopilot_touchdown()
	_expect(vehicle.autopilot_phase == "SPLASHDOWN","Low-energy broadside water contact should be recorded as a successful splashdown.")
	_expect(vehicle.last_flight_event == "WATER_SPLASHDOWN","Successful water contact should emit a mission event.")
	vehicle.queue_free()

	var orbital_vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(orbital_vehicle)
	await process_frame
	orbital_vehicle.flight_plan_type = "ORBITAL"
	orbital_vehicle.recovery_mode = "WATER_SPLASHDOWN"
	orbital_vehicle.coast_duration_s = 10.0
	orbital_vehicle.orbital_coast_elapsed_s = 9.0
	orbital_vehicle.orbital_period_s = 5400.0
	orbital_vehicle.autopilot_phase = "ORBITAL_COAST"
	orbital_vehicle._update_orbital_flight(2.0,9.5,2250000.0)
	_expect(orbital_vehicle.autopilot_phase == "REENTRY","Orbital return profile should automatically begin re-entry after its configured coast.")
	orbital_vehicle.queue_free()

	if failures.is_empty():
		print("PASS: flight preset catalogue, plan validation, recovery selection, water approach, splashdown contact and automatic orbital return.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool,message: String) -> void:
	if not condition:
		failures.append(message)
