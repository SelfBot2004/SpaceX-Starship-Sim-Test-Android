extends SceneTree

const Guidance = preload("res://simulation/orbital_guidance.gd")
const Orbit = preload("res://simulation/orbit_model.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	guidance.configure_from_step({"target_altitude_m": 250000.0, "velocity_gain": 0.05, "altitude_gain": 0.00002, "velocity_tolerance_m_s": 30.0})
	_check(is_equal_approx(guidance.target_altitude_m, 250000.0), "Orbital target altitude is loaded from flight-plan data")
	_check(is_equal_approx(guidance.velocity_gain, 0.05), "Orbital velocity gain is loaded from flight-plan data")
	_check(is_equal_approx(guidance.altitude_gain, 0.00002), "Orbital altitude gain is loaded from flight-plan data")
	var initial := guidance.compute(100000.0, 1000.0, 100.0, 100000.0, 2000000.0)
	_check(float(initial.target_circular_speed_m_s) > 7700.0, "Orbital guidance calculates LEO circular speed")
	_check(float(initial.pitch_rad) > 0.0, "Horizontal velocity deficit commands downrange pitch")
	_check(float(initial.throttle) >= 0.0 and float(initial.throttle) <= 1.0, "Orbital throttle is bounded")
	var target_speed := Orbit.circular_velocity_m_s(Orbit.EARTH_RADIUS_M + 200000.0)
	var settled := guidance.compute(200000.0, target_speed, 0.0, 100000.0, 2000000.0)
	_check(bool(settled.complete), "Guidance recognises near-circular target conditions")
	if failures.is_empty():
		print("ORBITAL_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ORBITAL_GUIDANCE_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
