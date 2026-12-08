extends SceneTree

const PlanModel = preload("res://scripts/flight_plan_model.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run()

func _run() -> void:
	var config := {
		"config_id": "test_vehicle",
		"display_name": "Test Vehicle",
		"dry_mass_kg": 700000.0,
		"propellant_mass_kg": 500000.0,
		"specific_impulse_s": 330.0,
		"engines": {"count": 6, "thrust_per_engine_n": 2250000.0}
	}
	var plan := PlanModel.build_plan(config, 180.0, 6, 1.0, "Stable")
	_expect(plan.stage_count == 1, "Prototype plan must disclose its single integrated stage.")
	_expect(plan.twr > 1.0, "Full six-engine configuration should have positive liftoff margin.")
	_expect(plan_is_launchable(plan), "Nominal test profile should pass readiness.")
	var reduced := PlanModel.build_plan(config, 180.0, 3, 0.5, "Stable")
	_expect(reduced.initial_mass_kg < plan.initial_mass_kg, "Reduced propellant configuration should reduce launch mass.")
	_expect(reduced.thrust_n < plan.thrust_n, "Reduced engine configuration should reduce thrust.")
	_expect(not plan_is_launchable(PlanModel.build_plan(config, 180.0, 1, 0.5, "Stable")), "Insufficient thrust must block launch.")
	_expect(PlanModel.build_plan(config, 999.0, 6, 1.0, "Stable").target_altitude_m <= PlanModel.MAX_ALTITUDE_M, "Target altitude must clamp to the supported envelope.")
	if failures.is_empty():
		print("PASS: deterministic flight-plan calculations and readiness validation.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func plan_is_launchable(plan: Dictionary) -> bool:
	return PlanModel.plan_is_launchable(plan)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
