extends SceneTree

const StateScript = preload("res://scripts/planar_flight_state.gd")
const GuidanceScript = preload("res://scripts/starship_return_autopilot.gd")

func _initialize() -> void:
	var state: PlanarFlightState = StateScript.new()
	state.dry_mass_kg = 100000.0
	state.propellant_mass_kg = 30000.0
	state.reset()
	state.position_m = Vector2(12000.0, 30000.0)
	state.velocity_m_s = Vector2(-900.0, -650.0)
	var guidance: StarshipReturnAutopilot = GuidanceScript.new()
	if not guidance.start(0.0, 35.0):
		push_error("Starship return guidance must start from an idle state.")
		quit(1)
		return
	var env := {
		"gravity_m_s2": 9.81,
		"density_kg_m3": 0.08,
		"dynamic_pressure_pa": 25000.0,
		"tower_available": true,
		"chopsticks_ready": true,
		"available_engines": 3,
		"thrust_per_engine_n": 900000.0,
		"specific_impulse_s": 330.0,
		"minimum_landing_reserve_kg": 5000.0
	}
	var first := guidance.update(state, env, 1.0 / 60.0)
	_expect(first.phase == GuidanceScript.PHASE_ENTRY_ATTITUDE, "Return begins with controlled entry attitude.")
	_expect(first.flap_commands_rad.size() == 4, "Guidance must emit four independent flap commands.")
	state.attitude_rad = PI * 0.5
	var belly := guidance.update(state, env, 1.0 / 60.0)
	_expect(belly.phase == GuidanceScript.PHASE_BELLYFLOP, "Entry attitude confirmation transitions to belly-flop.")
	state.position_m.y = 1300.0
	var start := guidance.update(state, env, 1.0 / 60.0)
	_expect(start.phase == GuidanceScript.PHASE_ENGINE_START and start.engine_start_request, "Low-altitude approach requests engine relight before flip.")
	var unconfirmed := guidance.update(state, env, 1.0 / 60.0)
	_expect(unconfirmed.phase == GuidanceScript.PHASE_ENGINE_START, "Vehicle must not flip before engine start confirmation.")
	env["engine_start_confirmed"] = true
	state.attitude_rad = PI * 0.5
	var flip := guidance.update(state, env, 1.0 / 60.0)
	_expect(flip.phase == GuidanceScript.PHASE_LANDING_FLIP, "Confirmed landing thrust permits the flip phase.")
	state.attitude_rad = 0.0
	state.angular_velocity_rad_s = 0.0
	var burn := guidance.update(state, env, 1.0 / 60.0)
	_expect(burn.phase in [GuidanceScript.PHASE_LANDING_BURN, GuidanceScript.PHASE_TOWER_ALIGNMENT], "Vertical attitude completion transitions to powered landing guidance.")
	_expect(float(burn.throttle) >= 0.0 and int(burn.engine_count) > 0, "Landing burn must issue bounded throttle and engine selection.")
	var no_tower := GuidanceScript.new()
	no_tower.start(0.0, 35.0)
	var blocked := no_tower.update(state, {"tower_available": false, "chopsticks_ready": false, "available_engines": 3, "thrust_per_engine_n": 900000.0}, 1.0 / 60.0)
	_expect(blocked.phase == GuidanceScript.PHASE_ENTRY_ATTITUDE, "A tower check is deferred until a landing commit phase.")
	state.position_m.y = 1300.0
	no_tower.phase = GuidanceScript.PHASE_ENGINE_START
	blocked = no_tower.update(state, {"tower_available": false, "chopsticks_ready": false, "available_engines": 3, "thrust_per_engine_n": 900000.0}, 1.0 / 60.0)
	_expect(blocked.phase == GuidanceScript.PHASE_ABORTED, "Unavailable catch tower must abort a committed catch approach.")
	var capture_guidance: StarshipReturnAutopilot = GuidanceScript.new()
	capture_guidance.start(0.0, 35.0)
	capture_guidance.phase = GuidanceScript.PHASE_CAPTURE_PENDING
	state.position_m = Vector2(0.0, 35.0)
	state.velocity_m_s = Vector2.ZERO
	state.attitude_rad = 0.0
	state.angular_velocity_rad_s = 0.0
	var capture_env := {
		"gravity_m_s2": 9.81,
		"tower_available": true,
		"chopsticks_ready": true,
		"available_engines": 3,
		"thrust_per_engine_n": 2000000.0,
		"engine_start_confirmed": true,
		"capture_position_tolerance_m": 0.8,
		"capture_speed_limit_m_s": 0.5
	}
	var capture := capture_guidance.update(state, capture_env, 1.0 / 60.0)
	_expect(capture.capture_request and capture.capture_permitted, "Aligned, stable vehicle may request tower capture.")
	state.velocity_m_s.x = 2.0
	capture = capture_guidance.update(state, capture_env, 1.0 / 60.0)
	_expect(not capture.capture_request, "Excessive lateral speed must inhibit tower capture.")
	state.velocity_m_s = Vector2.ZERO
	capture_env["capture_confirmed"] = true
	capture = capture_guidance.update(state, capture_env, 1.0 / 60.0)
	_expect(capture.phase == GuidanceScript.PHASE_CAPTURED, "Mission completes only after tower confirms an interlocked capture.")
	var pressure_guidance: StarshipReturnAutopilot = GuidanceScript.new()
	pressure_guidance.start(0.0, 35.0)
	var pressure_abort := pressure_guidance.update(state, {"dynamic_pressure_pa": 90000.0}, 1.0 / 60.0)
	_expect(pressure_abort.phase == GuidanceScript.PHASE_ABORTED, "Excessive dynamic pressure must abort the return profile.")
	if failures.is_empty():
		print("PASS: Starship return phase sequencing, relight interlock, flap commands and tower readiness gates.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

var failures: Array[String] = []

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
