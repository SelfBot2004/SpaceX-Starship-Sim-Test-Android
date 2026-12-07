extends SceneTree

const HotStagingRingScript = preload("res://scripts/hot_staging_ring.gd")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var vented := HotStagingRingScript.new() as HotStagingRing
	root.add_child(vented)
	_expect(vented.configure({
		"design_id":"V2_VENTED_RING",
		"ring_height_m":1.8,
		"vehicle_diameter_m":9.0,
		"vent_count":32,
		"jettison_after_staging":true,
		"jettison_delay_s":62.0
	}),"V2 vented ring configuration should validate.")
	_expect(_count_named(vented,"VentedPanel_") == 32,"V2 ring should build 32 vent panels.")
	_expect(not vented.register_ship_ignition(6,0.5),"Ship ignition must not be accepted before ring arming.")
	_expect(vented.arm_for_hot_staging(),"V2 ring should arm from READY.")
	_expect(not vented.register_ship_ignition(0,0.5),"Zero-engine ignition should be rejected.")
	_expect(vented.register_ship_ignition(6,0.65),"Valid Ship ignition should expose the ring.")
	var heat := vented.step_thermal_exposure(180000.0,40000.0,3.0e6,0.5)
	_expect(bool(heat.get("valid",false)),"Vented ring should process plume heating and structural loading.")
	_expect(float(heat.get("peak_temperature_k",0.0)) >= 290.0,"Vented ring should record a thermal peak.")
	_expect(vented.is_separation_ready(),"Healthy exposed V2 ring should permit stage separation.")
	_expect(vented.complete_stage_separation(),"V2 ring should record separation.")
	vented.tick(61.9)
	_expect(vented.ring_state == "SEPARATED" and vented.visible,"V2 ring should remain present before its jettison timer expires.")
	vented.tick(0.2)
	_expect(vented.ring_state == "JETTISONED" and not vented.visible,"V2 ring should jettison after its configured delay.")
	_expect(vented.jettisoned_debris != null and is_instance_valid(vented.jettisoned_debris),"V2 ring jettison should spawn an independent physical debris body.")
	var saved := vented.get_persistent_state()
	var restored := HotStagingRingScript.new() as HotStagingRing
	root.add_child(restored)
	_expect(restored.configure({"design_id":"V2_VENTED_RING","ring_height_m":1.8,"vehicle_diameter_m":9.0,"vent_count":32}),"Restored V2 ring should configure.")
	_expect(restored.restore_persistent_state(saved),"V2 ring state should restore against the matching variant.")
	var invalid_saved := saved.duplicate(true)
	invalid_saved["forward_dome_damage_fraction"] = 2.0
	_expect(not restored.restore_persistent_state(invalid_saved),"Ring restore must reject out-of-range forward-dome damage.")
	_expect(restored.ring_state == "JETTISONED" and not restored.visible,"Jettisoned ring state must survive persistence.")
	_expect(is_equal_approx(restored.forward_dome_temperature_k,vented.forward_dome_temperature_k),"Ring thermal state must survive persistence.")
	_expect(restored.jettisoned_debris != null and is_instance_valid(restored.jettisoned_debris),"Restoring a jettisoned ring should reconstruct its debris body.")

	var integrated := HotStagingRingScript.new() as HotStagingRing
	root.add_child(integrated)
	_expect(integrated.configure({
		"design_id":"V3_INTEGRATED_HOT_STAGE",
		"ring_height_m":5.0,
		"vehicle_diameter_m":9.0,
		"vent_count":0,
		"truss_station_count":20,
		"vent_open_area_fraction":0.82,
		"jettison_after_staging":false
	}),"V3 integrated hot-stage configuration should validate.")
	_expect(_count_named(integrated,"IntegratedTrussStrut_") == 40 and _count_named(integrated,"IntegratedTrussLowerBracket_") == 20,"V3 integrated hot stage should build an open 20-station truss with 40 diagonal struts.")
	_expect(_count_named(integrated,"RetractableInterstageActuator_") == 4,"V3 integrated hot stage should build four retractable actuator assemblies.")
	_expect(integrated.arm_for_hot_staging() and integrated.register_ship_ignition(6,0.7),"V3 integrated hot-stage should arm and register Ship ignition.")
	_expect(integrated.complete_stage_separation(),"V3 integrated hot-stage should record separation.")
	_expect(integrated.actuator_state == "RETRACTING","V3 interstage actuators should begin retracting after stage separation.")
	var dome_heat := integrated.step_thermal_exposure(200000.0,42000.0,3.0e6,0.5,290.0,3.8e6)
	_expect(bool(dome_heat.get("valid",false)) and integrated.peak_forward_dome_temperature_k > 290.0,"V3 forward dome should record exhaust heating.")
	_expect(integrated.forward_dome_pressure_margin > 0.0 and integrated.forward_dome_pressure_margin < 1.0,"Forward-dome structural margin should reflect the current tank pressure.")
	integrated.tick(180.0)
	_expect(integrated.actuator_state == "RETRACTED","V3 interstage actuators should retract to their post-separation state.")
	_expect(integrated.ring_state == "SEPARATED" and integrated.visible,"V3 integrated hot-stage must remain attached after the V2 jettison interval.")
	var failed := HotStagingRingScript.new() as HotStagingRing
	root.add_child(failed)
	_expect(failed.configure({"design_id":"V2_VENTED_RING","ring_height_m":1.8,"vehicle_diameter_m":9.0}),"Failure-test ring should configure.")
	_expect(not bool(failed.step_thermal_exposure(0.0,60000.0,1.0e10,1.0).get("valid",false)),"Plume exposure must be rejected before Ship ignition is registered.")
	_expect(failed.arm_for_hot_staging() and failed.register_ship_ignition(6,0.7),"Failure-test ring should arm and register Ship ignition.")
	var overload := failed.step_thermal_exposure(0.0,60000.0,1.0e10,1.0)
	_expect(bool(overload.get("valid",false)) and failed.ring_state == "FAILED","Extreme structural overload should latch ring failure.")
	_expect(not failed.arm_for_hot_staging(),"Failed ring must not arm for another hot-stage event.")

	if is_instance_valid(vented.jettisoned_debris):
		vented.jettisoned_debris.queue_free()
	if is_instance_valid(restored.jettisoned_debris):
		restored.jettisoned_debris.queue_free()
	vented.queue_free()
	restored.queue_free()
	integrated.queue_free()
	failed.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: V1/V2 vented and V3 integrated hot-staging ring lifecycle, exposure, jettison, failure and persistence.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _count_named(node: Node, prefix: String) -> int:
	var count := 1 if node.name.begins_with(prefix) else 0
	for child in node.get_children():
		count += _count_named(child,prefix)
	return count


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
