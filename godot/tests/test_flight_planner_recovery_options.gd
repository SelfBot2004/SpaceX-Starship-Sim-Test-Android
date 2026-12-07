extends SceneTree

const HudScript = preload("res://scripts/flight_hud.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var hud := HudScript.new()
	root.add_child(hud)
	await process_frame
	var v1_index := _profile_index(hud,"v1_ship")
	var v2_index := _profile_index(hud,"v2_ship")
	var v3_index := _profile_index(hud,"v3_ship")
	var sn8_index := _profile_index(hud,"sn8")
	_expect(v1_index >= 0 and v2_index >= 0 and v3_index >= 0 and sn8_index >= 0,"Planner must expose all tested vehicle profiles.")
	hud._update_selected_profile_info(v1_index)
	_expect(hud.destination_selector.selected == 2,"V1 selection should automatically choose offshore ocean recovery.")
	_expect(hud.plan_type_selector.selected == 2,"V1 selection should default to an orbital-return planning profile.")
	_expect(is_equal_approx(hud.plan_altitude_slider.value,150000.0),"V1 orbital-return preset should start at 150 km.")
	hud._update_selected_profile_info(v2_index)
	_expect(hud.destination_selector.selected == 2 and hud.plan_type_selector.selected == 2,"V2 should retain ocean recovery and orbital-return defaults.")
	hud._update_selected_profile_info(sn8_index)
	_expect(hud.destination_selector.selected == 0,"SN prototype selection should move away from ocean recovery to a landing pad.")
	_expect(hud.plan_type_selector.selected == 1 and is_equal_approx(hud.plan_altitude_slider.value,12500.0),"SN8 should default to its 12.5 km high-altitude landing scenario.")
	hud._update_selected_profile_info(v3_index)
	_expect(hud.plan_type_selector.selected == 0 and is_equal_approx(hud.plan_altitude_slider.value,6000.0),"Switching from SN to V3 should restore the standard 6 km test preset.")
	hud.queue_free()
	if failures.is_empty():
		print("PASS: flight planner chooses compatible recovery destinations and research-informed starting trajectories.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _profile_index(hud: FlightHud,profile_id: String) -> int:
	for index in range(hud.vehicle_profile_selector.item_count):
		if str(hud.vehicle_profile_selector.get_item_metadata(index)) == profile_id:
			return index
	return -1


var failures: Array[String] = []


func _expect(condition: bool,message: String) -> void:
	if not condition:
		failures.append(message)
