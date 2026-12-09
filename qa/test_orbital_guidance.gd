extends SceneTree

const Guidance = preload("res://simulation/orbital_guidance.gd")
const Orbit = preload("res://simulation/orbit_model.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	guidance.configure_from_step({"target_altitude_m": 250000.0, "velocity_gain": 0.05, "altitude_gain": 0.0005, "transfer_velocity_gain": 0.0005, "velocity_tolerance_m_s": 30.0})
	_check(is_equal_approx(guidance.target_altitude_m, 250000.0), "Orbital target altitude is loaded from flight-plan data")
	_check(is_equal_approx(guidance.velocity_gain, 0.05), "Orbital velocity gain is loaded from flight-plan data")
	_check(is_equal_approx(guidance.altitude_gain, 0.0005), "Orbital altitude gain is loaded from flight-plan data")
	var initial := guidance.compute(100000.0, 1000.0, 100.0, 100000.0, 2000000.0)
	_check(float(initial.target_circular_speed_m_s) > 7700.0, "Orbital guidance calculates LEO circular speed")
	_check(float(initial.target_horizontal_speed_m_s) > float(initial.target_circular_speed_m_s), "Orbital guidance adds prograde transfer velocity when the target orbit is higher than current altitude")
	_check(float(initial.pitch_rad) > 0.0 and float(initial.pitch_rad) < PI * 0.5, "Feasible orbit-raising command combines positive radial and downrange thrust")
	_check(float(initial.throttle) >= 0.0 and float(initial.throttle) <= 1.0, "Orbital throttle is bounded")
	_check(float(initial.applied_radial_thrust_acceleration_m_s2) >= 0.0, "Orbit-raising command never applies negative radial thrust")
	var target_speed := Orbit.circular_velocity_m_s(Orbit.EARTH_RADIUS_M + 250000.0)
	var settled := guidance.compute(250000.0, target_speed, 0.0, 100000.0, 2000000.0)
	_check(bool(settled.complete), "Guidance recognises near-circular target conditions")
	var tli_guidance = Guidance.new()
	tli_guidance.configure_from_step({"target_altitude_m": 185000.0, "target_horizontal_speed_m_s": 10850.0, "velocity_gain": 0.035})
	var tli_command = tli_guidance.compute(185000.0, 7800.0, 0.0, 175000.0, 920000.0)
	_check(is_equal_approx(tli_guidance.target_horizontal_speed_m_s, 10850.0), "Apollo TLI target velocity is retained from the mission profile")
	_check(is_equal_approx(float(tli_command.pitch_rad), PI * 0.5), "Translunar injection commands a prograde tangential burn rather than circular-orbit altitude hold")
	_check(float(tli_command.throttle) > 0.0 and float(tli_command.throttle) <= 1.0, "Translunar injection produces a bounded positive burn command")
	var tli_complete = tli_guidance.compute(185000.0, 10850.0, 150.0, 120000.0, 920000.0)
	_check(bool(tli_complete.complete), "TLI guidance completes on injection velocity without requiring a circular orbit")
	var partial_guidance = Guidance.new()
	partial_guidance.configure_from_step({"target_altitude_m": 174161.0, "target_horizontal_speed_m_s": 6980.0, "prograde_transfer": false})
	var partial_command = partial_guidance.compute(185000.0, 1676.0, 799.0, 680000.0, 5150000.0)
	_check(not partial_guidance.prograde_transfer, "S-II partial insertion selects altitude-hold mode rather than TLI mode")
	_check(is_equal_approx(float(partial_command.pitch_rad), PI * 0.5), "S-II guidance saturates at horizontal attitude instead of commanding below-horizon thrust when radial demand is negative")
	_check(not bool(partial_command.complete), "Partial insertion waits for target speed and near-circular vertical conditions")
	_check(partial_command.has("requested_radial_thrust_acceleration_m_s2"), "Partial insertion reports its raw requested radial thrust acceleration")
	_check(partial_command.has("applied_radial_thrust_acceleration_m_s2"), "Partial insertion reports its physically applied radial thrust acceleration")
	_check(float(partial_command.requested_radial_thrust_acceleration_m_s2) < 0.0, "High vertical-speed state exposes the infeasible negative radial demand")
	_check(is_equal_approx(float(partial_command.applied_radial_thrust_acceleration_m_s2), 0.0), "Infeasible negative radial demand is clamped to zero applied radial thrust")
	_check(bool(partial_command.requires_retrograde_radial_thrust) and bool(partial_command.radial_thrust_saturated), "Partial insertion flags radial-thrust saturation while preserving the raw diagnostic")
	_check(float(partial_command.pitch_rad) >= 0.0 and float(partial_command.pitch_rad) <= PI * 0.5, "Powered ascent pitch remains within the upper thrust hemisphere")
	var ivb_guidance = Guidance.new()
	ivb_guidance.configure_from_step({"target_altitude_m": 172914.0, "velocity_gain": 0.035})
	var ivb_recovery_command = ivb_guidance.compute(82246.8, 6166.1, -110.9, 170000.0, 920000.0)
	var ivb_maximum_acceleration := 920000.0 / 170000.0
	_check(float(ivb_recovery_command.applied_radial_thrust_acceleration_m_s2) > 5.0, "S-IVB orbit recovery prioritises radial acceleration while below target altitude and descending")
	_check(float(ivb_recovery_command.applied_horizontal_acceleration_m_s2) < 0.001, "S-IVB does not spend unavailable thrust on horizontal speed while radial demand saturates the engine")
	_check(float(ivb_recovery_command.applied_radial_thrust_acceleration_m_s2) <= ivb_maximum_acceleration + 0.001, "Radial-priority allocation never exceeds available engine acceleration")
	_check(float(ivb_recovery_command.throttle) <= 1.0 and is_equal_approx(float(ivb_recovery_command.throttle), 1.0), "S-IVB uses bounded full thrust when radial recovery demand exceeds available acceleration")
	var apollo16_plan = FlightPlanModel.new()
	apollo16_plan.configure_saturn_v_apollo16_lunar_mission()
	var restored_apollo16_plan = FlightPlanModel.new()
	_check(restored_apollo16_plan.from_dict(apollo16_plan.to_dict()), "Apollo 16 plan validation accepts the S-II partial orbital speed target")
	if failures.is_empty():
		print("ORBITAL_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ORBITAL_GUIDANCE_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
