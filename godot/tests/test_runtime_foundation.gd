extends SceneTree
const ClockScript = preload("res://scripts/simulation_clock.gd")
const RegistryScript = preload("res://scripts/world_entity_registry.gd")
const TelemetryScript = preload("res://scripts/telemetry_recorder.gd")
const EnvironmentScript = preload("res://scripts/environment_model.gd")
const OrbitScript = preload("res://scripts/orbital_mechanics.gd")
const ConditionScript = preload("res://scripts/component_condition_store.gd")
const MissionValidatorScript = preload("res://scripts/mission_plan_validator.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var clock = ClockScript.new()
	clock.configure(0.1, 4)
	var steps: Array[float] = clock.advance_frame(0.25)
	_expect(steps.size() == 2, "Fixed-step clock should emit two 0.1s steps for a 0.25s frame.")
	_expect(is_equal_approx(clock.simulation_time_s, 0.2), "Clock time should advance by fixed steps only.")
	clock.paused = true
	_expect(clock.advance_frame(0.2).is_empty(), "Paused clock must not advance.")

	var registry = RegistryScript.new()
	_expect(registry.bind_world("world-a"), "Registry should bind a World.")
	_expect(registry.register_entity({"entity_id":"ship-1","entity_type":"ship","mass_kg":120000.0}), "Registry should accept a unique entity.")
	_expect(not registry.register_entity({"entity_id":"ship-1","entity_type":"ship"}), "Registry should reject duplicate IDs.")
	_expect(registry.get_entity("ship-1").get("world_id") == "world-a", "Registry should stamp World ownership.")
	_expect(registry.bind_world("world-b"), "Registry should switch World.")
	_expect(registry.get_entity("ship-1").is_empty(), "Switching World must clear prior entities.")

	var recorder = TelemetryScript.new()
	recorder.configure(2)
	recorder.record(0.0, "propulsion", {"throttle":0.5})
	recorder.record(0.1, "guidance", {"pitch_deg":30.0})
	recorder.record_event(0.2, "MECO")
	_expect(recorder.snapshot().size() == 2, "Telemetry must enforce bounded capacity.")
	_expect(recorder.snapshot()[0].get("channel") == "guidance", "Telemetry must retain newest samples.")

	var sea = EnvironmentScript.state_at_altitude(0.0)
	var high = EnvironmentScript.state_at_altitude(10000.0)
	_expect(is_equal_approx(float(sea.get("density_kg_m3")), 1.225), "Sea-level density baseline should be 1.225 kg/m^3.")
	_expect(float(high.get("density_kg_m3")) < float(sea.get("density_kg_m3")), "Density should decrease with altitude.")
	_expect(float(EnvironmentScript.dynamic_pressure_pa(Vector3(100.0,0.0,0.0),0.0)) > 0.0, "Dynamic pressure should be positive for non-zero airspeed.")

	var radius := OrbitScript.EARTH_MEAN_RADIUS_M + 400000.0
	var speed := OrbitScript.circular_speed_m_s(radius)
	_expect(speed > 7000.0 and speed < 9000.0, "400 km circular speed should be plausible.")
	var propagated = OrbitScript.propagate_two_body(Vector3(radius,0.0,0.0), Vector3(0.0,speed,0.0), 1.0)
	_expect(bool(propagated.get("valid", false)), "Two-body propagation should accept positive time.")
	var propagated_position: Vector3 = propagated.get("position_m", Vector3.ZERO)
	_expect(propagated_position.is_finite(), "Propagated position must remain finite.")

	var condition = ConditionScript.new()
	_expect(condition.register_component("tile-row-a"), "Component should register.")
	_expect(condition.apply_damage("tile-row-a", 0.25), "Explicit damage should apply.")
	_expect(is_equal_approx(condition.health("tile-row-a"), 0.75), "Health should reflect damage.")
	_expect(condition.repair("tile-row-a", 0.1), "Repair should apply.")
	_expect(is_equal_approx(condition.health("tile-row-a"), 0.85), "Health should reflect repair.")

	var errors: Array[String] = MissionValidatorScript.validate(
		{"route_type":"suborbital","recovery_type":"tower_catch"},
		{"id":"ship-v3","family":"ship","supported_recovery_types":["tower_catch"]},
		{"id":"starbase-catch","supported_vehicle_families":["ship"]},
		[{"id":"demo-payload","mass_kg":250.0}]
	)
	_expect(errors.is_empty(), "Compatible mission plan should pass.")
	_expect(not MissionValidatorScript.validate({}, {}, {}, []).is_empty(), "Incomplete plan should return errors.")

	if failures.is_empty():
		print("PASS: runtime foundation clock, World registry, telemetry, environment, orbit, condition and mission validation.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
