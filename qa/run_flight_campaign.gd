extends SceneTree
## Deterministic end-to-end campaign runner. Every run writes telemetry and a schema-shaped report.

const Simulator = preload("res://simulation/flight_simulator.gd")
const APP_VERSION := "0.2.0"
const SIMULATION_MODEL_VERSION := "asterion-planar-prototype-1"
const MAX_TICKS_PER_FLIGHT := 90000
const ENVIRONMENT_PROFILES := [
	"earth_standard",
	"earth_hot_low_density",
	"earth_cold_high_density",
	"earth_high_pressure",
	"earth_low_pressure",
	"earth_crosswind",
	"earth_turbulent"
]
const REQUIRED_TELEMETRY := [
	"time_s", "phase", "altitude_m", "position_m", "velocity_mps",
	"acceleration_mps2", "attitude_deg", "angular_velocity_dps",
	"propellant_kg", "mass_kg", "dynamic_pressure_pa", "throttle",
	"engine_states", "control_commands", "event_codes"
]

func _initialize() -> void:
	call_deferred("_run_campaign")

func _run_campaign() -> void:
	var args := OS.get_cmdline_user_args()
	var run_count := _read_int_arg(args, "--runs=", 8)
	var start_index := _read_int_arg(args, "--start-index=", 0)
	var max_ticks := _read_int_arg(args, "--max-ticks=", MAX_TICKS_PER_FLIGHT)
	if run_count < 1 or run_count > 40 or start_index < 0 or max_ticks < 1:
		push_error("Invalid campaign arguments")
		quit(2)
		return
	max_ticks = mini(max_ticks, MAX_TICKS_PER_FLIGHT)
	var output_dir := OS.get_environment("ASTERION_QA_OUTPUT")
	if output_dir.is_empty():
		output_dir = ProjectSettings.globalize_path("user://qa_campaign")
	elif not output_dir.is_absolute_path():
		output_dir = ProjectSettings.globalize_path("res://" + output_dir)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Could not create campaign output directory: " + output_dir)
		quit(2)
		return

	var campaign_started := Time.get_datetime_string_from_system(true)
	var campaign_started_ms := Time.get_ticks_msec()
	var reports: Array[Dictionary] = []
	var counts := {"PASS": 0, "FAIL": 0, "ABORTED": 0, "INVALID": 0, "BLOCKED": 0}
	print("ASTERION_CAMPAIGN_START count=%d start_index=%d output=%s" % [run_count, start_index, output_dir])

	for offset in range(run_count):
		var run_index := start_index + offset
		var report := _run_one_flight(run_index, max_ticks, output_dir)
		reports.append(report)
		var outcome := str(report.get("status", "INVALID"))
		counts[outcome] = int(counts.get(outcome, 0)) + 1
		print("ASTERION_CAMPAIGN_FLIGHT index=%d status=%s profile=%s ticks=%d" % [
			run_index, outcome, str(report.get("environment_profile", "")), int(report.get("ticks", 0))
		])

	var campaign_status := "PASS"
	if int(counts.INVALID) > 0 or int(counts.BLOCKED) > 0:
		campaign_status = "INCOMPLETE"
	elif int(counts.FAIL) > 0 or int(counts.ABORTED) > 0:
		campaign_status = "COMPLETED_WITH_FLIGHT_FAILURES"
	var summary := {
		"schema_version": 1,
		"campaign_id": "asterion_v1_deterministic_full_mission",
		"campaign_status": campaign_status,
		"objective": "Complete ship ascent, stage separation, orbital insertion, entry guidance and safe ship touchdown while independently starting booster recovery guidance. Physical tower contact is not required or claimed.",
		"build_sha": OS.get_environment("GITHUB_SHA") if not OS.get_environment("GITHUB_SHA").is_empty() else "local-unverified",
		"app_version": APP_VERSION,
		"godot_version": Engine.get_version_info().string,
		"simulation_model_version": SIMULATION_MODEL_VERSION,
		"started_at": campaign_started,
		"duration_seconds": float(Time.get_ticks_msec() - campaign_started_ms) / 1000.0,
		"start_index": start_index,
		"requested_flights": run_count,
		"completed_reports": reports.size(),
		"outcome_counts": counts,
		"flights": reports
	}
	var summary_path := output_dir.path_join("campaign_summary_%02d_%02d.json" % [start_index, start_index + run_count - 1])
	if not _write_json(summary_path, summary):
		push_error("Campaign summary could not be written")
		quit(2)
		return
	print("ASTERION_CAMPAIGN_SUMMARY=" + JSON.stringify(summary))
	if summary.campaign_status == "PASS":
		print("ASTERION_CAMPAIGN_COMPLETE")
		quit(0)
	else:
		push_error("Campaign contains INVALID or BLOCKED runs; inspect reports")
		quit(1)

func _run_one_flight(run_index: int, max_ticks: int, output_dir: String) -> Dictionary:
	var started_ms := Time.get_ticks_msec()
	var started_at := Time.get_datetime_string_from_system(true)
	var seed_value := 20261208 + run_index
	seed(seed_value)
	var profile_id: String = ENVIRONMENT_PROFILES[run_index % ENVIRONMENT_PROFILES.size()]
	var scenario_id := "full_mission_" + profile_id
	var run_id := "flight_%03d" % run_index
	var simulator = Simulator.new()
	simulator.flight_environment.configure(profile_id)
	# Retain the whole mission at 1 Hz; the default interactive recorder window is shorter.
	simulator.flight_recorder.sample_interval_s = 1.0
	simulator.flight_recorder.max_samples = 9000
	simulator.flight_recorder.begin_session(run_id, scenario_id)
	var phase_changes: Array[String] = []
	var last_phase := ""
	var maximum_altitude_m := 0.0
	var orbital_guidance_seen := false
	var entry_guidance_seen := false
	var booster_recovery_seen := false
	var booster_catch_seen := false
	var ship_landed := false
	var ticks := 0
	var status := "FAIL"
	var failure_reason := "MISSION_OBJECTIVE_NOT_COMPLETED"
	var plan_started := simulator.start_plan()
	if not plan_started:
		status = "BLOCKED"
		failure_reason = simulator.plan_error if not simulator.plan_error.is_empty() else "DEFAULT_FLIGHT_PLAN_REJECTED"
	else:
		for tick in range(max_ticks):
			ticks = tick + 1
			var sample: Dictionary = simulator.step(0.1)
			var phase := str(sample.get("phase", "UNKNOWN"))
			if phase != last_phase:
				phase_changes.append(phase)
				last_phase = phase
			orbital_guidance_seen = orbital_guidance_seen or bool(sample.get("orbital_guidance_active", false))
			entry_guidance_seen = entry_guidance_seen or bool(sample.get("entry_guidance_active", false))
			booster_recovery_seen = booster_recovery_seen or bool(sample.get("booster_recovery_active", false))
			booster_catch_seen = booster_catch_seen or bool(sample.get("booster_catch_ready", false))
			maximum_altitude_m = maxf(maximum_altitude_m, float(sample.get("altitude_m", 0.0)))
			if not simulator.plan_running and simulator.vehicle.position_m.y <= 0.5 and simulator.vehicle.velocity_m_s.length() <= 2.0:
				ship_landed = true
				break
			if not simulator.plan_running and not simulator.plan_error.is_empty():
				failure_reason = simulator.plan_error
				break
			if simulator.vehicle.propellant_kg <= 0.0 and simulator.vehicle.position_m.y > 0.5:
				failure_reason = "SHIP_PROPELLANT_DEPLETED_BEFORE_TOUCHDOWN"
				break
		if ship_landed and phase_changes.has("ASCENT") and simulator.booster_separated and orbital_guidance_seen and entry_guidance_seen and booster_recovery_seen:
			status = "PASS"
			failure_reason = ""
		elif not simulator.plan_error.is_empty():
			failure_reason = simulator.plan_error
		elif ticks >= max_ticks:
			failure_reason = "MAXIMUM_TICK_BUDGET_REACHED"
		elif simulator.plan_error.is_empty() and failure_reason == "MISSION_OBJECTIVE_NOT_COMPLETED":
			failure_reason = "FLIGHT_PLAN_STOPPED_BEFORE_MISSION_OBJECTIVE"

	var samples: Array = simulator.flight_recorder.samples
	var telemetry_valid := not samples.is_empty()
	if telemetry_valid:
		var previous_time_s := -INF
		for sample_index in range(samples.size()):
			var sample_variant = samples[sample_index]
			if not sample_variant is Dictionary:
				telemetry_valid = false
				failure_reason = "TELEMETRY_SAMPLE_NOT_OBJECT_%d" % sample_index
				break
			var sample: Dictionary = sample_variant
			for key in REQUIRED_TELEMETRY:
				if not sample.has(key):
					telemetry_valid = false
					failure_reason = "MISSING_TELEMETRY_FIELD_" + str(key).to_upper()
					break
			if not telemetry_valid:
				break
			for key in ["time_s", "altitude_m", "dynamic_pressure_pa", "propellant_kg", "mass_kg", "throttle", "attitude_deg", "angular_velocity_dps"]:
				if not (typeof(sample[key]) == TYPE_INT or typeof(sample[key]) == TYPE_FLOAT) or not is_finite(float(sample[key])):
					telemetry_valid = false
					failure_reason = "INVALID_NUMERIC_TELEMETRY_" + str(key).to_upper()
					break
			if not telemetry_valid:
				break
			var sample_time_s := float(sample["time_s"])
			if sample_time_s < previous_time_s:
				telemetry_valid = false
				failure_reason = "NON_MONOTONIC_TELEMETRY_TIME"
				break
			previous_time_s = sample_time_s
			if float(sample["propellant_kg"]) < 0.0 or float(sample["mass_kg"]) <= 0.0 or float(sample["dynamic_pressure_pa"]) < 0.0 or float(sample["throttle"]) < 0.0 or float(sample["throttle"]) > 1.0:
				telemetry_valid = false
				failure_reason = "OUT_OF_RANGE_TELEMETRY_VALUE"
				break
			if not sample["engine_states"] is Dictionary or not sample["control_commands"] is Dictionary or not sample["event_codes"] is Array:
				telemetry_valid = false
				failure_reason = "INVALID_TELEMETRY_STRUCTURED_FIELD"
				break
			for key in ["position_m", "velocity_mps", "acceleration_mps2"]:
				var vector_value = sample[key]
				if not vector_value is Array or vector_value.size() < 2:
					telemetry_valid = false
					failure_reason = "INVALID_TELEMETRY_VECTOR_" + str(key).to_upper()
					break
				for component in vector_value:
					if not (typeof(component) == TYPE_INT or typeof(component) == TYPE_FLOAT) or not is_finite(float(component)):
						telemetry_valid = false
						failure_reason = "INVALID_TELEMETRY_VECTOR_" + str(key).to_upper()
						break
				if not telemetry_valid:
					break
	if not telemetry_valid:
		status = "INVALID"
		if samples.is_empty():
			failure_reason = "NO_TELEMETRY_SAMPLES"

	var telemetry_path := output_dir.path_join(run_id + "_telemetry.json")
	var telemetry_error: Error = simulator.flight_recorder.export_json(telemetry_path)
	if telemetry_error != OK:
		status = "INVALID"
		failure_reason = "TELEMETRY_EXPORT_FAILED_" + error_string(telemetry_error)

	var report := {
		"schema_version": 1,
		"run_id": run_id,
		"build_sha": OS.get_environment("GITHUB_SHA") if not OS.get_environment("GITHUB_SHA").is_empty() else "local-unverified",
		"app_version": APP_VERSION,
		"godot_version": Engine.get_version_info().string,
		"simulation_model_version": SIMULATION_MODEL_VERSION,
		"suite_id": "asterion_v1_deterministic_full_mission",
		"scenario_id": scenario_id,
		"environment_profile": profile_id,
		"seed": seed_value,
		"status": status,
		"failure_reason": failure_reason,
		"started_at": started_at,
		"duration_seconds": float(Time.get_ticks_msec() - started_ms) / 1000.0,
		"ticks": ticks,
		"vehicle_config": {
			"rocket_id": simulator.selected_rocket_id,
			"launchpad_id": simulator.selected_launchpad_id,
			"stage_ids": _stage_ids(simulator)
		},
		"telemetry_summary": {
			"sample_count": samples.size(),
			"maximum_altitude_m": maximum_altitude_m,
			"final_altitude_m": simulator.vehicle.position_m.y,
			"final_speed_m_s": simulator.vehicle.velocity_m_s.length(),
			"ship_landed": ship_landed,
			"booster_separated": simulator.booster_separated,
			"booster_caught": simulator.booster_caught or booster_catch_seen,
			"orbital_guidance_seen": orbital_guidance_seen,
			"entry_guidance_seen": entry_guidance_seen,
			"booster_recovery_seen": booster_recovery_seen,
			"phase_changes": phase_changes
		},
		"events": simulator.stack.events.duplicate(true),
		"findings": [] if status == "PASS" else [{"severity": "HIGH" if status in ["INVALID", "BLOCKED"] else "MEDIUM", "message": failure_reason}],
		"evidence": {"local_log_path": telemetry_path},
		"upload_status": "NOT_CONFIGURED"
	}
	var report_path := output_dir.path_join(run_id + "_report.json")
	if not _write_json(report_path, report):
		report.status = "INVALID"
		report.failure_reason = "REPORT_EXPORT_FAILED"
	return report

func _stage_ids(simulator) -> Array[String]:
	var ids: Array[String] = []
	for stage in simulator.stack.stages:
		ids.append(str(stage.stage_id))
	return ids

func _write_json(path: String, value: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(value, "\t"))
	var result := file.get_error()
	file.close()
	return result == OK

func _read_int_arg(args: PackedStringArray, prefix: String, fallback: int) -> int:
	for arg in args:
		if arg.begins_with(prefix):
			return int(arg.trim_prefix(prefix))
	return fallback
