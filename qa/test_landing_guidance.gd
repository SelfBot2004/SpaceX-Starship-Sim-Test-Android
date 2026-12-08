extends SceneTree

const Guidance = preload("res://simulation/landing_guidance.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	var slow := guidance.compute(1000.0, -5.0, 100000.0, 2000000.0, 1.0 / 60.0)
	guidance.reset()
	var fast := guidance.compute(1000.0, -40.0, 100000.0, 2000000.0, 1.0 / 60.0)
	_check(float(fast.throttle) > float(slow.throttle), "Higher downward speed requests more braking thrust")
	_check(float(fast.throttle) >= 0.0 and float(fast.throttle) <= 1.0, "Throttle command remains bounded")
	var near_ground := guidance.compute(0.1, -0.5, 100000.0, 2000000.0, 1.0 / 60.0)
	_check(float(near_ground.throttle) == 0.0, "Touchdown state cuts throttle")
	var low_thrust := guidance.compute(100.0, -40.0, 100000.0, 100000.0, 1.0 / 60.0)
	var lateral := guidance.compute(1000.0, -30.0, 100000.0, 2000000.0, 1.0 / 60.0, 120.0)
	_check(float(lateral.pitch_rad) < 0.0, "Powered descent commands retrograde pitch against horizontal drift")
	_check(float(lateral.lateral_acceleration_m_s2) < 0.0, "Lateral acceleration opposes downrange velocity")
	_check(float(low_thrust.throttle) <= 1.0, "Underpowered vehicle command saturates safely")
	var tower_approach := guidance.compute(50.0, -1.5, 100000.0, 2000000.0, 1.0 / 60.0, 0.0, 50.0)
	_check(is_equal_approx(float(tower_approach.desired_vertical_speed_m_s), -1.5), "Ship landing guidance targets a low sink rate at tower catch height")
	_check(float(tower_approach.throttle) > 0.0, "Ship guidance continues powered descent control through the catch window")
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
