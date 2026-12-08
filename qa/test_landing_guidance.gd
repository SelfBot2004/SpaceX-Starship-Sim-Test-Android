extends SceneTree

const Guidance = preload("res://simulation/landing_guidance.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	guidance.configure_from_step({"target_vertical_speed_m_s": -2.0, "maximum_sink_speed_m_s": 35.0, "braking_acceleration_m_s2": 16.0})
	_check(is_equal_approx(guidance.target_vertical_speed_m_s, -2.0), "Landing target sink rate is loaded from flight-plan data")
	_check(is_equal_approx(guidance.maximum_sink_speed_m_s, 35.0), "Landing sink-speed limit is loaded from flight-plan data")
	_check(is_equal_approx(guidance.braking_acceleration_m_s2, 16.0), "Landing braking acceleration is loaded from flight-plan data")
	var slow := guidance.compute(1000.0, -5.0, 100000.0, 2000000.0, 1.0 / 60.0)
	guidance.reset()
	var fast := guidance.compute(1000.0, -40.0, 100000.0, 2000000.0, 1.0 / 60.0)
	_check(float(fast.throttle) > float(slow.throttle), "Higher downward speed requests more braking thrust")
	_check(float(fast.throttle) >= 0.0 and float(fast.throttle) <= 1.0, "Throttle command remains bounded")
	var near_ground := guidance.compute(0.1, -0.5, 100000.0, 2000000.0, 1.0 / 60.0)
	_check(float(near_ground.throttle) == 0.0, "Touchdown state cuts throttle when vertical and horizontal speeds are safe")
	var lateral_at_touchdown := guidance.compute(0.0, 0.0, 100000.0, 2000000.0, 1.0 / 60.0, 3.5)
	_check(float(lateral_at_touchdown.throttle) > 0.0, "Landing guidance maintains thrust to arrest unsafe horizontal touchdown speed")
	var safe_touchdown := guidance.compute(0.0, 0.0, 100000.0, 2000000.0, 1.0 / 60.0, 1.0)
	_check(float(safe_touchdown.throttle) == 0.0, "Landing guidance cuts thrust once both velocity components are safe")
	var low_thrust := guidance.compute(100.0, -40.0, 100000.0, 100000.0, 1.0 / 60.0)
	var lateral := guidance.compute(1000.0, -30.0, 100000.0, 2000000.0, 1.0 / 60.0, 120.0)
	_check(float(lateral.pitch_rad) < 0.0, "Powered descent commands retrograde pitch against horizontal drift")
	_check(float(lateral.lateral_acceleration_m_s2) < 0.0, "Lateral acceleration opposes downrange velocity")
	_check(float(low_thrust.throttle) <= 1.0, "Underpowered vehicle command saturates safely")
	if failures.is_empty():
		print("LANDING_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("LANDING_GUIDANCE_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
