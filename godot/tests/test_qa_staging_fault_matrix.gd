extends SceneTree

const BoosterScene = preload("res://scenes/super_heavy_vehicle.tscn")
const StackControllerScript = preload("res://scripts/two_stage_stack_controller.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var ship := RigidBody3D.new()
	ship.name = "StagingMatrixShip"
	ship.mass = 100000.0
	ship.gravity_scale = 0.0
	ship.position = Vector3(0.0,80.0,0.0)
	var booster := BoosterScene.instantiate() as SuperHeavyVehicle
	booster.name = "StagingMatrixBooster"
	booster.gravity_scale = 0.0
	root.add_child(ship)
	root.add_child(booster)
	await process_frame
	var config := {
		"id":"qa_staging_fault_matrix",
		"vehicle_id":"qa_staging_booster",
		"dry_mass_kg":100000.0,
		"propellant_capacity_kg":10000.0,
		"hot_staging_required":true,
		"engines":[{"id":"qa_stage_engine","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3.ZERO}],
		"aerodynamic_surfaces":[]
	}
	_check(booster.configure(config),"Hot-stage booster fixture configures.")
	var stack := StackControllerScript.new() as TwoStageStackController
	root.add_child(stack)
	_check(stack.connect_stages(ship,booster,"qa_staging_ship","qa_staging_stack"),"Ship and booster connect with interstage joint.")
	_check(not bool(stack.separate_stages(1000.0).get("ok",false)),"Separation is blocked while booster is on pad.")
	_check(booster.set_flight_phase("ASCENT") and booster.set_flight_phase("STAGING"),"Booster reaches staging through valid phase transitions.")
	_check(not bool(stack.separate_stages(1000.0).get("ok",false)),"Hot-staging interlock blocks separation before ring arming and Ship ignition.")
	_check(stack.begin_hot_staging(),"Ring arms for hot staging.")
	_check(not stack.register_ship_ignition(0,0.5),"Zero-engine ignition is rejected.")
	_check(not stack.register_ship_ignition(1,0.0),"Zero-thrust ignition is rejected.")
	_check(stack.register_ship_ignition(6,0.65),"Valid Ship ignition registers exactly once.")
	_check(not stack.register_ship_ignition(6,0.65),"Duplicate Ship ignition registration is rejected.")
	var exposure: Dictionary = stack.update_hot_staging_exposure(150000.0,42000.0,3.5e6,0.5)
	_check(bool(exposure.get("valid",false)) and booster.hot_staging_ring.is_separation_ready(),"Valid ignition exposure makes a healthy ring separation-ready.")
	ship.linear_velocity = Vector3(0.0,120.0,0.0)
	booster.linear_velocity = Vector3(0.0,120.0,0.0)
	var before := ship.linear_velocity*ship.mass+booster.linear_velocity*booster.mass
	var separated: Dictionary = stack.separate_stages(150000.0)
	var after := ship.linear_velocity*ship.mass+booster.linear_velocity*booster.mass
	_check(bool(separated.get("ok",false)),"Valid staged separation completes.")
	_check((after-before).length() < 0.05,"Staging separation conserves total linear momentum.")
	_check(not bool(stack.separate_stages(150000.0).get("ok",false)),"Second separation attempt is rejected.")
	_check(booster.hot_staging_ring.ring_state == "SEPARATED","Ring lifecycle records successful separation.")
	print("QA_TRACE staging separation_impulse_ns=150000 momentum_error=%.6f ring=%s" % [(after-before).length(),booster.hot_staging_ring.ring_state])
	stack.queue_free()
	ship.queue_free()
	booster.queue_free()
	await process_frame
	print("QA_STAGING_FAULT_SUMMARY failed=%d" % failures.size())
	quit(1 if not failures.is_empty() else 0)

func _check(condition: bool, detail: String) -> void:
	if condition:
		print("PASS staging_fault_matrix :: "+detail)
	else:
		failures.append(detail)
		push_error("FAIL staging_fault_matrix :: "+detail)
