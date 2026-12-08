extends SceneTree

const Simulator = preload("res://simulation/flight_simulator.gd")
const MANIFEST_PATH := "res://qa/short_cycle_manifest.json"
const DEFAULT_SEED := 841703

var failures: Array[Dictionary] = []
var results: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var run_count := 32
var duration_s := 15.0
var tier := "15s"
var run_index := 0
var stop_on_critical := true
var report_directory := "user://"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manifest_file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if manifest_file == null:
		push_error("SHORT_QA: manifest missing")
		quit(2)
		return
	var manifest_variant: Variant = JSON.parse_string(manifest_file.get_as_text())
	if not manifest_variant is Dictionary:
		push_error("SHORT_QA: manifest invalid")
		quit(2)
	var manifest: Dictionary = manifest_variant
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if str(arg).begins_with("--tier="):
			tier = str(arg).trim_prefix("--tier=")
		elif str(arg).begins_with("--report-dir="):
			report_directory = "res://" + str(arg).trim_prefix("--report-dir=").trim_prefix("/")
	var tiers: Dictionary = manifest.get("tiers", {})
	if not tiers.has(tier):
		push_error("SHORT_QA: unknown tier " + tier)
		quit(2)
		return
	var tier_config: Dictionary = tiers[tier]
	run_count = int(tier_config.get("run_count", 32))
	duration_s = float(tier_config.get("simulation_seconds_per_run", 15.0))
	print("SHORT_QA_START tier=%s runs=%d simulated_seconds_each=%.1f" % [tier, run_count, duration_s])
	var categories: Array = manifest.get("categories", [])
	var schedule := _build_schedule(categories, run_count)
	for index in range(run_count):
		run_index = index
		var category := str(schedule[index])
		var seed := DEFAULT_SEED + index * 7919
		var result: Dictionary = await _execute_run(category, seed)
		results.append(result)
		if str(result.get("status", "")) != "PASS":
			print("SHORT_QA_FAILURE run=%d category=%s seed=%d status=%s" % [index + 1, category, seed, str(result.get("status", ""))])
			var replay_statuses: Array[String] = []
			for replay_index in range(2):
				var replay := await _execute_run(category, seed)
				replay["replay"] = replay_index + 1
				results.append(replay)
				replay_statuses.append(str(replay.get("status", "")))
			result["replay_statuses"] = replay_statuses
			var replay_failures := 0
			for replay_status in replay_statuses:
				if replay_status != "PASS":
					replay_failures += 1
			result["classification"] = "REPRODUCIBLE" if replay_failures == replay_statuses.size() else "INTERMITTENT"
			failures.append(result)
			if result["classification"] == "INTERMITTENT":
				print("SHORT_QA_INTERMITTENT run=%d seed=%d" % [index + 1, seed])
			if stop_on_critical and str(result.get("severity", "")) == "CRITICAL":
				break
	var passed := 0
	var failed := 0
	for item in results:
		if str(item.get("status", "")) == "PASS":
			passed += 1
		else:
			failed += 1
	var report := {
		"schema_version": 1,
		"suite_id": "asterion_extreme_short_qa",
		"tier": tier,
		"planned_runs": run_count,
		"executed_runs_including_replays": results.size(),
		"passed": passed,
		"failed": failed,
		"seed_base": DEFAULT_SEED,
		"engine_version": Engine.get_version_info().string,
		"duration_simulated_seconds_per_run": duration_s,
		"results": results,
		"confirmed_failure_candidates": failures,
		"device_validation": "NOT_PERFORMED_HEADLESS_ONLY"
	}
	var report_text := JSON.stringify(report, "\t")
	if report_directory.begins_with("res://"):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(report_directory))
	var report_path := report_directory.path_join("short_qa_%s_%d.json" % [tier, int(Time.get_unix_time_from_system())])
	var output := FileAccess.open(report_path, FileAccess.WRITE)
	if output != null:
		output.store_string(report_text)
	print("SHORT_QA_REPORT=" + report_text)
	print("SHORT_QA_SUMMARY tier=%s passed=%d failed=%d report=%s" % [tier, passed, failed, report_path])
	quit(0 if failed == 0 else 1)

func _build_schedule(categories: Array, requested_runs: int) -> Array[String]:
	var schedule: Array[String] = []
	var round_index := 0
	while schedule.size() < requested_runs:
		for category_variant in categories:
			var category: Dictionary = category_variant
			if round_index < int(category.get("runs", 0)) and schedule.size() < requested_runs:
				schedule.append(str(category.get("id", "unspecified")))
		round_index += 1
	if schedule.is_empty():
		schedule.append("seeded_random_regression")
	return schedule

func _execute_run(category: String, seed: int) -> Dictionary:
	var started := Time.get_ticks_msec()
	rng.seed = seed
	var issues: Array[String] = []
	var critical_failure := false
	var sim = Simulator.new()
	var scene_instance: Node
	if category in ["startup_scene", "ui_controls_smoke", "flight_view_camera_presence"]:
		var packed := load("res://scenes/main.tscn") as PackedScene
		if packed == null:
			issues.append("Main scene failed to load")
		else:
			scene_instance = packed.instantiate()
			root.add_child(scene_instance)
			await process_frame
			if category == "startup_scene":
				_check(scene_instance is Control, "Main scene root is Control", issues)
				_check(scene_instance.get_node_or_null("FlightView") is Control, "FlightView exists", issues)
				_check(scene_instance.get_node_or_null("TelemetryPanel") is PanelContainer, "TelemetryPanel exists", issues)
				_check(scene_instance.get_node_or_null("FlightControls") is PanelContainer, "FlightControls exists", issues)
			elif category == "ui_controls_smoke":
				_check(scene_instance.get_node_or_null("FlightControls/ControlsScroll") is ScrollContainer, "Controls scroll container exists", issues)
				_check(scene_instance.get_node_or_null("FlightControls") != null, "Flight controls remain reachable", issues)
			else:
				_check(scene_instance.get_node_or_null("FlightView") != null, "Flight visualisation host exists", issues)
				var viewport_width := int(ProjectSettings.get_setting("display/window/size/viewport_width", 720))
				var viewport_height := int(ProjectSettings.get_setting("display/window/size/viewport_height", 1280))
				_check(viewport_width < viewport_height, "Logical viewport is portrait", issues)
		var elapsed_scene := Time.get_ticks_msec() - started
		if elapsed_scene > 15000:
			issues.append("Scene smoke exceeded 15 second wall-clock budget")
	if category == "staging_state_logic":
		_check(sim.stack.stages.size() >= 2, "Multi-stage stack exists", issues)
		_check(sim.ignite_active_stage(1.0), "Booster ignition accepted", issues)
		_check(sim.arm_hot_staging(), "Hot staging can be armed", issues)
		_check(sim.separate_stage(2.0), "Stage separation succeeds", issues)
		_check(sim.booster_body != null, "Detached booster body created", issues)
	elif category == "engine_failure_recovery":
		_check(sim.fail_active_engine(0), "Engine failure accepted", issues)
		_check(not sim.fail_active_engine(0), "Duplicate engine failure rejected", issues)
		_check(sim.stack.active_stage().active_engine_count() == 32, "Active engine count reflects failure", issues)
	elif category == "reset_serialization_lifecycle":
		var snapshot: Dictionary = sim.to_dict()
		var restored = Simulator.new()
		_check(restored.from_dict(snapshot), "Simulator state round-trips", issues)
		_check(restored.stack.stages.size() == sim.stack.stages.size(), "Restored stage count matches", issues)
	var steps := int(round(duration_s * 60.0))
	var previous_propellant := sim.vehicle.propellant_kg
	for step_index in range(steps):
		var throttle := 0.72
		var pitch := 0.0
		var roll := 0.0
		if category == "seeded_random_regression":
			throttle = rng.randf_range(0.15, 1.0)
			pitch = rng.randf_range(-0.12, 0.12)
			roll = rng.randf_range(-1.0, 1.0)
		elif category == "flight_physics_propulsion":
			throttle = 1.0 if step_index < steps / 2 else 0.55
			pitch = sin(float(step_index) * 0.006) * 0.08
		elif category == "engine_failure_recovery":
			throttle = 0.8
			roll = sin(float(step_index) * 0.02)
		if step_index == 0:
			sim.ignite_active_stage(throttle)
		await create_timer(1.0 / 60.0).timeout
		var sample: Dictionary = sim.step(1.0 / 60.0, throttle, pitch, roll)
		var altitude := float(sample.get("altitude_m", NAN))
		var mass := float(sample.get("mass_kg", NAN))
		var propellant := float(sample.get("propellant_kg", NAN))
		if not is_finite(altitude) or not is_finite(mass) or not is_finite(propellant):
			issues.append("Non-finite telemetry at simulation step %d" % step_index)
			critical_failure = true
			break
		if mass < sim.vehicle.dry_mass_kg - 0.01:
			issues.append("Vehicle mass fell below dry mass")
			break
		if propellant < -0.001 or propellant > previous_propellant + 0.001:
			issues.append("Propellant invariant violated")
			break
		previous_propellant = propellant
	if scene_instance != null:
		scene_instance.queue_free()
		await process_frame
	var elapsed := Time.get_ticks_msec() - started
	return {
		"run_id": "%s-%02d-%d" % [tier, run_index + 1, seed],
		"category": category,
		"seed": seed,
		"simulated_seconds": duration_s,
		"steps": steps,
		"status": "PASS" if issues.is_empty() else "FAIL",
		"severity": "CRITICAL" if critical_failure else "HIGH" if not issues.is_empty() else "NONE",
		"issues": issues,
		"wall_time_ms": elapsed
	}

func _check(condition: bool, description: String, issues: Array[String]) -> void:
	if not condition:
		issues.append(description)
