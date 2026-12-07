extends SceneTree

const FlightModel = preload("res://scripts/flight_model.gd")
var failures: Array[String] = []


func _initialize() -> void:
	_test_air_density()
	_test_drag()
	_test_bellyflop_atmosphere()
	_test_thrust()
	_test_engine_pressure_interpolation()
	_test_vertical_acceleration()
	_test_vertical_hold()
	_test_mass_flow()
	_test_vertical_controller()
	_test_landing_profile()
	_test_atmospheric_wind()
	_test_atmosphere_state()
	_test_atmosphere_profile_bounds()
	_test_convective_heating()
	_test_heating_parameter_sensitivity()
	_test_dynamic_response_helpers()
	_test_variable_mass_properties()
	_test_heat_damage_accumulation()
	_test_structural_overload_damage()
	_test_aerodynamic_coefficient_tables()
	_test_separate_tank_mass_properties()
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


func _test_engine_pressure_interpolation() -> void:
	var sea_level := FlightModel.pressure_interpolated_engine_thrust(2.45e6,2.70e6,101325.0)
	var half_pressure := FlightModel.pressure_interpolated_engine_thrust(2.45e6,2.70e6,50662.5)
	var vacuum := FlightModel.pressure_interpolated_engine_thrust(2.45e6,2.70e6,0.0)
	_expect(is_equal_approx(sea_level,2.45e6),"Sea-level pressure should retain the published sea-level thrust endpoint.")
	_expect(is_equal_approx(half_pressure,2.575e6),"Ambient pressure interpolation should remain bounded between the two headline endpoints.")
	_expect(is_equal_approx(vacuum,2.70e6),"Vacuum should reach the published vacuum thrust endpoint.")
	_expect(is_equal_approx(FlightModel.pressure_interpolated_engine_thrust(2.45e6,2.70e6,200000.0),2.45e6),"Pressure above sea level must clamp to the sea-level endpoint.")
	_expect(is_equal_approx(FlightModel.pressure_interpolated_engine_thrust(2.45e6,2.70e6,-1.0),2.70e6),"Negative ambient pressure must clamp to the vacuum endpoint.")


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


func _test_atmosphere_profile_bounds() -> void:
	var sea := FlightModel.atmosphere_state(0.0)
	var six_km := FlightModel.atmosphere_state(6000.0)
	var tropopause := FlightModel.atmosphere_state(11000.0)
	var stratosphere := FlightModel.atmosphere_state(20000.0)
	var upper := FlightModel.atmosphere_state(80000.0)
	_expect(float(sea.density_kg_m3) > float(six_km.density_kg_m3) and float(six_km.density_kg_m3) > float(tropopause.density_kg_m3),"Density must decrease monotonically through the troposphere.")
	_expect(is_equal_approx(float(tropopause.temperature_k),216.65),"The simplified ISA profile must reach its 11 km tropopause temperature.")
	_expect(is_equal_approx(float(stratosphere.temperature_k),216.65),"The current simplified lower-stratosphere isothermal layer must remain stable through 20 km.")
	_expect(float(upper.density_kg_m3) > 0.0 and float(upper.density_kg_m3) < float(stratosphere.density_kg_m3),"Upper-atmosphere density must remain positive and lower than at 20 km.")
	_expect(float(upper.pressure_pa) > 0.0 and float(upper.pressure_pa) < float(stratosphere.pressure_pa),"Upper-atmosphere pressure must remain finite and decrease with altitude.")
	var custom := FlightModel.atmosphere_state(0.0,1.0,5000.0)
	_expect(is_equal_approx(float(custom.density_kg_m3),1.0),"Custom sea-level density must be honoured.")
	_expect(is_equal_approx(float(custom.pressure_pa),1.0*287.05*288.15),"Pressure must be derived consistently from density, gas constant and temperature.")
	_expect(float(FlightModel.atmosphere_state(5000.0,1.0,5000.0).density_kg_m3) < 1.0,"Custom scale height must affect density at altitude.")


func _test_convective_heating() -> void:
	var slow := FlightModel.convective_heat_flux(1000.0,0.1,4.5)
	var fast := FlightModel.convective_heat_flux(2000.0,0.1,4.5)
	_expect(fast > slow*7.9 and fast < slow*8.1,"Stagnation heating proxy should scale approximately with speed cubed.")
	_expect(is_equal_approx(FlightModel.convective_heat_flux(1000.0,0.0),0.0),"No atmosphere should produce no convective heating.")


func _test_heating_parameter_sensitivity() -> void:
	var baseline := FlightModel.convective_heat_flux(1500.0,0.1,4.5)
	var denser := FlightModel.convective_heat_flux(1500.0,0.4,4.5)
	var larger_nose := FlightModel.convective_heat_flux(1500.0,0.1,18.0)
	_expect(denser > baseline*1.99 and denser < baseline*2.01,"Heating proxy must scale with the square root of atmospheric density.")
	_expect(larger_nose < baseline*0.51 and larger_nose > baseline*0.49,"Heating proxy must scale inversely with the square root of nose radius.")
	_expect(is_equal_approx(FlightModel.convective_heat_flux(-100.0,0.1,4.5),0.0),"Negative speed must be clamped to zero heating.")
	_expect(FlightModel.convective_heat_flux(1500.0,0.1,0.0) > 0.0,"Nose radius must be bounded away from zero.")


func _test_dynamic_response_helpers() -> void:
	var spooling := FlightModel.engine_throttle_step(0.0,1.0,0.2,1.8,2.6)
	_expect(is_equal_approx(spooling,0.36), "Engine throttle must spool at the configured finite rate, not jump instantly.")
	var spooling_down := FlightModel.engine_throttle_step(spooling,0.0,0.1,1.8,2.6)
	_expect(spooling_down < spooling and spooling_down > 0.0, "Engine shutdown must ramp down at its own finite rate.")
	_expect(is_equal_approx(FlightModel.gimbal_step(0.0,0.2,0.1,0.5),0.05), "Gimbal actuator movement must respect its rate limit.")
	_expect(is_equal_approx(FlightModel.rate_limit(0.4,0.0,2.0,0.1),0.2), "Rate limiter must move toward the target without overshoot.")


func _test_variable_mass_properties() -> void:
	var full := FlightModel.combined_mass_properties(120000.0,450000.0,-2.5,1.8)
	var depleted := FlightModel.combined_mass_properties(120000.0,100000.0,-2.5,1.8)
	_expect(is_equal_approx(float(full.mass_kg),570000.0), "Combined mass must conserve dry mass plus propellant.")
	_expect(float(depleted.mass_kg) < float(full.mass_kg), "Vehicle mass must fall as propellant is consumed.")
	_expect(float(depleted.center_of_mass_y_m) < float(full.center_of_mass_y_m), "Centre of mass must move toward the dry-vehicle centroid as propellant is depleted.")
	var inertia: Vector3 = full.inertia_kg_m2
	_expect(inertia.x > 0.0 and inertia.y > 0.0 and inertia.z > 0.0, "All principal inertia terms must remain positive.")
	_expect(is_finite(inertia.x) and is_finite(inertia.y) and is_finite(inertia.z), "Mass-property inertia must remain finite.")


func _test_heat_damage_accumulation() -> void:
	var unchanged := FlightModel.heat_damage_step(0.2,1600.0,1750.0,10.0,1.0/180000.0)
	var damaged := FlightModel.heat_damage_step(0.2,1900.0,1750.0,10.0,1.0/180000.0)
	_expect(is_equal_approx(unchanged,0.2), "TPS damage must not accumulate below its configured threshold.")
	_expect(damaged > unchanged and damaged <= 1.0, "TPS damage must accumulate above the configured threshold and remain bounded.")


func _test_structural_overload_damage() -> void:
	var below_limit := FlightModel.overload_damage_step(0.2,0.8,10.0,0.04)
	var overloaded := FlightModel.overload_damage_step(0.2,1.5,10.0,0.04)
	_expect(is_equal_approx(below_limit,0.2), "Structural damage must not accumulate below the configured load envelope.")
	_expect(is_equal_approx(overloaded,0.4), "Structural overload damage must accumulate deterministically above the load envelope.")
	_expect(is_equal_approx(FlightModel.overload_damage_step(0.99,3.0,100.0,0.04),1.0), "Structural damage must saturate at complete failure.")


func _test_aerodynamic_coefficient_tables() -> void:
	_expect(is_equal_approx(FlightModel.mach_drag_multiplier(0.5),1.0),"Subsonic drag multiplier should remain at its baseline.")
	_expect(FlightModel.mach_drag_multiplier(1.0) > FlightModel.mach_drag_multiplier(0.8),"The provisional transonic curve must model a drag rise near Mach 1.")
	_expect(FlightModel.mach_drag_multiplier(5.0) < FlightModel.mach_drag_multiplier(1.0),"The provisional supersonic drag curve should relax after the transonic rise.")
	_expect(is_equal_approx(FlightModel.lift_coefficient_from_aoa(0.0),0.0),"Aligned flow must produce zero body lift.")
	_expect(FlightModel.lift_coefficient_from_aoa(deg_to_rad(20.0)) > FlightModel.lift_coefficient_from_aoa(deg_to_rad(5.0)),"Body lift must increase through the attached-flow angle range.")
	_expect(is_equal_approx(FlightModel.lift_coefficient_from_aoa(PI*0.5),0.0),"Broadside flow must not produce a false axial body-lift coefficient.")


func _test_separate_tank_mass_properties() -> void:
	var full := FlightModel.tank_mass_properties(120000.0,352350.0,97650.0,-2.5,6.5,-10.5)
	var oxidizer_only := FlightModel.tank_mass_properties(120000.0,100000.0,0.0,-2.5,2.25,-10.5)
	var full_inertia: Vector3 = full.inertia_kg_m2
	var depleted_inertia: Vector3 = oxidizer_only.inertia_kg_m2
	_expect(is_equal_approx(float(full.mass_kg),570000.0),"Separate-tank mass properties must conserve dry, oxidizer and fuel mass.")
	_expect(is_finite(float(full.center_of_mass_y_m)) and float(full.center_of_mass_y_m) > -20.0 and float(full.center_of_mass_y_m) < 20.0,"Separate-tank centre of mass must remain within the vehicle envelope.")
	_expect(full_inertia.x > 0.0 and full_inertia.y > 0.0 and full_inertia.z > 0.0,"Separate tank inertia tensor must remain positive.")
	_expect(depleted_inertia.x != full_inertia.x and depleted_inertia.y != full_inertia.y,"Independent tank depletion must alter vehicle inertia.")
	var offset := FlightModel.tank_mass_properties(120000.0,352350.0,97650.0,-2.5,6.5,-10.5,4.5,52.1,17.0,17.0,0.5,-0.25)
	_expect(absf(float(offset.center_of_mass_x_m)) > 0.0 and absf(float(offset.center_of_mass_z_m)) > 0.0,"Tank slosh offset must shift the combined vehicle centre of mass.")
