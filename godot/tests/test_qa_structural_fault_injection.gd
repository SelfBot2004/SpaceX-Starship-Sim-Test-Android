extends SceneTree

const BoosterScene = preload("res://scenes/super_heavy_vehicle.tscn")
const HotStagingRingScript = preload("res://scripts/hot_staging_ring.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await _test_engine_fault()
	_test_ring_overload()
	print("QA_STRUCTURAL_FAULT_SUMMARY failed=%d" % failures.size())
	quit(1 if not failures.is_empty() else 0)

func _test_engine_fault() -> void:
	var booster := BoosterScene.instantiate() as SuperHeavyVehicle
	root.add_child(booster)
	await process_frame
	var config := {
		"id":"qa_structural_engine_fault",
		"vehicle_id":"qa_structural_booster",
		"dry_mass_kg":100000.0,
		"propellant_capacity_kg":10000.0,
		"engines":[{"id":"qa_engine_left","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(-1.0,0.0,0.0)},{"id":"qa_engine_right","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(1.0,0.0,0.0)}],
		"aerodynamic_surfaces":[]
	}
	_check(booster.configure(config),"Booster structural fault fixture configures.")
	_check(booster.set_engine_running("qa_engine_left",true) and booster.set_engine_running("qa_engine_right",true),"Both engines start before fault injection.")
	booster.set_throttle(0.6)
	var healthy: Dictionary = booster.simulate_propulsion_step(0.1,false)
	_check(float(healthy.get("thrust_n",0.0)) > 0.0,"Healthy engine pair produces thrust before fault.")
	_check(booster.set_engine_failed("qa_engine_left","qa_structural_damage_injection"),"Named engine damage can be injected.")
	var left: Dictionary = {}
	for engine in booster.engine_states:
		if str(engine.get("id","")) == "qa_engine_left":
			left = engine
	_check(float(left.get("health_fraction",1.0)) == 0.0 and not bool(left.get("running",true)),"Failed engine health latches at zero and engine shuts down.")
	_check(not booster.set_engine_running("qa_engine_left",true),"Damaged engine relight is rejected.")
	var degraded: Dictionary = booster.simulate_propulsion_step(0.1,false)
	_check(float(degraded.get("thrust_n",0.0)) < float(healthy.get("thrust_n",0.0)),"Engine-out reduces cluster thrust.")
	_check(float(degraded.get("thrust_n",0.0)) > 0.0,"Unaffected engine continues producing thrust after single-engine failure.")
	print("QA_TRACE engine_out healthy_thrust_n=%.1f degraded_thrust_n=%.1f" % [float(healthy.get("thrust_n",0.0)),float(degraded.get("thrust_n",0.0))])
	booster.queue_free()
	await process_frame

func _test_ring_overload() -> void:
	var ring := HotStagingRingScript.new() as HotStagingRing
	root.add_child(ring)
	_check(ring.configure({"design_id":"V2_VENTED_RING","ring_height_m":1.8,"vehicle_diameter_m":9.0,"vent_count":32,"allowable_axial_load_n":8.0e6,"damage_rate_per_s":0.025}),"Vented ring structural fixture configures.")
	_check(ring.arm_for_hot_staging(),"Ring arms before controlled load case.")
	_check(ring.register_ship_ignition(6,0.65),"Valid Ship ignition opens the exposure window.")
	var invalid := ring.step_thermal_exposure(100000.0,50000.0,1.0e7,0.0)
	_check(not bool(invalid.get("valid",false)),"Zero-duration thermal/load sample is rejected.")
	var overload := ring.step_thermal_exposure(0.0,60000.0,1.0e10,1.0)
	_check(bool(overload.get("valid",false)),"Extreme axial load is processed as a measured fault case.")
	_check(ring.structural_damage_fraction >= 1.0 and ring.ring_state == "FAILED","Axial overload drives structural damage to failure.")
	_check(not ring.is_separation_ready(),"Failed ring blocks stage separation.")
	_check(not bool(ring.step_thermal_exposure(0.0,0.0,0.0,1.0).get("valid",false)),"Failed ring rejects further exposure updates.")
	print("QA_TRACE ring overload_n=%.1f damage=%.3f state=%s" % [ring.peak_axial_load_n,ring.structural_damage_fraction,ring.ring_state])
	ring.queue_free()
	await process_frame

func _check(condition: bool, detail: String) -> void:
	if condition:
		print("PASS structural_fault :: "+detail)
	else:
		failures.append(detail)
		push_error("FAIL structural_fault :: "+detail)
