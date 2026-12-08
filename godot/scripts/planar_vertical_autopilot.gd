extends RefCounted
class_name PlanarVerticalAutopilot

const PHASE_IDLE := "IDLE"
const PHASE_ASCENT := "ASCENT"
const PHASE_HOLD := "HOLD"
const PHASE_DESCENT := "DESCENT"
const PHASE_LANDED := "LANDED"
const PHASE_ABORTED := "ABORTED"

var phase := PHASE_IDLE
var target_altitude_m := 180.0
var hold_duration_s := 3.0
var hold_elapsed_s := 0.0

func start(target_altitude: float, hold_duration: float = 3.0) -> bool:
	if target_altitude <= 0.0:
		return false
	target_altitude_m = target_altitude
	hold_duration_s = maxf(hold_duration, 0.0)
	hold_elapsed_s = 0.0
	phase = PHASE_ASCENT
	return true

func update(state: PlanarFlightState, available_thrust_n: float, gravity_m_s2: float, delta_s: float) -> Dictionary:
	var gravity := maxf(gravity_m_s2, 0.0)
	var dt := clampf(delta_s, 0.0, 0.1)
	var thrust := maxf(available_thrust_n, 0.0)
	if phase in [PHASE_IDLE, PHASE_LANDED, PHASE_ABORTED]:
		return {"throttle": 0.0, "attitude_command": 0.0, "phase": phase}
	if state.propellant_mass_kg <= 0.0 or thrust <= 0.0:
		phase = PHASE_ABORTED
		return {"throttle": 0.0, "attitude_command": 0.0, "phase": phase}

	var mass := maxf(state.mass_kg, 0.001)
	var maximum_net_acceleration := maxf(thrust / mass - gravity, 0.0)
	var acceleration_command := 0.0
	match phase:
		PHASE_ASCENT:
			acceleration_command = clampf(
				(target_altitude_m - state.position_m.y) * 0.12 - state.velocity_m_s.y * 0.7,
				-gravity * 0.9,
				maximum_net_acceleration
			)
			if state.position_m.y >= target_altitude_m - 1.0 and absf(state.velocity_m_s.y) <= 1.5:
				phase = PHASE_HOLD
				hold_elapsed_s = 0.0
		PHASE_HOLD:
			acceleration_command = clampf(
				(target_altitude_m - state.position_m.y) * 0.12 - state.velocity_m_s.y * 0.7,
				-gravity * 0.9,
				maximum_net_acceleration
			)
			hold_elapsed_s += dt
			if hold_elapsed_s >= hold_duration_s:
				phase = PHASE_DESCENT
		PHASE_DESCENT:
			var safe_descent_speed := minf(8.0, sqrt(maxf(0.0, 2.0 * 8.0 * state.position_m.y * 0.1)))
			var desired_vertical_speed := -safe_descent_speed
			acceleration_command = clampf(
				(desired_vertical_speed - state.velocity_m_s.y) * 2.5,
				-gravity * 0.9,
				maximum_net_acceleration
			)
			if state.position_m.y <= 1.0 and absf(state.velocity_m_s.y) <= 2.0:
				phase = PHASE_LANDED
				return {"throttle": 0.0, "attitude_command": 0.0, "phase": phase}

	var required_thrust := mass * (gravity + acceleration_command)
	var throttle := clampf(required_thrust / thrust, 0.0, 1.0)
	return {"throttle": throttle, "attitude_command": 0.0, "phase": phase}

func reset() -> void:
	phase = PHASE_IDLE
	hold_elapsed_s = 0.0
