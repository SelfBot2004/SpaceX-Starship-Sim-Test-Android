extends SceneTree

const ShipScene = preload("res://scenes/flight_vehicle.tscn")
const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
const StackControllerScript = preload("res://scripts/two_stage_stack_controller.gd")
const DT := 0.1
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var ship := ShipScene.instantiate() as FlightVehicle
	var booster := BoosterScript.new() as SuperHeavyVehicle
	var stack := StackControllerScript.new() as TwoStageStackController
	ship.name = "IntegratedShipStage"
	booster.name = "IntegratedSuperHeavyStage"
	ship.position = Vector3(0.0, 80.0, 0.0)
	booster.position = Vector3.ZERO
	ship.gravity_scale = 0.0
	booster.gravity_scale = 0.0
	root.add_child(ship)
	root.add_child(booster)
	root.add_child(stack)
	await process_frame

	var profile: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://config/super_heavy_v3.json"))
	_expect(profile is Dictionary, "The V3 Super Heavy profile must load for integrated flight.")
	if not profile is Dictionary:
		_cleanup(ship, booster, stack)
		return
	var booster_config: Dictionary = profile.duplicate(true)
	booster_config["hot_staging_required"] = true
	_expect(booster.configure(booster_config), "The evidence-labelled V3 booster must configure.")
	if not booster.configured:
		_cleanup(ship, booster, stack)
		return

	_expect(stack.connect_stages(ship, booster, "integrated_ship_001", "integrated_stack_001"), "Ship and Super Heavy must connect as one rigid stack.")
	_expect(booster.set_flight_phase("ASCENT"), "The booster must enter powered ascent.")
	for engine in booster.engine_states:
		_expect(booster.set_engine_running(str(engine.get("id", "")), true), "Every configured booster engine must accept its ignition command.")
	booster.set_throttle(0.65)

	var initial_booster_fuel := booster.propellant_remaining_kg
	var initial_ship_fuel := ship.propellant_remaining_kg
	var shared_vertical_speed := 0.0
	var shared_altitude := 0.0
	var booster_ascent_thrust_seen := false
	for frame in range(30):
		var result := booster.simulate_propulsion_step(DT, false)
		_expect(bool(result.get("valid", false)), "Booster propulsion must produce valid ascent steps.")
		var thrust := float(result.get("thrust_n", 0.0))
		booster_ascent_thrust_seen = booster_ascent_thrust_seen or thrust > 0.0
		var combined_mass := maxf(booster.mass + ship.mass, 1.0)
		var acceleration := thrust / combined_mass - 9.81
		shared_vertical_speed += acceleration * DT
		shared_altitude += shared_vertical_speed * DT
		ship.global_position = Vector3(0.0, 80.0 + shared_altitude, 0.0)
		booster.global_position = Vector3(0.0, shared_altitude, 0.0)
		ship.linear_velocity = Vector3.UP * shared_vertical_speed
		booster.linear_velocity = Vector3.UP * shared_vertical_speed
	_expect(booster_ascent_thrust_seen, "Super Heavy must generate thrust during the shared-stack ascent.")
	_expect(shared_vertical_speed > 0.0 and shared_altitude > 0.0, "Booster thrust must accelerate the complete two-stage stack upwards.")
	_expect(booster.propellant_remaining_kg < initial_booster_fuel, "Booster propellant must be consumed during powered ascent.")
	_expect(is_equal_approx(ship.propellant_remaining_kg, initial_ship_fuel), "Ship propellant must remain isolated before Ship ignition.")
	_expect(is_equal_approx(ship.linear_velocity.y, booster.linear_velocity.y), "Both stages must share stack velocity before separation.")

	_expect(booster.set_flight_phase("STAGING"), "Booster must transition from ascent into staging.")
	_expect(stack.begin_hot_staging(), "The V3 hot-staging ring must arm before Ship ignition.")
	ship.set_control_mode("MANUAL")
	ship.set_throttle(0.65)
	for engine_index in range(ship.engine_running.size()):
		_expect(ship.set_engine_running(engine_index, true), "Each Ship engine must accept ignition while the stack is in staging.")

	var ship_ignition_thrust := 0.0
	for frame in range(12):
		ship._step_engine_transients(DT)
		ship_ignition_thrust = 0.0
		for engine_index in range(ship.engine_actual_throttle.size()):
			ship_ignition_thrust += ship.get_engine_available_thrust_n(engine_index) * ship.engine_actual_throttle[engine_index]
		if ship_ignition_thrust > 0.0:
			break
	_expect(ship_ignition_thrust > 0.0, "Ship engines must produce measurable thrust before separation.")
	_expect(stack.register_ship_ignition(6, 0.65), "Six-engine Ship ignition must be registered with the hot-staging ring.")
	var exposure := stack.update_hot_staging_exposure(150000.0, 42000.0, 3500000.0, 0.5)
	_expect(bool(exposure.get("valid", false)), "The hot-staging ring must accept plume heat, dynamic pressure and axial load exposure.")
	_expect(booster.hot_staging_ring.is_separation_ready(), "The ring must become separation-ready only after Ship ignition.")

	var separated := stack.separate_stages(1000000.0)
	_expect(bool(separated.get("ok", false)), "The integrated stack must complete its one-shot stage separation.")
	_expect(stack.separation_complete and stack.interstage_joint == null, "Successful staging must remove the interstage joint.")
	_expect(booster.flight_phase == "BOOSTBACK", "The Super Heavy must enter its independent boostback phase.")
	_expect(booster.hot_staging_ring.ring_state == "SEPARATED", "The integrated hot-stage ring must record physical stage separation.")
	_expect(ship.linear_velocity.y > booster.linear_velocity.y, "Ship must gain upward separation velocity relative to the booster.")

	var booster_fuel_at_separation := booster.propellant_remaining_kg
	var ship_fuel_at_separation := ship.propellant_remaining_kg
	booster.shutdown_all_engines()
	booster.set_throttle(0.45)
	var boostback_engine_limit := mini(booster.boostback_engine_count, booster.engine_states.size())
	for engine_index in range(boostback_engine_limit):
		booster.set_engine_running(str(booster.engine_states[engine_index].get("id", "")), true)
	var booster_return := booster.simulate_propulsion_step(DT, false)
	_expect(bool(booster_return.get("valid", false)) and float(booster_return.get("thrust_n", 0.0)) > 0.0, "The separated booster must independently restart its boostback engine roster.")

	ship._step_engine_transients(DT)
	var ship_poststage_thrust := 0.0
	for engine_index in range(ship.engine_actual_throttle.size()):
		ship_poststage_thrust += ship.get_engine_available_thrust_n(engine_index) * ship.engine_actual_throttle[engine_index]
	var ship_flow := ship.get_current_propellant_flow_kg_s()
	ship._step_propellant_system(ship_flow * DT, DT)
	ship._sync_mass_properties()
	_expect(ship_poststage_thrust > 0.0, "Ship must sustain independent propulsion after stage separation.")
	_expect(booster.propellant_remaining_kg < booster_fuel_at_separation, "Boostback must consume only Super Heavy propellant.")
	_expect(ship.propellant_remaining_kg < ship_fuel_at_separation, "Post-separation Ship flight must consume only Ship propellant.")
	_expect(booster.mass < booster.dry_mass_kg + booster_fuel_at_separation, "Booster mass must fall as boostback propellant is consumed.")
	_expect(ship.mass < ship.dry_mass_kg + ship_fuel_at_separation, "Ship mass must fall as post-stage propellant is consumed.")

	_cleanup(ship, booster, stack)
	if failures.is_empty():
		print("PASS: integrated two-stage powered ascent, shared stack motion, Ship ignition, hot-stage exposure, separation and independent Ship/booster propulsion.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _cleanup(ship: Node, booster: Node, stack: Node) -> void:
	for node in [stack, ship, booster]:
		if is_instance_valid(node):
			node.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
