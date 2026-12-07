extends Node3D
class_name HotStagingRing

# Geometry and material response are visual/gameplay approximations. Publicly
# available sources do not provide a complete production ring CAD definition.

const VALID_STATES := ["READY","ARMED","EXPOSED","SEPARATED","JETTISONED","FAILED"]
const STEFAN_BOLTZMANN := 5.670374419e-8

var design_id := "V2_VENTED_RING"
var ring_state := "READY"
var ring_height_m := 1.8
var vehicle_diameter_m := 9.0
var vent_count := 32
var truss_station_count := 20
var vent_open_area_fraction := 0.42
var jettison_after_staging := true
var jettison_delay_s := 62.0
var separation_elapsed_s := 0.0
var component_mass_kg := 1800.0
var specific_heat_j_kg_k := 500.0
var emissivity := 0.78
var effective_conductance_w_k := 12000.0
var max_operating_temperature_k := 950.0
var allowable_axial_load_n := 8.0e6
var damage_rate_per_s := 0.025
var surface_temperature_k := 290.0
var peak_temperature_k := 290.0
var peak_heat_flux_w_m2 := 0.0
var peak_dynamic_pressure_pa := 0.0
var peak_axial_load_n := 0.0
var structural_damage_fraction := 0.0
var thermal_damage_fraction := 0.0
var vent_panel_damage: Array[float] = []
var ship_ignition_seen := false
var ship_ignition_engine_count := 0
var ship_ignition_thrust_fraction := 0.0
var last_thermal_result: Dictionary = {}
var geometry_root: Node3D
var jettisoned_debris: RigidBody3D
var jettison_separation_speed_m_s := 2.0
var actuator_state := "NOT_APPLICABLE"
var actuator_retraction_duration_s := 0.8
var actuator_retraction_elapsed_s := 0.0
var actuator_meshes: Array[MeshInstance3D] = []
var forward_dome_temperature_k := 290.0
var peak_forward_dome_temperature_k := 290.0
var forward_dome_damage_fraction := 0.0
var forward_dome_pressure_margin := 1.0


func configure(configuration: Dictionary) -> bool:
	if is_instance_valid(jettisoned_debris):
		jettisoned_debris.queue_free()
	jettisoned_debris = null
	var requested_design := str(configuration.get("design_id","")).strip_edges()
	var requested_height := float(configuration.get("ring_height_m",0.0))
	var requested_diameter := float(configuration.get("vehicle_diameter_m",9.0))
	var requested_vents := int(configuration.get("vent_count",32 if requested_design == "V2_VENTED_RING" else 0))
	var requested_truss_stations := int(configuration.get("truss_station_count",0 if requested_design == "V2_VENTED_RING" else 20))
	var requested_mass := float(configuration.get("component_mass_kg",1800.0))
	var requested_open_fraction := float(configuration.get("vent_open_area_fraction",0.42 if requested_design == "V2_VENTED_RING" else 0.82))
	if requested_design not in ["V2_VENTED_RING","V3_INTEGRATED_HOT_STAGE"]:
		return false
	if not is_finite(requested_height) or requested_height <= 0.2 or requested_height > 8.0:
		return false
	if not is_finite(requested_diameter) or requested_diameter <= 1.0:
		return false
	if requested_design == "V2_VENTED_RING" and (requested_vents < 8 or requested_vents > 96):
		return false
	if requested_design == "V3_INTEGRATED_HOT_STAGE" and (requested_truss_stations < 8 or requested_truss_stations > 40):
		return false
	if not is_finite(requested_mass) or requested_mass <= 0.0:
		return false
	if not is_finite(requested_open_fraction) or requested_open_fraction < 0.05 or requested_open_fraction > 0.85:
		return false
	design_id = requested_design
	ring_height_m = requested_height
	vehicle_diameter_m = requested_diameter
	vent_count = requested_vents
	truss_station_count = requested_truss_stations
	component_mass_kg = requested_mass
	vent_open_area_fraction = requested_open_fraction
	jettison_after_staging = bool(configuration.get("jettison_after_staging",design_id == "V2_VENTED_RING"))
	jettison_delay_s = maxf(float(configuration.get("jettison_delay_s",62.0)),0.0)
	specific_heat_j_kg_k = maxf(float(configuration.get("specific_heat_j_kg_k",500.0)),1.0)
	emissivity = clampf(float(configuration.get("emissivity",0.78)),0.05,1.0)
	effective_conductance_w_k = maxf(float(configuration.get("effective_conductance_w_k",12000.0)),0.0)
	max_operating_temperature_k = maxf(float(configuration.get("max_operating_temperature_k",950.0)),300.0)
	allowable_axial_load_n = maxf(float(configuration.get("allowable_axial_load_n",8.0e6)),1.0)
	damage_rate_per_s = maxf(float(configuration.get("damage_rate_per_s",0.025)),0.0)
	actuator_retraction_duration_s = maxf(float(configuration.get("actuator_retraction_duration_s",0.8)),0.05)
	vent_panel_damage.clear()
	for index in range(vent_count):
		vent_panel_damage.append(0.0)
	ring_state = "READY"
	surface_temperature_k = 290.0
	peak_temperature_k = 290.0
	peak_heat_flux_w_m2 = 0.0
	peak_dynamic_pressure_pa = 0.0
	peak_axial_load_n = 0.0
	structural_damage_fraction = 0.0
	thermal_damage_fraction = 0.0
	ship_ignition_seen = false
	ship_ignition_engine_count = 0
	ship_ignition_thrust_fraction = 0.0
	separation_elapsed_s = 0.0
	actuator_state = "EXTENDED" if design_id == "V3_INTEGRATED_HOT_STAGE" else "NOT_APPLICABLE"
	actuator_retraction_elapsed_s = 0.0
	forward_dome_temperature_k = 290.0
	peak_forward_dome_temperature_k = 290.0
	forward_dome_damage_fraction = 0.0
	forward_dome_pressure_margin = 1.0
	_build_geometry()
	return true


func _build_geometry() -> void:
	if geometry_root != null and is_instance_valid(geometry_root):
		geometry_root.queue_free()
	geometry_root = Node3D.new()
	geometry_root.name = "HotStagingRingGeometry"
	actuator_meshes.clear()
	add_child(geometry_root)
	var radius := vehicle_diameter_m*0.5
	var bottom_y := 0.0
	var top_y := ring_height_m
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = Color(0.29,0.33,0.36)
	frame_material.metallic = 0.84
	frame_material.roughness = 0.42
	var shield_material := StandardMaterial3D.new()
	shield_material.albedo_color = Color(0.43,0.46,0.47) if design_id == "V2_VENTED_RING" else Color(0.25,0.29,0.31)
	shield_material.metallic = 0.76
	shield_material.roughness = 0.54
	var inner_radius := radius-0.075
	for band_y in [bottom_y,top_y]:
		var band := MeshInstance3D.new()
		band.name = "RingHoopRail"
		var mesh := TorusMesh.new()
		mesh.inner_radius = inner_radius
		mesh.outer_radius = radius
		mesh.ring_segments = 64
		band.mesh = mesh
		band.rotation.x = PI*0.5
		band.position.y = band_y
		band.material_override = frame_material
		geometry_root.add_child(band)
	if design_id == "V2_VENTED_RING":
		for index in range(vent_count):
			var angle := TAU*float(index)/float(vent_count)
			var support := MeshInstance3D.new()
			support.name = "RingAxialSupport_%02d" % index
			var support_mesh := BoxMesh.new()
			support_mesh.size = Vector3(0.10,ring_height_m,0.13)
			support.mesh = support_mesh
			support.position = Vector3(cos(angle)*(radius-0.025),ring_height_m*0.5,sin(angle)*(radius-0.025))
			support.rotation.y = -angle
			support.material_override = frame_material
			geometry_root.add_child(support)
			var panel := Node3D.new()
			panel.name = "VentedPanel_%02d" % index
			panel.position = Vector3(cos(angle)*(radius-0.02),ring_height_m*0.5,sin(angle)*(radius-0.02))
			panel.rotation.y = -angle
			geometry_root.add_child(panel)
			var panel_width := maxf(0.12,(TAU*radius/float(vent_count))*0.72)
			for slat_index in range(3):
				var slat := MeshInstance3D.new()
				slat.name = "VentLouvre_%02d" % slat_index
				var slat_mesh := BoxMesh.new()
				slat_mesh.size = Vector3(panel_width,ring_height_m*0.12,0.055)
				slat.mesh = slat_mesh
				slat.position.y = -ring_height_m*0.34+float(slat_index)*ring_height_m*0.34
				slat.material_override = shield_material
				panel.add_child(slat)
	else:
		# V3 is an integrated open truss, not the earlier disposable solid/vented ring.
		var station_count := truss_station_count
		var bracket_radius := radius-0.08
		var attachment_radius := radius+0.12
		for index in range(station_count):
			var lower_angle := TAU*float(index)/float(station_count)
			var upper_angle := lower_angle+PI/float(station_count)
			var lower_point := Vector3(cos(lower_angle)*bracket_radius,0.0,sin(lower_angle)*bracket_radius)
			var next_lower_angle := TAU*float(index+1)/float(station_count)
			var next_lower_point := Vector3(cos(next_lower_angle)*bracket_radius,0.0,sin(next_lower_angle)*bracket_radius)
			var upper_point := Vector3(cos(upper_angle)*attachment_radius,ring_height_m,sin(upper_angle)*attachment_radius)
			var bracket := MeshInstance3D.new()
			bracket.name = "IntegratedTrussLowerBracket_%02d" % index
			var bracket_mesh := BoxMesh.new()
			bracket_mesh.size = Vector3(0.38,0.34,0.24)
			bracket.mesh = bracket_mesh
			bracket.position = lower_point
			bracket.rotation.y = -lower_angle
			bracket.material_override = frame_material
			geometry_root.add_child(bracket)
			_add_truss_strut("IntegratedTrussStrut_%02d_A" % index,upper_point,lower_point,frame_material)
			_add_truss_strut("IntegratedTrussStrut_%02d_B" % index,upper_point,next_lower_point,frame_material)
		# Four representative interstage actuator assemblies retract after Ship separation.
		for actuator_index in range(4):
			var actuator_angle := TAU*float(actuator_index)/4.0
			var actuator := MeshInstance3D.new()
			actuator.name = "RetractableInterstageActuator_%02d" % actuator_index
			var actuator_mesh := BoxMesh.new()
			actuator_mesh.size = Vector3(0.18,ring_height_m*0.86,0.18)
			actuator.mesh = actuator_mesh
			actuator.position = Vector3(cos(actuator_angle)*(radius-0.28),ring_height_m*0.5,sin(actuator_angle)*(radius-0.28))
			actuator.rotation.y = -actuator_angle
			actuator.material_override = frame_material
			geometry_root.add_child(actuator)
			actuator_meshes.append(actuator)
		var dome_layer := MeshInstance3D.new()
		dome_layer.name = "ForwardDomeNonStructuralSteelLayer"
		var dome_mesh := SphereMesh.new()
		dome_mesh.radius = radius
		dome_mesh.height = 1.0
		dome_mesh.radial_segments = 48
		dome_mesh.rings = 12
		dome_layer.mesh = dome_mesh
		dome_layer.scale = Vector3(1.0,0.42,1.0)
		dome_layer.position.y = -0.08
		dome_layer.material_override = shield_material
		geometry_root.add_child(dome_layer)
	visible = true


func _add_truss_strut(strut_name: String, from_point: Vector3, to_point: Vector3, material: Material) -> void:
	var direction := to_point-from_point
	var length := direction.length()
	if length <= 0.001:
		return
	var strut := MeshInstance3D.new()
	strut.name = strut_name
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.12,length,0.12)
	strut.mesh = mesh
	strut.position = (from_point+to_point)*0.5
	strut.basis = Basis(Quaternion(Vector3.UP,direction.normalized()))
	strut.material_override = material
	geometry_root.add_child(strut)


func arm_for_hot_staging() -> bool:
	if ring_state != "READY" or structural_damage_fraction >= 1.0 or thermal_damage_fraction >= 1.0 or forward_dome_damage_fraction >= 1.0:
		return false
	ring_state = "ARMED"
	return true


func register_ship_ignition(engine_count: int, thrust_fraction: float) -> bool:
	if ring_state != "ARMED" or engine_count <= 0 or not is_finite(thrust_fraction) or thrust_fraction <= 0.0 or thrust_fraction > 1.0:
		return false
	ship_ignition_seen = true
	ship_ignition_engine_count = engine_count
	ship_ignition_thrust_fraction = thrust_fraction
	ring_state = "EXPOSED"
	return true


func is_separation_ready() -> bool:
	return ring_state == "EXPOSED" and ship_ignition_seen and structural_damage_fraction < 1.0 and thermal_damage_fraction < 1.0 and forward_dome_damage_fraction < 1.0


func complete_stage_separation() -> bool:
	if not is_separation_ready():
		return false
	ring_state = "SEPARATED"
	separation_elapsed_s = 0.0
	if design_id == "V3_INTEGRATED_HOT_STAGE":
		actuator_state = "RETRACTING"
		actuator_retraction_elapsed_s = 0.0
	return true


func step_thermal_exposure(heat_flux_w_m2: float, dynamic_pressure_pa: float, axial_load_n: float, delta_s: float, ambient_temperature_k: float = 290.0, tank_pressure_pa: float = 4.5e6) -> Dictionary:
	if not is_finite(heat_flux_w_m2) or not is_finite(dynamic_pressure_pa) or not is_finite(axial_load_n) or not is_finite(delta_s) or delta_s <= 0.0:
		return {"valid":false,"reason":"invalid_thermal_or_load_input"}
	if ring_state in ["JETTISONED","FAILED"]:
		return {"valid":false,"reason":"ring_not_attached_or_failed"}
	if ring_state not in ["EXPOSED","SEPARATED"]:
		return {"valid":false,"reason":"ring_not_in_hot_stage_exposure_window"}
	var heat_flux := maxf(heat_flux_w_m2,0.0)
	var q_pa := maxf(dynamic_pressure_pa,0.0)
	var axial_load := absf(axial_load_n)
	var area := PI*vehicle_diameter_m*ring_height_m
	var radiative_loss := emissivity*STEFAN_BOLTZMANN*area*(pow(surface_temperature_k,4.0)-pow(maxf(ambient_temperature_k,3.0),4.0))
	var conductive_loss := effective_conductance_w_k*(surface_temperature_k-ambient_temperature_k)
	var absorbed_power := heat_flux*area*(1.0-vent_open_area_fraction)
	var net_power := absorbed_power-radiative_loss-conductive_loss
	var thermal_capacity := maxf(component_mass_kg*specific_heat_j_kg_k,1.0)
	surface_temperature_k = clampf(surface_temperature_k+net_power*delta_s/thermal_capacity,ambient_temperature_k,4000.0)
	peak_temperature_k = maxf(peak_temperature_k,surface_temperature_k)
	peak_heat_flux_w_m2 = maxf(peak_heat_flux_w_m2,heat_flux)
	peak_dynamic_pressure_pa = maxf(peak_dynamic_pressure_pa,q_pa)
	peak_axial_load_n = maxf(peak_axial_load_n,axial_load)
	var thermal_ratio := surface_temperature_k/max_operating_temperature_k
	var structural_ratio := axial_load/allowable_axial_load_n
	var thermal_overload := maxf(thermal_ratio-1.0,0.0)
	var structural_overload := maxf(structural_ratio-1.0,0.0)
	var damage_step := damage_rate_per_s*delta_s*(thermal_overload+structural_overload)
	thermal_damage_fraction = clampf(thermal_damage_fraction+damage_step*thermal_overload,0.0,1.0)
	structural_damage_fraction = clampf(structural_damage_fraction+damage_step*structural_overload,0.0,1.0)
	if design_id == "V3_INTEGRATED_HOT_STAGE":
		forward_dome_pressure_margin = clampf(maxf(tank_pressure_pa,0.0)/4.5e6,0.25,1.5)
		var dome_area := PI*pow(vehicle_diameter_m*0.5,2.0)
		var dome_absorbed_power := heat_flux*dome_area*0.22
		var dome_cooling := effective_conductance_w_k*0.5*(forward_dome_temperature_k-ambient_temperature_k)
		var dome_capacity := maxf(component_mass_kg*0.6*specific_heat_j_kg_k,1.0)
		forward_dome_temperature_k = clampf(forward_dome_temperature_k+(dome_absorbed_power-dome_cooling)*delta_s/dome_capacity,ambient_temperature_k,4000.0)
		peak_forward_dome_temperature_k = maxf(peak_forward_dome_temperature_k,forward_dome_temperature_k)
		var dome_thermal_overload := maxf(forward_dome_temperature_k/max_operating_temperature_k-1.0,0.0)
		var dome_structural_overload := maxf(axial_load/(allowable_axial_load_n*forward_dome_pressure_margin)-1.0,0.0)
		var dome_damage_step := damage_rate_per_s*delta_s*(dome_thermal_overload+dome_structural_overload)
		forward_dome_damage_fraction = clampf(forward_dome_damage_fraction+dome_damage_step*(dome_thermal_overload+dome_structural_overload),0.0,1.0)
	var combined_damage := maxf(maxf(thermal_damage_fraction,structural_damage_fraction),forward_dome_damage_fraction)
	for index in range(vent_panel_damage.size()):
		var angular_factor := 0.75+0.25*cos(TAU*float(index)/float(maxi(vent_count,1)))
		vent_panel_damage[index] = clampf(vent_panel_damage[index]+damage_step*angular_factor,0.0,1.0)
	if combined_damage >= 1.0:
		ring_state = "FAILED"
	last_thermal_result = {
		"valid":true,
		"surface_temperature_k":surface_temperature_k,
		"peak_temperature_k":peak_temperature_k,
		"heat_flux_w_m2":heat_flux,
		"dynamic_pressure_pa":q_pa,
		"axial_load_n":axial_load,
		"thermal_damage_fraction":thermal_damage_fraction,
		"structural_damage_fraction":structural_damage_fraction,
		"forward_dome_temperature_k":forward_dome_temperature_k,
		"peak_forward_dome_temperature_k":peak_forward_dome_temperature_k,
		"forward_dome_damage_fraction":forward_dome_damage_fraction,
		"forward_dome_pressure_margin":forward_dome_pressure_margin,
		"ring_state":ring_state
	}
	return last_thermal_result.duplicate(true)


func tick(delta_s: float) -> void:
	if ring_state != "SEPARATED" or not is_finite(delta_s) or delta_s <= 0.0:
		return
	separation_elapsed_s += delta_s
	if actuator_state == "RETRACTING":
		actuator_retraction_elapsed_s += delta_s
		var retraction_fraction := clampf(actuator_retraction_elapsed_s/actuator_retraction_duration_s,0.0,1.0)
		for actuator in actuator_meshes:
			if is_instance_valid(actuator):
				actuator.scale.y = lerpf(1.0,0.15,retraction_fraction)
				actuator.position.y = ring_height_m*0.5-ring_height_m*0.36*retraction_fraction
		if retraction_fraction >= 1.0:
			actuator_state = "RETRACTED"
	if jettison_after_staging and separation_elapsed_s >= jettison_delay_s:
		ring_state = "JETTISONED"
		_spawn_jettisoned_debris()
		visible = false


func _spawn_jettisoned_debris() -> void:
	if is_instance_valid(jettisoned_debris) or geometry_root == null or not is_instance_valid(geometry_root):
		return
	var debris_parent: Node = get_parent()
	var possible_booster := get_parent().get_parent() if get_parent() != null else null
	if possible_booster is RigidBody3D and possible_booster.get_parent() != null:
		debris_parent = possible_booster.get_parent()
	if debris_parent == null:
		return
	var debris := RigidBody3D.new()
	debris.name = "JettisonedHotStagingRingDebris"
	debris.mass = component_mass_kg
	debris.gravity_scale = 1.0
	debris.continuous_cd = true
	debris_parent.add_child(debris)
	debris.global_transform = global_transform
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = vehicle_diameter_m*0.5
	shape.height = ring_height_m
	collision.shape = shape
	debris.add_child(collision)
	var booster_velocity := Vector3.ZERO
	if possible_booster is RigidBody3D:
		booster_velocity = possible_booster.linear_velocity
	debris.linear_velocity = booster_velocity+Vector3.DOWN*jettison_separation_speed_m_s
	debris.angular_velocity = Vector3(0.02,0.01,-0.015)
	if geometry_root.get_parent() != null:
		geometry_root.reparent(debris,true)
	jettisoned_debris = debris


func get_persistent_state() -> Dictionary:
	return {
		"design_id":design_id,
		"ring_state":ring_state,
		"ring_height_m":ring_height_m,
		"vent_count":vent_count,
		"truss_station_count":truss_station_count,
		"surface_temperature_k":surface_temperature_k,
		"peak_temperature_k":peak_temperature_k,
		"peak_heat_flux_w_m2":peak_heat_flux_w_m2,
		"peak_dynamic_pressure_pa":peak_dynamic_pressure_pa,
		"peak_axial_load_n":peak_axial_load_n,
		"structural_damage_fraction":structural_damage_fraction,
		"thermal_damage_fraction":thermal_damage_fraction,
		"vent_panel_damage":vent_panel_damage.duplicate(),
		"ship_ignition_seen":ship_ignition_seen,
		"ship_ignition_engine_count":ship_ignition_engine_count,
		"ship_ignition_thrust_fraction":ship_ignition_thrust_fraction,
		"separation_elapsed_s":separation_elapsed_s,
		"actuator_state":actuator_state,
		"actuator_retraction_elapsed_s":actuator_retraction_elapsed_s,
		"forward_dome_temperature_k":forward_dome_temperature_k,
		"peak_forward_dome_temperature_k":peak_forward_dome_temperature_k,
		"forward_dome_damage_fraction":forward_dome_damage_fraction,
		"forward_dome_pressure_margin":forward_dome_pressure_margin
	}


func restore_persistent_state(state: Dictionary) -> bool:
	if str(state.get("design_id","")) != design_id or int(state.get("vent_count",-1)) != vent_count or int(state.get("truss_station_count",truss_station_count)) != truss_station_count:
		return false
	var restored_state := str(state.get("ring_state","READY"))
	var saved_panels: Variant = state.get("vent_panel_damage",[])
	if restored_state not in VALID_STATES or not saved_panels is Array or saved_panels.size() != vent_count:
		return false
	var saved_temperature := float(state.get("surface_temperature_k",-1.0))
	var saved_structural := float(state.get("structural_damage_fraction",-1.0))
	var saved_thermal := float(state.get("thermal_damage_fraction",-1.0))
	var saved_dome_temperature := float(state.get("forward_dome_temperature_k",290.0))
	var saved_dome_damage := float(state.get("forward_dome_damage_fraction",0.0))
	var saved_dome_pressure_margin := float(state.get("forward_dome_pressure_margin",1.0))
	var saved_actuator_state := str(state.get("actuator_state","NOT_APPLICABLE"))
	if saved_actuator_state not in ["NOT_APPLICABLE","EXTENDED","RETRACTING","RETRACTED"]:
		return false
	if not is_finite(saved_temperature) or saved_temperature < 0.0 or saved_temperature > 4000.0 or not is_finite(saved_dome_temperature) or saved_dome_temperature < 0.0 or saved_dome_temperature > 4000.0:
		return false
	if not is_finite(saved_structural) or saved_structural < 0.0 or saved_structural > 1.0 or not is_finite(saved_thermal) or saved_thermal < 0.0 or saved_thermal > 1.0 or not is_finite(saved_dome_damage) or saved_dome_damage < 0.0 or saved_dome_damage > 1.0:
		return false
	if not is_finite(saved_dome_pressure_margin) or saved_dome_pressure_margin < 0.0 or saved_dome_pressure_margin > 1.5:
		return false
	var panels: Array[float] = []
	for value in saved_panels:
		var damage := float(value)
		if not is_finite(damage) or damage < 0.0 or damage > 1.0:
			return false
		panels.append(damage)
	ring_state = restored_state
	surface_temperature_k = saved_temperature
	peak_temperature_k = maxf(float(state.get("peak_temperature_k",saved_temperature)),saved_temperature)
	peak_heat_flux_w_m2 = maxf(float(state.get("peak_heat_flux_w_m2",0.0)),0.0)
	peak_dynamic_pressure_pa = maxf(float(state.get("peak_dynamic_pressure_pa",0.0)),0.0)
	peak_axial_load_n = maxf(float(state.get("peak_axial_load_n",0.0)),0.0)
	structural_damage_fraction = saved_structural
	thermal_damage_fraction = saved_thermal
	forward_dome_temperature_k = saved_dome_temperature
	peak_forward_dome_temperature_k = maxf(float(state.get("peak_forward_dome_temperature_k",forward_dome_temperature_k)),forward_dome_temperature_k)
	forward_dome_damage_fraction = saved_dome_damage
	forward_dome_pressure_margin = saved_dome_pressure_margin
	actuator_state = saved_actuator_state
	actuator_retraction_elapsed_s = maxf(float(state.get("actuator_retraction_elapsed_s",0.0)),0.0)
	vent_panel_damage = panels
	ship_ignition_seen = bool(state.get("ship_ignition_seen",false))
	ship_ignition_engine_count = int(state.get("ship_ignition_engine_count",0))
	ship_ignition_thrust_fraction = clampf(float(state.get("ship_ignition_thrust_fraction",0.0)),0.0,1.0)
	separation_elapsed_s = maxf(float(state.get("separation_elapsed_s",0.0)),0.0)
	visible = ring_state != "JETTISONED"
	if ring_state == "JETTISONED":
		_spawn_jettisoned_debris()
	return true
