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
	# CapsuleShape3D.height is the cylindrical section; its two 4.5 m end caps
	# add 9 m to the total. With the collision shape centred at local y=3.55 m,
	# the aft extent is 27.0 m below the body origin. Place the Ship at 100 m
	# so its collider clears the booster nose (about 71.65 m) by >1 m.
	ship.position = Vector3(0.0, 100.0, 0.0)
	booster.position = Vector3.ZERO
	ship.gravity_scale = 1.0
	booster.gravity_scale = 1.0
	root.add_child(ship)
	root.add_child(booster)
	root.add_child(stack)
	await process_frame
	# Ship engines must remain shut down during booster-only ascent; hot-stage ignition
	# is commanded explicitly later in the test, immediately before separation.
	ship.set_control_mode("MANUAL")
	ship.shutdown_all_engines()

	var profile: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://config/super_heavy_v3.json"))
	_expect(profile is Dictionary, "The V3 Super Heavy profile must load for integrated flight.")
	if not profile is Dictionary:
		_cleanup(ship, booster, stack)
		return
	var booster_config: Dictionary = profile.duplicate(true)
	booster_config["hot_staging_required"] = true
	_expect(booster.configure(booster_config), "The evidence-labelled V3 booster must configure.")
	# Runtime mass/centre-of-mass changes are committed to the physics server on
	# a physics tick. Do not connect or thrust against stale pre-configuration mass.
	await physics_frame
	if not booster.configured:
		_cleanup(ship, booster, stack)
		return

	_expect(stack.connect_stages(ship, booster, "integrated_ship_001", "integrated_stack_001"), "Ship and Super Heavy must connect as one rigid stack.")
	# Let the newly-created interstage constraint and attached COM mode settle
	# before ignition so the first thrust tick cannot use stale solver state.
	await physics_frame
	_expect(booster.set_flight_phase("ASCENT"), "The booster must enter powered ascent.")
	for engine in booster.engine_states:
		_expect(booster.set_engine_running(str(engine.get("id", "")), true), "Every configured booster engine must accept its ignition command.")
	booster.set_throttle(0.65)

	var initial_booster_fuel := booster.propellant_remaining_kg
	var initial_ship_fuel := ship.propellant_remaining_kg
	var initial_stack_position := (ship.global_position * ship.mass + booster.global_position * booster.mass) / maxf(ship.mass + booster.mass, 1.0)
	var booster_ascent_thrust_seen := false
	for frame in range(30):
		await physics_frame
		var thrust := float(stack.last_shared_ascent_result.get("thrust_n", 0.0))
		booster_ascent_thrust_seen = booster_ascent_thrust_seen or thrust > 0.0
		if frame < 5 or frame == 29:
			print("TRACE ascent_frame=%d ship_v=%s booster_v=%s ship_p=%s booster_p=%s joint=%s thrust_n=%.1f stack_attached=%s impulse_ns=%.3f ship_mass=%.1f booster_mass=%.1f server_mass_booster=%.1f" % [frame,ship.linear_velocity,booster.linear_velocity,ship.global_position,booster.global_position,is_instance_valid(stack.interstage_joint),float(stack.last_shared_ascent_result.get("thrust_n",0.0)),str(stack.last_shared_ascent_result.get("stack_attached",false)),float(stack.last_shared_ascent_result.get("total_impulse_ns",0.0)),ship.mass,booster.mass,PhysicsServer3D.body_get_param(booster.get_rid(),PhysicsServer3D.BODY_PARAM_MASS)])
	_expect(booster_ascent_thrust_seen, "Super Heavy must generate thrust through the shared-stack physics controller.")
	var shared_vertical_speed := (ship.linear_velocity.y + booster.linear_velocity.y) * 0.5
	var stack_displacement := (ship.global_position * ship.mass + booster.global_position * booster.mass) / maxf(ship.mass + booster.mass, 1.0) - initial_stack_position
	print("TRACE coupled ascent: ship_pos=%s booster_pos=%s ship_v=%s booster_v=%s ship_mass=%.1f booster_mass=%.1f thrust=%.1f joint_valid=%s" % [ship.global_position,booster.global_position,ship.linear_velocity,booster.linear_velocity,ship.mass,booster.mass,float(stack.last_shared_ascent_result.get("thrust_n",0.0)),is_instance_valid(stack.interstage_joint)])
	print("TRACE booster basis_y=%s gravity_scale=%.3f force_result=%s" % [booster.global_basis.y,booster.gravity_scale,stack.last_shared_ascent_result])
	print("TRACE sleep_state ship=%s booster=%s can_sleep_ship=%s can_sleep_booster=%s" % [ship.sleeping,booster.sleeping,ship.can_sleep,booster.can_sleep])
	print("TRACE physics_server_mass booster=%.3f ship=%.3f" % [PhysicsServer3D.body_get_param(booster.get_rid(),PhysicsServer3D.BODY_PARAM_MASS),PhysicsServer3D.body_get_param(ship.get_rid(),PhysicsServer3D.BODY_PARAM_MASS)])
	_expect(shared_vertical_speed > 0.0 and stack_displacement.y > 0.0, "Booster thrust must accelerate the physically constrained two-stage stack upwards against gravity.")
	_expect(shared_vertical_speed < 30.0, "Coupled ascent speed remains within a physically plausible first-half-second envelope; observed %.3f m/s." % shared_vertical_speed)
	_expect(stack_displacement.y < 20.0, "Coupled stack displacement remains bounded during the first half-second; observed %.3f m." % stack_displacement.y)
	_expect(absf(ship.linear_velocity.y-booster.linear_velocity.y) < 0.15, "The locked interstage joint must keep both stage velocities coupled during ascent.")
	_expect(str(stack.last_shared_ascent_result.get("integration", "")) == "godot_rigidbody_joint_shared_stack;gravity_once_per_body;booster_thrust_once", "Ascent telemetry must identify one thrust integration and native per-body gravity.")
	_expect(booster.propellant_remaining_kg < initial_booster_fuel, "Booster propellant must be consumed during powered ascent.")
	_expect(is_equal_approx(ship.propellant_remaining_kg, initial_ship_fuel), "Ship propellant must remain isolated before Ship ignition.")
	_expect(absf(ship.linear_velocity.y - booster.linear_velocity.y) < 0.15, "Both stages must share stack velocity before separation.")

	_expect(booster.set_flight_phase("STAGING"), "Booster must transition from ascent into staging.")
	_expect(stack.begin_hot_staging(), "The V3 hot-staging ring must arm before Ship ignition.")
	ship.set_control_mode("MANUAL")
	print("TRACE ship ignition readiness: mode=%s phase=%s engines=%d cooldowns=%s" % [ship.control_mode,ship.autopilot_phase,ship.engine_running.size(),ship.engine_restart_cooldown_remaining_s])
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
