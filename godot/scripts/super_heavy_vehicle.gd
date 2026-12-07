extends RigidBody3D
class_name SuperHeavyVehicle

const STANDARD_GRAVITY_M_S2: float = 9.80665
const HotStagingRingScript = preload("res://scripts/hot_staging_ring.gd")
const PropellantSystem = preload("res://scripts/propellant_system.gd")
const FlightModel = preload("res://scripts/flight_model.gd")
const VALID_PHASES: Array[String] = ["PAD", "ASCENT", "STAGING", "BOOSTBACK", "ENTRY", "LANDING", "SECURED", "FAILED"]

var vehicle_id: String = "super_heavy_001"
var configuration_id: String = ""
var dry_mass_kg: float = 0.0
var propellant_capacity_kg: float = 0.0
var propellant_remaining_kg: float = 0.0
var oxidizer_initial_kg := 0.0
var oxidizer_remaining_kg := 0.0
var methane_initial_kg := 0.0
var methane_remaining_kg := 0.0
var oxidizer_mass_fraction := 0.783
var oxidizer_tank_pressure_pa := 4.5e6
var methane_tank_pressure_pa := 4.5e6
var nominal_feed_pressure_pa := 4.5e6
var minimum_feed_pressure_pa := 2.0e6
var tank_pressure_recovery_pa_s := 250000.0
var tank_pressure_depletion_pa_s := 0.0
var oxidizer_tank_bottom_y_m := 43.0
var oxidizer_tank_height_m := 22.0
var methane_tank_bottom_y_m := 17.0
var methane_tank_height_m := 22.0
var dry_center_of_mass_y_m := 30.0
var propellant_slosh_offset_m := Vector2.ZERO
var current_inertia_kg_m2 := Vector3.ZERO
var stack_attached := false
var boostback_engine_count := 13
var landing_engine_stage := "IDLE"
var guidance_status := "IDLE"
var last_guidance_result: Dictionary = {}
var recovery_target_position := Vector3.ZERO
var recovery_target_configured := false
var recovery_outcome := "NONE"
var recovery_event: Dictionary = {}
var throttle_command: float = 0.0
var control_mode: String = "AUTOPILOT"
var flight_phase: String = "PAD"
var configured: bool = false
var engine_states: Array[Dictionary] = []
var aerodynamic_surfaces: Array[Dictionary] = []
var last_aerodynamic_result: Dictionary = {}
var last_propulsion_result: Dictionary = {}
var mission_id: String = ""
var recovery_target_id: String = ""
var visual_detail_root: Node3D
var visual_variant: String = "v3"
var visual_grid_fin_count := 3
var visual_engine_count := 33
var visual_ring_course_count := 37
var visual_interstage_height := 5.0
var visual_overall_height := 72.3
var hot_staging_ring: HotStagingRing
var hot_staging_required := false
var engine_restart_cooldown_s := 0.4
var _pending_propulsion_force_world := Vector3.ZERO
var _pending_propulsion_torque_world := Vector3.ZERO
var physics_integration_count := 0


func _ready() -> void:
	_build_booster_visuals("v3")


func _build_booster_visuals(variant_id: String) -> void:
	if visual_detail_root != null and is_instance_valid(visual_detail_root):
		visual_detail_root.queue_free()
	visual_variant = variant_id
	var is_early := variant_id in ["v1","v2"]
	var is_v3 := not is_early
	visual_grid_fin_count = 4 if is_early else 3
	visual_engine_count = 33
	visual_ring_course_count = 37
	hot_staging_ring = null
	var overall_height := 71.0 if is_early else 72.3
	visual_overall_height = overall_height
	var collider := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collider != null and collider.shape is CylinderShape3D:
		var collision_cylinder := (collider.shape as CylinderShape3D).duplicate() as CylinderShape3D
		collision_cylinder.height = overall_height
		collider.shape = collision_cylinder
		collider.position.y = overall_height*0.5
	var hull := get_node_or_null("BoosterHull") as MeshInstance3D
	if hull != null and hull.mesh is CylinderMesh:
		var hull_cylinder := (hull.mesh as CylinderMesh).duplicate() as CylinderMesh
		hull_cylinder.height = overall_height
		hull.mesh = hull_cylinder
		hull.position.y = overall_height*0.5
		var hull_material := StandardMaterial3D.new()
		hull_material.albedo_color = Color(0.70,0.72,0.72) if is_v3 else Color(0.63,0.65,0.65)
		hull_material.metallic = 0.72
		hull_material.roughness = 0.29 if is_v3 else 0.40
		hull.material_override = hull_material
	visual_detail_root = Node3D.new()
	visual_detail_root.name = "BoosterVisualDetails"
	add_child(visual_detail_root)
	var seam_material := StandardMaterial3D.new()
	seam_material.albedo_color = Color(0.29,0.31,0.32) if is_early else Color(0.34,0.37,0.39)
	seam_material.metallic = 0.68
	seam_material.roughness = 0.64 if is_early else 0.48
	var bead_material := StandardMaterial3D.new()
	bead_material.albedo_color = Color(0.73,0.75,0.74)
	bead_material.metallic = 0.82
	bead_material.roughness = 0.36
	# Four shorter aft courses (~1.4 m) plus 33 standard barrel courses (~1.83 m).
	# The published/reporting literature describes this construction; exact section joints vary by block.
	for short_index in range(1,4):
		_add_booster_ring_seam("BoosterAftShortRingSeam_%02d" % short_index,1.4*float(short_index),seam_material)
	for main_index in range(1,33):
		_add_booster_ring_seam("BoosterMainRingSeam_%02d" % main_index,5.6+1.83*float(main_index),seam_material)
	# Vertical welds are one per rolled course; they are deliberately low-profile.
	for course_index in range(37):
		var course_bottom := 1.4*float(course_index) if course_index < 4 else 5.6+1.83*float(course_index-4)
		var course_height := 1.4 if course_index < 4 else 1.83
		var angle := deg_to_rad(fposmod(float(course_index)*137.507+18.0,360.0))
		var vertical_weld := MeshInstance3D.new()
		vertical_weld.name = "BoosterLongitudinalWeld_%02d" % course_index
		var weld_mesh := CylinderMesh.new()
		weld_mesh.top_radius = 0.012
		weld_mesh.bottom_radius = 0.012
		weld_mesh.height = course_height*0.96
		weld_mesh.radial_segments = 6
		vertical_weld.mesh = weld_mesh
		vertical_weld.position = Vector3(cos(angle)*4.502,course_bottom+course_height*0.5,sin(angle)*4.502)
		vertical_weld.material_override = bead_material
		visual_detail_root.add_child(vertical_weld)
	# Earlier Block 1/2 boosters carry a rougher, more visibly handled stainless finish.
	var booster_wear_root := Node3D.new()
	booster_wear_root.name = "BoosterHistoricalWear"
	booster_wear_root.visible = is_early
	visual_detail_root.add_child(booster_wear_root)
	var booster_wear_palette := [Color(0.36,0.37,0.36),Color(0.50,0.48,0.43),Color(0.29,0.31,0.32),Color(0.59,0.56,0.49)]
	for wear_index in range(10):
		var wear_angle := deg_to_rad(fposmod(float(wear_index)*113.0+17.0,360.0))
		var wear_y := 8.0+float((wear_index*13)%52)*1.02
		var patch := MeshInstance3D.new()
		patch.name = "BoosterWeldHeatScuff_%02d" % wear_index
		var patch_mesh := BoxMesh.new()
		patch_mesh.size = Vector3(0.58,0.34,0.025)
		patch.mesh = patch_mesh
		patch.position = Vector3(cos(wear_angle)*4.515,wear_y,sin(wear_angle)*4.515)
		patch.rotation.y = PI*0.5-wear_angle
		var patch_material := StandardMaterial3D.new()
		patch_material.albedo_color = booster_wear_palette[wear_index%booster_wear_palette.size()]
		patch_material.metallic = 0.34
		patch_material.roughness = 0.84
		patch.material_override = patch_material
		booster_wear_root.add_child(patch)
	# Dark aft skirt / engine-bay band.
	var skirt := MeshInstance3D.new()
	skirt.name = "BoosterAftEngineSkirt"
	var skirt_mesh := CylinderMesh.new()
	skirt_mesh.top_radius = 4.49
	skirt_mesh.bottom_radius = 4.42
	skirt_mesh.height = 5.6
	skirt_mesh.radial_segments = 64
	skirt.mesh = skirt_mesh
	skirt.position.y = 2.8
	var skirt_material := StandardMaterial3D.new()
	skirt_material.albedo_color = Color(0.075,0.083,0.09)
	skirt_material.metallic = 0.55
	skirt_material.roughness = 0.68
	skirt.material_override = skirt_material
	visual_detail_root.add_child(skirt)
	# Hot-staging interface is a separately stateful component, not just a decorative band.
	var interstage_height := 1.8 if is_early else 5.0
	visual_interstage_height = interstage_height
	hot_staging_ring = HotStagingRingScript.new() as HotStagingRing
	hot_staging_ring.name = "HotStagingRing"
	visual_detail_root.add_child(hot_staging_ring)
	hot_staging_ring.position.y = overall_height-interstage_height
	var ring_design := "V2_VENTED_RING" if is_early else "V3_INTEGRATED_HOT_STAGE"
	var ring_config := {
		"design_id":ring_design,
		"ring_height_m":interstage_height,
		"vehicle_diameter_m":9.0,
		"vent_count":32 if is_early else 0,
		"truss_station_count":0 if is_early else 20,
		"component_mass_kg":1800.0 if is_early else 2400.0,
		"vent_open_area_fraction":0.48 if is_early else 0.82,
		"jettison_after_staging":is_early,
		"jettison_delay_s":62.0
	}
	hot_staging_ring.configure(ring_config)
	# Three/four large grid-fin frames with visible lattice bars. V3 uses a three-fin T layout.
	var fin_y := 51.0 if is_v3 else 56.0
	var fin_width := 3.675 if is_v3 else 2.45
	var fin_height := 3.525 if is_v3 else 2.35
	for fin_index in range(visual_grid_fin_count):
		var angle_deg: float = 90.0*float(fin_index)
		if is_v3:
			angle_deg = [0.0,90.0,180.0][fin_index]
		var angle := deg_to_rad(angle_deg)
		var fin_root := Node3D.new()
		fin_root.name = "BoosterGridFin_%02d" % fin_index
		fin_root.position = Vector3(cos(angle)*4.58,fin_y,sin(angle)*4.58)
		fin_root.rotation.y = -angle
		visual_detail_root.add_child(fin_root)
		for edge in [Vector3(0.0,fin_height*0.5,0.0),Vector3(0.0,-fin_height*0.5,0.0),Vector3(-fin_width*0.5,0.0,0.0),Vector3(fin_width*0.5,0.0,0.0)]:
			var rail := MeshInstance3D.new()
			var rail_mesh := BoxMesh.new()
			rail_mesh.size = Vector3(0.16,0.16,0.20) if absf(edge.x)>0.01 else Vector3(fin_width,0.16,0.20)
			if absf(edge.x)>0.01:
				rail_mesh.size = Vector3(0.16,fin_height,0.20)
			rail.mesh = rail_mesh
			rail.position = edge
			rail.material_override = skirt_material
			fin_root.add_child(rail)
		for lattice_index in range(1,5):
			var lattice := MeshInstance3D.new()
			var lattice_mesh := BoxMesh.new()
			lattice_mesh.size = Vector3(fin_width*0.92,0.055,0.11)
			lattice.mesh = lattice_mesh
			lattice.position.y = -fin_height*0.5+fin_height*float(lattice_index)/5.0
			lattice.rotation.z = deg_to_rad(25.0 if lattice_index%2==0 else -25.0)
			lattice.material_override = bead_material
			fin_root.add_child(lattice)
		for lattice_column in range(1,5):
			var vertical_lattice := MeshInstance3D.new()
			vertical_lattice.name = "BoosterGridFinLatticeVertical_%02d" % lattice_column
			var vertical_mesh := BoxMesh.new()
			vertical_mesh.size = Vector3(0.055,fin_height*0.92,0.11)
			vertical_lattice.mesh = vertical_mesh
			vertical_lattice.position.x = -fin_width*0.5+fin_width*float(lattice_column)/5.0
			vertical_lattice.rotation.z = deg_to_rad(-25.0 if lattice_column%2==0 else 25.0)
			vertical_lattice.material_override = bead_material
			fin_root.add_child(vertical_lattice)
	# 33-engine cluster: 3 centre, 10 inner-ring and 20 outer-ring nozzles.
	var engine_plate := MeshInstance3D.new()
	engine_plate.name = "BoosterThrustPuck"
	var plate_mesh := CylinderMesh.new()
	plate_mesh.top_radius = 3.95
	plate_mesh.bottom_radius = 3.95
	plate_mesh.height = 0.42
	plate_mesh.radial_segments = 64
	engine_plate.mesh = plate_mesh
	engine_plate.position.y = 0.10
	engine_plate.material_override = skirt_material
	visual_detail_root.add_child(engine_plate)
	var engine_support_ring := MeshInstance3D.new()
	engine_support_ring.name = "BoosterEngineMountSupportRing"
	var support_ring_mesh := TorusMesh.new()
	support_ring_mesh.inner_radius = 3.78
	support_ring_mesh.outer_radius = 3.90
	support_ring_mesh.ring_segments = 48
	engine_support_ring.mesh = support_ring_mesh
	engine_support_ring.rotation.x = PI/2.0
	engine_support_ring.position.y = 0.38
	engine_support_ring.material_override = bead_material
	visual_detail_root.add_child(engine_support_ring)
	var nozzle_material := StandardMaterial3D.new()
	nozzle_material.albedo_color = Color(0.12,0.14,0.16)
	nozzle_material.metallic = 0.78
	nozzle_material.roughness = 0.42
	var nozzle_lip_material := StandardMaterial3D.new()
	nozzle_lip_material.albedo_color = Color(0.42,0.44,0.45)
	nozzle_lip_material.metallic = 0.88
	nozzle_lip_material.roughness = 0.32
	var engine_positions: Array[Vector2] = []
	for centre_index in range(3):
		var centre_angle := TAU*float(centre_index)/3.0
		engine_positions.append(Vector2(cos(centre_angle)*0.52,sin(centre_angle)*0.52))
	for inner_index in range(10):
		var inner_angle := TAU*float(inner_index)/10.0
		engine_positions.append(Vector2(cos(inner_angle)*1.68,sin(inner_angle)*1.68))
	for outer_index in range(20):
		var outer_angle := TAU*(float(outer_index)+0.5)/20.0
		engine_positions.append(Vector2(cos(outer_angle)*3.35,sin(outer_angle)*3.35))
	for engine_index in range(engine_positions.size()):
		var nozzle := MeshInstance3D.new()
		nozzle.name = "BoosterRaptorNozzle_%02d" % engine_index
		var nozzle_mesh := CylinderMesh.new()
		nozzle_mesh.top_radius = 0.18
		nozzle_mesh.bottom_radius = 0.39
		nozzle_mesh.height = 1.05
		nozzle_mesh.radial_segments = 12
		nozzle.mesh = nozzle_mesh
		nozzle.position = Vector3(engine_positions[engine_index].x, -0.58, engine_positions[engine_index].y)
		nozzle.material_override = nozzle_material
		visual_detail_root.add_child(nozzle)
		var lip := MeshInstance3D.new()
		lip.name = "BoosterRaptorNozzleLip_%02d" % engine_index
		var lip_mesh := TorusMesh.new()
		lip_mesh.inner_radius = 0.34
		lip_mesh.outer_radius = 0.39
		lip_mesh.ring_segments = 12
		lip.mesh = lip_mesh
		lip.position = nozzle.position+Vector3(0.0,-0.525,0.0)
		lip.material_override = nozzle_lip_material
		visual_detail_root.add_child(lip)
	# External service pipes and quick-disconnect hardware break up the otherwise bare cylinder.
	for pipe_index in range(3):
		var pipe_angle := deg_to_rad(30.0+120.0*float(pipe_index))
		var pipe := MeshInstance3D.new()
		pipe.name = "BoosterExternalDowncomer_%02d" % pipe_index
		var pipe_mesh := CylinderMesh.new()
		pipe_mesh.top_radius = 0.055
		pipe_mesh.bottom_radius = 0.055
		pipe_mesh.height = 38.0
		pipe_mesh.radial_segments = 8
		pipe.mesh = pipe_mesh
		pipe.position = Vector3(cos(pipe_angle)*4.53,29.0,sin(pipe_angle)*4.53)
		pipe.material_override = bead_material
		visual_detail_root.add_child(pipe)
	for qd_index in range(2):
		var qd := MeshInstance3D.new()
		qd.name = "BoosterQuickDisconnect_%02d" % qd_index
		var qd_mesh := BoxMesh.new()
		qd_mesh.size = Vector3(0.75,0.9,0.35)
		qd.mesh = qd_mesh
		qd.position = Vector3(-4.55,40.0+float(qd_index)*4.0,0.0)
		qd.material_override = skirt_material
		visual_detail_root.add_child(qd)


func _add_booster_ring_seam(node_name: String, seam_y: float, material: Material) -> void:
	var seam := MeshInstance3D.new()
	seam.name = node_name
	var seam_mesh := TorusMesh.new()
	seam_mesh.inner_radius = 4.482
	seam_mesh.outer_radius = 4.505
	seam_mesh.ring_segments = 64
	seam.mesh = seam_mesh
	seam.rotation.x = PI/2.0
	seam.position.y = seam_y
	seam.material_override = material
	visual_detail_root.add_child(seam)


func configure(configuration: Dictionary) -> bool:
	var requested_id := str(configuration.get("id", "")).strip_edges()
	var requested_dry_mass := float(configuration.get("dry_mass_kg", 0.0))
	var requested_propellant := float(configuration.get("propellant_capacity_kg", 0.0))
	var requested_engines: Variant = configuration.get("engines", [])
	if requested_id.is_empty() or not is_finite(requested_dry_mass) or requested_dry_mass <= 0.0:
		return false
	if not is_finite(requested_propellant) or requested_propellant <= 0.0 or not requested_engines is Array or requested_engines.is_empty():
		return false

	var validated_engines: Array[Dictionary] = []
	var seen_ids: Dictionary = {}
	for item in requested_engines:
		if not item is Dictionary:
			return false
		var engine_id := str(item.get("id", "")).strip_edges()
		var thrust := float(item.get("max_thrust_n", 0.0))
		var isp := float(item.get("specific_impulse_s", 0.0))
		var position := _vector_from_value(item.get("position_m", Vector3.ZERO))
		if engine_id.is_empty() or seen_ids.has(engine_id) or not is_finite(thrust) or thrust <= 0.0:
			return false
		if not is_finite(isp) or isp <= 0.0 or not position.is_finite():
			return false
		seen_ids[engine_id] = true
		validated_engines.append({
			"id": engine_id,
			"role":str(item.get("role","UNSPECIFIED")),
			"gimballed":bool(item.get("gimballed",false)),
			"max_thrust_n": thrust,
			"specific_impulse_s": isp,
			"position_m": position,
			"running": false,
			"actual_throttle":0.0,
			"ignition_elapsed_s":0.0,
			"ignition_delay_s":maxf(float(item.get("ignition_delay_s",0.0)),0.0),
			"spool_rate_per_s":maxf(float(item.get("spool_rate_per_s",8.0)),0.1),
			"gimbal_limit_rad":maxf(float(item.get("gimbal_limit_rad",0.12)),0.0),
			"gimbal_rate_rad_s":maxf(float(item.get("gimbal_rate_rad_s",0.08)),0.0),
			"gimbal_command_rad":Vector2.ZERO,
			"gimbal_actual_rad":Vector2.ZERO,
			"shutdown_rate_per_s":maxf(float(item.get("shutdown_rate_per_s",5.0)),0.1),
			"restart_cooldown_s":engine_restart_cooldown_s,
			"restart_cooldown_remaining_s":0.0,
			"health_fraction":1.0,
			"failure_reason":""
		})

	var validated_surfaces: Array[Dictionary] = []
	var surface_ids: Dictionary = {}
	var requested_surfaces: Variant = configuration.get("aerodynamic_surfaces", [])
	if not requested_surfaces is Array:
		return false
	for item in requested_surfaces:
		if not item is Dictionary:
			return false
		var surface_id := str(item.get("id", "")).strip_edges()
		var area := float(item.get("area_m2", 0.0))
		var drag_coefficient := float(item.get("drag_coefficient", 0.0))
		var lift_slope := float(item.get("lift_coefficient_per_rad", 0.0))
		var control_limit := float(item.get("control_limit_rad", 0.0))
		var position := _vector_from_value(item.get("position_m", Vector3.ZERO))
		var normal := _vector_from_value(item.get("normal_local", Vector3.RIGHT))
		if surface_id.is_empty() or surface_ids.has(surface_id):
			return false
		if not is_finite(area) or area <= 0.0 or not is_finite(drag_coefficient) or drag_coefficient < 0.0:
			return false
		if not is_finite(lift_slope) or lift_slope < 0.0 or not is_finite(control_limit) or control_limit <= 0.0:
			return false
		if not position.is_finite() or not normal.is_finite() or normal.length_squared() < 0.000001:
			return false
		surface_ids[surface_id] = true
		validated_surfaces.append({
			"id": surface_id,
			"area_m2": area,
			"drag_coefficient": drag_coefficient,
			"lift_coefficient_per_rad": lift_slope,
			"control_limit_rad": control_limit,
			"position_m": position,
			"normal_local": normal.normalized(),
			"command_rad": 0.0
		})

	configuration_id = requested_id
	stack_attached = false
	var visual_id := "v1" if requested_id.to_lower().contains("v1") else ("v2" if requested_id.to_lower().contains("v2") else "v3")
	_build_booster_visuals(visual_id)
	boostback_engine_count = maxi(int(configuration.get("boostback_engine_count",13)),1)
	var requested_ring: Variant = configuration.get("hot_staging",{})
	if requested_ring is Dictionary and not requested_ring.is_empty():
		var ring_configuration: Dictionary = requested_ring.duplicate(true)
		ring_configuration["design_id"] = str(ring_configuration.get("design_id","V3_INTEGRATED_HOT_STAGE" if visual_id == "v3" else "V2_VENTED_RING"))
		ring_configuration["ring_height_m"] = float(ring_configuration.get("ring_height_m",visual_interstage_height))
		ring_configuration["vehicle_diameter_m"] = float(configuration.get("diameter_m",9.0))
		if not hot_staging_ring.configure(ring_configuration):
			return false
		visual_interstage_height = hot_staging_ring.ring_height_m
		hot_staging_ring.position.y = visual_overall_height-visual_interstage_height
	hot_staging_required = bool(configuration.get("hot_staging_required",false))
	vehicle_id = str(configuration.get("vehicle_id", "super_heavy_001"))
	dry_mass_kg = requested_dry_mass
	propellant_capacity_kg = requested_propellant
	propellant_remaining_kg = requested_propellant
	var tank_layout: Dictionary = configuration.get("tank_layout",{}) if configuration.get("tank_layout",{}) is Dictionary else {}
	var oxidizer_fraction := clampf(float(configuration.get("oxidizer_mass_fraction",0.783)),0.05,0.95)
	oxidizer_mass_fraction = oxidizer_fraction
	var tank_split := PropellantSystem.split_mass(requested_propellant,oxidizer_mass_fraction)
	oxidizer_initial_kg = float(tank_split.oxidizer_kg)
	oxidizer_remaining_kg = oxidizer_initial_kg
	methane_initial_kg = float(tank_split.fuel_kg)
	methane_remaining_kg = methane_initial_kg
	oxidizer_tank_pressure_pa = maxf(float(configuration.get("oxidizer_tank_pressure_pa",4.5e6)),0.0)
	methane_tank_pressure_pa = maxf(float(configuration.get("methane_tank_pressure_pa",4.5e6)),0.0)
	nominal_feed_pressure_pa = maxf(float(configuration.get("nominal_feed_pressure_pa",4.5e6)),1.0)
	minimum_feed_pressure_pa = clampf(float(configuration.get("minimum_feed_pressure_pa",2.0e6)),0.0,nominal_feed_pressure_pa-1.0)
	tank_pressure_recovery_pa_s = maxf(float(configuration.get("tank_pressure_recovery_pa_s",250000.0)),0.0)
	tank_pressure_depletion_pa_s = maxf(float(configuration.get("tank_pressure_depletion_pa_s",0.0)),0.0)
	oxidizer_tank_bottom_y_m = float(configuration.get("oxidizer_tank_bottom_y_m",tank_layout.get("oxidizer_tank_bottom_y_m",43.0)))
	oxidizer_tank_height_m = maxf(float(configuration.get("oxidizer_tank_height_m",tank_layout.get("oxidizer_tank_height_m",22.0))),0.1)
	methane_tank_bottom_y_m = float(configuration.get("methane_tank_bottom_y_m",tank_layout.get("methane_tank_bottom_y_m",17.0)))
	methane_tank_height_m = maxf(float(configuration.get("methane_tank_height_m",tank_layout.get("methane_tank_height_m",22.0))),0.1)
	dry_center_of_mass_y_m = float(configuration.get("dry_center_of_mass_y_m",tank_layout.get("dry_center_of_mass_y_m",30.0)))
	propellant_slosh_offset_m = Vector2.ZERO
	engine_states = validated_engines
	boostback_engine_count = clampi(boostback_engine_count,1,engine_states.size())
	aerodynamic_surfaces = validated_surfaces
	mission_id = str(configuration.get("mission_id", ""))
	recovery_target_id = str(configuration.get("recovery_target_id", ""))
	_sync_mass_properties()
	flight_phase = "PAD"
	throttle_command = 0.0
	configured = true
	return true


func _sync_mass_properties() -> void:
	var oxidizer_fill := oxidizer_remaining_kg/maxf(oxidizer_initial_kg,0.001)
	var methane_fill := methane_remaining_kg/maxf(methane_initial_kg,0.001)
	var oxidizer_centroid := PropellantSystem.tank_liquid_centroid_y(oxidizer_tank_bottom_y_m,oxidizer_tank_height_m,oxidizer_fill)
	var methane_centroid := PropellantSystem.tank_liquid_centroid_y(methane_tank_bottom_y_m,methane_tank_height_m,methane_fill)
	var properties := FlightModel.tank_mass_properties(
		dry_mass_kg,oxidizer_remaining_kg,methane_remaining_kg,dry_center_of_mass_y_m,
		oxidizer_centroid,methane_centroid,4.5,visual_overall_height,
		oxidizer_tank_height_m,methane_tank_height_m,propellant_slosh_offset_m.x,propellant_slosh_offset_m.y
	)
	mass = float(properties.get("mass_kg",dry_mass_kg+propellant_remaining_kg))
	current_inertia_kg_m2 = properties.get("inertia_kg_m2",Vector3.ZERO)
	if not stack_attached:
		center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		center_of_mass = Vector3(float(properties.get("center_of_mass_x_m",0.0)),float(properties.get("center_of_mass_y_m",0.0)),float(properties.get("center_of_mass_z_m",0.0)))
		inertia = current_inertia_kg_m2


func set_stack_attached(attached: bool) -> void:
	stack_attached = attached
	if stack_attached:
		center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_AUTO
	else:
		_sync_mass_properties()


func _update_tank_feed(delta_s: float, total_flow_kg_s: float) -> float:
	var draw_fraction := clampf(total_flow_kg_s/maxf(propellant_remaining_kg,1.0),0.0,1.0)
	oxidizer_tank_pressure_pa = PropellantSystem.pressure_step(oxidizer_tank_pressure_pa,nominal_feed_pressure_pa,draw_fraction,delta_s,tank_pressure_recovery_pa_s,tank_pressure_depletion_pa_s)
	methane_tank_pressure_pa = PropellantSystem.pressure_step(methane_tank_pressure_pa,nominal_feed_pressure_pa,draw_fraction,delta_s,tank_pressure_recovery_pa_s,tank_pressure_depletion_pa_s)
	var oxidizer_feed := PropellantSystem.feed_pressure_fraction(oxidizer_tank_pressure_pa,minimum_feed_pressure_pa,nominal_feed_pressure_pa)
	var methane_feed := PropellantSystem.feed_pressure_fraction(methane_tank_pressure_pa,minimum_feed_pressure_pa,nominal_feed_pressure_pa)
	return minf(oxidizer_feed,methane_feed)


func set_throttle(value: float) -> void:
	throttle_command = clampf(value, 0.0, 1.0)


func arm_hot_staging() -> bool:
	if not configured or flight_phase != "STAGING" or not is_instance_valid(hot_staging_ring):
		return false
	return hot_staging_ring.arm_for_hot_staging()


func register_ship_hot_stage_ignition(engine_count: int, thrust_fraction: float) -> bool:
	if not configured or flight_phase != "STAGING" or not is_instance_valid(hot_staging_ring):
		return false
	return hot_staging_ring.register_ship_ignition(engine_count,thrust_fraction)


func step_hot_staging_ring(heat_flux_w_m2: float, dynamic_pressure_pa: float, axial_load_n: float, delta_s: float) -> Dictionary:
	if not is_instance_valid(hot_staging_ring):
		return {"valid":false,"reason":"hot_staging_ring_missing"}
	return hot_staging_ring.step_thermal_exposure(heat_flux_w_m2,dynamic_pressure_pa,axial_load_n,delta_s,290.0,minf(oxidizer_tank_pressure_pa,methane_tank_pressure_pa))


func set_control_mode(mode: String) -> bool:
	if mode not in ["MANUAL", "AUTOPILOT"]:
		return false
	control_mode = mode
	return true


func set_engine_running(engine_id: String, running: bool) -> bool:
	if not configured or flight_phase in ["SECURED", "FAILED"] or (running and propellant_remaining_kg <= 0.0):
		return false
	for index in range(engine_states.size()):
		if str(engine_states[index]["id"]) != engine_id:
			continue
		if running:
			if float(engine_states[index].get("health_fraction",1.0)) <= 0.0 or float(engine_states[index].get("restart_cooldown_remaining_s",0.0)) > 0.0:
				return false
			engine_states[index]["running"] = true
			engine_states[index]["ignition_elapsed_s"] = 0.0
		else:
			if bool(engine_states[index].get("running",false)):
				engine_states[index]["restart_cooldown_remaining_s"] = engine_restart_cooldown_s
			engine_states[index]["running"] = false
		return true
	return false


func shutdown_all_engines() -> void:
	throttle_command = 0.0
	for engine in engine_states:
		if bool(engine.get("running",false)):
			set_engine_running(str(engine.get("id","")),false)


func set_engine_failed(engine_id: String, reason: String = "injected_engine_failure") -> bool:
	for index in range(engine_states.size()):
		if str(engine_states[index].get("id","")) == engine_id:
			engine_states[index]["health_fraction"] = 0.0
			engine_states[index]["failure_reason"] = reason
			engine_states[index]["running"] = false
			engine_states[index]["restart_cooldown_remaining_s"] = engine_restart_cooldown_s
			return true
	return false


func set_flight_phase(next_phase: String) -> bool:
	if next_phase not in VALID_PHASES:
		return false
	var allowed: Dictionary = {
		"PAD": ["ASCENT", "FAILED"],
		"ASCENT": ["STAGING", "BOOSTBACK", "FAILED"],
		"STAGING": ["BOOSTBACK", "ENTRY", "FAILED"],
		"BOOSTBACK": ["ENTRY", "LANDING", "FAILED"],
		"ENTRY": ["LANDING", "FAILED"],
		"LANDING": ["SECURED", "FAILED"],
		"SECURED": [],
		"FAILED": []
	}
	if not allowed.get(flight_phase, []).has(next_phase):
		return false
	flight_phase = next_phase
	return true


# Deterministic propulsion step shared by live physics and headless regression tests.
# Engine performance is supplied by the selected configuration; no universal Raptor values are assumed.
func simulate_propulsion_step(delta_s: float, apply_to_body: bool = true) -> Dictionary:
	if not configured or not is_finite(delta_s) or delta_s <= 0.0:
		return {"valid":false,"reason":"invalid_configuration_or_delta"}
	var requested_flow := 0.0
	var requested_thrust := 0.0
	var active_count := 0
	var active_engines: Array[Dictionary] = []
	for index in range(engine_states.size()):
		var engine := engine_states[index]
		engine["restart_cooldown_remaining_s"] = maxf(float(engine.get("restart_cooldown_remaining_s",0.0))-delta_s,0.0)
		var running := bool(engine.get("running",false)) and float(engine.get("health_fraction",1.0)) > 0.0 and propellant_remaining_kg > 0.0
		if running:
			engine["ignition_elapsed_s"] = float(engine.get("ignition_elapsed_s",0.0))+delta_s
		var ignition_ready := float(engine.get("ignition_elapsed_s",0.0)) >= float(engine.get("ignition_delay_s",0.0))
		var target_throttle := throttle_command if running and ignition_ready else 0.0
		var spool_rate := float(engine.get("spool_rate_per_s",8.0)) if target_throttle > float(engine.get("actual_throttle",0.0)) else float(engine.get("shutdown_rate_per_s",5.0))
		var actual := move_toward(float(engine.get("actual_throttle",0.0)),target_throttle,spool_rate*delta_s)
		actual = clampf(actual,0.0,1.0)
		engine["actual_throttle"] = actual
		engine_states[index] = engine
		var thrust := float(engine["max_thrust_n"])*actual*clampf(float(engine.get("health_fraction",1.0)),0.0,1.0)
		if thrust <= 0.0:
			continue
		var flow := thrust/(float(engine["specific_impulse_s"])*STANDARD_GRAVITY_M_S2)
		requested_flow += flow
		requested_thrust += thrust
		active_count += 1
		var gimbal_command: Vector2 = engine.get("gimbal_command_rad",Vector2.ZERO)
		var gimbal_actual: Vector2 = engine.get("gimbal_actual_rad",Vector2.ZERO)
		var gimbal_target := gimbal_command if bool(engine.get("gimballed",false)) else Vector2.ZERO
		var gimbal_rate := float(engine.get("gimbal_rate_rad_s",0.08))*delta_s
		gimbal_actual = Vector2(move_toward(gimbal_actual.x,gimbal_target.x,gimbal_rate),move_toward(gimbal_actual.y,gimbal_target.y,gimbal_rate))
		engine["gimbal_actual_rad"] = gimbal_actual
		engine_states[index] = engine
		active_engines.append({"position_m":engine["position_m"],"thrust_n":thrust,"gimbal_actual_rad":gimbal_actual})
	var feed_fraction := _update_tank_feed(delta_s,requested_flow)
	var requested_mass := requested_flow*delta_s
	var requested_oxidizer := requested_mass*oxidizer_mass_fraction
	var requested_methane := requested_mass*(1.0-oxidizer_mass_fraction)
	var delivery_fraction := feed_fraction
	if requested_oxidizer > oxidizer_remaining_kg and requested_oxidizer > 0.0:
		delivery_fraction = minf(delivery_fraction,oxidizer_remaining_kg/requested_oxidizer)
	if requested_methane > methane_remaining_kg and requested_methane > 0.0:
		delivery_fraction = minf(delivery_fraction,methane_remaining_kg/requested_methane)
	delivery_fraction = clampf(delivery_fraction,0.0,1.0)
	var consumed := requested_mass*delivery_fraction
	var oxidizer_consumed := requested_oxidizer*delivery_fraction
	var methane_consumed := requested_methane*delivery_fraction
	oxidizer_remaining_kg = maxf(oxidizer_remaining_kg-oxidizer_consumed,0.0)
	methane_remaining_kg = maxf(methane_remaining_kg-methane_consumed,0.0)
	propellant_remaining_kg = oxidizer_remaining_kg+methane_remaining_kg
	var delivered_thrust := requested_thrust*delivery_fraction
	var delivered_flow := requested_flow*delivery_fraction
	_sync_mass_properties()
	if apply_to_body and delivered_thrust > 0.0:
		for engine in active_engines:
			var engine_thrust := float(engine["thrust_n"])*delivery_fraction
			var local_position: Vector3 = engine["position_m"]
			var gimbal: Vector2 = engine.get("gimbal_actual_rad",Vector2.ZERO)
			var thrust_axis_local := Vector3(sin(gimbal.x),cos(gimbal.x)*cos(gimbal.y),sin(gimbal.y)).normalized()
			var force_world := global_basis * thrust_axis_local * engine_thrust
			# Accumulate forces for the rigid-body integration callback. This keeps
			# propulsion and torque in the same physics integration as joint impulses.
			_pending_propulsion_force_world += force_world
			_pending_propulsion_torque_world += (global_basis * local_position).cross(force_world)
	if propellant_remaining_kg <= 0.0:
		for index in range(engine_states.size()):
			engine_states[index]["running"] = false
		active_count = 0
	last_propulsion_result = {
		"valid":true,
		"thrust_n":delivered_thrust,
		"propellant_flow_kg_s":delivered_flow,
		"propellant_consumed_kg":consumed,
		"oxidizer_consumed_kg":oxidizer_consumed,
		"methane_consumed_kg":methane_consumed,
		"oxidizer_remaining_kg":oxidizer_remaining_kg,
		"methane_remaining_kg":methane_remaining_kg,
		"oxidizer_tank_pressure_pa":oxidizer_tank_pressure_pa,
		"methane_tank_pressure_pa":methane_tank_pressure_pa,
		"feed_pressure_fraction":feed_fraction,
		"propellant_remaining_kg":propellant_remaining_kg,
		"mass_kg":mass,
		"center_of_mass_m":center_of_mass,
		"inertia_kg_m2":current_inertia_kg_m2,
		"active_engine_count":active_count,
		"fuel_limited":delivery_fraction<1.0,
		"delivery_fraction":delivery_fraction,
		"engine_throttle_actual":engine_states.map(func(engine: Dictionary) -> float: return float(engine.get("actual_throttle",0.0))),
		"engine_gimbal_actual_rad":engine_states.map(func(engine: Dictionary) -> Array: var value: Vector2 = engine.get("gimbal_actual_rad",Vector2.ZERO); return [value.x,value.y])
	}
	return last_propulsion_result.duplicate(true)


func set_engine_gimbal(engine_id: String, pitch_rad: float, yaw_rad: float) -> bool:
	if not is_finite(pitch_rad) or not is_finite(yaw_rad):
		return false
	for index in range(engine_states.size()):
		if str(engine_states[index].get("id","")) != engine_id or not bool(engine_states[index].get("gimballed",false)):
			continue
		var limit := float(engine_states[index].get("gimbal_limit_rad",0.12))
		engine_states[index]["gimbal_command_rad"] = Vector2(clampf(pitch_rad,-limit,limit),clampf(yaw_rad,-limit,limit))
		return true
	return false


func _command_engine_roster(target_ids: Array[String]) -> void:
	for index in range(engine_states.size()):
		var engine_id := str(engine_states[index].get("id",""))
		var should_run := target_ids.has(engine_id)
		if bool(engine_states[index].get("running",false)) != should_run:
			set_engine_running(engine_id,should_run)


func _select_landing_engine_roster(altitude_m: float) -> Array[String]:
	var center_ids: Array[String] = []
	var inner_ids: Array[String] = []
	for engine in engine_states:
		var role := str(engine.get("role",""))
		if role == "CENTER_GIMBALLED":
			center_ids.append(str(engine.get("id","")))
		elif role == "INNER_GIMBALLED":
			inner_ids.append(str(engine.get("id","")))
	if center_ids.is_empty():
		var fallback: Array[String] = []
		for index in range(mini(3,engine_states.size())):
			fallback.append(str(engine_states[index].get("id","")))
		return fallback
	var selected := center_ids.duplicate()
	if altitude_m > 100.0:
		selected.append_array(inner_ids)
		landing_engine_stage = "HIGH_THRUST_13"
	elif altitude_m > 35.0:
		for index in range(mini(2,inner_ids.size())):
			selected.append(inner_ids[index])
		landing_engine_stage = "DIVERT_5"
	else:
		landing_engine_stage = "TERMINAL_3"
	return selected


func set_recovery_target(target_position: Vector3) -> bool:
	if not target_position.is_finite() or flight_phase in ["SECURED","FAILED"]:
		return false
	recovery_target_position = target_position
	recovery_target_configured = true
	return true


func clear_recovery_target() -> void:
	recovery_target_configured = false
	recovery_target_position = Vector3.ZERO


func update_return_guidance(delta_s: float, target_position: Vector3, relative_air_velocity_world: Vector3 = Vector3.ZERO, density_kg_m3: float = 0.0, gravity_m_s2: float = 9.81) -> Dictionary:
	if not configured or control_mode != "AUTOPILOT" or not target_position.is_finite() or not is_finite(delta_s) or delta_s <= 0.0:
		return {"valid":false,"reason":"invalid_guidance_state"}
	if flight_phase not in ["BOOSTBACK","ENTRY","LANDING"]:
		return {"valid":false,"reason":"booster_not_in_return_phase"}
	var horizontal_error := Vector2(target_position.x-global_position.x,target_position.z-global_position.z)
	var horizontal_velocity := Vector2(linear_velocity.x,linear_velocity.z)
	var desired_horizontal_accel := horizontal_error*0.012-horizontal_velocity*0.18
	var max_lateral := 12.0 if flight_phase == "BOOSTBACK" else 4.0
	if desired_horizontal_accel.length() > max_lateral:
		desired_horizontal_accel = desired_horizontal_accel.normalized()*max_lateral
	var target_engine_ids: Array[String] = []
	var target_vertical_accel := 0.0
	if flight_phase == "BOOSTBACK":
		for index in range(mini(boostback_engine_count,engine_states.size())):
			target_engine_ids.append(str(engine_states[index].get("id","")))
		landing_engine_stage = "BOOSTBACK"
	elif flight_phase == "ENTRY":
		landing_engine_stage = "COAST"
	else:
		target_vertical_accel = clampf((-1.0-linear_velocity.y)*0.7,-5.0,5.0)
		target_engine_ids = _select_landing_engine_roster(maxf(global_position.y,0.0))
	_command_engine_roster(target_engine_ids)
	var desired_world_thrust := Vector3(desired_horizontal_accel.x,maxf(gravity_m_s2+target_vertical_accel,0.1),desired_horizontal_accel.y)
	var desired_local_thrust := global_basis.inverse()*desired_world_thrust
	var pitch_command := atan2(desired_local_thrust.x,maxf(absf(desired_local_thrust.y),0.001))
	var yaw_command := atan2(desired_local_thrust.z,maxf(absf(desired_local_thrust.y),0.001))
	var selected_max_thrust := 0.0
	for engine in engine_states:
		if target_engine_ids.has(str(engine.get("id",""))):
			selected_max_thrust += float(engine.get("max_thrust_n",0.0))
	var desired_accel := desired_world_thrust.length()
	throttle_command = clampf(desired_accel*mass/maxf(selected_max_thrust,1.0),0.0,1.0) if flight_phase != "ENTRY" else 0.0
	for engine in engine_states:
		if bool(engine.get("gimballed",false)):
			set_engine_gimbal(str(engine.get("id","")),pitch_command,yaw_command)
	if flight_phase == "ENTRY":
		var lateral_air_speed := Vector2(relative_air_velocity_world.x,relative_air_velocity_world.z).length()
		var fin_command := clampf(horizontal_error.length()/5000.0-lateral_air_speed/1500.0,-0.25,0.25)
		for index in range(aerodynamic_surfaces.size()):
			var sign := -1.0 if index%2==0 else 1.0
			set_aerodynamic_surface_command(str(aerodynamic_surfaces[index].get("id","")),fin_command*sign)
	if density_kg_m3 > 0.0 and relative_air_velocity_world.length_squared() > 0.0:
		simulate_aerodynamic_step(relative_air_velocity_world,density_kg_m3,Engine.is_in_physics_frame())
	guidance_status = "GUIDING_"+flight_phase
	last_guidance_result = {
		"valid":true,
		"phase":flight_phase,
		"target_position_m":[target_position.x,target_position.y,target_position.z],
		"horizontal_error_m":horizontal_error.length(),
		"desired_horizontal_acceleration_m_s2":[desired_horizontal_accel.x,desired_horizontal_accel.y],
		"desired_thrust_axis_local":[desired_local_thrust.x,desired_local_thrust.y,desired_local_thrust.z],
		"engine_stage":landing_engine_stage,
		"selected_engine_count":target_engine_ids.size(),
		"throttle_command":throttle_command,
		"gimbal_pitch_command_rad":pitch_command,
		"gimbal_yaw_command_rad":yaw_command
	}
	return last_guidance_result.duplicate(true)


func set_aerodynamic_surface_command(surface_id: String, command_rad: float) -> bool:
	if not is_finite(command_rad) or flight_phase in ["SECURED", "FAILED"]:
		return false
	for index in range(aerodynamic_surfaces.size()):
		if str(aerodynamic_surfaces[index]["id"]) == surface_id:
			aerodynamic_surfaces[index]["command_rad"] = clampf(command_rad, -float(aerodynamic_surfaces[index]["control_limit_rad"]), float(aerodynamic_surfaces[index]["control_limit_rad"]))
			return true
	return false


# Coefficient-based grid-fin / aerodynamic-surface model.
# Relative airflow is vehicle velocity minus local wind; coefficients and geometry are configuration inputs.
func simulate_aerodynamic_step(relative_air_velocity_world: Vector3, density_kg_m3: float, apply_to_body: bool = true) -> Dictionary:
	if not configured or not relative_air_velocity_world.is_finite() or not is_finite(density_kg_m3) or density_kg_m3 < 0.0:
		return {"valid": false, "reason": "invalid_aerodynamic_inputs"}
	var speed := relative_air_velocity_world.length()
	var dynamic_pressure := 0.5 * density_kg_m3 * speed * speed
	var total_force := Vector3.ZERO
	var total_torque := Vector3.ZERO
	var surface_results: Array[Dictionary] = []
	if speed > 0.0001 and dynamic_pressure > 0.0:
		var flow_direction := relative_air_velocity_world / speed
		for surface in aerodynamic_surfaces:
			var area := float(surface["area_m2"])
			var drag := dynamic_pressure * area * float(surface["drag_coefficient"])
			var command := float(surface["command_rad"])
			var lift_coefficient := float(surface["lift_coefficient_per_rad"]) * command
			var normal_local: Vector3 = surface["normal_local"]
			var normal_world := (global_basis * normal_local).normalized()
			var lift_direction := normal_world - flow_direction * normal_world.dot(flow_direction)
			var lift_force := Vector3.ZERO
			if lift_direction.length_squared() > 0.000001:
				lift_force = lift_direction.normalized() * dynamic_pressure * area * lift_coefficient
			var drag_force := -flow_direction * drag
			var force := drag_force + lift_force
			var local_position: Vector3 = surface["position_m"]
			var lever_arm: Vector3 = global_basis * local_position
			var torque := lever_arm.cross(force)
			total_force += force
			total_torque += torque
			surface_results.append({
				"id": surface["id"],
				"dynamic_pressure_pa": dynamic_pressure,
				"drag_force_n": drag_force,
				"lift_force_n": lift_force,
				"net_force_n": force,
				"torque_nm": torque,
				"command_rad": command
			})
			if apply_to_body and force.length_squared() > 0.0:
				apply_force(force, lever_arm)
	last_aerodynamic_result = {
		"valid": true,
		"dynamic_pressure_pa": dynamic_pressure,
		"relative_air_speed_m_s": speed,
		"total_force_n": total_force,
		"total_torque_nm": total_torque,
		"surfaces": surface_results
	}
	return last_aerodynamic_result.duplicate(true)


func get_telemetry() -> Dictionary:
	var engine_telemetry: Array[Dictionary] = []
	for engine in engine_states:
		var actual_gimbal: Vector2 = engine.get("gimbal_actual_rad",Vector2.ZERO)
		var commanded_gimbal: Vector2 = engine.get("gimbal_command_rad",Vector2.ZERO)
		engine_telemetry.append({
			"id":str(engine.get("id","")),
			"role":str(engine.get("role","")),
			"running":bool(engine.get("running",false)),
			"actual_throttle":float(engine.get("actual_throttle",0.0)),
			"health_fraction":float(engine.get("health_fraction",1.0)),
			"gimbal_actual_rad":[actual_gimbal.x,actual_gimbal.y],
			"gimbal_command_rad":[commanded_gimbal.x,commanded_gimbal.y],
			"restart_cooldown_remaining_s":float(engine.get("restart_cooldown_remaining_s",0.0)),
			"failure_reason":str(engine.get("failure_reason",""))
		})
	var ring_telemetry: Dictionary = hot_staging_ring.get_persistent_state() if is_instance_valid(hot_staging_ring) else {}
	return {
		"vehicle_id":vehicle_id,
		"configuration_id":configuration_id,
		"flight_phase":flight_phase,
		"control_mode":control_mode,
		"mass_kg":mass,
		"dry_mass_kg":dry_mass_kg,
		"propellant_remaining_kg":propellant_remaining_kg,
		"oxidizer_remaining_kg":oxidizer_remaining_kg,
		"methane_remaining_kg":methane_remaining_kg,
		"oxidizer_tank_pressure_pa":oxidizer_tank_pressure_pa,
		"methane_tank_pressure_pa":methane_tank_pressure_pa,
		"centre_of_mass_m":[center_of_mass.x,center_of_mass.y,center_of_mass.z],
		"inertia_kg_m2":[current_inertia_kg_m2.x,current_inertia_kg_m2.y,current_inertia_kg_m2.z],
		"engine_states":engine_telemetry,
		"aerodynamic_surfaces":aerodynamic_surfaces.duplicate(true),
		"guidance_status":guidance_status,
		"landing_engine_stage":landing_engine_stage,
		"recovery_outcome":recovery_outcome,
		"hot_staging_ring":ring_telemetry,
		"last_propulsion_result":last_propulsion_result.duplicate(true),
		"last_aerodynamic_result":last_aerodynamic_result.duplicate(true)
	}


func get_persistent_state() -> Dictionary:
	var saved_engines: Array[Dictionary] = []
	for engine in engine_states:
		var saved_engine := engine.duplicate(true)
		var engine_position: Vector3 = engine["position_m"]
		var gimbal_actual: Vector2 = engine.get("gimbal_actual_rad",Vector2.ZERO)
		var gimbal_command: Vector2 = engine.get("gimbal_command_rad",Vector2.ZERO)
		saved_engine["position_m"] = [engine_position.x, engine_position.y, engine_position.z]
		saved_engine["gimbal_actual_rad"] = [gimbal_actual.x,gimbal_actual.y]
		saved_engine["gimbal_command_rad"] = [gimbal_command.x,gimbal_command.y]
		saved_engines.append(saved_engine)
	var saved_surfaces: Array[Dictionary] = []
	for surface in aerodynamic_surfaces:
		var saved_surface := surface.duplicate(true)
		var surface_position: Vector3 = surface["position_m"]
		var surface_normal: Vector3 = surface["normal_local"]
		saved_surface["position_m"] = [surface_position.x, surface_position.y, surface_position.z]
		saved_surface["normal_local"] = [surface_normal.x, surface_normal.y, surface_normal.z]
		saved_surfaces.append(saved_surface)
	return {
		"vehicle_id": vehicle_id,
		"configuration_id": configuration_id,
		"mission_id": mission_id,
		"recovery_target_id": recovery_target_id,
		"position_m": [global_position.x, global_position.y, global_position.z],
		"rotation_rad": [global_rotation.x, global_rotation.y, global_rotation.z],
		"linear_velocity_m_s": [linear_velocity.x, linear_velocity.y, linear_velocity.z],
		"angular_velocity_rad_s": [angular_velocity.x, angular_velocity.y, angular_velocity.z],
		"dry_mass_kg": dry_mass_kg,
		"propellant_capacity_kg": propellant_capacity_kg,
		"propellant_remaining_kg": propellant_remaining_kg,
		"oxidizer_initial_kg":oxidizer_initial_kg,
		"oxidizer_remaining_kg":oxidizer_remaining_kg,
		"methane_initial_kg":methane_initial_kg,
		"methane_remaining_kg":methane_remaining_kg,
		"oxidizer_tank_pressure_pa":oxidizer_tank_pressure_pa,
		"methane_tank_pressure_pa":methane_tank_pressure_pa,
		"propellant_slosh_offset_m":[propellant_slosh_offset_m.x,propellant_slosh_offset_m.y],
		"center_of_mass_m":[center_of_mass.x,center_of_mass.y,center_of_mass.z],
		"inertia_kg_m2":[current_inertia_kg_m2.x,current_inertia_kg_m2.y,current_inertia_kg_m2.z],
		"hot_staging_required":hot_staging_required,
		"stack_attached":stack_attached,
		"boostback_engine_count":boostback_engine_count,
		"landing_engine_stage":landing_engine_stage,
		"guidance_status":guidance_status,
		"recovery_target_position_m":[recovery_target_position.x,recovery_target_position.y,recovery_target_position.z],
		"recovery_target_configured":recovery_target_configured,
		"recovery_outcome":recovery_outcome,
		"recovery_event":recovery_event.duplicate(true),
		"last_guidance_result":last_guidance_result.duplicate(true),
		"hot_staging_ring":hot_staging_ring.get_persistent_state() if is_instance_valid(hot_staging_ring) else {},
		"throttle_command": throttle_command,
		"control_mode": control_mode,
		"flight_phase": flight_phase,
		"engine_states": saved_engines,
		"aerodynamic_surfaces": saved_surfaces
	}


func apply_persistent_state(state: Dictionary) -> bool:
	if not configured or str(state.get("configuration_id", "")) != configuration_id:
		return false
	var remaining := float(state.get("propellant_remaining_kg", -1.0))
	if not is_finite(remaining) or remaining < 0.0 or remaining > propellant_capacity_kg:
		return false
	var saved_engines: Variant = state.get("engine_states", [])
	if not saved_engines is Array or saved_engines.size() != engine_states.size():
		return false
	var saved_by_id: Dictionary = {}
	for item in saved_engines:
		if not item is Dictionary:
			return false
		saved_by_id[str(item.get("id", ""))] = item.duplicate(true)
	for index in range(engine_states.size()):
		var engine_id := str(engine_states[index]["id"])
		if not saved_by_id.has(engine_id):
			return false
		var saved_engine: Dictionary = saved_by_id[engine_id]
		engine_states[index]["running"] = bool(saved_engine.get("running",false))
		engine_states[index]["actual_throttle"] = clampf(float(saved_engine.get("actual_throttle",0.0)),0.0,1.0)
		engine_states[index]["ignition_elapsed_s"] = maxf(float(saved_engine.get("ignition_elapsed_s",0.0)),0.0)
		engine_states[index]["restart_cooldown_remaining_s"] = maxf(float(saved_engine.get("restart_cooldown_remaining_s",0.0)),0.0)
		engine_states[index]["health_fraction"] = clampf(float(saved_engine.get("health_fraction",1.0)),0.0,1.0)
		engine_states[index]["failure_reason"] = str(saved_engine.get("failure_reason",""))
		var saved_gimbal: Variant = saved_engine.get("gimbal_actual_rad",[0.0,0.0])
		var saved_gimbal_command: Variant = saved_engine.get("gimbal_command_rad",[0.0,0.0])
		if saved_gimbal is Vector2:
			engine_states[index]["gimbal_actual_rad"] = saved_gimbal
		elif saved_gimbal is Array and saved_gimbal.size() >= 2:
			engine_states[index]["gimbal_actual_rad"] = Vector2(float(saved_gimbal[0]),float(saved_gimbal[1]))
		if saved_gimbal_command is Vector2:
			engine_states[index]["gimbal_command_rad"] = saved_gimbal_command
		elif saved_gimbal_command is Array and saved_gimbal_command.size() >= 2:
			engine_states[index]["gimbal_command_rad"] = Vector2(float(saved_gimbal_command[0]),float(saved_gimbal_command[1]))
	var saved_surfaces: Variant = state.get("aerodynamic_surfaces", [])
	if not saved_surfaces is Array or saved_surfaces.size() != aerodynamic_surfaces.size():
		return false
	var saved_commands: Dictionary = {}
	for item in saved_surfaces:
		if not item is Dictionary:
			return false
		saved_commands[str(item.get("id", ""))] = float(item.get("command_rad", 0.0))
	for index in range(aerodynamic_surfaces.size()):
		var surface_id := str(aerodynamic_surfaces[index]["id"])
		if not saved_commands.has(surface_id) or not is_finite(float(saved_commands[surface_id])):
			return false
		aerodynamic_surfaces[index]["command_rad"] = clampf(float(saved_commands[surface_id]), -float(aerodynamic_surfaces[index]["control_limit_rad"]), float(aerodynamic_surfaces[index]["control_limit_rad"]))
	var saved_ring: Variant = state.get("hot_staging_ring",{})
	if not is_instance_valid(hot_staging_ring):
		return false
	if saved_ring is Dictionary and not saved_ring.is_empty():
		if not hot_staging_ring.restore_persistent_state(saved_ring):
			return false
	# Older World records only carried total propellant; split them using the
	# configuration's oxidizer fraction rather than rejecting the entire save.
	var saved_oxidizer := float(state.get("oxidizer_remaining_kg",remaining*oxidizer_mass_fraction))
	var saved_methane := float(state.get("methane_remaining_kg",remaining-saved_oxidizer))
	if not is_finite(saved_oxidizer) or not is_finite(saved_methane) or saved_oxidizer < 0.0 or saved_methane < 0.0 or absf(saved_oxidizer+saved_methane-remaining) > 0.1:
		return false
	oxidizer_remaining_kg = saved_oxidizer
	methane_remaining_kg = saved_methane
	oxidizer_tank_pressure_pa = maxf(float(state.get("oxidizer_tank_pressure_pa",nominal_feed_pressure_pa)),0.0)
	methane_tank_pressure_pa = maxf(float(state.get("methane_tank_pressure_pa",nominal_feed_pressure_pa)),0.0)
	var saved_slosh: Variant = state.get("propellant_slosh_offset_m",[0.0,0.0])
	if saved_slosh is Array and saved_slosh.size() >= 2:
		propellant_slosh_offset_m = Vector2(float(saved_slosh[0]),float(saved_slosh[1]))
	propellant_remaining_kg = remaining
	stack_attached = bool(state.get("stack_attached",false))
	_sync_mass_properties()
	throttle_command = clampf(float(state.get("throttle_command", 0.0)), 0.0, 1.0)
	control_mode = str(state.get("control_mode", "AUTOPILOT"))
	if control_mode not in ["MANUAL", "AUTOPILOT"]:
		return false
	var phase := str(state.get("flight_phase", "PAD"))
	if phase not in VALID_PHASES:
		return false
	flight_phase = phase
	boostback_engine_count = clampi(int(state.get("boostback_engine_count",boostback_engine_count)),1,engine_states.size())
	landing_engine_stage = str(state.get("landing_engine_stage","IDLE"))
	guidance_status = str(state.get("guidance_status","IDLE"))
	recovery_target_configured = bool(state.get("recovery_target_configured",false))
	recovery_outcome = str(state.get("recovery_outcome","NONE"))
	recovery_event = state.get("recovery_event",{}).duplicate(true) if state.get("recovery_event",{}) is Dictionary else {}
	var saved_target: Variant = state.get("recovery_target_position_m",[0.0,0.0,0.0])
	if saved_target is Array and saved_target.size() >= 3:
		recovery_target_position = Vector3(float(saved_target[0]),float(saved_target[1]),float(saved_target[2]))
	last_guidance_result = state.get("last_guidance_result",{}).duplicate(true) if state.get("last_guidance_result",{}) is Dictionary else {}
	mission_id = str(state.get("mission_id", ""))
	recovery_target_id = str(state.get("recovery_target_id", ""))
	_apply_vector_state(state, "position_m", "global_position")
	_apply_vector_state(state, "linear_velocity_m_s", "linear_velocity")
	_apply_vector_state(state, "angular_velocity_rad_s", "angular_velocity")
	var rotation_data: Variant = state.get("rotation_rad", [])
	if rotation_data is Array and rotation_data.size() >= 3:
		global_rotation = Vector3(float(rotation_data[0]), float(rotation_data[1]), float(rotation_data[2]))
	return true


func _apply_vector_state(state: Dictionary, key: String, property_name: String) -> void:
	var values: Variant = state.get(key, [])
	if not values is Array or values.size() < 3:
		return
	var vector := Vector3(float(values[0]), float(values[1]), float(values[2]))
	if not vector.is_finite():
		return
	if property_name == "global_position":
		global_position = vector
	elif property_name == "linear_velocity":
		linear_velocity = vector
	elif property_name == "angular_velocity":
		angular_velocity = vector


func _vector_from_value(value: Variant) -> Vector3:
	if value is Vector3:
		return value
	if value is Array and value.size() >= 3:
		return Vector3(float(value[0]), float(value[1]), float(value[2]))
	return Vector3.ZERO


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	physics_integration_count += 1
	# Godot has already integrated native gravity and other forces when this
	# callback runs. Add the pending engine impulse using the body's live inverse
	# mass/inertia, leaving the physics server to solve the interstage joint.
	if _pending_propulsion_force_world.length_squared() > 0.0:
		state.linear_velocity += _pending_propulsion_force_world * state.inverse_mass * state.step
	if _pending_propulsion_torque_world.length_squared() > 0.0:
		state.angular_velocity += state.inverse_inertia * _pending_propulsion_torque_world * state.step
	_pending_propulsion_force_world = Vector3.ZERO
	_pending_propulsion_torque_world = Vector3.ZERO


func _physics_process(delta: float) -> void:
	if is_instance_valid(hot_staging_ring):
		hot_staging_ring.tick(delta)
	if configured and flight_phase not in ["SECURED", "FAILED"]:
		if control_mode == "AUTOPILOT" and recovery_target_configured and flight_phase in ["BOOSTBACK","ENTRY","LANDING"]:
			var local_density := FlightModel.air_density(maxf(global_position.y,0.0))
			update_return_guidance(delta,recovery_target_position,linear_velocity,local_density,STANDARD_GRAVITY_M_S2)
		var propulsion_transient := throttle_command > 0.001
		for engine in engine_states:
			if bool(engine.get("running",false)) or float(engine.get("actual_throttle",0.0)) > 0.001 or float(engine.get("restart_cooldown_remaining_s",0.0)) > 0.0:
				propulsion_transient = true
				break
		if propulsion_transient and not stack_attached:
			simulate_propulsion_step(delta,true)
