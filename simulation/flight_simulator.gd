class_name FlightSimulator
extends RefCounted
## Coordinates fixed-step vehicle physics, autopilot and sequential plan execution.

var vehicle := FlightState.new()
var autopilot := FlightAutopilot.new()
var flight_plan := FlightPlan.new()
var current_step_index := 0
var plan_running := false
var manual_override := false
var telemetry_history: Array[Dictionary] = []
var max_history_samples := 1800

func start_plan(plan: FlightPlan = null) -> bool:
	if plan != null:
		flight_plan = plan
	if flight_plan.steps.is_empty():
		return false
	current_step_index = 0
	plan_running = true
	_apply_current_step()
	return true

func stop_plan() -> void:
	plan_running = false
	autopilot.disengage()

func set_manual_override(enabled: bool) -> void:
	manual_override = enabled

func step(delta_time_s: float, manual_throttle: float = 0.0, manual_pitch_rad: float = 0.0) -> Dictionary:
	var throttle := clampf(manual_throttle, 0.0, 1.0)
	var pitch := manual_pitch_rad
	if plan_running and current_step_index < flight_plan.steps.size():
		var commands := autopilot.compute_commands(vehicle.telemetry(), delta_time_s, manual_override)
		if commands.active:
			throttle = float(commands.throttle)
			pitch = float(commands.pitch_rad)
		_advance_plan_if_complete()
	var sample := vehicle.step(delta_time_s, throttle, pitch)
	sample["autopilot_active"] = autopilot.mode != FlightAutopilot.Mode.OFF and not manual_override
	sample["flight_plan_id"] = flight_plan.plan_id if plan_running else ""
	sample["flight_plan_step"] = current_step_index
	telemetry_history.append(sample.duplicate(true))
	if telemetry_history.size() > max_history_samples:
		telemetry_history.pop_front()
	return sample

func _apply_current_step() -> void:
	if current_step_index >= flight_plan.steps.size():
		stop_plan()
		return
	var item: Dictionary = flight_plan.steps[current_step_index]
	if not bool(item.get("enabled", true)):
		current_step_index += 1
		_apply_current_step()
		return
	var action := str(item.get("action", ""))
	var target := float(item.get("target_altitude_m", 100000.0))
	match action:
		"AUTOPILOT_VERTICAL":
			autopilot.engage(FlightAutopilot.Mode.VERTICAL_ASCENT, target)
		"AUTOPILOT_GRAVITY_TURN":
			autopilot.engage(FlightAutopilot.Mode.GRAVITY_TURN, target)
		"AUTOPILOT_TARGET_ALTITUDE":
			autopilot.engage(FlightAutopilot.Mode.TARGET_ALTITUDE, target)
		"CUTOFF":
			autopilot.disengage()
			vehicle.powered = false
		_:
			autopilot.disengage()

func _advance_plan_if_complete() -> void:
	if current_step_index >= flight_plan.steps.size():
		stop_plan()
		return
	var item: Dictionary = flight_plan.steps[current_step_index]
	var target := float(item.get("target_altitude_m", -1.0))
	if target >= 0.0 and vehicle.position_m.y >= target:
		current_step_index += 1
		if current_step_index >= flight_plan.steps.size():
			stop_plan()
		else:
			_apply_current_step()
