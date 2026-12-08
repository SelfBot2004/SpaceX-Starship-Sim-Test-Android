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
	_expect(plan.stages.size() == 1, "Stage detail must be present in the shared mission plan.")
	_expect(plan.stages[0].engine_count == 6, "Stage detail must use the configured engine count.")
	_expect(plan.mission_phases.size() == 3, "The vertical profile must expose its ordered mission phases.")
	_expect(plan.trajectory_points.size() == 6, "The profile must expose ordered trajectory waypoints.")
	_expect(plan.trajectory_points[3].altitude_m == plan.target_altitude_m, "The trajectory waypoint must match the selected target altitude.")
	_expect(not plan.trajectory_propagated, "Authored profile points must not be labelled as propagated flight predictions.")
	_expect(plan.trajectory_source == "Authored commanded vertical profile", "Trajectory provenance must be explicit.")
	_expect(plan.twr > 1.0, "Full six-engine configuration should have positive liftoff margin.")
	_expect(PlanModel.plan_is_launchable(plan), "Nominal test profile should pass readiness.")
	var reduced := PlanModel.build_plan(config, 180.0, 3, 0.5, "Stable")
	_expect(reduced.initial_mass_kg < plan.initial_mass_kg, "Reduced propellant configuration should reduce launch mass.")
	_expect(reduced.thrust_n < plan.thrust_n, "Reduced engine configuration should reduce thrust.")
	_expect(not PlanModel.plan_is_launchable(PlanModel.build_plan(config, 180.0, 1, 0.5, "Stable")), "Insufficient thrust must block launch.")
	_expect(PlanModel.build_plan(config, 999.0, 6, 1.0, "Stable").target_altitude_m <= PlanModel.MAX_ALTITUDE_M, "Target altitude must clamp to the supported envelope.")
	if failures.is_empty():
		print("PASS: mission plan stage/phase data, trajectory provenance and readiness.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
