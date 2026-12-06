extends SceneTree

const FlightModel = preload("res://scripts/flight_model.gd")
var failures: Array[String] = []


func _initialize() -> void:
	_test_air_density()
	_test_drag()
	_test_bellyflop_atmosphere()
	_test_thrust()
	_test_vertical_acceleration()
	_test_vertical_hold()
	_test_mass_flow()
	_test_vertical_controller()
	_test_landing_profile()
	_test_atmospheric_wind()
	_test_atmosphere_state()
	_test_convective_heating()
	if failures.is_empty():
		print("PASS: all flight-model tests passed.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _test_air_density() -> void:
	_expect(is_equal_approx(FlightModel.air_density(0.0), 1.225), "Sea-level density baseline must be 1.225 kg/m^3.")
	_expect(FlightModel.air_density(8500.0) < FlightModel.air_density(0.0), "Density must decrease with altitude.")
	_expect(is_equal_approx(FlightModel.air_density(-100.0), 1.225), "Negative altitude should clamp to sea-level density.")


func _test_drag() -> void:
	var drag_at_100 := FlightModel.drag_magnitude(100.0, 0.0, 0.5, 10.0)
	var drag_at_200 := FlightModel.drag_magnitude(200.0, 0.0, 0.5, 10.0)
	_expect(is_equal_approx(drag_at_200, drag_at_100 * 4.0), "Quadratic drag must scale with speed squared.")
	_expect(is_equal_approx(FlightModel.drag_magnitude(0.0, 0.0, 0.5, 10.0), 0.0), "Zero speed must produce zero drag.")


func _test_bellyflop_atmosphere() -> void:
	var density_at_6km := FlightModel.air_density(6000.0)
	_expect(density_at_6km > 0.55 and density_at_6km < 0.65, "Standard atmosphere density at 6 km should be about 0.61 kg/m^3.")
	var descent_velocity := Vector3(0.0,-100.0,0.0)
	var bellyflop_drag := FlightModel.aerodynamic_drag_force(descent_velocity,6000.0,1.05,420.0)
	_expect(bellyflop_drag.y > 0.0, "Broadside bellyflop drag must act upward against a downward descent.")
	_expect(bellyflop_drag.length() > 1000000.0, "A broadside ship at 100 m/s in the 6 km atmosphere should experience substantial deceleration.")
	_expect(FlightModel.dynamic_pressure(100.0,6000.0) > 2500.0, "Atmospheric dynamic pressure should remain meaningful at the 6 km test altitude.")


func _test_thrust() -> void:
	_expect(is_equal_approx(FlightModel.total_thrust(6, 2250000.0, 1.0), 13500000.0), "Six engines at full throttle must sum correctly.")
	_expect(is_equal_approx(FlightModel.total_thrust(5, 2250000.0, 1.0), 11250000.0), "Engine-out thrust must remove one engine's contribution.")
	_expect(is_equal_approx(FlightModel.total_thrust(6, 2250000.0, 0.5), 6750000.0), "Throttle scaling must be linear in this prototype model.")
	_expect(is_equal_approx(FlightModel.total_thrust(6, 2250000.0, 2.0), 13500000.0), "Throttle commands must clamp to 100 percent.")


func _test_vertical_acceleration() -> void:
	_expect(FlightModel.vertical_acceleration(12000000.0, 1000000.0) > 0.0, "Thrust-to-weight above one must accelerate upward.")
	_expect(FlightModel.vertical_acceleration(9000000.0, 1000000.0) < 0.0, "Thrust-to-weight below one must not lift off.")


func _test_vertical_hold() -> void:
	var stable := FlightModel.vertical_hold_torque(Vector3.UP, Vector3.ZERO, 10.0, 5.0)
	_expect(stable.length() < 0.0001, "Vertical hold must command no torque when upright and stationary.")
	var correcting := FlightModel.vertical_hold_torque(Vector3.RIGHT, Vector3.ZERO, 10.0, 5.0)
	_expect(correcting.length() > 0.0, "Vertical hold must command a correction when tilted.")


func _test_mass_flow() -> void:
	var flow := FlightModel.mass_flow_rate(3300000.0, 330.0)
	_expect(is_equal_approx(flow, 3300000.0 / (330.0 * 9.80665)), "Mass flow must follow thrust divided by Isp and standard gravity.")
	_expect(is_equal_approx(FlightModel.mass_flow_rate(0.0, 330.0), 0.0), "Zero thrust must consume no propellant.")
	_expect(is_equal_approx(FlightModel.mass_flow_rate(3300000.0, 0.0), 3300000.0 / (0.001 * 9.80665)), "Invalid Isp must be bounded away from division by zero.")


func _test_vertical_controller() -> void:
	var hover_throttle := FlightModel.vertical_controller_throttle(1000000.0, 9.81, 0.0, 20000000.0)
	_expect(hover_throttle > 0.48 and hover_throttle < 0.50, "Hover throttle should approximately balance weight.")
	var upward_throttle := FlightModel.vertical_controller_throttle(1000000.0, 9.81, 2.0, 20000000.0)
	_expect(upward_throttle > hover_throttle, "Positive vertical acceleration should request more thrust.")
	var saturated := FlightModel.vertical_controller_throttle(1000000.0, 9.81, 20.0, 1000000.0)
	_expect(is_equal_approx(saturated, 1.0), "Vertical controller must saturate at full throttle when thrust is insufficient.")


func _test_landing_profile() -> void:
	var high_descent := FlightModel.landing_descent_speed(200.0, 6.0, 0.8, 100.0)
	var flare_descent := FlightModel.landing_descent_speed(50.0, 6.0, 0.8, 100.0)
	var touchdown_descent := FlightModel.landing_descent_speed(0.0, 6.0, 0.8, 100.0)
	_expect(is_equal_approx(high_descent, -6.0), "High-altitude landing target should use terminal descent speed.")
	_expect(flare_descent > high_descent and flare_descent < touchdown_descent, "Landing flare should progressively reduce target descent speed.")
	_expect(is_equal_approx(touchdown_descent, -0.8), "Touchdown target speed should be gentle.")


func _test_atmospheric_wind() -> void:
	var calm := FlightModel.atmospheric_wind_velocity(0.0, 90.0)
	var crosswind := FlightModel.atmospheric_wind_velocity(10.0, 90.0)
	_expect(calm.length() < 0.0001, "Zero wind speed should produce a zero wind vector.")
	_expect(is_equal_approx(crosswind.length(), 10.0), "Wind vector magnitude should match the configured speed.")


func _test_atmosphere_state() -> void:
	var sea := FlightModel.atmosphere_state(0.0)
	var high := FlightModel.atmosphere_state(11000.0)
	_expect(is_equal_approx(float(sea.temperature_k),288.15),"Sea-level atmosphere temperature should match the ISA reference.")
	_expect(float(high.temperature_k) < float(sea.temperature_k),"Tropospheric temperature must decrease with altitude.")
	_expect(float(high.pressure_pa) < float(sea.pressure_pa),"Atmospheric pressure must decrease with altitude.")
	_expect(float(sea.speed_of_sound_m_s) > 330.0 and float(sea.speed_of_sound_m_s) < 350.0,"Sea-level speed of sound should be physically plausible.")


func _test_convective_heating() -> void:
	var slow := FlightModel.convective_heat_flux(1000.0,0.1,4.5)
	var fast := FlightModel.convective_heat_flux(2000.0,0.1,4.5)
	_expect(fast > slow*7.9 and fast < slow*8.1,"Stagnation heating proxy should scale approximately with speed cubed.")
	_expect(is_equal_approx(FlightModel.convective_heat_flux(1000.0,0.0),0.0),"No atmosphere should produce no convective heating.")
