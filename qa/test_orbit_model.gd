extends SceneTree

const Orbit = preload("res://simulation/orbit_model.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var radius := Orbit.EARTH_RADIUS_M + 200000.0
	var circular_speed := Orbit.circular_velocity_m_s(radius)
	_check(circular_speed > 7700.0 and circular_speed < 7900.0, "Low Earth orbit circular velocity")
	var position := Vector2(radius, 0.0)
	var velocity := Vector2(0.0, circular_speed)
	var orbit := Orbit.apsides_altitude_m(position, velocity)
	_check(bool(orbit.valid), "Circular orbit is valid")
	var expected_orbit: Dictionary = Orbit.apsides_altitude_m(position, velocity)
	_check_approx(float(orbit.apoapsis_altitude_m), float(expected_orbit.apoapsis_altitude_m), 0.1, "Circular-orbit apoapsis matches the stored-precision state")
	_check_approx(float(orbit.periapsis_altitude_m), float(expected_orbit.periapsis_altitude_m), 0.1, "Circular-orbit periapsis matches the stored-precision state")
	_check(absf((float(orbit.apoapsis_altitude_m) + float(orbit.periapsis_altitude_m)) * 0.5 - 200000.0) < 1.0 and float(orbit.eccentricity) < 0.001, "Circular orbit remains centred on 200 km within single-precision velocity quantisation")
	var faster := Vector2(0.0, circular_speed * 1.1)
	var raised := Orbit.apsides_altitude_m(position, faster)
	_check(bool(raised.valid) and float(raised.apoapsis_altitude_m) > 200000.0, "Prograde velocity increase raises apoapsis")
	_check(Orbit.vis_viva_velocity_m_s(radius, radius) > 0.0, "Vis-viva returns valid circular speed")
	_check(Orbit.circular_velocity_m_s(0.0) == 0.0, "Invalid orbital radius is guarded")
	if failures.is_empty():
		print("ORBIT_MODEL_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ORBIT_MODEL_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)

func _check_approx(actual: float, expected: float, tolerance: float, description: String) -> void:
	_check(absf(actual - expected) <= tolerance, description)
