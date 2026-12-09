class_name FlightAutopilot
extends RefCounted
## Small deterministic guidance controller. Commands remain overridable by manual input.

enum Mode { OFF, VERTICAL_ASCENT, GRAVITY_TURN, TARGET_ALTITUDE, HOLD_ATTITUDE }

var mode: Mode = Mode.OFF
var target_altitude_m := 100000.0
var target_pitch_rad := 1.483529864
var max_pitch_rate_rad_s := 0.08
var max_throttle := 1.0
var min_throttle := 0.0
var gravity_turn_exponent := 1.0
var integral_error := 0.0
var previous_error := 0.0

func engage(new_mode: Mode, altitude_target_m: float = 100000.0, pitch_target_rad: float = 1.483529864, throttle_limit: float = 1.0, turn_exponent: float = 1.0, pitch_rate_limit_rad_s: float = 0.08) -> void:
	mode = new_mode
	target_altitude_m = maxf(0.0, altitude_target_m)
	target_pitch_rad = clampf(pitch_target_rad, -PI, PI)
	max_throttle = clampf(throttle_limit, 0.0, 1.0)
	gravity_turn_exponent = clampf(turn_exponent, 0.25, 4.0)
	max_pitch_rate_rad_s = clampf(pitch_rate_limit_rad_s, 0.01, 0.5)
	integral_error = 0.0
	previous_error = 0.0

func configure_from_step(new_mode: Mode, step: Dictionary) -> void:
	engage(
		new_mode,
		float(step.get("target_altitude_m", target_altitude_m)),
		float(step.get("target_pitch_rad", deg_to_rad(85.0))),
		float(step.get("max_throttle", 1.0)),
		float(step.get("gravity_turn_exponent", 1.0)),
		float(step.get("max_pitch_rate_rad_s", 0.08))
	)


func disengage() -> void:
	mode = Mode.OFF
	integral_error = 0.0
	previous_error = 0.0

func compute_commands(telemetry: Dictionary, delta_time_s: float, manual_override: bool = false) -> Dictionary:
	if mode == Mode.OFF or manual_override:
		return {"active": false, "throttle": 0.0, "pitch_rad": float(telemetry.get("attitude_rad", 0.0)), "mode": "OFF"}
	var altitude := float(telemetry.get("altitude_m", 0.0))
	var vertical_speed := float(telemetry.get("vertical_speed_m_s", 0.0))
	var current_pitch := float(telemetry.get("attitude_rad", 0.0))
	var desired_pitch := 0.0
	var throttle := max_throttle
	match mode:
		Mode.VERTICAL_ASCENT:
			desired_pitch = 0.0
		Mode.GRAVITY_TURN:
			var progress := pow(clampf(altitude / maxf(1.0, target_altitude_m), 0.0, 1.0), gravity_turn_exponent)
			desired_pitch = target_pitch_rad * progress
		Mode.TARGET_ALTITUDE:
			var remaining := target_altitude_m - altitude
			desired_pitch = clampf(remaining / 200000.0, -0.25, 0.35)
			throttle = clampf(remaining / 15000.0, min_throttle, max_throttle)
			if remaining <= 0.0 and vertical_speed > 0.0:
				throttle = 0.0
		Mode.HOLD_ATTITUDE:
			desired_pitch = target_pitch_rad
	var error := desired_pitch - current_pitch
	var dt := maxf(0.001, delta_time_s)
	integral_error = clampf(integral_error + error * dt, -1.0, 1.0)
	var derivative := (error - previous_error) / dt
	previous_error = error
	var correction := clampf(1.8 * error + 0.08 * integral_error + 0.12 * derivative, -max_pitch_rate_rad_s, max_pitch_rate_rad_s)
	var commanded_pitch := current_pitch + correction * dt
	return {"active": true, "throttle": clampf(throttle, 0.0, max_throttle), "pitch_rad": commanded_pitch, "mode": Mode.keys()[mode], "altitude_error_m": target_altitude_m - altitude, "target_pitch_rad": target_pitch_rad, "desired_pitch_rad": desired_pitch, "gravity_turn_exponent": gravity_turn_exponent}
