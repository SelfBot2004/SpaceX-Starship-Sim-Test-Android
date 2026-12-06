extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const SAMPLE_EVERY_FRAMES := 12
const MAX_FRAMES := 36000
const FlightPlanCatalog = preload("res://scripts/flight_plan_catalog.gd")

var failures: Array[String] = []
var samples: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("_run_agent")


func _run_agent() -> void:
	var agent_id := OS.get_environment("FLIGHT_AGENT_ID")
	var scenario_id := OS.get_environment("FLIGHT_SCENARIO")
	var preset_id := OS.get_environment("FLIGHT_PRESET")
	if agent_id.is_empty():
		agent_id = "local-agent"
	if scenario_id.is_empty():
		scenario_id = "nominal-ascent"
	if preset_id.is_empty():
		preset_id = "STARSHIP_SUBORBITAL_CATCH"

	var wind_speed := float(OS.get_environment("FLIGHT_WIND_SPEED"))
	var wind_direction := float(OS.get_environment("FLIGHT_WIND_DIRECTION"))
	var app := MAIN_SCENE.instantiate()
	if app == null:
		_fail("Could not instantiate the actual main application scene.")
		_finish(agent_id, scenario_id, 0, 0.0, "SCENE_LOAD_FAILED")
		return

	root.add_child(app)
	await process_frame
	await physics_frame

	var vehicle := app.get("vehicle") as FlightVehicle
	if vehicle == null:
		_fail("Main application scene did not create its FlightVehicle.")
		_finish(agent_id, scenario_id, 0, 0.0, "VEHICLE_MISSING")
		return

	vehicle.set_atmosphere_settings({
		"wind_speed_m_s": wind_speed,
		"wind_direction_degrees": wind_direction
	})
	var flight_plan := FlightPlanCatalog.build_plan(preset_id)
	if flight_plan.is_empty():
		_fail("Requested flight preset is missing or unavailable: %s" % preset_id)
		_finish(agent_id,scenario_id,0,0.0,"PLAN_UNAVAILABLE")
		return
	app.call("_on_flight_plan_requested",flight_plan)
	if vehicle.autopilot_phase == "IDLE":
		_fail("Flight planner did not engage the autopilot for %s." % preset_id)

	var initial_fuel := vehicle.propellant_remaining_kg
	var maximum_altitude := vehicle.get_altitude_m()
	var phase_changes := 0
	var previous_phase := vehicle.autopilot_phase
	var terminal_phase := previous_phase
	var non_finite_samples := 0

	for frame in range(MAX_FRAMES):
		await physics_frame
		var data: Dictionary = vehicle.telemetry()
		var phase := str(data.get("autopilot_phase", "UNKNOWN"))
		if phase != previous_phase:
			phase_changes += 1
			previous_phase = phase
		terminal_phase = phase
		var altitude := float(data.get("altitude_m", 0.0))
		maximum_altitude = maxf(maximum_altitude, altitude)

		if frame % SAMPLE_EVERY_FRAMES == 0:
			var sample := {
				"sim_time_s": float(frame + 1) / 60.0,
				"phase": phase,
				"flight_plan_id": str(data.get("flight_plan_id","")),
				"recovery_mode": str(data.get("recovery_mode","")),
				"last_flight_event": str(data.get("last_flight_event","")),
				"flight_event_sequence": int(data.get("flight_event_sequence",0)),
				"stage_separation_required": bool(data.get("stage_separation_required",false)),
				"stage_separation_complete": bool(data.get("stage_separation_complete",false)),
				"altitude_m": altitude,
				"speed_m_s": float(data.get("speed_m_s", 0.0)),
				"vertical_speed_m_s": float(data.get("vertical_speed_m_s", 0.0)),
				"fuel_kg": float(data.get("fuel_kg", 0.0)),
				"fuel_fraction": float(data.get("fuel_fraction", 0.0)),
				"throttle": float(data.get("throttle", 0.0)),
				"thrust_n": float(data.get("thrust_n", 0.0)),
				"engines": int(data.get("engines", 0)),
				"engine_out_triggered": bool(data.get("engine_out_triggered", false)),
				"dynamic_pressure_kpa": float(data.get("dynamic_pressure_kpa", 0.0)),
				"max_q_kpa": float(data.get("max_q_kpa", 0.0)),
				"mach": float(data.get("mach", 0.0)),
				"target_error_m": float(data.get("target_error_m", 0.0))
			}
			for key in ["altitude_m", "speed_m_s", "vertical_speed_m_s", "fuel_kg", "throttle", "thrust_n", "dynamic_pressure_kpa", "mach"]:
				if not is_finite(float(sample[key])):
					non_finite_samples += 1
			samples.append(sample)

		if phase in ["NO FUEL", "ORBITAL_INSERTION_FAILED", "SPLASHDOWN_HARD"]:
			_fail("Vehicle entered terminal failure phase: %s" % phase)
			break

	terminal_phase = vehicle.autopilot_phase
	if vehicle.propellant_remaining_kg >= initial_fuel:
		_fail("Flight did not consume propellant; ignition/thrust path may not have run.")
	if maximum_altitude < 100.0:
		_fail("Vehicle failed to climb 100 m; maximum altitude was %.2f m." % maximum_altitude)
	if vehicle.linear_velocity.y < 5.0:
		_fail("Vehicle did not establish a sustained vertical climb; final vertical speed was %.2f m/s." % vehicle.linear_velocity.y)
	if non_finite_samples > 0:
		_fail("Telemetry contained %d non-finite values." % non_finite_samples)

	_finish(agent_id, scenario_id, phase_changes, maximum_altitude, terminal_phase, wind_speed, wind_direction, initial_fuel, vehicle.propellant_remaining_kg, non_finite_samples)


func _fail(message: String) -> void:
	failures.append(message)
	push_error(message)


func _finish(agent_id: String, scenario_id: String, phase_changes: int, maximum_altitude: float, terminal_phase: String, wind_speed: float = 0.0, wind_direction: float = 0.0, initial_fuel: float = 0.0, remaining_fuel: float = 0.0, non_finite_samples: int = 0) -> void:
	var output_dir := ProjectSettings.globalize_path("res://test-results")
	DirAccess.make_dir_recursive_absolute(output_dir)
	var report := {
		"schema_version": 1,
		"agent_id": agent_id,
		"scenario_id": scenario_id,
		"flight_plan_id": preset_id,
		"recovery_mode": str(vehicle.recovery_mode) if is_instance_valid(vehicle) else "",
		"build_sha": OS.get_environment("GITHUB_SHA"),
		"started_at_utc": Time.get_datetime_string_from_system(true, true),
		"godot_version": Engine.get_version_info().get("string", "unknown"),
		"status": "passed" if failures.is_empty() else "failed",
		"passed": failures.is_empty(),
		"simulated_duration_s": float(MAX_FRAMES) / 60.0,
		"sample_count": samples.size(),
		"phase_changes": phase_changes,
		"terminal_phase": terminal_phase,
		"maximum_altitude_m": maximum_altitude,
		"wind_speed_m_s": wind_speed,
		"wind_direction_degrees": wind_direction,
		"initial_fuel_kg": initial_fuel,
		"remaining_fuel_kg": remaining_fuel,
		"non_finite_samples": non_finite_samples,
		"failures": failures,
		"samples": samples
	}
	var safe_agent := agent_id.replace("/", "_").replace(" ", "_")
	var path := output_dir.path_join("flight-agent-%s.json" % safe_agent)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write flight-agent report: %s" % path)
		quit(2)
		return
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print("FLIGHT_AGENT_RESULT %s" % JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)
