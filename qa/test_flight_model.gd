extends SceneTree

const FlightModel = preload("res://simulation/flight_model.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check_approx(FlightModel.remaining_propellant(1000.0, 10.0, 5.0), 950.0, 0.0001, "Propellant decreases by mass flow over time")
	_check_approx(FlightModel.remaining_propellant(10.0, 10.0, 5.0), 0.0, 0.0001, "Propellant cannot become negative")
	_check_approx(FlightModel.acceleration_from_thrust(1000000.0, 100000.0), 10.0, 0.0001, "Thrust acceleration uses total mass")
	_check_approx(FlightModel.acceleration_from_thrust(1000.0, 0.0), 0.0, 0.0001, "Zero mass is guarded")
	_check_approx(FlightModel.drag_force_n(1.0, 100.0, 0.5, 10.0), 25000.0, 0.0001, "Drag follows dynamic-pressure equation")
	_check_approx(FlightModel.drag_force_n(-1.0, -100.0, -0.5, -10.0), 0.0, 0.0001, "Invalid drag inputs are clamped")
	_check_approx(FlightModel.gravitational_acceleration_m_s2(3.986004418e14, 6371000.0), 9.820250, 0.002, "Earth surface gravity is in expected range")
	_check_approx(FlightModel.gravitational_acceleration_m_s2(1.0, 0.0), 0.0, 0.0001, "Invalid radius is guarded")
	_check_approx(FlightModel.rocket_equation_delta_v_m_s(300.0, 100000.0, 50000.0), 2039.0, 2.0, "Rocket equation delta-v")
	_check_approx(FlightModel.rocket_equation_delta_v_m_s(0.0, 100.0, 50.0), 0.0, 0.0001, "Invalid specific impulse is guarded")
	if failures.is_empty():
		print("FLIGHT_MODEL_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("FLIGHT_MODEL_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check_approx(actual: float, expected: float, tolerance: float, label: String) -> void:
	if absf(actual - expected) <= tolerance:
		print("PASS: " + label)
	else:
		failures.append("%s: expected %.6f, got %.6f" % [label, expected, actual])
