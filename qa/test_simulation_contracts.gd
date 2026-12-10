extends SceneTree

const Contracts = preload("res://simulation/simulation_contracts.gd")
const FlightBody = preload("res://simulation/flight_state.gd")
const VehicleStack = preload("res://simulation/vehicle_stack.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var runtime_body = FlightBody.new()
	_check(Contracts.validate_simulation_state(runtime_body.to_dict()).valid, "Runtime flight-body snapshot conforms to the versioned state contract")
	var state := {
		"schema_version": Contracts.SCHEMA_VERSION,
		"simulation_time_s": 12.5,
		"position_m": [1200.0, 4500.0],
		"velocity_m_s": [85.0, 210.0],
		"attitude_rad": 0.2
	}
	_check(Contracts.validate_simulation_state(state).valid, "Valid SI simulation state accepted")
	var bad_state := state.duplicate(true)
	bad_state["position_m"] = [0.0, "nan"]
	_check(not Contracts.validate_simulation_state(bad_state).valid, "Malformed state vector rejected")
	bad_state = state.duplicate(true)
	bad_state["simulation_time_s"] = -1.0
	_check(not Contracts.validate_simulation_state(bad_state).valid, "Negative simulation time rejected")
	bad_state = state.duplicate(true)
	bad_state["schema_version"] = 99
	_check(not Contracts.validate_simulation_state(bad_state).valid, "Unknown state schema rejected")

	var booster := {
		"stage_id": "super_heavy", "dry_mass_kg": 200000.0,
		"propellant_mass_kg": 3000000.0, "thrust_n": 70000000.0,
		"specific_impulse_s": 330.0, "engine_count": 33
	}
	var ship := {
		"stage_id": "starship", "dry_mass_kg": 120000.0,
		"propellant_mass_kg": 1200000.0, "thrust_n": 15000000.0,
		"specific_impulse_s": 360.0, "engine_count": 6
	}
	var vehicle := {
		"schema_version": Contracts.SCHEMA_VERSION,
		"vehicle_id": "starship_v1", "display_name": "Starship / Super Heavy",
		"stages": [booster, ship]
	}
	_check(Contracts.validate_vehicle_definition(vehicle).valid, "Valid two-stage vehicle definition accepted")
	var starship_cluster := ship.duplicate(true)
	starship_cluster["sea_level_engine_count"] = 3
	starship_cluster["vacuum_engine_count"] = 3
	_check(Contracts.validate_stage_definition(starship_cluster).valid, "Six-engine Starship cluster accepts three sea-level and three vacuum engines")
	starship_cluster["vacuum_engine_count"] = 4
	_check(not Contracts.validate_stage_definition(starship_cluster).valid, "Engine cluster split cannot exceed the total configured engine count")
	var valid_stack := VehicleStack.new()
	_check(valid_stack.from_dict({"schema_version": 1, "active_stage_index": 0, "stages": [booster, ship]}), "Vehicle stack restores validated stage definitions")
	var invalid_stack_data := {"schema_version": 1, "active_stage_index": 0, "stages": [booster, booster.duplicate(true)]}
	_check(not valid_stack.from_dict(invalid_stack_data), "Vehicle stack rejects duplicate stage identifiers")
	var duplicate_vehicle := vehicle.duplicate(true)
	duplicate_vehicle["stages"] = [booster, booster.duplicate(true)]
	_check(not Contracts.validate_vehicle_definition(duplicate_vehicle).valid, "Duplicate stage identifiers rejected")
	var invalid_stage := ship.duplicate(true)
	invalid_stage["thrust_n"] = -1.0
	_check(not Contracts.validate_stage_definition(invalid_stage).valid, "Negative stage thrust rejected")
	invalid_stage = ship.duplicate(true)
	invalid_stage["specific_impulse_s"] = 0.0
	_check(not Contracts.validate_stage_definition(invalid_stage).valid, "Powered stage with zero specific impulse rejected")

	var scenario := {
		"schema_version": Contracts.SCHEMA_VERSION,
		"scenario_id": "nominal_ascent", "vehicle_id": "starship_v1",
		"seed": 424242, "initial_altitude_m": 0.0
	}
	_check(Contracts.validate_scenario_definition(scenario).valid, "Valid seeded scenario accepted")
	scenario["initial_altitude_m"] = -50.0
	_check(not Contracts.validate_scenario_definition(scenario).valid, "Negative scenario altitude rejected")
	var event := {"event_code": "LIFTOFF", "simulation_time_s": 0.0, "severity": "INFO"}
	_check(Contracts.validate_flight_event(event).valid, "Valid mission event accepted")
	event["severity"] = "UNKNOWN"
	_check(not Contracts.validate_flight_event(event).valid, "Unknown event severity rejected")

	if failures.is_empty():
		print("SIMULATION_CONTRACT_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("SIMULATION_CONTRACT_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
