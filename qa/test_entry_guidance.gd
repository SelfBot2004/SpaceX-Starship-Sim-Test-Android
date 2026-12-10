extends SceneTree

const Guidance = preload("res://simulation/entry_guidance.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	guidance.reset()
	guidance.configure_from_step({
		"entry_interface_altitude_m": 110000.0,
		"flip_start_altitude_m": 3000.0,
		"landing_burn_altitude_m": 1200.0,
		"target_bellyflop_aoa_rad": deg_to_rad(50.0),
		"deorbit_speed_fraction": 0.9
	})
	_check(is_equal_approx(guidance.entry_interface_altitude_m, 110000.0), "Entry interface altitude is configured from flight-plan data")
	_check(is_equal_approx(guidance.flip_start_altitude_m, 3000.0), "Flip initiation altitude is configured from flight-plan data")
	_check(is_equal_approx(guidance.landing_burn_altitude_m, 1200.0), "Landing-burn transition altitude is configured from flight-plan data")
	_check(is_equal_approx(guidance.deorbit_speed_fraction, 0.9), "Deorbit speed target fraction is configured from flight-plan data")
	var deorbit: Dictionary = guidance.compute(200000.0, Vector2(7800.0, 0.0), 0.0)
	_check(str(deorbit.phase) == "DEORBIT", "Orbital return begins with a deorbit phase")
	_check(bool(deorbit.deorbit_burn_required) and float(deorbit.throttle) == 1.0, "Deorbit phase commands a retrograde burn")
	_check(float(deorbit.target_attitude_rad) < 0.0, "Deorbit burn points against positive downrange velocity")
	var entry: Dictionary = guidance.compute(120000.0, Vector2(7000.0, -100.0), 0.0)
	_check(str(entry.phase) == "ENTRY", "Entry interface phase selected after deorbit target speed")
	var post_deorbit: Dictionary = guidance.compute(150000.0, Vector2(7800.0, 0.0), 0.0)
	_check(str(post_deorbit.phase) == "ENTRY" and not bool(post_deorbit.deorbit_burn_required), "Completed deorbit remains latched during orbital-speed oscillation instead of restarting retrograde burns")
	guidance.reset()
	var reset_deorbit: Dictionary = guidance.compute(200000.0, Vector2(7800.0, 0.0), 0.0)
	_check(str(reset_deorbit.phase) == "DEORBIT" and bool(reset_deorbit.deorbit_burn_required), "Reset re-arms the deorbit manoeuvre for a new flight")
	var belly: Dictionary = guidance.compute(30000.0, Vector2(1000.0, -100.0), 0.0)
	_check(str(belly.phase) == "BELLY_FLOP", "Belly-flop phase selected")
	_check(float(belly.target_attitude_rad) > 0.0, "Belly-flop commands a nonvertical attitude")
	var flip: Dictionary = guidance.compute(2000.0, Vector2(100.0, -50.0), 1.0)
	_check(str(flip.phase) == "FLIP", "Flip phase selected above landing-burn altitude")
	var burn: Dictionary = guidance.compute(1000.0, Vector2(100.0, -50.0), 1.0)
	_check(str(burn.phase) == "LANDING_BURN", "Landing-burn phase selected below burn altitude")
	_check(float(burn.target_attitude_rad) == 0.0, "Landing sequence commands upright attitude")
	_check(float(burn.attitude_rate_limit_rad_s) > 0.45, "Flip permits faster attitude slew")
	var touchdown: Dictionary = guidance.compute(0.0, Vector2(0.0, -1.0), 0.0)
	_check(bool(touchdown.touchdown), "Touchdown state detected")
	var unsafe_touchdown: Dictionary = guidance.compute(0.2, Vector2(25.0, 0.0), 0.0)
	_check(not bool(unsafe_touchdown.touchdown), "Unsafe horizontal touchdown speed is rejected")
	if failures.is_empty():
		print("ENTRY_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ENTRY_GUIDANCE_TESTS_FAIL count=%d" % failures.size())

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
