extends SceneTree

const FlightModel = preload("res://scripts/flight_model.gd")
var failures: Array[String] = []


func _initialize() -> void:
	_test_air_density()
	_test_drag()
	_test_thrust()
	_test_vertical_acceleration()
	_test_vertical_hold()
	_test_mass_flow()
	if failures.is_empty():
		print("PASS: all flight-model tests passed.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _test_air_density() -> void:
	_expect(is_equal_approx(FlightModel.air_density(0.0), 1.225), "Sea-level density baseline must be 1.225 kg/m^3.")
	_expect(FlightModel.air_density(8500.0) < FlightModel.air_density(0.0), "Density must decrease with altitude.")
	_expect(is_equal_approx(FlightModel.air_density(-100.0), 1.225), "Negative altitude should clamp to sea-level density.")


func _test_drag() -> void:
	var drag_at_100 := FlightModel.drag_magnitude(100.0, 0.0, 0.5, 10.0)
	var drag_at_200 := FlightModel.drag_magnitude(200.0, 0.0, 0.5, 10.0)
	_expect(is_equal_approx(drag_at_200, drag_at_100 * 4.0), "Quadratic drag must scale with speed squared.")
	_expect(is_equal_approx(FlightModel.drag_magnitude(0.0, 0.0, 0.5, 10.0), 0.0), "Zero speed must produce zero drag.")


func _test_thrust() -> void:
	_expect(is_equal_approx(FlightModel.total_thrust(6, 2250000.0, 1.0), 13500000.0), "Six engines at full throttle must sum correctly.")
	_expect(is_equal_approx(FlightModel.total_thrust(5, 2250000.0, 1.0), 11250000.0), "Engine-out thrust must remove one engine's contribution.")
	_expect(is_equal_approx(FlightModel.total_thrust(6, 2250000.0, 0.5), 6750000.0), "Throttle scaling must be linear in this prototype model.")
	_expect(is_equal_approx(FlightModel.total_thrust(6, 2250000.0, 2.0), 13500000.0), "Throttle commands must clamp to 100 percent.")


func _test_vertical_acceleration() -> void:
	_expect(FlightModel.vertical_acceleration(12000000.0, 1000000.0) > 0.0, "Thrust-to-weight above one must accelerate upward.")
	_expect(FlightModel.vertical_acceleration(9000000.0, 1000000.0) < 0.0, "Thrust-to-weight below one must not lift off.")


func _test_vertical_hold() -> void:
	var stable := FlightModel.vertical_hold_torque(Vector3.UP, Vector3.ZERO, 10.0, 5.0)
	_expect(stable.length() < 0.0001, "Vertical hold must command no torque when upright and stationary.")
	var correcting := FlightModel.vertical_hold_torque(Vector3.RIGHT, Vector3.ZERO, 10.0, 5.0)
	_expect(correcting.length() > 0.0, "Vertical hold must command a correction when tilted.")


func _test_mass_flow() -> void:
	var flow := FlightModel.mass_flow_rate(3300000.0, 330.0)
	_expect(is_equal_approx(flow, 3300000.0 / (330.0 * 9.80665)), "Mass flow must follow thrust divided by Isp and standard gravity.")
	_expect(is_equal_approx(FlightModel.mass_flow_rate(0.0, 330.0), 0.0), "Zero thrust must consume no propellant.")
	_expect(is_equal_approx(FlightModel.mass_flow_rate(3300000.0, 0.0), 3300000.0 / (0.001 * 9.80665)), "Invalid Isp must be bounded away from division by zero.")
