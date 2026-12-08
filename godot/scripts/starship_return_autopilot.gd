extends RefCounted
class_name StarshipReturnAutopilot

const PHASE_IDLE := "IDLE"
const PHASE_ENTRY_ATTITUDE := "ENTRY_ATTITUDE"
const PHASE_BELLYFLOP := "BELLYFLOP"
const PHASE_ENGINE_START := "ENGINE_START"
const PHASE_LANDING_FLIP := "LANDING_FLIP"
const PHASE_LANDING_BURN := "LANDING_BURN"
const PHASE_TOWER_ALIGNMENT := "TOWER_ALIGNMENT"
const PHASE_CAPTURE_PENDING := "CAPTURE_PENDING"
const PHASE_CAPTURED := "CAPTURED"
const PHASE_ABORTED := "ABORTED"
const PHASE_MISSED := "MISSED"

const DEG_TO_RAD := PI / 180.0

var phase := PHASE_IDLE
var target_position_m := Vector2.ZERO
var catch_height_m := 35.0
var engine_start_altitude_m := 1400.0
var landing_flip_altitude_m := 650.0
var engine_start_timeout_s := 6.0
var phase_elapsed_s := 0.0
var max_dynamic_pressure_pa := 65000.0
var max_flap_deflection_rad := 35.0 * DEG_TO_RAD
var max_flap_rate_rad_s := 20.0 * DEG_TO_RAD
var flap_commands_rad := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
var abort_reason := ""

func start(target_x_m: float, tower_catch_height_m: float = 35.0) -> bool:
	if phase not in [PHASE_IDLE, PHASE_CAPTURED, PHASE_ABORTED, PHASE_MISSED]:
		return false
	target_position_m = Vector2(target_x_m, maxf(tower_catch_height_m, 0.0))
	catch_height_m = target_position_m.y
	phase_elapsed_s = 0.0
	abort_reason = ""
	flap_commands_rad = PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
	phase = PHASE_ENTRY_ATTITUDE
	return true

func update(state: PlanarFlightState, environment: Dictionary, delta_s: float) -> Dictionary:
	var dt := clampf(delta_s, 0.0, 0.1)
	phase_elapsed_s += dt
	var gravity := maxf(float(environment.get("gravity_m_s2", 9.81)), 0.0)
	var density := maxf(float(environment.get("density_kg_m3", 0.0)), 0.0)
	var air_velocity: Vector2 = environment.get("air_velocity_m_s", state.velocity_m_s)
	var dynamic_pressure := float(environment.get("dynamic_pressure_pa", 0.5 * density * air_velocity.length_squared()))
	var tower_available := bool(environment.get("tower_available", false))
	var chopsticks_ready := bool(environment.get("chopsticks_ready", false))
	var engines_available := maxi(int(environment.get("available_engines", 0)), 0)
	var engine_start_confirmed := bool(environment.get("engine_start_confirmed", false))
	var capture_confirmed := bool(environment.get("capture_confirmed", false))
	var thrust_per_engine := maxf(float(environment.get("thrust_per_engine_n", 0.0)), 0.0)
	var isp := maxf(float(environment.get("specific_impulse_s", 0.0)), 1.0)
	var min_throttle := clampf(float(environment.get("minimum_throttle", 0.4)), 0.0, 1.0)
	var max_flap_rate := maxf(float(environment.get("flap_rate_rad_s", max_flap_rate_rad_s)), 0.0)
	var available_thrust := thrust_per_engine * float(engines_available)

	if phase in [PHASE_IDLE, PHASE_CAPTURED, PHASE_ABORTED, PHASE_MISSED]:
		return _commands(0.0, 0, 0.0, 0.0, false, false)

	if dynamic_pressure > max_dynamic_pressure_pa:
		return _abort("Dynamic pressure exceeded the configured return limit.")
	if state.propellant_mass_kg <= maxf(float(environment.get("minimum_landing_reserve_kg", 0.0)), 0.0):
		return _abort("Propellant is below the configured landing reserve.")
	if not tower_available or not chopsticks_ready:
		if phase in [PHASE_ENGINE_START, PHASE_LANDING_FLIP, PHASE_LANDING_BURN, PHASE_TOWER_ALIGNMENT, PHASE_CAPTURE_PENDING]:
			return _abort("Assigned catch tower or chopsticks are not ready.")

	var target_attitude := PI * 0.5
	var throttle := 0.0
	var selected_engines := 0
	var engine_start_request := false
	var capture_request := false
	var flap_base := 0.0
	var flap_differential := 0.0

	match phase:
		PHASE_ENTRY_ATTITUDE:
			target_attitude = PI * 0.5
			if absf(_attitude_error(target_attitude, state.attitude_rad)) <= 4.0 * DEG_TO_RAD:
				phase = PHASE_BELLYFLOP
				phase_elapsed_s = 0.0
		PHASE_BELLYFLOP:
			var horizontal_error := target_position_m.x - state.position_m.x
			var desired_horizontal_speed := clampf(horizontal_error * 0.025, -180.0, 180.0)
			var horizontal_speed_error := desired_horizontal_speed - state.velocity_m_s.x
			var pitch_bias := clampf(horizontal_speed_error * 0.00025, -12.0 * DEG_TO_RAD, 12.0 * DEG_TO_RAD)
			target_attitude = PI * 0.5 + pitch_bias
			var desired_sink_rate := -minf(180.0, sqrt(maxf(state.position_m.y - catch_height_m, 0.0) * 2.0 * 2.2))
			flap_base = clampf((desired_sink_rate - state.velocity_m_s.y) * 0.0015, -0.38, 0.38)
			flap_differential = clampf(_attitude_error(target_attitude, state.attitude_rad) * 0.8, -0.22, 0.22)
			if state.position_m.y <= engine_start_altitude_m:
				phase = PHASE_ENGINE_START
				phase_elapsed_s = 0.0
				engine_start_request = true
		PHASE_ENGINE_START:
			engine_start_request = true
			selected_engines = mini(3, engines_available)
			if engine_start_confirmed and selected_engines > 0 and available_thrust > state.mass_kg * gravity * 1.05:
				phase = PHASE_LANDING_FLIP
				phase_elapsed_s = 0.0
			elif phase_elapsed_s > engine_start_timeout_s:
				return _abort("Landing engine start was not confirmed before timeout.")
			else:
				return _commands(0.0, selected_engines, PI * 0.5, 0.0, true, false)
		PHASE_LANDING_FLIP:
			target_attitude = 0.0
			selected_engines = mini(3, engines_available)
			if selected_engines <= 0 or available_thrust < state.mass_kg * gravity * 1.05:
				return _abort("Insufficient confirmed engine thrust for landing flip.")
			if absf(_attitude_error(0.0, state.attitude_rad)) <= 3.0 * DEG_TO_RAD and absf(state.angular_velocity_rad_s) <= 3.0 * DEG_TO_RAD:
				phase = PHASE_LANDING_BURN
				phase_elapsed_s = 0.0
		PHASE_LANDING_BURN, PHASE_TOWER_ALIGNMENT:
			target_attitude = 0.0
			var height_to_catch := maxf(state.position_m.y - catch_height_m, 0.0)
			var max_braking_accel := maxf(float(environment.get("landing_deceleration_m_s2", 18.0)), 2.0)
			var desired_vertical_speed := -minf(45.0, sqrt(2.0 * max_braking_accel * height_to_catch))
			var vertical_accel_command := clampf((desired_vertical_speed - state.velocity_m_s.y) * 0.65, -gravity * 0.75, max_braking_accel)
			var desired_horizontal_speed := clampf((target_position_m.x - state.position_m.x) * 0.8, -25.0, 25.0)
			var horizontal_accel_command := clampf((desired_horizontal_speed - state.velocity_m_s.x) * 0.8, -4.0, 4.0)
			target_attitude = atan2(horizontal_accel_command, maxf(gravity + vertical_accel_command, 1.0))
			var required_thrust := state.mass_kg * Vector2(horizontal_accel_command, gravity + vertical_accel_command).length()
			var engine_choice := _choose_engine_set(required_thrust, thrust_per_engine, engines_available, min_throttle)
			selected_engines = int(engine_choice.get("count", 0))
			throttle = float(engine_choice.get("throttle", 0.0))
			if selected_engines <= 0:
				return _abort("Available landing engines cannot meet the current braking demand.")
			if state.position_m.y <= catch_height_m + 120.0:
				phase = PHASE_TOWER_ALIGNMENT
			if state.position_m.y < catch_height_m - 2.0:
				return _missed("Vehicle passed below the catch plane without capture.")
			if state.position_m.y <= catch_height_m + 1.5:
				phase = PHASE_CAPTURE_PENDING
		PHASE_CAPTURE_PENDING:
			target_attitude = 0.0
			selected_engines = mini(1, engines_available)
			throttle = clampf(state.mass_kg * gravity / maxf(thrust_per_engine * float(maxi(selected_engines, 1)), 0.001), 0.0, 1.0)
			var position_error := state.position_m.distance_to(target_position_m)
			var speed := (state.velocity_m_s - Vector2.ZERO).length()
			var attitude_ok := absf(_attitude_error(0.0, state.attitude_rad)) <= 1.5 * DEG_TO_RAD
			var angular_rate_ok := absf(state.angular_velocity_rad_s) <= 1.0 * DEG_TO_RAD
			var position_ok := position_error <= float(environment.get("capture_position_tolerance_m", 0.8))
			var speed_ok := speed <= float(environment.get("capture_speed_limit_m_s", 0.5))
			var engines_ok := engine_start_confirmed and engines_available > 0
			capture_request = tower_available and chopsticks_ready and attitude_ok and angular_rate_ok and position_ok and speed_ok and engines_ok
			if capture_confirmed and capture_request:
				phase = PHASE_CAPTURED
				throttle = 0.0
			elif state.position_m.y < catch_height_m - 2.0:
				return _missed("Vehicle crossed the catch plane without satisfying capture interlocks.")

	var attitude_command := _attitude_controller(state, target_attitude)
	var flap_commands := _build_flap_commands(flap_base, flap_differential)
	flap_commands_rad = flap_commands
	return {
		"phase": phase,
		"throttle": throttle,
		"engine_count": selected_engines,
		"engine_start_request": engine_start_request,
		"capture_request": capture_request,
		"capture_permitted": capture_request,
		"attitude_target_rad": target_attitude,
		"attitude_command": attitude_command,
		"flap_commands_rad": flap_commands,
		"abort_reason": abort_reason,
		"trajectory_target_m": target_position_m
	}

func _choose_engine_set(required_thrust_n: float, thrust_per_engine_n: float, available_engines: int, minimum_throttle: float) -> Dictionary:
	if required_thrust_n <= 0.0 or thrust_per_engine_n <= 0.0:
		return {"count": 0, "throttle": 0.0}
	for count in [1, 2, 3]:
		if count > available_engines:
			continue
		var throttle := required_thrust_n / (thrust_per_engine_n * float(count))
		if throttle >= minimum_throttle and throttle <= 1.0:
			return {"count": count, "throttle": throttle}
	return {"count": 0, "throttle": 0.0}

func _attitude_error(target: float, current: float) -> float:
	return wrapf(target - current, -PI, PI)

func _attitude_controller(state: PlanarFlightState, target: float) -> float:
	var error := _attitude_error(target, state.attitude_rad)
	return clampf(error * 2.0 - state.angular_velocity_rad_s * 0.8, -1.0, 1.0)

func _build_flap_commands(base: float, differential: float) -> PackedFloat32Array:
	var forward := clampf(base - differential, -max_flap_deflection_rad, max_flap_deflection_rad)
	var aft := clampf(base + differential, -max_flap_deflection_rad, max_flap_deflection_rad)
	return PackedFloat32Array([forward, forward, aft, aft])

func _commands(throttle: float, engines: int, attitude: float, attitude_command: float, start_request: bool, capture: bool) -> Dictionary:
	return {
		"phase": phase,
		"throttle": throttle,
		"engine_count": engines,
		"engine_start_request": start_request,
		"capture_request": capture,
		"capture_permitted": capture,
		"attitude_target_rad": attitude,
		"attitude_command": attitude_command,
		"flap_commands_rad": flap_commands_rad,
		"abort_reason": abort_reason,
		"trajectory_target_m": target_position_m
	}

func _abort(reason: String) -> Dictionary:
	phase = PHASE_ABORTED
	abort_reason = reason
	return _commands(0.0, 0, 0.0, 0.0, false, false)

func _missed(reason: String) -> Dictionary:
	phase = PHASE_MISSED
	abort_reason = reason
	return _commands(0.0, 0, 0.0, 0.0, false, false)

func reset() -> void:
	phase = PHASE_IDLE
	phase_elapsed_s = 0.0
	abort_reason = ""
	flap_commands_rad = PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
