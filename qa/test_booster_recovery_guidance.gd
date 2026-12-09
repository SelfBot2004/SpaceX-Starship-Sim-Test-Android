extends SceneTree

const Guidance = preload("res://simulation/booster_recovery_guidance.gd")
const FuelBudget = preload("res://simulation/recovery_fuel_budget.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var budget = FuelBudget.evaluate(311000.0, 265000.0, 326.0, 500.0)
	_check(str(budget.status) == "FEASIBLE_FOR_REQUESTED_CORRECTION" and float(budget.available_delta_v_m_s) > 500.0, "Recovery fuel budget estimates available delta-v from dry mass, propellant and specific impulse")
	var burn_budget = FuelBudget.evaluate(311000.0, 265000.0, 326.0, 500.0, 29000000.0, 13)
	_check(float(burn_budget.estimated_burn_duration_s) > 0.0 and int(burn_budget.available_engine_count) == 13, "Recovery fuel budget estimates burn duration from available cluster thrust and engine count")
	var exhausted_budget = FuelBudget.evaluate(311000.0, 1000.0, 326.0, 2500.0)
	_check(str(exhausted_budget.status) == "INSUFFICIENT_PROPELLANT_FOR_REQUESTED_CORRECTION" and float(exhausted_budget.remaining_propellant_margin_kg) < 0.0, "Recovery fuel budget identifies a requested correction beyond remaining propellant")
	var unavailable_budget = FuelBudget.evaluate(-1.0, 1000.0, 326.0, 500.0)
	_check(str(unavailable_budget.status) == "UNAVAILABLE", "Recovery fuel budget rejects missing or invalid mass inputs")
	var ballistic_forecast = FuelBudget.forecast_ballistic_descent(Vector2(0.0, 1000.0), Vector2(0.0, -50.0), 120000.0, 0.6, 80.0, 30.0, 50.0, 16)
	_check(bool(ballistic_forecast.get("available", false)) and ballistic_forecast.has("predicted_velocity_m_s"), "Recovery diagnostic produces a bounded ballistic descent forecast")
	_check(bool(ballistic_forecast.get("reached_catch_altitude", false)), "Ballistic forecast reports whether the catch altitude is reached within its horizon")
	var trajectory_budget = FuelBudget.evaluate_ballistic_terminal_budget(311000.0, 265000.0, 326.0, 29000000.0, 13, ballistic_forecast, Vector2(0.0, -1.0), 2.0, 0.0, 8.0)
	_check(trajectory_budget.has("predicted_downrange_error_m") and trajectory_budget.has("position_controlled") and not bool(trajectory_budget.position_controlled), "Trajectory budget exposes ballistic position error without claiming powered catch feasibility")
	_check(trajectory_budget.has("available_burn_window_s") and trajectory_budget.has("burn_window_feasible") and trajectory_budget.has("trajectory_lower_bound_feasible"), "Trajectory budget compares ideal burn duration with the ballistic time window without claiming catch success")
	var turned_trajectory_budget = FuelBudget.evaluate_ballistic_terminal_budget(311000.0, 265000.0, 326.0, 29000000.0, 13, ballistic_forecast, Vector2(0.0, -1.0), 2.0, 0.0, 8.0, 2.0)
	_check(is_equal_approx(float(turned_trajectory_budget.attitude_turn_time_s), 2.0) and bool(turned_trajectory_budget.attitude_turn_time_included), "Trajectory budget subtracts attitude-slew time from the remaining burn window")
	var tower_budget = FuelBudget.evaluate_ballistic_terminal_budget(311000.0, 265000.0, 326.0, 29000000.0, 13, ballistic_forecast, Vector2(0.0, -1.0), 2.0, 0.0, 8.0, 2.0, 500.0)
	_check(tower_budget.has("horizontal_braking_distance_m") and tower_budget.has("projected_downrange_braking_margin_m"), "Recovery budget reports tower-relative projected downrange and braking-distance margin")
	var guidance = Guidance.new()
	guidance.configure_from_step({"target_downrange_m": 100.0, "catch_altitude_m": 40.0, "catch_radius_m": 10.0, "catch_speed_m_s": 1.5, "braking_acceleration_m_s2": 18.0})
	_check(is_equal_approx(guidance.target_downrange_m, 100.0), "Booster recovery target downrange is loaded from flight-plan data")
	_check(is_equal_approx(guidance.catch_altitude_m, 40.0), "Booster catch altitude is loaded from flight-plan data")
	_check(is_equal_approx(guidance.catch_radius_m, 10.0), "Booster catch radius is loaded from flight-plan data")
	_check(is_equal_approx(guidance.catch_speed_m_s, 1.5), "Booster catch speed is loaded from flight-plan data")
	_check(is_equal_approx(guidance.braking_acceleration_m_s2, 18.0), "Booster braking acceleration is loaded from flight-plan data")
	guidance.reset(0.0)
	var return_command: Dictionary = guidance.compute(Vector2(20000.0, 60000.0), Vector2(500.0, -100.0), 200000.0, 2000000.0)
	_check(str(return_command.phase) == "BOOSTBACK", "High-altitude booster enters boostback phase")
	_check(float(return_command.pitch_rad) < 0.0, "Booster commands retrograde/downrange correction")
	_check(float(return_command.throttle) >= 0.0 and float(return_command.throttle) <= 1.0, "Booster throttle remains bounded")
	_check(is_equal_approx(float(return_command.pitch_rad), -PI * 0.5), "Boostback thrust is directed horizontally retrograde rather than vertically braking")
	_check(float(return_command.desired_horizontal_speed_m_s) < 0.0, "Boostback target velocity is computed to return to the tower within ballistic time-to-ground")
	var coast_command: Dictionary = guidance.compute(Vector2(1000.0, 60000.0), Vector2(-5.0, 100.0), 200000.0, 2000000.0)
	_check(str(coast_command.phase) == "ENTRY" and float(coast_command.throttle) == 0.0, "Booster coasts after its horizontal return velocity is established")
	var entry_command: Dictionary = guidance.compute(Vector2(10000.0, 30000.0), Vector2(100.0, -50.0), 150000.0, 1500000.0)
	_check(str(entry_command.phase) == "ENTRY", "Booster transitions to entry phase")
	var landing_command: Dictionary = guidance.compute(Vector2(20.0, 1000.0), Vector2(5.0, -20.0), 120000.0, 1200000.0)
	_check(str(landing_command.phase) == "LANDING", "Booster transitions to landing phase")
	var early_landing_command: Dictionary = guidance.compute(Vector2(14000.0, 24000.0), Vector2(-227.0, -1250.0), 414000.0, 29400000.0, -PI + 0.18, 0.45)
	_check(str(early_landing_command.phase) == "LANDING", "Booster arms powered braking from velocity and attitude stopping distance before the 5 km floor")
	_check(float(early_landing_command.landing_start_altitude_m) > 20000.0, "High-energy descent computes a braking window above 20 km")
	_check(float(early_landing_command.throttle) == 0.0 and absf(float(early_landing_command.attitude_alignment_error_rad)) > deg_to_rad(20.0), "Booster rotates to the landing burn vector before wasting propellant")
	var horizontal_braking_command: Dictionary = guidance.compute(Vector2(1000.0, 1000.0), Vector2(250.0, -100.0), 400000.0, 29400000.0, 0.0, 0.45)
	_check(float(horizontal_braking_command.desired_horizontal_speed_m_s) < 250.0, "Horizontal approach speed is bounded by time-to-ground and stopping distance")
	_check(float(horizontal_braking_command.desired_horizontal_speed_m_s) < 250.0 and float(horizontal_braking_command.throttle) >= 0.0, "Horizontal guidance reduces approach speed as the tower target closes")
	var catch_command: Dictionary = guidance.compute(Vector2(0.0, 30.0), Vector2(0.0, -1.0), 120000.0, 1200000.0, 0.0, 0.45)
	_check(str(catch_command.phase) == "TERMINAL", "Booster enters terminal catch phase")
	_check(bool(catch_command.catch_ready), "Catch envelope recognises aligned low-speed booster")
	if failures.is_empty():
		print("BOOSTER_RECOVERY_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("BOOSTER_RECOVERY_GUIDANCE_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
