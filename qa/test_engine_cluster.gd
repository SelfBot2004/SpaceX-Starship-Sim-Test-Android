extends SceneTree

const Stage = preload("res://simulation/vehicle_stage.gd")
const FlightBody = preload("res://simulation/flight_state.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var stage = Stage.new()
	stage.engine_count = 33
	stage.thrust_n = 70000000.0
	_check(stage.active_engine_count() == 33, "All configured engines are initially available")
	_check(is_equal_approx(stage.available_thrust_n(), 70000000.0), "Nominal cluster thrust matches configured rating")
	_check(stage.fail_engine(0), "Individual engine failure is accepted")
	_check(not stage.fail_engine(0), "Duplicate engine failure is rejected")
	_check(not stage.fail_engine(33), "Out-of-range engine failure is rejected")
	_check(stage.active_engine_count() == 32, "Failed engine is removed from active count")
	_check(is_equal_approx(stage.available_thrust_n(), 70000000.0 * 32.0 / 33.0), "Cluster thrust scales with surviving engine count")
	_check(stage.restore_engine(0), "Engine restoration is accepted for scenario reset")
	_check(not stage.restore_engine(0), "Restoring a healthy engine is rejected")
	stage.maximum_gimbal_angle_rad = deg_to_rad(5.0)
	stage.gimbal_command_rad = deg_to_rad(20.0)
	_check(is_equal_approx(stage.gimbal_angle_rad(), deg_to_rad(5.0)), "Gimbal command clamps to configured limit")
	stage.gimbal_command_rad = deg_to_rad(-20.0)
	_check(is_equal_approx(stage.gimbal_angle_rad(), -deg_to_rad(5.0)), "Negative gimbal command clamps symmetrically")
	stage.fail_engine(2)
	var restored = Stage.from_dict(stage.to_dict())
	_check(restored.failed_engine_indices.has(2), "Engine-out state survives stage serialization")
	_check(is_equal_approx(restored.maximum_gimbal_angle_rad, stage.maximum_gimbal_angle_rad), "Gimbal limit survives stage serialization")
	var body = FlightBody.new()
	body.position_m = Vector2(0.0, 20000.0)
	body.dry_mass_kg = 100000.0
	body.propellant_kg = 100000.0
	body.thrust_vacuum_n = 2000000.0
	body.attitude_rad = 0.0
	body.step(0.1, 1.0, 0.0, Vector2.ZERO, -1.0, deg_to_rad(5.0))
	_check(body.velocity_m_s.x > 0.0, "Gimballed thrust produces lateral acceleration")
	_check(body.velocity_m_s.y > -1.0, "Gimballed thrust retains a predominantly upward component")
	_check(body.angular_velocity_rad_s > 0.0, "Gimbal torque produces a physical body rotation response")
	_check(absf(body.angular_acceleration_rad_s2) <= body.maximum_angular_acceleration_rad_s2, "Angular acceleration remains within configured control limits")
	if failures.is_empty():
		print("ENGINE_CLUSTER_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ENGINE_CLUSTER_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
