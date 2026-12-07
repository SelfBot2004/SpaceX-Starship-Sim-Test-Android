extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const PropellantSystem = preload("res://scripts/propellant_system.gd")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame
	await physics_frame

	_expect(vehicle.engine_actual_throttle.size() == 6, "All six Ship engines must have independent actual-throttle state.")
	_expect(vehicle.engine_start_elapsed_s.size() == 6, "All six engines must have independent ignition timers.")
	_expect(vehicle.engine_health_fraction.size() == 6, "All six engines must have independent health state.")
	_expect(vehicle.tps_zone_temperatures_k.size() == 4 and vehicle.tps_zone_damage_fractions.size() == 4,"TPS thermal model must track four independent surface zones.")
	vehicle.convective_heat_flux_w_m2 = 100000000.0
	vehicle.space_thermal_flux_w_m2 = 0.0
	vehicle._step_tps_thermal_zones(1.0,288.15)
	_expect(vehicle.tps_zone_temperatures_k[0] > vehicle.tps_zone_temperatures_k[2],"Nose and windward TPS zones must heat more rapidly than the leeward zone.")
	vehicle.tps_zone_damage_fractions[3] = 0.8
	_expect(vehicle.get_flap_thermal_authority() < 1.0,"TPS and hinge damage must reduce flap actuator authority.")
	vehicle.tps_zone_temperatures_k = [290.0,290.0,290.0,290.0]
	vehicle.tps_zone_damage_fractions = [0.0,0.0,0.0,0.0]
	vehicle.tps_surface_temperature_k = 290.0
	vehicle.tps_damage_fraction = 0.0
	_expect(vehicle.get_engine_specific_impulse_s(3) > vehicle.get_engine_specific_impulse_s(0),"Vacuum and sea-level engine classes must use separate configured Isp values.")

	var slosh := PropellantSystem.slosh_offset_step(Vector2.ZERO,Vector2(9.80665,-9.80665),10.0,0.5,1.0)
	_expect(slosh.length() <= 0.5 and slosh.length() > 0.0,"Lateral tank slosh offset must respond to acceleration and remain bounded.")

	var initial_oxidizer := vehicle.oxidizer_remaining_kg
	var initial_fuel := vehicle.fuel_remaining_kg
	_expect(is_equal_approx(initial_oxidizer+initial_fuel,vehicle.initial_propellant_kg),"Separate oxidizer and fuel tanks must conserve total initial propellant.")
	_expect(initial_oxidizer > initial_fuel*3.0,"Tank split must retain the configured oxidizer-rich mixture.")
	var full_tank_centroid := vehicle.propellant_center_of_mass_local.y
	vehicle.oxidizer_remaining_kg *= 0.5
	vehicle.fuel_remaining_kg *= 0.5
	vehicle.propellant_remaining_kg = vehicle.oxidizer_remaining_kg+vehicle.fuel_remaining_kg
	vehicle._update_propellant_geometry()
	_expect(not is_equal_approx(vehicle.propellant_center_of_mass_local.y,full_tank_centroid),"Tank liquid centroids must move as fill levels fall.")
	vehicle._reset_propellant_system()
	vehicle._sync_mass_properties()
	var pressure_before := vehicle.oxidizer_tank_pressure_pa
	vehicle._step_propellant_system(5000.0,1.0)
	_expect(vehicle.oxidizer_remaining_kg < initial_oxidizer,"Engine burn must draw from the oxidizer tank.")
	_expect(vehicle.fuel_remaining_kg < initial_fuel,"Engine burn must draw from the fuel tank.")
	_expect(vehicle.oxidizer_tank_pressure_pa <= pressure_before,"Propellant draw must not increase tank pressure without pressurant recovery.")
	_expect(vehicle.get_propellant_feed_pressure_fraction() >= 0.0 and vehicle.get_propellant_feed_pressure_fraction() <= 1.0,"Feed pressure authority must remain bounded.")
	vehicle.oxidizer_tank_pressure_pa = vehicle.tank_minimum_feed_pressure_pa
	vehicle.fuel_tank_pressure_pa = vehicle.tank_minimum_feed_pressure_pa
	_expect(is_equal_approx(vehicle.get_propellant_feed_pressure_fraction(),0.0),"Insufficient tank pressure must remove available engine thrust.")
	vehicle.oxidizer_tank_pressure_pa = vehicle.tank_nominal_pressure_pa
	vehicle.fuel_tank_pressure_pa = vehicle.tank_nominal_pressure_pa
	vehicle._step_propellant_system(0.0,1.0)
	_expect(vehicle.propellant_center_of_mass_local.y > -20.0 and vehicle.propellant_center_of_mass_local.y < 20.0,"Tank centroid must remain inside the vehicle envelope.")

	for i in range(vehicle.engine_running.size()):
		vehicle.engine_running[i] = i == 0
	vehicle.throttle_command = 0.5
	vehicle._step_engine_transients(0.05)
	_expect(is_equal_approx(vehicle.engine_actual_throttle[0],0.0), "Engine must observe the ignition delay before producing thrust.")
	vehicle._step_engine_transients(0.05)
	_expect(vehicle.engine_actual_throttle[0] > 0.0 and vehicle.engine_actual_throttle[0] < 0.5, "Engine must spool up progressively after ignition.")
	_expect(vehicle.get_current_propellant_flow_kg_s() > 0.0,"Actual per-engine thrust and engine-class Isp must produce positive propellant flow.")
	vehicle.pitch_command = 1.0
	vehicle._step_engine_transients(0.1)
	_expect(vehicle.engine_gimbal_pitch_actual[0] > 0.0, "Engine gimbal must respond to the pitch command.")
	_expect(vehicle.engine_gimbal_pitch_actual[0] < deg_to_rad(8.0), "Engine gimbal must not teleport to its commanded limit.")
	vehicle._step_flap_actuators(0.1)
	_expect(vehicle.current_flap_deflections[0] > 0.0, "Aerodynamic flap actuators must respond to the attitude command.")
	_expect(vehicle.current_flap_deflections[0] < deg_to_rad(30.0), "Aerodynamic flap deflection must respect the actuator rate limit.")
	vehicle.shutdown_all_engines()
	_expect(vehicle.engine_restart_cooldown_remaining_s[0] > 0.0,"Engine shutdown must arm an individual restart cooldown.")
	_expect(not vehicle.set_engine_running(0,true),"An engine must not restart while its cooldown is active.")
	vehicle._step_engine_transients(0.4)
	_expect(is_equal_approx(vehicle.engine_restart_cooldown_remaining_s[0],0.0),"Restart cooldown must expire after its configured interval.")
	_expect(vehicle.set_engine_running(0,true),"A healthy engine may restart after its cooldown expires.")
	vehicle.throttle_command = 0.5
	vehicle._step_engine_transients(0.05)
	_expect(is_equal_approx(vehicle.engine_actual_throttle[0],0.0),"A restarted engine must still observe its ignition delay.")
	vehicle._step_engine_transients(0.05)
	_expect(vehicle.engine_actual_throttle[0] > 0.0,"A restarted engine must spool after the ignition delay.")

	var mass_at_full_load := vehicle.mass
	var com_at_full_load := vehicle.center_of_mass_local.y
	vehicle.propellant_remaining_kg = 100000.0
	vehicle._sync_mass_properties()
	_expect(vehicle.mass < mass_at_full_load, "RigidBody mass must update when propellant is consumed.")
	_expect(vehicle.center_of_mass_local.y < com_at_full_load, "RigidBody centre of mass must update as propellant mass falls.")
	_expect(vehicle.current_inertia_kg_m2.x > 0.0 and vehicle.current_inertia_kg_m2.y > 0.0, "RigidBody inertia must remain positive after mass-property updates.")

	_expect(vehicle.set_engine_health_fraction(0,0.0,"QA_ENGINE_OUT"), "Engine health API must accept a valid engine index.")
	_expect(is_equal_approx(vehicle.get_engine_available_thrust_n(0),0.0), "A failed engine must contribute no available thrust.")
	_expect(not vehicle.set_engine_running(0,true), "A failed engine must be prevented from restarting.")

	vehicle.tps_zone_temperatures_k[0] = 1300.0
	vehicle.tps_zone_damage_fractions[0] = 0.25
	vehicle.structural_component_damage_fractions[0] = 0.2
	vehicle.engine_restart_cooldown_remaining_s[2] = 0.2
	var saved_state := vehicle.get_persistent_state()
	var saved_throttle: Array = saved_state.get("engine_actual_throttle",[])
	var saved_health: Array = saved_state.get("engine_health_fraction",[])
	var saved_flaps: Array = saved_state.get("flap_deflections_rad",[])
	_expect(saved_throttle.size() == 6, "World snapshots must preserve per-engine throttle transients.")
	_expect(saved_health.size() == 6, "World snapshots must preserve per-engine health.")
	_expect(saved_flaps.size() == 4, "World snapshots must preserve the four actual flap deflections.")
	_expect(saved_state.has("oxidizer_remaining_kg") and saved_state.has("fuel_remaining_kg"),"World snapshots must preserve separate propellant tank masses.")
	_expect(saved_state.has("oxidizer_tank_pressure_pa") and saved_state.has("fuel_tank_pressure_pa"),"World snapshots must preserve independent tank pressures.")
	_expect(saved_state.has("tps_zone_temperatures_k") and saved_state.has("tps_zone_damage_fractions"),"World snapshots must preserve per-zone TPS thermal state.")
	_expect(saved_state.has("structural_component_damage_fractions"),"World snapshots must preserve component-level structural damage.")
	_expect(saved_state.has("engine_restart_cooldown_remaining_s"),"World snapshots must preserve per-engine restart cooldowns.")
	var saved_oxidizer := float(saved_state.get("oxidizer_remaining_kg",0.0))
	var saved_oxidizer_pressure := float(saved_state.get("oxidizer_tank_pressure_pa",0.0))
	vehicle.oxidizer_remaining_kg = 1.0
	vehicle.fuel_remaining_kg = 1.0
	vehicle.propellant_remaining_kg = 2.0
	vehicle.oxidizer_tank_pressure_pa = 0.0
	vehicle.tps_zone_temperatures_k[0] = 800.0
	vehicle.tps_zone_damage_fractions[0] = 0.0
	vehicle.structural_component_damage_fractions[0] = 0.0
	vehicle.engine_restart_cooldown_remaining_s[2] = 0.0
	vehicle.apply_persistent_state(saved_state)
	_expect(is_equal_approx(vehicle.oxidizer_remaining_kg,saved_oxidizer),"Restored World state must recover the oxidizer tank quantity.")
	_expect(is_equal_approx(vehicle.oxidizer_tank_pressure_pa,saved_oxidizer_pressure),"Restored World state must recover oxidizer tank pressure.")
	_expect(is_equal_approx(vehicle.tps_zone_temperatures_k[0],1300.0) and is_equal_approx(vehicle.tps_zone_damage_fractions[0],0.25),"Restored World state must recover per-zone TPS temperature and damage.")
	_expect(is_equal_approx(vehicle.structural_component_damage_fractions[0],0.2),"Restored World state must recover pressure-vessel structural damage.")
	_expect(is_equal_approx(vehicle.engine_restart_cooldown_remaining_s[2],0.2),"Restored World state must recover engine restart cooldowns.")

	vehicle.dynamic_pressure_pa = vehicle.structural_max_q_pa*2.0
	vehicle._previous_velocity_for_loads = vehicle.linear_velocity
	vehicle._update_structural_loads(25.0,9.81)
	_expect(vehicle.structural_failure_triggered, "Sustained structural overload must trigger a vehicle failure state.")
	_expect(vehicle.autopilot_phase == "STRUCTURAL_FAILURE", "Structural failure must terminate automated flight guidance.")
	_expect(vehicle.last_flight_event == "STRUCTURAL_FAILURE", "Structural failure must emit a flight event.")
	_expect(vehicle.structural_component_damage_fractions[0] >= 1.0,"Dynamic-pressure overload must propagate into pressure-vessel component damage.")
	_expect(vehicle.get_propellant_feed_pressure_fraction() < 1.0,"Pressure-vessel damage must derate propellant feed authority.")
	_expect(vehicle.get_flap_thermal_authority() < 1.0,"Structural damage must reduce flap control authority.")
	vehicle.set_throttle(1.0)
	_expect(is_equal_approx(vehicle.throttle_command,0.0), "Throttle commands must remain locked out after structural failure.")
	_expect(not vehicle.set_engine_running(1,true), "Engine restart must remain locked out after structural failure.")
	vehicle.set_control_mode("AUTOPILOT")
	_expect(vehicle.control_mode == "MANUAL", "Autopilot must not re-engage a structurally failed vehicle.")

	vehicle.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: Starship engine transients, gimbal rate limits, engine health, variable mass, centre of mass, inertia and persistence contracts.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
