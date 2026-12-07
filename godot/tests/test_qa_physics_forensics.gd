extends SceneTree

const BoosterScene = preload("res://scenes/super_heavy_vehicle.tscn")
const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
const StackControllerScript = preload("res://scripts/two_stage_stack_controller.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await _test_propulsion_accounting()
	await _test_rigidbody_impulse_mass_scaling()
	await _test_separation_momentum()
	print("QA_PHYSICS_FORENSICS_SUMMARY failed=%d" % failures.size())
	quit(1 if not failures.is_empty() else 0)

func _make_booster(vehicle_id: String) -> SuperHeavyVehicle:
	var booster := BoosterScene.instantiate() as SuperHeavyVehicle
	root.add_child(booster)
	await process_frame
	var config := {
		"id":"qa_physics_forensics",
		"vehicle_id":vehicle_id,
		"dry_mass_kg":100000.0,
		"propellant_capacity_kg":10000.0,
		"engines":[{"id":"qa_main","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3.ZERO}],
		"aerodynamic_surfaces":[]
	}
	_check(booster.configure(config), "Booster fixture configures.")
	return booster
	return booster

func _test_propulsion_accounting() -> void:
	var booster := await _make_booster("qa_physics_propulsion")
	booster.gravity_scale = 0.0
	_check(booster.set_engine_running("qa_main",true), "Healthy engine accepts ignition.")
	booster.set_throttle(0.8)
	var mass_before := booster.mass
	var fuel_before := booster.propellant_remaining_kg
	var result: Dictionary = booster.simulate_propulsion_step(0.1,false)
	var thrust := float(result.get("thrust_n",0.0))
	var consumed := float(result.get("propellant_consumed_kg",0.0))
	var expected_flow := thrust/(300.0*BoosterScript.STANDARD_GRAVITY_M_S2)
	_check(bool(result.get("valid",false)) and thrust > 0.0, "Propulsion solver returns positive thrust for a healthy running engine.")
	_check(absf(consumed-expected_flow*0.1) < 0.0001, "Fuel flow matches thrust divided by Isp and standard gravity; observed %.6f kg expected %.6f kg." % [consumed,expected_flow*0.1])
	_check(float(result.get("oxidizer_consumed_kg",0.0)) > 0.0 and float(result.get("methane_consumed_kg",0.0)) > 0.0, "Both propellant components are consumed.")
	_check(booster.propellant_remaining_kg < fuel_before and booster.mass < mass_before, "Propellant depletion reduces total vehicle mass.")
	_check(booster.set_engine_failed("qa_main","qa_injected_failure"), "Fault injector can latch a named engine failure.")
	_check(not booster.set_engine_running("qa_main",true), "A failed engine cannot be restarted.")
	var failed_result: Dictionary = booster.simulate_propulsion_step(0.1,false)
	_check(float(failed_result.get("thrust_n",0.0)) == 0.0, "Failed engine produces no thrust on the next solver step.")
	print("QA_TRACE propulsion thrust_n=%.3f flow_kg_s=%.6f consumed_kg=%.6f mass_before=%.3f mass_after=%.3f" % [thrust,float(result.get("propellant_flow_kg_s",0.0)),consumed,mass_before,booster.mass])
	booster.queue_free()
	await process_frame

func _test_rigidbody_impulse_mass_scaling() -> void:
	var body := RigidBody3D.new()
	body.name = "QAImpulseMassProbe"
	body.mass = 1.0
	body.gravity_scale = 0.0
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.5
	shape.shape = sphere
	body.add_child(shape)
	root.add_child(body)
	await physics_frame
	body.mass = 3850000.0
	await physics_frame
	var server_mass := float(PhysicsServer3D.body_get_param(body.get_rid(),PhysicsServer3D.BODY_PARAM_MASS))
	var impulse_ns := 48938.4296875
	body.apply_central_impulse(Vector3.UP*impulse_ns)
	await physics_frame
	var expected_delta_v := impulse_ns/body.mass
	var observed_delta_v := body.linear_velocity.y
	_check(is_equal_approx(server_mass,body.mass), "Physics server mass agrees with the RigidBody3D mass before impulse.")
	_check(absf(observed_delta_v-expected_delta_v) < 0.001, "Rigid-body impulse response is mass-scaled; observed %.6f m/s expected %.6f m/s (server mass %.1f kg)." % [observed_delta_v,expected_delta_v,server_mass])
	print("QA_TRACE rigidbody_impulse mass_kg=%.1f server_mass_kg=%.1f impulse_ns=%.3f observed_delta_v=%.6f expected_delta_v=%.6f custom_integrator=%s" % [body.mass,server_mass,impulse_ns,observed_delta_v,expected_delta_v,body.custom_integrator])
	body.queue_free()
	await physics_frame

func _test_separation_momentum() -> void:
	var ship := RigidBody3D.new()
	ship.name = "PhysicsAuditShip"
	ship.mass = 120000.0
	ship.gravity_scale = 0.0
	var booster := await _make_booster("qa_physics_stack_booster")
	booster.gravity_scale = 0.0
	booster.position = Vector3(0.0,0.0,0.0)
	ship.position = Vector3(0.0,80.0,0.0)
	root.add_child(ship)
	await process_frame
	var stack := StackControllerScript.new() as TwoStageStackController
	root.add_child(stack)
	_check(stack.connect_stages(ship,booster,"qa_physics_ship","qa_physics_stack"), "Two-stage bodies connect for momentum audit.")
	_check(booster.set_flight_phase("ASCENT") and booster.set_flight_phase("STAGING"), "Booster enters staging through legal phase transitions.")
	ship.linear_velocity = Vector3(12.0,85.0,-3.0)
	booster.linear_velocity = Vector3(12.0,85.0,-3.0)
	var booster_mass_before := booster.mass
	var before := ship.linear_velocity*ship.mass + booster.linear_velocity*booster_mass_before
	var rejected := stack.separate_stages(0.0)
	_check(not bool(rejected.get("ok",false)), "Zero separation impulse is rejected without releasing the joint.")
	var impulse_ns := 240000.0
	var event: Dictionary = stack.separate_stages(impulse_ns,Vector3.UP)
	var after := ship.linear_velocity*ship.mass + booster.linear_velocity*booster.mass
	_check(is_equal_approx(booster.mass,booster_mass_before), "Booster mass remains consistent with its configured dry mass and remaining propellant across separation.")
	_check(bool(event.get("ok",false)), "Valid staging impulse releases the interstage joint.")
	_check((after-before).length() < 0.05, "Equal-and-opposite separation impulses conserve total linear momentum; error %.6f kg m/s." % (after-before).length())
	_check(absf((ship.linear_velocity.y-85.0)-impulse_ns/ship.mass) < 0.001, "Ship receives the expected +J/m velocity increment.")
	_check(absf((booster.linear_velocity.y-85.0)+impulse_ns/booster.mass) < 0.001, "Booster receives the expected -J/m velocity increment.")
	_check(not bool(stack.separate_stages(impulse_ns).get("ok",false)), "A repeated separation command is rejected.")
	print("QA_TRACE separation impulse_ns=%.1f momentum_error=%.6f" % [impulse_ns,(after-before).length()])
	stack.queue_free()
	ship.queue_free()
	booster.queue_free()
	await process_frame

func _check(condition: bool, detail: String) -> void:
	if condition:
		print("PASS physics_forensics :: "+detail)
	else:
		failures.append(detail)
		push_error("FAIL physics_forensics :: "+detail)
