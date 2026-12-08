extends SceneTree

const PlanModel = preload("res://scripts/flight_plan_model.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run()

func _run() -> void:
	var config := {
		"config_id": "test_vehicle",
		"display_name": "Test Vehicle",
		"dry_mass_kg": 1000.0,
		"propellant_mass_kg": 300.0,
		"specific_impulse_s": 300.0,
		"engines": {"count": 6, "thrust_per_engine_n": 3000.0},
		"aerodynamics": {"drag_coefficient": 0.35, "reference_area_m2": 8.0}
	}
	var plan := PlanModel.build_plan(config, 180.0, 6, 1.0, "Stable")
	_expect(plan.stage_count == 1, "Prototype plan must disclose its single integrated stage.")
	_expect(plan.stages.size() == 1, "Stage detail must be present in the shared mission plan.")
	_expect(plan.stages[0].engine_count == 6, "Stage detail must use the configured engine count.")
	_expect(plan.mission_phases.size() == 3, "The vertical profile must expose its ordered mission phases.")
	_expect(plan.trajectory_points.size() > 20, "Numerical propagation must produce a useful set of trajectory samples.")
	_expect(plan.trajectory_propagated, "Nominal profile must be numerically propagated.")
	_expect(plan.trajectory_source == "Numerically propagated planar autopilot profile", "Trajectory provenance must be explicit.")
	_expect(absf(plan.predicted_peak_altitude_m - plan.target_altitude_m) <= 5.0, "Predicted peak altitude must remain within the selected target envelope.")
	_expect(plan.predicted_touchdown_speed_m_s <= 2.0, "Predicted touchdown must meet the 2 m/s vertical-speed limit.")
	_expect(plan.predicted_propellant_remaining_kg > 0.0, "Nominal profile must retain propellant at touchdown.")
	_expect(plan.twr > 1.0, "Full six-engine configuration should have positive liftoff margin.")
	_expect(PlanModel.plan_is_launchable(plan), "Nominal test profile should pass readiness.")
	var reduced := PlanModel.build_plan(config, 180.0, 6, 0.5, "Stable")
	_expect(not reduced.trajectory_propagated, "Insufficient propellant must fail the propagated mission profile.")
	_expect(not PlanModel.plan_is_launchable(reduced), "An incomplete predicted flight must block launch.")
	_expect(reduced.initial_mass_kg < plan.initial_mass_kg, "Reduced propellant configuration should reduce launch mass.")
	_expect(reduced.thrust_n == plan.thrust_n, "Propellant changes must not change engine thrust.")
	_expect(not PlanModel.plan_is_launchable(PlanModel.build_plan(config, 180.0, 1, 1.0, "Stable")), "Insufficient thrust must block launch.")
	var higher := PlanModel.build_plan(config, 240.0, 6, 1.0, "Stable")
	_expect(higher.trajectory_propagated, "The full-load 240 m profile should remain inside the tested fuel envelope.")
	_expect(higher.predicted_peak_altitude_m > plan.predicted_peak_altitude_m, "Higher target selection must produce a higher propagated trajectory.")
	_expect(PlanModel.build_plan(config, 999.0, 6, 1.0, "Stable").target_altitude_m <= PlanModel.MAX_ALTITUDE_M, "Target altitude must clamp to the supported envelope.")
	if failures.is_empty():
		print("PASS: numerically propagated trajectory, stage/phase plan data and readiness validation.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
