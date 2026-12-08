extends SceneTree

const StateScript = preload("res://scripts/planar_flight_state.gd")
const FlightModel = preload("res://scripts/planar_flight_model.gd")
const AutopilotScript = preload("res://scripts/planar_vertical_autopilot.gd")

func _initialize() -> void:
	var first := _run_profile()
	var second := _run_profile()
	if not bool(first.landed):
		push_error("Vertical autopilot did not reach the landed phase.")
		quit(1)
		return
	if absf(float(first.peak_altitude_m) - 180.0) > 5.0:
		push_error("Vertical autopilot did not reach the selected altitude envelope.")
		quit(1)
		return
	if absf(float(first.touchdown_speed_m_s)) > 2.0:
		push_error("Vertical autopilot touchdown speed exceeded the 2 m/s limit.")
		quit(1)
		return
	if float(first.propellant_remaining_kg) <= 0.0:
		push_error("Vertical autopilot exhausted propellant before touchdown.")
		quit(1)
		return
	if not is_equal_approx(float(first.flight_duration_s), float(second.flight_duration_s)):
		push_error("Identical autopilot runs must have repeatable flight duration.")
		quit(1)
		return
	if not is_equal_approx(float(first.peak_altitude_m), float(second.peak_altitude_m)):
		push_error("Identical autopilot runs must have repeatable peak altitude.")
		quit(1)
		return
	print("PASS: planar vertical autopilot ascent, hold, powered descent and repeatability.")
	quit(0)

func _run_profile() -> Dictionary:
	var state: PlanarFlightState = StateScript.new()
	state.dry_mass_kg = 1000.0
	state.propellant_mass_kg = 300.0
	state.reset()
	var autopilot: PlanarVerticalAutopilot = AutopilotScript.new()
	if not autopilot.start(180.0, 3.0):
		return {"landed": false}
	var peak_altitude := 0.0
	var elapsed := 0.0
	for _i in range(60 * 120):
		var guidance := autopilot.update(state, 18000.0, 9.81, 1.0 / 60.0)
		if str(guidance.phase) == PlanarVerticalAutopilot.PHASE_LANDED:
			var touchdown_speed := state.velocity_m_s.y
			state.position_m.y = 0.0
			state.velocity_m_s.y = 0.0
			return {
				"landed": true,
				"peak_altitude_m": peak_altitude,
				"touchdown_speed_m_s": touchdown_speed,
				"propellant_remaining_kg": state.propellant_mass_kg,
				"flight_duration_s": elapsed
			}
		if str(guidance.phase) == PlanarVerticalAutopilot.PHASE_ABORTED:
			break
		FlightModel.step(state, {
			"gravity_m_s2": 9.81,
			"thrust_n": 18000.0,
			"throttle": float(guidance.throttle),
			"specific_impulse_s": 300.0,
			"drag_coefficient": 0.35,
			"reference_area_m2": 8.0
		}, 1.0 / 60.0)
		if state.position_m.y < 0.0:
			state.position_m.y = 0.0
			state.velocity_m_s.y = maxf(state.velocity_m_s.y, 0.0)
		peak_altitude = maxf(peak_altitude, state.position_m.y)
		elapsed += 1.0 / 60.0
	return {"landed": false, "peak_altitude_m": peak_altitude, "propellant_remaining_kg": state.propellant_mass_kg, "flight_duration_s": elapsed}
