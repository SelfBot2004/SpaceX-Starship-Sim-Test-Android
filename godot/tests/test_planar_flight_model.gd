extends SceneTree

const State = preload("res://scripts/planar_flight_state.gd")
const Model = preload("res://scripts/planar_flight_model.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_test_gravity_and_thrust()
	_test_drag_opposes_relative_motion()
	_test_propellant_mass_flow()
	_test_empty_tank_removes_thrust()
	_test_attitude_rate_is_bounded()
	_test_visual_roll_is_not_physical()
	_test_repeatable_integration()
	if failures.is_empty():
		print("PASS: all planar flight-model tests passed.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _new_state() -> PlanarFlightState:
	var state: PlanarFlightState = State.new()
	state.dry_mass_kg = 1000.0
	state.propellant_mass_kg = 100.0
	state.mass_kg = 1100.0
	state.position_m = Vector2(0.0, 1000.0)
	return state

func _test_gravity_and_thrust() -> void:
	var falling := _new_state()
	Model.step(falling, {"gravity_m_s2": 9.81}, 1.0 / 60.0)
	_expect(falling.velocity_m_s.y < 0.0, "Gravity must accelerate the vehicle toward lower altitude.")
	var powered := _new_state()
	Model.step(powered, {"gravity_m_s2": 9.81, "thrust_n": 20000.0, "throttle": 1.0, "specific_impulse_s": 300.0}, 1.0 / 60.0)
	_expect(powered.velocity_m_s.y > 0.0, "Thrust greater than weight must accelerate the vehicle upward.")

func _test_drag_opposes_relative_motion() -> void:
	var state := _new_state()
	state.velocity_m_s = Vector2(100.0, 0.0)
	var initial_speed := state.velocity_m_s.length()
	Model.step(state, {"gravity_m_s2": 0.0, "drag_coefficient": 0.5, "reference_area_m2": 10.0}, 1.0 / 60.0)
	_expect(state.velocity_m_s.x < initial_speed, "Aerodynamic drag must oppose air-relative velocity.")

func _test_propellant_mass_flow() -> void:
	var state := _new_state()
	Model.step(state, {"gravity_m_s2": 0.0, "thrust_n": 100000.0, "throttle": 1.0, "specific_impulse_s": 300.0}, 0.1)
	_expect(state.propellant_mass_kg < 100.0, "Positive thrust with propellant must consume propellant.")
	_expect(state.mass_kg < 1100.0 and state.mass_kg >= state.dry_mass_kg, "Vehicle mass must track consumed propellant without falling below dry mass.")

func _test_empty_tank_removes_thrust() -> void:
	var state := _new_state()
	state.propellant_mass_kg = 0.0
	state.mass_kg = state.dry_mass_kg
	Model.step(state, {"gravity_m_s2": 0.0, "thrust_n": 100000.0, "throttle": 1.0, "specific_impulse_s": 300.0}, 1.0 / 60.0)
	_expect(state.velocity_m_s.length() < 0.000001, "An empty tank must not produce thrust.")

func _test_attitude_rate_is_bounded() -> void:
	var state := _new_state()
	Model.step(state, {"gravity_m_s2": 0.0, "max_attitude_rate_rad_s": 0.2, "max_angular_acceleration_rad_s2": 0.5, "attitude_command": 1.0}, 1.0 / 60.0)
	_expect(absf(state.angular_velocity_rad_s) <= 0.2, "Attitude rate must remain within the configured control limit.")
	_expect(absf(state.attitude_rad) < 0.01, "Attitude response must be bounded during one fixed step.")

func _test_visual_roll_is_not_physical() -> void:
	var first := _new_state()
	var second := _new_state()
	second.visual_axial_roll_rad = 2.4
	var inputs := {"gravity_m_s2": 9.81, "thrust_n": 15000.0, "throttle": 0.7, "specific_impulse_s": 300.0}
	Model.step(first, inputs, 1.0 / 60.0)
	Model.step(second, inputs, 1.0 / 60.0)
	_expect(first.position_m.is_equal_approx(second.position_m), "Visual axial roll must not alter planar position.")
	_expect(first.velocity_m_s.is_equal_approx(second.velocity_m_s), "Visual axial roll must not alter planar velocity.")

func _test_repeatable_integration() -> void:
	var first := _new_state()
	var second := Model.clone_state(first)
	var inputs := {"gravity_m_s2": 9.81, "thrust_n": 16000.0, "throttle": 0.8, "specific_impulse_s": 320.0}
	for _i in range(120):
		Model.step(first, inputs, 1.0 / 60.0)
		Model.step(second, inputs, 1.0 / 60.0)
	_expect(first.position_m.is_equal_approx(second.position_m), "Identical fixed-step inputs must produce repeatable position.")
	_expect(first.velocity_m_s.is_equal_approx(second.velocity_m_s), "Identical fixed-step inputs must produce repeatable velocity.")
