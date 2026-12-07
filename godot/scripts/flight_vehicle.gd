extends RigidBody3D
class_name FlightVehicle

const FlightModel = preload("res://scripts/flight_model.gd")
const PropellantSystem = preload("res://scripts/propellant_system.gd")
const ResearchCatalog = preload("res://scripts/research_vehicle_catalog.gd")
const OceanRecoveryModel = preload("res://scripts/ocean_recovery_model.gd")
const EARTH_RADIUS_M := 6371000.0
const EARTH_CENTRE := Vector3(0.0,-6371000.0,0.0)
const EARTH_MU := 3.986004418e14

var config: Dictionary = {}
var selected_vehicle_profile_id := "v3_ship"
var selected_vehicle_profile: Dictionary = {}
var selected_failure_scenario_id := "none"
var selected_failure_scenario: Dictionary = {}
var selected_engine_count := 6
var landing_gear_enabled := false
var catch_capable := true
var landing_feed_pressure_fraction := 1.0
var landing_gear_damage_fraction := 0.0
var post_landing_fire_active := false
var post_landing_fire_pending := false
var post_landing_fire_suppressed := false
var post_landing_fire_visual: Node3D
var post_landing_fire_delay_remaining_s := 0.0
var ocean_recovery_outcome := "NOT_ATTEMPTED"
var ocean_damage_fraction := 0.0
var ocean_floating_elapsed_s := 0.0
var landing_gear_visuals: Array[Node3D] = []
var catch_pin_visuals: Array[Node3D] = []
var landing_gear_collision_shapes: Array[CollisionShape3D] = []
var external_model_root: Node3D
var current_profile_scale_y := 1.0
var throttle_command := 0.0
var pilot_throttle_override := false
var pilot_throttle_command := 0.0
var pitch_command := 0.0
var yaw_command := 0.0
var roll_command := 0.0
var control_mode := "MANUAL"
var pilot_pitch_input := 0.0
var pilot_yaw_input := 0.0
var pilot_roll_input := 0.0
var engine_running: Array[bool] = []
var engine_actual_throttle: Array[float] = []
var engine_start_elapsed_s: Array[float] = []
var engine_gimbal_pitch_actual: Array[float] = []
var engine_gimbal_yaw_actual: Array[float] = []
var engine_health_fraction: Array[float] = []
var engine_ignition_delay_s := 0.08
var engine_ignition_stagger_s := 0.015
var engine_restart_cooldown_s := 0.35
var engine_restart_cooldown_remaining_s: Array[float] = []
var engine_spool_up_rate_per_s := 6.0
var engine_spool_down_rate_per_s := 3.5
var engine_gimbal_rate_rad_s := deg_to_rad(12.0)
var engine_is_vacuum: Array[bool] = []
var engine_positions: Array[Vector3] = []
var nozzle_nodes: Array[Node3D] = []
var plume_nodes: Array[MeshInstance3D] = []
var flap_pivots: Array[Node3D] = []
var flap_base_angles: Array[float] = []
var rcs_plume_nodes: Array[MeshInstance3D] = []
var rcs_available := true
var rcs_active := false
var rcs_demand := 0.0
var catch_arms_ready := false
var catch_latched := false
var catch_latch_joints: Array[Generic6DOFJoint3D] = []
var left_pin_contact_body: StaticBody3D
var right_pin_contact_body: StaticBody3D
var left_pin_sensor: Area3D
var right_pin_sensor: Area3D
var current_thrust_n := 0.0
var dry_mass_kg := 120000.0
var propellant_remaining_kg := 450000.0
var oxidizer_remaining_kg := 352350.0
var fuel_remaining_kg := 97650.0
var oxidizer_initial_kg := 352350.0
var fuel_initial_kg := 97650.0
var oxidizer_tank_pressure_pa := 1800000.0
var fuel_tank_pressure_pa := 1800000.0
var tank_nominal_pressure_pa := 1800000.0
var tank_minimum_feed_pressure_pa := 1200000.0
var tank_pressure_recovery_pa_s := 200000.0
var tank_pressure_drawdown_pa_s := 800000.0
var propellant_oxidizer_mass_fraction := 0.783
var propellant_slosh_response_rate_per_s := 0.8
var propellant_maximum_slosh_m := 0.65
var oxidizer_tank_bottom_y_m := -2.0
var oxidizer_tank_height_m := 17.0
var fuel_tank_bottom_y_m := -19.0
var fuel_tank_height_m := 17.0
var propellant_slosh_offset_local := Vector2.ZERO
var _previous_velocity_for_slosh := Vector3.ZERO
var dry_center_of_mass_local := Vector3(0.0,-2.5,0.0)
var propellant_center_of_mass_local := Vector3(0.0,1.8,0.0)
var center_of_mass_local := Vector3.ZERO
var current_inertia_kg_m2 := Vector3.ZERO
var structural_load_fraction := 0.0
var peak_structural_load_fraction := 0.0
var structural_damage_fraction := 0.0
var structural_failure_triggered := false
var structural_component_names: Array[String] = ["PRESSURE_VESSEL","ENGINE_THRUST_FRAME","FLAP_HINGES","CATCH_PIN_ATTACHMENTS"]
var structural_component_damage_fractions: Array[float] = [0.0,0.0,0.0,0.0]
var _previous_velocity_for_loads := Vector3.ZERO
var structural_max_q_pa := 55000.0
var structural_max_axial_g := 5.0
# Initial pad contact and the locked interstage joint can generate a brief
# constraint-settling impulse. Do not interpret spawn resolution as flight damage.
var structural_loads_grace_remaining_s := 0.0
var structural_last_measured_acceleration_m_s2 := Vector3.ZERO
var structural_last_delta_s := 0.0
var structural_last_gravity_m_s2 := 0.0
var structural_max_lateral_g := 3.0
var initial_propellant_kg := 450000.0
var atmosphere_settings := {"sea_level_density_kg_m3":1.225,"scale_height_m":8500.0,"gravity_m_s2":9.81,"wind_speed_m_s":0.0,"wind_direction_degrees":0.0}
var autopilot_phase := "IDLE"
var autopilot_target_altitude_m := 6000.0
var flight_plan_type := "SUBORBITAL"
var flight_plan_inclination_degrees := 28.5
var orbital_plane_normal := Vector3(0.0,0.0,-1.0)
var orbital_coast_elapsed_s := 0.0
var orbital_period_s := 0.0
var orbital_target_speed_m_s := 0.0
var orbital_insertion_complete := false
var autopilot_hold_timer_s := 0.0
var engine_out_triggered := false
var engine_out_index := -1
var landing_fuel_target_fraction := 0.18
var landing_fuel_floor_fraction := 0.15
var landing_burn_budget_seconds := 23.0
var current_flap_deflections: Array[float] = [0.0,0.0,0.0,0.0]
var flap_actuator_rate_rad_s := deg_to_rad(18.0)
var flight_event_sequence := 0
var last_flight_event := ""
var last_flight_event_detail := ""
var touchdown_detected := false
var max_q_pa := 0.0
var mach_number := 0.0
var target_error_m := 0.0
var target_position := Vector3.ZERO
var landing_destination_id := "LAUNCH_SITE"
var catch_height_m := 75.0
var catch_body_origin_m := 58.0
var launch_site_origin := Vector3.ZERO
var dynamic_pressure_pa := 0.0
var ambient_pressure_pa := 101325.0
var ambient_temperature_k := 288.15
var convective_heat_flux_w_m2 := 0.0
var space_thermal_flux_w_m2 := 0.0
var solar_direction_world := Vector3(1.0,0.0,0.0)
var peak_convective_heat_flux_w_m2 := 0.0
var tps_surface_temperature_k := 290.0
var tps_damage_fraction := 0.0
var tps_zone_names: Array[String] = ["NOSE","WINDWARD_HULL","LEEWARD_HULL","FLAPS"]
var tps_zone_temperatures_k: Array[float] = [290.0,290.0,290.0,290.0]
var tps_zone_damage_fractions: Array[float] = [0.0,0.0,0.0,0.0]
var tps_zone_convective_multipliers: Array[float] = [1.0,0.62,0.12,0.48]
var tps_zone_thermal_mass_j_m2_k: Array[float] = [260000.0,420000.0,360000.0,190000.0]
var tps_zone_damage_thresholds_k: Array[float] = [1850.0,1750.0,1750.0,1550.0]
var tps_zone_damage_rates: Array[float] = [1.0/200000.0,1.0/180000.0,1.0/180000.0,1.0/120000.0]
var aerodynamic_drag_n := 0.0
var _flow_texture: Texture2D
var _hull_texture: Texture2D
var _tile_texture: Texture2D
var _frost_texture: Texture2D
var _cryo_particles: Array[GPUParticles3D] = []
var _q_ring: MeshInstance3D
var _mach_ring: MeshInstance3D
var _belly_flow: MeshInstance3D
var body_visual_root: Node3D
var nose_visual_root: Node3D
var surface_wear_root: Node3D
var _hull_material: StandardMaterial3D
var external_model_loaded := false
var external_raptor_loaded := false
var external_booster_group_found := false
var external_booster_group_hidden := false

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 16
	_create_pin_contact_sensors()
	_load_configuration()
	_load_propellant_configuration()
	engine_restart_cooldown_s = maxf(float(config.get("engines",{}).get("restart_cooldown_s",0.35)),0.0)
	dry_mass_kg = float(config.get("dry_mass_kg", 120000.0))
	initial_propellant_kg = float(config.get("propellant_mass_kg", 450000.0))
	propellant_remaining_kg = initial_propellant_kg
	_reset_propellant_system()
	mass = dry_mass_kg + propellant_remaining_kg
	linear_damp = 0.0
	angular_damp = 0.025
	gravity_scale = 1.0
	_build_textures()
	_build_vehicle_visuals()
	_load_external_visual_asset()
	apply_research_profile("v3_ship",false)
	_sync_mass_properties()
	_reset_engine_transients()

func _load_configuration() -> void:
	var file := FileAccess.open("res://config/prototype_ship.json", FileAccess.READ)
	if file == null:
		push_error("Prototype vehicle configuration could not be opened.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		config = parsed
	else:
		push_error("Prototype vehicle configuration is invalid JSON.")

func _load_propellant_configuration() -> void:
	var settings: Dictionary = config.get("propellant_system",{})
	propellant_oxidizer_mass_fraction = clampf(float(settings.get("oxidizer_mass_fraction",0.783)),0.0,1.0)
	tank_nominal_pressure_pa = maxf(float(settings.get("nominal_tank_pressure_pa",1800000.0)),1.0)
	tank_minimum_feed_pressure_pa = clampf(float(settings.get("minimum_feed_pressure_pa",1200000.0)),0.0,tank_nominal_pressure_pa)
	tank_pressure_recovery_pa_s = maxf(float(settings.get("pressure_recovery_pa_s",200000.0)),0.0)
	tank_pressure_drawdown_pa_s = maxf(float(settings.get("pressure_drawdown_pa_s",800000.0)),0.0)
	oxidizer_tank_bottom_y_m = float(settings.get("oxidizer_tank_bottom_y_m",-2.0))
	oxidizer_tank_height_m = maxf(float(settings.get("oxidizer_tank_height_m",17.0)),0.1)
	fuel_tank_bottom_y_m = float(settings.get("fuel_tank_bottom_y_m",-19.0))
	fuel_tank_height_m = maxf(float(settings.get("fuel_tank_height_m",17.0)),0.1)
	propellant_slosh_response_rate_per_s = maxf(float(settings.get("slosh_response_rate_per_s",0.8)),0.0)
	propellant_maximum_slosh_m = maxf(float(settings.get("maximum_lateral_slosh_m",0.65)),0.0)


func _build_textures() -> void:
	var hull_image := Image.create(256, 512, false, Image.FORMAT_RGBA8)
	for y in range(512):
		for x in range(256):
			var ring_phase := fposmod(float(y),24.4)
			var circumferential_weld := ring_phase < 0.9 or ring_phase > 23.5
			# Longitudinal seams are modelled per ring in geometry, not repeated as four false texture stripes.
			var longitudinal_weld := false
			var brushed_grain := 0.010 * sin(float(x) * 2.7) + 0.004 * sin(float(x) * 9.1 + float(y) * 0.04)
			var broad_reflection := 0.018 * sin(float(x) * 0.11) + 0.009 * cos(float(y) * 0.17)
			var weathering := 0.012 * sin(float(x) * 0.37 + float(y) * 0.021)
			var shade := clampf(0.79 + brushed_grain + broad_reflection + weathering - (0.13 if circumferential_weld else 0.0) - (0.055 if longitudinal_weld else 0.0), 0.0, 1.0)
			hull_image.set_pixel(x, y, Color(shade, shade * 1.012, shade * 1.035, 1.0))
	_hull_texture = ImageTexture.create_from_image(hull_image)
	var plume_image := Image.create(64, 256, false, Image.FORMAT_RGBA8)
	for y in range(256):
		var t := float(y) / 255.0
		var alpha := pow(1.0 - t, 1.35) * 0.9
		for x in range(64):
			var radial := absf((float(x) / 63.0) - 0.5) * 2.0
			var core := 1.0 - smoothstep(0.18, 1.0, radial)
			var hot := clampf(1.0 - t * 1.4, 0.0, 1.0)
			plume_image.set_pixel(x, y, Color(1.0, 0.42 + hot * 0.48, 0.12 + hot * 0.28, alpha * core))
	_flow_texture = ImageTexture.create_from_image(plume_image)
	# Procedural ceramic TPS: staggered, individually shaded hexagonal tiles with narrow expansion gaps.
	var tile_image := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	for y in range(256):
		for x in range(256):
			var row := int(floor(float(y) / 18.0))
			var shifted_x := float(x) + (10.0 if row % 2 == 1 else 0.0)
			var cx := fposmod(shifted_x, 20.0) - 10.0
			var cy := fposmod(float(y), 18.0) - 9.0
			var edge := absf(cx) > 8.8 or absf(cy) > 7.8 or absf(cx) * 0.52 + absf(cy) > 9.0
			var tile_noise := 0.012 * sin(float(x) * 0.19 + float(y) * 0.13) + 0.006 * cos(float(x) * 0.41)
			var tile_tone := clampf(0.105 + tile_noise, 0.075, 0.135)
			if edge:
				tile_tone *= 0.42
			tile_image.set_pixel(x, y, Color(tile_tone, tile_tone * 1.018, tile_tone * 1.04, 1.0))
	_tile_texture = ImageTexture.create_from_image(tile_image)
	# Frost/condensation mask: translucent, irregular patches rather than a solid white coat.
	var frost_image := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	for y in range(256):
		for x in range(256):
			var n := 0.5 + 0.25 * sin(float(x) * 0.071) * cos(float(y) * 0.053) + 0.18 * sin(float(x + y) * 0.117)
			var alpha := clampf((n - 0.38) * 0.38, 0.0, 0.22)
			frost_image.set_pixel(x, y, Color(0.72, 0.86, 0.94, alpha))
	_frost_texture = ImageTexture.create_from_image(frost_image)

func _find_visual_node(root: Node, token: String) -> Node:
	if root.name.to_lower().replace(" ","_").replace(".","").contains(token):
		return root
	for child in root.get_children():
		var found := _find_visual_node(child,token)
		if found != null:
			return found
	return null


func _hide_external_subassembly(node: Node) -> void:
	var clean_name := node.name.to_lower().replace(" ","_").replace(".","")
	if clean_name.contains("superheavy") or clean_name.contains("foward_flap") or clean_name.contains("aft_flaps"):
		if node is Node3D:
			(node as Node3D).visible = false
	for child in node.get_children():
		_hide_external_subassembly(child)


func _load_external_visual_asset() -> void:
	const ASSET_PATH := "res://assets/starship-block3-mobile.glb"
	if not ResourceLoader.exists(ASSET_PATH):
		return
	var packed := load(ASSET_PATH) as PackedScene
	if packed == null:
		push_warning("Licensed V3 GLB was present but could not be loaded; using procedural body fallback.")
		return
	var imported_stack := packed.instantiate() as Node3D
	if imported_stack == null:
		push_warning("Licensed V3 GLB root was not Node3D; using procedural body fallback.")
		return
	# Audit the source hierarchy before hiding its incomplete Booster subtree from solo-Ship flight.
	var source_booster_group := _find_visual_node(imported_stack,"superheavy") as Node3D
	external_booster_group_found = source_booster_group != null
	# Source analysis identifies only 13 Booster Raptor positions; the separate procedural booster scene supplies 33.
	# Source model bounds: ship group y=14.5..25.1 within a 25.1-unit full stack.
	# Scale that 10.6-unit ship envelope to 52.1 m and align skirt/nose to our physics origin.
	var model_scale := 52.1/(25.1-14.5)
	imported_stack.scale = Vector3.ONE*model_scale
	imported_stack.position.y = -22.5-14.5*model_scale
	_hide_external_subassembly(imported_stack)
	external_booster_group_hidden = source_booster_group != null and not source_booster_group.visible
	imported_stack.name = "LicensedStarshipV3Exterior"
	external_model_root = imported_stack
	add_child(imported_stack)
	body_visual_root.visible = false
	external_model_loaded = true
	var imported_raptor := _find_visual_node(imported_stack,"raptor")
	if imported_raptor != null:
		external_raptor_loaded = true
		# Keep the detailed CC BY Raptor 3 engine meshes and retain simulator-controlled
		# plume/light nodes plus the procedural gimbal ring/actuator animation.
		for nozzle in nozzle_nodes:
			for component in nozzle.get_children():
				if component is MeshInstance3D and not plume_nodes.has(component):
					var component_name := component.name.to_lower()
					if component_name in ["proceduralchamber","proceduralinjector","proceduralbell","proceduralnozzlelip","proceduralfeedline"]:
						component.visible = false


func _build_vehicle_visuals() -> void:
	body_visual_root = Node3D.new()
	body_visual_root.name = "ProceduralBodyFallback"
	_hull_material = StandardMaterial3D.new()
	_hull_material.albedo_texture = _hull_texture
	_hull_material.metallic = 0.58
	_hull_material.roughness = 0.27
	_hull_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR

	# V3 public-envelope target: 9 m diameter and approximately 52.1 m overall ship height.
	# The 38.4 m barrel meets the 13.7 m ogive at y=15.9 m; total envelope is 52.1 m.
	var hull := MeshInstance3D.new()
	var hull_mesh := CylinderMesh.new()
	hull_mesh.top_radius = 4.5
	hull_mesh.bottom_radius = 4.5
	hull_mesh.height = 38.4
	hull_mesh.radial_segments = 64
	hull_mesh.rings = 12
	hull.mesh = hull_mesh
	hull.position.y = -3.3
	hull.material_override = _hull_material
	body_visual_root.add_child(hull)

	var nose_profile: Array[Vector2] = [
		Vector2(4.5,15.9),Vector2(4.5,17.5),Vector2(4.35,18.5),Vector2(4.0,20.0),
		Vector2(3.55,21.0),Vector2(3.1,22.0),Vector2(2.7,23.0),
		Vector2(2.2,26.1),Vector2(1.2,28.0),Vector2(0.0,29.6)
	]
	nose_visual_root = Node3D.new()
	nose_visual_root.name = "ProfileScaledNoseAndForwardHardware"
	body_visual_root.add_child(nose_visual_root)
	var nose := MeshInstance3D.new()
	nose.mesh = _make_revolved_profile(nose_profile, 64)
	nose.material_override = _hull_material
	nose_visual_root.add_child(nose)

	# The V3 research reference describes 21 barrel rings at 1.83 m each.
	# 20 internal circumferential joints are placed from the actual barrel datum.
	var weld_root := Node3D.new()
	weld_root.name = "ShipRingWeldDetails"
	body_visual_root.add_child(weld_root)
	var seam_material := StandardMaterial3D.new()
	seam_material.albedo_color = Color(0.39, 0.42, 0.44)
	seam_material.metallic = 0.72
	seam_material.roughness = 0.48
	var seam_highlight := StandardMaterial3D.new()
	seam_highlight.albedo_color = Color(0.66,0.68,0.68)
	seam_highlight.metallic = 0.78
	seam_highlight.roughness = 0.38
	for ring_index in range(1,21):
		var seam_y := -22.5 + 1.83*float(ring_index)
		var seam := MeshInstance3D.new()
		seam.name = "ShipRingSeam_%02d" % ring_index
		var seam_mesh := TorusMesh.new()
		seam_mesh.inner_radius = 4.482
		seam_mesh.outer_radius = 4.501
		seam_mesh.ring_segments = 64
		seam.mesh = seam_mesh
		seam.rotation.x = PI/2.0
		seam.position.y = seam_y
		seam.material_override = seam_material
		weld_root.add_child(seam)
		# Each rolled course has one longitudinal sheet-closing weld.
		var weld_angle := deg_to_rad(fposmod(float(ring_index)*137.507,360.0))
		var longitudinal := MeshInstance3D.new()
		longitudinal.name = "ShipLongitudinalWeld_%02d" % ring_index
		var longitudinal_mesh := CylinderMesh.new()
		longitudinal_mesh.top_radius = 0.014
		longitudinal_mesh.bottom_radius = 0.014
		longitudinal_mesh.height = 1.79
		longitudinal_mesh.radial_segments = 6
		longitudinal.mesh = longitudinal_mesh
		longitudinal.position = Vector3(cos(weld_angle)*4.502,seam_y+0.915,sin(weld_angle)*4.502)
		longitudinal.material_override = seam_highlight
		weld_root.add_child(longitudinal)
	# Six barrel subassemblies are described in the research; their exterior joins are subtle.
	for section_ring_boundary in [4,8,11,14,18]:
		var section_joint := MeshInstance3D.new()
		section_joint.name = "ShipBarrelSectionJoint_%02d" % section_ring_boundary
		var joint_mesh := TorusMesh.new()
		joint_mesh.inner_radius = 4.478
		joint_mesh.outer_radius = 4.507
		joint_mesh.ring_segments = 64
		section_joint.mesh = joint_mesh
		section_joint.rotation.x = PI/2.0
		section_joint.position.y = -22.5 + 1.83*float(section_ring_boundary)
		section_joint.material_override = seam_highlight
		weld_root.add_child(section_joint)
	# Bronze-coloured raceway collars are approximate photo-derived cues.
	var collar_material := StandardMaterial3D.new()
	collar_material.albedo_color = Color(0.34,0.27,0.17)
	collar_material.metallic = 0.74
	collar_material.roughness = 0.42
	for collar_y in [-1.0,6.8]:
		var collar := MeshInstance3D.new()
		collar.name = "ApproximateRacewayCollar"
		var collar_mesh := TorusMesh.new()
		collar_mesh.inner_radius = 4.49
		collar_mesh.outer_radius = 4.535
		collar_mesh.ring_segments = 64
		collar.mesh = collar_mesh
		collar.rotation.x = PI/2.0
		collar.position.y = collar_y
		collar.material_override = collar_material
		weld_root.add_child(collar)
	surface_wear_root = Node3D.new()
	surface_wear_root.name = "HistoricalSurfaceWear"
	surface_wear_root.visible = false
	body_visual_root.add_child(surface_wear_root)
	var wear_palette := [Color(0.34,0.35,0.34),Color(0.49,0.47,0.42),Color(0.28,0.30,0.31),Color(0.58,0.55,0.48)]
	for wear_index in range(12):
		var wear_patch := MeshInstance3D.new()
		wear_patch.name = "WeldHeatAndHandlingScuff_%02d" % wear_index
		var wear_angle := deg_to_rad(fposmod(float(wear_index)*97.0+31.0,360.0))
		var patch_height := 0.28+float((wear_index*7)%5)*0.16
		var patch_y := -19.5+float((wear_index*11)%34)*0.92
		wear_patch.mesh = _make_cylinder_sector_mesh(4.512,patch_y-patch_height*0.5,patch_y+patch_height*0.5,rad_to_deg(wear_angle)-2.0,rad_to_deg(wear_angle)+2.0,3)
		var wear_material := StandardMaterial3D.new()
		wear_material.albedo_color = wear_palette[wear_index%wear_palette.size()]
		wear_material.metallic = 0.38
		wear_material.roughness = 0.78
		wear_patch.material_override = wear_material
		surface_wear_root.add_child(wear_patch)

	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.045, 0.052, 0.060)
	dark.metallic = 0.32
	dark.roughness = 0.66
	var aft_skirt := MeshInstance3D.new()
	var skirt_mesh := CylinderMesh.new()
	skirt_mesh.top_radius = 4.48
	skirt_mesh.bottom_radius = 4.42
	skirt_mesh.height = 3.6
	skirt_mesh.radial_segments = 64
	aft_skirt.mesh = skirt_mesh
	aft_skirt.position.y = -20.7
	aft_skirt.material_override = dark
	body_visual_root.add_child(aft_skirt)

	# V3 catch-pin fairings sit on the nosecone at about 39.5 m above the skirt.
	# Their small steel pads and pin bars are represented separately from the collision proxies.
	var catch_pin_material := StandardMaterial3D.new()
	catch_pin_material.albedo_color = Color(0.34,0.38,0.41)
	catch_pin_material.metallic = 0.82
	catch_pin_material.roughness = 0.3
	var catch_pin_fairing_material := StandardMaterial3D.new()
	catch_pin_fairing_material.albedo_texture = _tile_texture
	catch_pin_fairing_material.metallic = 0.08
	catch_pin_fairing_material.roughness = 0.88
	for side in [-1.0,1.0]:
		var pin_fairing := MeshInstance3D.new()
		var fairing_mesh := BoxMesh.new()
		fairing_mesh.size = Vector3(0.55,0.22,0.55)
		pin_fairing.mesh = fairing_mesh
		pin_fairing.position = Vector3(side*4.72,17.08,0.0)
		pin_fairing.material_override = catch_pin_fairing_material
		nose_visual_root.add_child(pin_fairing)
		catch_pin_visuals.append(pin_fairing)
		var pin_bar := MeshInstance3D.new()
		var pin_mesh := CylinderMesh.new()
		pin_mesh.top_radius = 0.075
		pin_mesh.bottom_radius = 0.075
		pin_mesh.height = 0.52
		pin_bar.mesh = pin_mesh
		pin_bar.rotation.z = PI/2.0
		pin_bar.position = Vector3(side*4.75,16.92,0.0)
		pin_bar.material_override = catch_pin_material
		nose_visual_root.add_child(pin_bar)
		catch_pin_visuals.append(pin_bar)
		var pin_pad := MeshInstance3D.new()
		var pad_mesh := BoxMesh.new()
		pad_mesh.size = Vector3(0.26,0.10,0.34)
		pin_pad.mesh = pad_mesh
		pin_pad.position = Vector3(side*4.92,16.89,0.0)
		pin_pad.material_override = catch_pin_material
		nose_visual_root.add_child(pin_pad)
		catch_pin_visuals.append(pin_pad)

	# Windward thermal-protection coverage: a curved ~210-degree barrel sector plus the nose.
	var tile_material := StandardMaterial3D.new()
	tile_material.albedo_texture = _tile_texture
	tile_material.metallic = 0.08
	tile_material.roughness = 0.88
	tile_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var barrel_tiles := MeshInstance3D.new()
	barrel_tiles.mesh = _make_cylinder_sector_mesh(4.535,-22.35,15.75,-105.0,105.0,64)
	barrel_tiles.material_override = tile_material
	body_visual_root.add_child(barrel_tiles)
	var tiled_nose_profile: Array[Vector2] = []
	for profile_point in nose_profile:
		tiled_nose_profile.append(Vector2(profile_point.x + 0.035, profile_point.y))
	var nose_tiles := MeshInstance3D.new()
	nose_tiles.mesh = _make_profile_sector_mesh(tiled_nose_profile, -128.0, 128.0, 48)
	nose_tiles.material_override = tile_material
	nose_visual_root.add_child(nose_tiles)

	# Cryogenic frost patches around tank shoulders and service lines.
	var frost_material := StandardMaterial3D.new()
	frost_material.albedo_texture = _frost_texture
	frost_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	frost_material.roughness = 0.42
	var frost_sleeve := MeshInstance3D.new()
	frost_sleeve.mesh = _make_cylinder_sector_mesh(4.548,14.0,15.75,-180.0,180.0,96)
	frost_sleeve.material_override = frost_material
	body_visual_root.add_child(frost_sleeve)
	var aft_frost := MeshInstance3D.new()
	aft_frost.mesh = _make_cylinder_sector_mesh(4.548, -17.5, -13.8, -180.0, 180.0, 96)
	aft_frost.material_override = frost_material
	body_visual_root.add_child(aft_frost)

	# Low-rate white cryogenic vent clouds from tank and aft service vents.
	for vent_position in [Vector3(0.0, 18.2, -4.52), Vector3(3.2, 17.5, 3.2), Vector3(-3.2, 17.5, 3.2), Vector3(0.0, -15.8, -4.52)]:
		var vent := GPUParticles3D.new()
		vent.position = vent_position
		vent.amount = 28
		vent.emitting = true
		vent.lifetime = 3.8
		vent.randomness = 0.72
		var process_material := ParticleProcessMaterial.new()
		process_material.direction = Vector3(0.0, 1.0, 0.0)
		process_material.spread = 32.0
		process_material.initial_velocity_min = 0.55
		process_material.initial_velocity_max = 1.9
		process_material.gravity = Vector3(0.0, 0.7, 0.0)
		process_material.scale_min = 0.55
		process_material.scale_max = 1.35
		process_material.color = Color(0.82, 0.91, 0.98, 0.34)
		var vent_gradient := Gradient.new()
		vent_gradient.set_color(0,Color(0.82,0.91,0.98,0.30))
		vent_gradient.set_color(1,Color(0.82,0.91,0.98,0.0))
		var vent_ramp := GradientTexture1D.new()
		vent_ramp.gradient = vent_gradient
		process_material.color_ramp = vent_ramp
		vent.process_material = process_material
		var puff := SphereMesh.new()
		puff.radius = 0.42
		puff.height = 0.84
		var puff_material := StandardMaterial3D.new()
		puff_material.albedo_color = Color(0.82, 0.91, 0.98, 0.28)
		puff_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		puff_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		puff_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		puff.material = puff_material
		vent.draw_pass_1 = puff
		add_child(vent)
		_cryo_particles.append(vent)

	# Exactly four aerodynamic flaps: two small forward flaps, two large aft flaps.
	# Forward pair is on the leeward side (~140 degrees apart); aft pair are opposite.
	var aft_flap_material := StandardMaterial3D.new()
	aft_flap_material.albedo_texture = _tile_texture
	aft_flap_material.metallic = 0.12
	aft_flap_material.roughness = 0.82
	var rcs_plume_material := StandardMaterial3D.new()
	rcs_plume_material.albedo_color = Color(0.58,0.82,1.0,0.58)
	rcs_plume_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rcs_plume_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rcs_plume_material.emission_enabled = true
	rcs_plume_material.emission = Color(0.28,0.62,1.0)
	# The forward hinges run up the nose from ~43.3 to 48.6 m above the skirt.
	# Their outboard tips are shorter and swept aft. The aft pair hinge from ~15 to 8.6 m.
	var forward_outline: Array[Vector2] = [
		Vector2(-2.8,0.0), Vector2(2.5,0.0), Vector2(-1.7,3.7), Vector2(-3.7,3.7)
	]
	var aft_outline: Array[Vector2] = [
		Vector2(0.0,0.0), Vector2(-6.4,0.0), Vector2(-8.8,4.0), Vector2(-3.0,4.0)
	]
	var flap_definitions := [
		{"kind":"FORWARD","angle":98.0,"leeward_offset":14.0,"radius":3.1,"y":23.45,"outline":forward_outline},
		{"kind":"FORWARD","angle":262.0,"leeward_offset":-14.0,"radius":3.1,"y":23.45,"outline":forward_outline},
		{"kind":"AFT","angle":90.0,"leeward_offset":0.0,"radius":4.34,"y":-7.5,"outline":aft_outline},
		{"kind":"AFT","angle":270.0,"leeward_offset":0.0,"radius":4.34,"y":-7.5,"outline":aft_outline}
	]
	for definition in flap_definitions:
		var angle_deg := float(definition.angle)
		var angle := deg_to_rad(angle_deg)
		var radial := Vector3(sin(angle),0.0,cos(angle))
		var pivot := Node3D.new()
		var hinge_angle := angle + deg_to_rad(float(definition.get("leeward_offset",0.0)))
		pivot.position = radial * float(definition.radius) + Vector3(0.0,float(definition.y),0.0)
		pivot.set_meta("base_y",pivot.position.y)
		pivot.set_meta("base_radius",float(definition.radius))
		pivot.set_meta("base_angle_deg",angle_deg)
		pivot.set_meta("leeward_offset_deg",float(definition.get("leeward_offset",0.0)))
		pivot.rotation.y = hinge_angle
		add_child(pivot)
		var flap := MeshInstance3D.new()
		var is_forward := str(definition.kind) == "FORWARD"
		var root_offsets: Array[float] = []
		if is_forward:
			for outline_point in definition.outline:
				root_offsets.append(_nose_radius_at_y(nose_profile,float(definition.y)+outline_point.x)-float(definition.radius))
		var windward_face_side := -1 if rad_to_deg(angle) < 180.0 else 1
		flap.mesh = _make_flap_mesh(definition.outline,0.18 if is_forward else 0.70,0.18 if is_forward else 0.35,root_offsets,windward_face_side,is_forward,aft_flap_material,_hull_material,seam_material)
		pivot.add_child(flap)
		# Forward pair: three hinge stations and one actuator. Aft pair: four hinges,
		# with the third-from-top hinge carrying the bulkier central drive assembly.
		var hinge_stations: Array[float] = []
		if is_forward:
			hinge_stations.append_array([-2.35,0.0,2.35])
		else:
			hinge_stations.append_array([-0.55,-2.25,-4.15,-5.85])
		for hinge_y in hinge_stations:
			var hinge := MeshInstance3D.new()
			var hinge_mesh := CylinderMesh.new()
			hinge_mesh.top_radius = 0.095 if is_forward else 0.14
			hinge_mesh.bottom_radius = hinge_mesh.top_radius
			hinge_mesh.height = 0.58
			hinge.mesh = hinge_mesh
			hinge.position.y = hinge_y
			hinge.material_override = dark
			pivot.add_child(hinge)
			if not is_forward and is_equal_approx(hinge_y,-4.15):
				var central_drive := MeshInstance3D.new()
				var drive_mesh := CylinderMesh.new()
				drive_mesh.top_radius = 0.22
				drive_mesh.bottom_radius = 0.22
				drive_mesh.height = 0.82
				central_drive.mesh = drive_mesh
				central_drive.position = Vector3(0.20,hinge_y,0.28)
				central_drive.material_override = seam_material
				pivot.add_child(central_drive)
		if is_forward:
			var actuator := MeshInstance3D.new()
			actuator.name = "ProceduralGimbalActuator"
			var actuator_mesh := CylinderMesh.new()
			actuator_mesh.top_radius = 0.065
			actuator_mesh.bottom_radius = 0.09
			actuator_mesh.height = 1.0
			actuator.mesh = actuator_mesh
			actuator.position = Vector3(0.12,0.0,0.45)
			actuator.rotation.x = deg_to_rad(24.0)
			actuator.material_override = seam_material
			pivot.add_child(actuator)
		else:
			var static_aero_strip := MeshInstance3D.new()
			var strip_mesh := BoxMesh.new()
			strip_mesh.size = Vector3(0.34,6.4,0.75)
			static_aero_strip.mesh = strip_mesh
			static_aero_strip.position = Vector3(0.0,-3.2,0.20)
			static_aero_strip.material_override = aft_flap_material
			pivot.add_child(static_aero_strip)
			var leading_edge_cap := MeshInstance3D.new()
			var cap_mesh := BoxMesh.new()
			cap_mesh.size = Vector3(0.8,1.2,0.5)
			leading_edge_cap.mesh = cap_mesh
			leading_edge_cap.position = Vector3(0.0,0.55,0.36)
			leading_edge_cap.material_override = aft_flap_material
			pivot.add_child(leading_edge_cap)
		# Static-wick tip and hinge camera housing details.
		var camera_housing := MeshInstance3D.new()
		var camera_mesh := SphereMesh.new()
		camera_mesh.radius = 0.13
		camera_mesh.height = 0.26
		camera_housing.mesh = camera_mesh
		camera_housing.position = Vector3(0.18,0.0,0.08)
		camera_housing.material_override = dark
		pivot.add_child(camera_housing)
		var static_wick := MeshInstance3D.new()
		var wick_mesh := CylinderMesh.new()
		wick_mesh.top_radius = 0.035
		wick_mesh.bottom_radius = 0.035
		wick_mesh.height = 0.48
		static_wick.mesh = wick_mesh
		static_wick.rotation.z = PI/2.0
		static_wick.position = Vector3(0.0,-2.7 if is_forward else -5.9,3.7 if is_forward else 4.0)
		static_wick.material_override = seam_material
		pivot.add_child(static_wick)
		if not is_forward:
			# V3 public update describes RCS outlets routed through the aft-flap hinge region.
			# Port positions and internal plumbing are visual approximations, not published CAD.
			var rcs_manifold := MeshInstance3D.new()
			var manifold_mesh := BoxMesh.new()
			manifold_mesh.size = Vector3(0.42,0.34,0.58)
			rcs_manifold.mesh = manifold_mesh
			rcs_manifold.position = Vector3(0.0,-4.15,0.30)
			rcs_manifold.material_override = dark
			pivot.add_child(rcs_manifold)
			for outlet_side in [-1.0,1.0]:
				var rcs_outlet := MeshInstance3D.new()
				var outlet_mesh := CylinderMesh.new()
				outlet_mesh.top_radius = 0.075
				outlet_mesh.bottom_radius = 0.11
				outlet_mesh.height = 0.24
				rcs_outlet.mesh = outlet_mesh
				rcs_outlet.position = Vector3(outlet_side*0.20,-4.15,0.62)
				rcs_outlet.rotation.x = PI/2.0
				rcs_outlet.material_override = seam_material
				pivot.add_child(rcs_outlet)
				var rcs_plume := MeshInstance3D.new()
				var rcs_plume_mesh := CylinderMesh.new()
				rcs_plume_mesh.top_radius = 0.012
				rcs_plume_mesh.bottom_radius = 0.075
				rcs_plume_mesh.height = 0.62
				rcs_plume.mesh = rcs_plume_mesh
				rcs_plume.position = Vector3(outlet_side*0.20,-4.15,0.94)
				rcs_plume.rotation.x = PI/2.0
				rcs_plume.material_override = rcs_plume_material
				rcs_plume.visible = false
				pivot.add_child(rcs_plume)
				rcs_plume_nodes.append(rcs_plume)
		flap_pivots.append(pivot)
		flap_base_angles.append(hinge_angle)

	# V3-style six-engine ship cluster: three sea-level engines and three larger vacuum bells.
	var engines: Dictionary = config.get("engines", {})
	var plume_material := StandardMaterial3D.new()
	plume_material.albedo_texture = _flow_texture
	plume_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	plume_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plume_material.emission_enabled = true
	plume_material.emission = Color(1.0, 0.32, 0.08)
	plume_material.emission_energy_multiplier = 2.0
	for item in engines.get("positions_m", []):
		var p := Vector3(float(item.get("x", 0.0)), -22.35, float(item.get("z", 0.0)))
		var is_vacuum := str(item.get("type", "SEA_LEVEL")) == "VACUUM"
		engine_positions.append(p)
		engine_running.append(true)
		engine_actual_throttle.append(0.0)
		engine_start_elapsed_s.append(0.0)
		engine_restart_cooldown_remaining_s.append(0.0)
		engine_gimbal_pitch_actual.append(0.0)
		engine_gimbal_yaw_actual.append(0.0)
		engine_health_fraction.append(1.0)
		engine_is_vacuum.append(is_vacuum)
		var nozzle := Node3D.new()
		nozzle.position = p
		add_child(nozzle)
		# Raptor 3-inspired exposed engine assembly: compact chamber, injector head and bell.
		var chamber := MeshInstance3D.new()
		chamber.name = "ProceduralChamber"
		var chamber_mesh := CylinderMesh.new()
		chamber_mesh.top_radius = 0.38 if not is_vacuum else 0.48
		chamber_mesh.bottom_radius = 0.32 if not is_vacuum else 0.40
		chamber_mesh.height = 0.82
		chamber_mesh.radial_segments = 24
		chamber.mesh = chamber_mesh
		chamber.position.y = 0.08
		chamber.material_override = seam_material
		nozzle.add_child(chamber)
		var injector := MeshInstance3D.new()
		injector.name = "ProceduralInjector"
		var injector_mesh := CylinderMesh.new()
		injector_mesh.top_radius = 0.43 if not is_vacuum else 0.52
		injector_mesh.bottom_radius = 0.43 if not is_vacuum else 0.52
		injector_mesh.height = 0.16
		injector_mesh.radial_segments = 24
		injector.mesh = injector_mesh
		injector.position.y = 0.52
		injector.material_override = dark
		nozzle.add_child(injector)
		var gimbal_ring := MeshInstance3D.new()
		gimbal_ring.name = "ProceduralGimbalRing"
		var gimbal_mesh := TorusMesh.new()
		gimbal_mesh.inner_radius = 0.46 if not is_vacuum else 0.58
		gimbal_mesh.outer_radius = 0.52 if not is_vacuum else 0.64
		gimbal_mesh.ring_segments = 24
		gimbal_ring.mesh = gimbal_mesh
		gimbal_ring.position.y = -0.28
		gimbal_ring.rotation.x = PI / 2.0
		gimbal_ring.material_override = seam_material
		nozzle.add_child(gimbal_ring)
		for actuator_side in [-1.0,1.0]:
			var actuator := MeshInstance3D.new()
			var actuator_mesh := CylinderMesh.new()
			actuator_mesh.top_radius = 0.075
			actuator_mesh.bottom_radius = 0.095
			actuator_mesh.height = 0.72
			actuator.mesh = actuator_mesh
			actuator.position = Vector3(actuator_side * 0.43,-0.10,0.0)
			actuator.rotation.z = actuator_side * deg_to_rad(28.0)
			actuator.material_override = dark
			nozzle.add_child(actuator)
		var bell := MeshInstance3D.new()
		bell.name = "ProceduralBell"
		var bell_profile: Array[Vector2]
		if is_vacuum:
			bell_profile = [Vector2(0.94,-2.75),Vector2(0.88,-2.55),Vector2(0.68,-1.85),Vector2(0.43,-0.95),Vector2(0.34,-0.25),Vector2(0.36,-0.02)]
		else:
			bell_profile = [Vector2(0.62,-1.75),Vector2(0.58,-1.58),Vector2(0.43,-1.05),Vector2(0.29,-0.42),Vector2(0.31,-0.02)]
		bell.mesh = _make_revolved_profile(bell_profile, 32)
		bell.material_override = dark
		nozzle.add_child(bell)
		var lip := MeshInstance3D.new()
		lip.name = "ProceduralNozzleLip"
		var lip_mesh := TorusMesh.new()
		lip_mesh.inner_radius = 0.59 if not is_vacuum else 0.90
		lip_mesh.outer_radius = 0.65 if not is_vacuum else 0.96
		lip_mesh.ring_segments = 32
		lip.mesh = lip_mesh
		lip.position.y = -1.72 if not is_vacuum else -2.72
		lip.rotation.x = PI / 2.0
		lip.material_override = seam_material
		nozzle.add_child(lip)
		for side in [-1.0,1.0]:
			var feed_line := MeshInstance3D.new()
			feed_line.name = "ProceduralFeedLine"
			var feed_mesh := CylinderMesh.new()
			feed_mesh.top_radius = 0.045
			feed_mesh.bottom_radius = 0.045
			feed_mesh.height = 0.95
			feed_line.mesh = feed_mesh
			feed_line.position = Vector3(side * 0.31, -0.12, 0.18)
			feed_line.rotation.z = side * deg_to_rad(22.0)
			feed_line.material_override = seam_material
			nozzle.add_child(feed_line)
		nozzle_nodes.append(nozzle)
		var plume := MeshInstance3D.new()
		plume.name = "EnginePlume"
		var plume_profile: Array[Vector2] = [Vector2(0.12,0.0),Vector2(0.42,-1.5),Vector2(0.78,-5.5),Vector2(1.02,-11.0),Vector2(0.78,-16.0)]
		if is_vacuum:
			plume_profile = [Vector2(0.16,0.0),Vector2(0.62,-2.0),Vector2(1.05,-7.0),Vector2(1.38,-14.0),Vector2(1.0,-20.0)]
		plume.mesh = _make_revolved_profile(plume_profile, 20)
		plume.position.y = -1.8 if not is_vacuum else -2.8
		plume.material_override = plume_material
		plume.visible = false
		nozzle.add_child(plume)
		plume_nodes.append(plume)
		var engine_light := OmniLight3D.new()
		engine_light.name = "EngineLight"
		engine_light.light_color = Color(1.0,0.34,0.12)
		engine_light.light_energy = 0.0
		engine_light.omni_range = 14.0
		engine_light.position.y = -3.2
		nozzle.add_child(engine_light)
		nozzle.set_meta("engine_light", engine_light)

	# Six small landing-leg assemblies are enabled only for early high-altitude
	# prototype profiles. Count and detailed geometry are simulator reconstructions.
	var landing_leg_material := StandardMaterial3D.new()
	landing_leg_material.albedo_color = Color(0.32,0.35,0.38)
	landing_leg_material.metallic = 0.72
	landing_leg_material.roughness = 0.42
	for leg_index in range(6):
		var angle := TAU*float(leg_index)/6.0
		var radial := Vector3(cos(angle),0.0,sin(angle))
		var leg_root := Node3D.new()
		leg_root.name = "LandingLegVisual_%02d" % leg_index
		leg_root.position = radial*4.05 + Vector3(0.0,-22.0,0.0)
		var strut := MeshInstance3D.new()
		var strut_mesh := CylinderMesh.new()
		strut_mesh.top_radius = 0.12
		strut_mesh.bottom_radius = 0.17
		strut_mesh.height = 2.35
		strut.mesh = strut_mesh
		strut.position.y = 0.55
		strut.material_override = landing_leg_material
		leg_root.add_child(strut)
		var foot := MeshInstance3D.new()
		var foot_mesh := BoxMesh.new()
		foot_mesh.size = Vector3(0.9,0.18,0.55)
		foot.mesh = foot_mesh
		foot.position = Vector3(0.0,-1.18,0.0)
		foot.material_override = dark
		leg_root.add_child(foot)
		add_child(leg_root)
		landing_gear_visuals.append(leg_root)
		var leg_collision := CollisionShape3D.new()
		leg_collision.name = "LandingLegCollision_%02d" % leg_index
		var leg_shape := BoxShape3D.new()
		leg_shape.size = Vector3(0.42,2.45,0.42)
		leg_collision.shape = leg_shape
		leg_collision.position = radial*4.05 + Vector3(0.0,-22.0,0.0)
		leg_collision.disabled = true
		add_child(leg_collision)
		landing_gear_collision_shapes.append(leg_collision)

	post_landing_fire_visual = Node3D.new()
	post_landing_fire_visual.name = "PostLandingFireVisual"
	post_landing_fire_visual.position = Vector3(0.0,-19.8,0.0)
	var fire_material := StandardMaterial3D.new()
	fire_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fire_material.albedo_color = Color(1.0,0.24,0.025,0.88)
	fire_material.emission_enabled = true
	fire_material.emission = Color(1.0,0.12,0.01)
	fire_material.emission_energy_multiplier = 2.4
	for flame_index in range(4):
		var flame := MeshInstance3D.new()
		var flame_mesh := CylinderMesh.new()
		flame_mesh.top_radius = 0.035
		flame_mesh.bottom_radius = 0.48
		flame_mesh.height = 3.1
		flame.mesh = flame_mesh
		var flame_angle := TAU*float(flame_index)/4.0
		flame.position = Vector3(cos(flame_angle)*2.7,0.0,sin(flame_angle)*2.7)
		flame.material_override = fire_material
		post_landing_fire_visual.add_child(flame)
	add_child(post_landing_fire_visual)
	post_landing_fire_visual.visible = false

	_q_ring = _make_effect_ring(Color(1.0, 0.34, 0.08, 0.9), 5.1, 0.08)
	_q_ring.position.y = 29.8
	_mach_ring = _make_effect_ring(Color(0.2, 0.72, 1.0, 0.8), 5.4, 0.06)
	_mach_ring.position.y = 30.2
	_belly_flow = MeshInstance3D.new()
	var flow_mesh := CylinderMesh.new()
	flow_mesh.top_radius = 4.65
	flow_mesh.bottom_radius = 4.65
	flow_mesh.height = 30.0
	flow_mesh.radial_segments = 24
	_belly_flow.mesh = flow_mesh
	var flow_mat := StandardMaterial3D.new()
	flow_mat.albedo_color = Color(0.22, 0.62, 0.9, 0.12)
	flow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_belly_flow.material_override = flow_mat
	_belly_flow.visible = false
	add_child(_belly_flow)
	add_child(body_visual_root)


func _make_revolved_profile(profile: Array[Vector2], segments: int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(profile.size() - 1):
		for i in range(segments):
			var a0 := TAU * float(i) / float(segments)
			var a1 := TAU * float(i + 1) / float(segments)
			var p00 := Vector3(cos(a0) * profile[j].x, profile[j].y, sin(a0) * profile[j].x)
			var p01 := Vector3(cos(a1) * profile[j].x, profile[j].y, sin(a1) * profile[j].x)
			var p10 := Vector3(cos(a0) * profile[j + 1].x, profile[j + 1].y, sin(a0) * profile[j + 1].x)
			var p11 := Vector3(cos(a1) * profile[j + 1].x, profile[j + 1].y, sin(a1) * profile[j + 1].x)
			var v0 := float(j) / float(maxi(1,profile.size() - 1))
			var v1 := float(j + 1) / float(maxi(1,profile.size() - 1))
			var u0 := float(i) / float(segments)
			var u1 := float(i + 1) / float(segments)
			surface.set_uv(Vector2(u0,v0)); surface.add_vertex(p00)
			surface.set_uv(Vector2(u0,v1)); surface.add_vertex(p10)
			surface.set_uv(Vector2(u1,v1)); surface.add_vertex(p11)
			surface.set_uv(Vector2(u0,v0)); surface.add_vertex(p00)
			surface.set_uv(Vector2(u1,v1)); surface.add_vertex(p11)
			surface.set_uv(Vector2(u1,v0)); surface.add_vertex(p01)
	surface.generate_normals()
	return surface.commit()

func _make_profile_sector_mesh(profile: Array[Vector2], start_deg: float, end_deg: float, segments: int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(profile.size() - 1):
		for i in range(segments):
			var a0 := lerpf(deg_to_rad(start_deg), deg_to_rad(end_deg), float(i) / segments)
			var a1 := lerpf(deg_to_rad(start_deg), deg_to_rad(end_deg), float(i + 1) / segments)
			var p00 := Vector3(cos(a0) * profile[j].x, profile[j].y, sin(a0) * profile[j].x)
			var p01 := Vector3(cos(a1) * profile[j].x, profile[j].y, sin(a1) * profile[j].x)
			var p10 := Vector3(cos(a0) * profile[j + 1].x, profile[j + 1].y, sin(a0) * profile[j + 1].x)
			var p11 := Vector3(cos(a1) * profile[j + 1].x, profile[j + 1].y, sin(a1) * profile[j + 1].x)
			surface.set_uv(Vector2(float(i) / segments, float(j) / maxf(1.0, profile.size() - 1)))
			surface.add_vertex(p00)
			surface.set_uv(Vector2(float(i) / segments, float(j + 1) / maxf(1.0, profile.size() - 1)))
			surface.add_vertex(p10)
			surface.set_uv(Vector2(float(i + 1) / segments, float(j + 1) / maxf(1.0, profile.size() - 1)))
			surface.add_vertex(p11)
			surface.set_uv(Vector2(float(i) / segments, float(j) / maxf(1.0, profile.size() - 1)))
			surface.add_vertex(p00)
			surface.set_uv(Vector2(float(i + 1) / segments, float(j + 1) / maxf(1.0, profile.size() - 1)))
			surface.add_vertex(p11)
			surface.set_uv(Vector2(float(i + 1) / segments, float(j) / maxf(1.0, profile.size() - 1)))
			surface.add_vertex(p01)
	surface.generate_normals()
	return surface.commit()


func _make_cylinder_sector_mesh(radius: float, y_min: float, y_max: float, start_deg: float, end_deg: float, segments: int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(segments):
		var a0 := lerpf(deg_to_rad(start_deg), deg_to_rad(end_deg), float(i) / segments)
		var a1 := lerpf(deg_to_rad(start_deg), deg_to_rad(end_deg), float(i + 1) / segments)
		var p00 := Vector3(cos(a0) * radius, y_min, sin(a0) * radius)
		var p01 := Vector3(cos(a1) * radius, y_min, sin(a1) * radius)
		var p10 := Vector3(cos(a0) * radius, y_max, sin(a0) * radius)
		var p11 := Vector3(cos(a1) * radius, y_max, sin(a1) * radius)
		surface.set_uv(Vector2(float(i) / segments, 0.0)); surface.add_vertex(p00)
		surface.set_uv(Vector2(float(i) / segments, 1.0)); surface.add_vertex(p10)
		surface.set_uv(Vector2(float(i + 1) / segments, 1.0)); surface.add_vertex(p11)
		surface.set_uv(Vector2(float(i) / segments, 0.0)); surface.add_vertex(p00)
		surface.set_uv(Vector2(float(i + 1) / segments, 1.0)); surface.add_vertex(p11)
		surface.set_uv(Vector2(float(i + 1) / segments, 0.0)); surface.add_vertex(p01)
	surface.generate_normals()
	return surface.commit()


func _nose_radius_at_y(profile: Array[Vector2], y_value: float) -> float:
	if y_value <= profile[0].y:
		return profile[0].x
	for i in range(profile.size()-1):
		var lower := profile[i]
		var upper := profile[i+1]
		if y_value <= upper.y:
			var weight := clampf((y_value-lower.y)/maxf(upper.y-lower.y,0.001),0.0,1.0)
			return lerpf(lower.x,upper.x,weight)
	return profile[-1].x


func _make_flap_mesh(outline: Array[Vector2],root_thickness: float,tip_thickness: float,root_offsets: Array[float],windward_side: int,forward_panel: bool,tile_material: Material,steel_material: Material,edge_material: Material) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var half_widths: Array[float] = []
	var radial_offsets: Array[float] = []
	for i in range(outline.size()):
		half_widths.append(lerpf(root_thickness*0.5,tip_thickness*0.5,clampf(outline[i].y/4.0,0.0,1.0)))
		radial_offsets.append(root_offsets[i] if i < root_offsets.size() else 0.0)
	# Build the two broad faces as separate surfaces: the windward face is tiled,
	# while the forward-flap leeward face remains brushed stainless steel.
	for side in [-1,1]:
		var face := SurfaceTool.new()
		face.begin(Mesh.PRIMITIVE_TRIANGLES)
		if side == windward_side or not forward_panel:
			face.set_material(tile_material)
		else:
			face.set_material(steel_material)
		for i in range(1,outline.size()-1):
			var a := Vector3(side*half_widths[0],outline[0].x,outline[0].y+radial_offsets[0])
			var b := Vector3(side*half_widths[i],outline[i].x,outline[i].y+radial_offsets[i])
			var c := Vector3(side*half_widths[i+1],outline[i+1].x,outline[i+1].y+radial_offsets[i+1])
			if side < 0:
				face.set_uv(Vector2(outline[0].y/4.5,(outline[0].x+9.0)/18.0)); face.add_vertex(a)
				face.set_uv(Vector2(outline[i].y/4.5,(outline[i].x+9.0)/18.0)); face.add_vertex(b)
				face.set_uv(Vector2(outline[i+1].y/4.5,(outline[i+1].x+9.0)/18.0)); face.add_vertex(c)
			else:
				face.set_uv(Vector2(outline[0].y/4.5,(outline[0].x+9.0)/18.0)); face.add_vertex(a)
				face.set_uv(Vector2(outline[i+1].y/4.5,(outline[i+1].x+9.0)/18.0)); face.add_vertex(c)
				face.set_uv(Vector2(outline[i].y/4.5,(outline[i].x+9.0)/18.0)); face.add_vertex(b)
		face.generate_normals()
		face.commit(mesh)
	# Thin metallic side walls and leading/trailing edges.
	var edges := SurfaceTool.new()
	edges.begin(Mesh.PRIMITIVE_TRIANGLES)
	edges.set_material(edge_material)
	for i in range(outline.size()):
		var j := (i+1)%outline.size()
		var a := Vector3(-half_widths[i],outline[i].x,outline[i].y+radial_offsets[i])
		var b := Vector3(-half_widths[j],outline[j].x,outline[j].y+radial_offsets[j])
		var c := Vector3(half_widths[j],outline[j].x,outline[j].y+radial_offsets[j])
		var d := Vector3(half_widths[i],outline[i].x,outline[i].y+radial_offsets[i])
		edges.set_uv(Vector2(0.0,0.0)); edges.add_vertex(a)
		edges.set_uv(Vector2(1.0,0.0)); edges.add_vertex(b)
		edges.set_uv(Vector2(1.0,1.0)); edges.add_vertex(c)
		edges.set_uv(Vector2(0.0,0.0)); edges.add_vertex(a)
		edges.set_uv(Vector2(1.0,1.0)); edges.add_vertex(c)
		edges.set_uv(Vector2(0.0,1.0)); edges.add_vertex(d)
	edges.generate_normals()
	edges.commit(mesh)
	return mesh

func _make_effect_ring(color: Color, radius: float, thickness: float) -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius
	mesh.outer_radius = radius + thickness
	mesh.ring_segments = 32
	ring.mesh = mesh
	ring.rotation.x = PI / 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.4
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = mat
	ring.visible = false
	add_child(ring)
	return ring

func get_research_profile() -> Dictionary:
	return selected_vehicle_profile.duplicate(true)


func apply_research_profile(profile_id: String, reset_state: bool = true) -> bool:
	var profile := ResearchCatalog.get_profile(profile_id)
	if profile.is_empty():
		push_warning("Unknown research vehicle profile: " + profile_id)
		return false
	selected_vehicle_profile_id = profile_id
	selected_vehicle_profile = profile
	selected_engine_count = int(profile.get("engine_count",6))
	landing_gear_enabled = bool(profile.get("landing_gear_enabled",false))
	catch_capable = bool(profile.get("catch_capable",false))
	var height_value: Variant = profile.get("height_m",52.1)
	var vehicle_height := 52.1 if height_value == null else float(height_value)
	# Keep the 38.4 m barrel and its 1.83 m ring courses full-size; only the nose/upper hardware changes height.
	current_profile_scale_y = clampf((vehicle_height-38.4)/13.7,0.1,1.0)
	var engines: Dictionary = config.get("engines",{}).duplicate(true)
	var sea_level_value: Variant = profile.get("sea_level_thrust_n")
	var vacuum_value: Variant = profile.get("vacuum_thrust_n")
	var sea_level_thrust := float(profile.get("game_tuned_sea_level_thrust_n",engines.get("thrust_per_engine_n",2250000.0))) if sea_level_value == null else float(sea_level_value)
	var vacuum_thrust := sea_level_thrust if vacuum_value == null else float(vacuum_value)
	engines["sea_level_thrust_n"] = sea_level_thrust
	engines["vacuum_thrust_n"] = vacuum_thrust
	engines["thrust_per_engine_n"] = sea_level_thrust
	engines["engine_family"] = str(profile.get("engine_family","unknown"))
	config["engines"] = engines
	if body_visual_root != null:
		body_visual_root.scale = Vector3.ONE
		body_visual_root.visible = profile_id != "v3_ship" or not external_model_loaded
	if nose_visual_root != null:
		nose_visual_root.scale = Vector3(1.0,current_profile_scale_y,1.0)
		nose_visual_root.position.y = 15.9*(1.0-current_profile_scale_y)
	if surface_wear_root != null:
		surface_wear_root.visible = profile_id.begins_with("sn")
		if _hull_material != null:
			_hull_material.roughness = 0.34 if profile_id.begins_with("sn") else (0.29 if profile_id == "v1_ship" else 0.25)
			_hull_material.metallic = 0.46 if profile_id.begins_with("sn") else 0.58
	if external_model_root != null:
		external_model_root.visible = profile_id == "v3_ship"
	for i in range(nozzle_nodes.size()):
		var enabled := i < selected_engine_count
		nozzle_nodes[i].visible = enabled
		nozzle_nodes[i].position.y = -22.35
		if i < plume_nodes.size():
			plume_nodes[i].visible = false
		if i < engine_positions.size():
			var scaled_engine_position := engine_positions[i]
			scaled_engine_position.y = -22.35
			engine_positions[i] = scaled_engine_position
	for flap_index in range(flap_pivots.size()):
		var pivot := flap_pivots[flap_index]
		var base_angle_deg := float(pivot.get_meta("base_angle_deg",rad_to_deg(pivot.rotation.y)))
		# Public V2 imagery shows the forward flap pair moved closer together.
		# These angular offsets are a reconstructed visual approximation, not measured CAD.
		if profile_id == "v2_ship" and flap_index < 2:
			base_angle_deg = 108.0 if flap_index == 0 else 252.0
		var radial := Vector3(sin(deg_to_rad(base_angle_deg)),0.0,cos(deg_to_rad(base_angle_deg)))
		var radius := float(pivot.get_meta("base_radius",3.1))
		var base_y := float(pivot.get_meta("base_y",pivot.position.y))
		var profile_y := 15.9+(base_y-15.9)*current_profile_scale_y if base_y > 15.9 else base_y
		pivot.position = radial*radius + Vector3(0.0,profile_y,0.0)
		var hinge_angle := deg_to_rad(base_angle_deg+float(pivot.get_meta("leeward_offset_deg",0.0)))
		pivot.rotation.y = hinge_angle
		flap_base_angles[flap_index] = hinge_angle
	if _q_ring != null:
		_q_ring.position.y = 15.9+(29.8-15.9)*current_profile_scale_y
	if _mach_ring != null:
		_mach_ring.position.y = 15.9+(30.2-15.9)*current_profile_scale_y
	if left_pin_sensor != null:
		left_pin_sensor.monitoring = catch_capable
		left_pin_sensor.position.y = 15.9+1.1*current_profile_scale_y
	if right_pin_sensor != null:
		right_pin_sensor.monitoring = catch_capable
		right_pin_sensor.position.y = 15.9+1.1*current_profile_scale_y
	var left_pin_collision := get_node_or_null("CatchPinCollisionLeft") as CollisionShape3D
	var right_pin_collision := get_node_or_null("CatchPinCollisionRight") as CollisionShape3D
	if left_pin_collision != null:
		left_pin_collision.disabled = not catch_capable
	if right_pin_collision != null:
		right_pin_collision.disabled = not catch_capable
	for visual in landing_gear_visuals:
		visual.visible = landing_gear_enabled
	for visual in catch_pin_visuals:
		visual.visible = catch_capable
	for collision in landing_gear_collision_shapes:
		collision.disabled = not landing_gear_enabled
	_sync_post_landing_fire_visual()
	var hull_collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if hull_collision != null and hull_collision.shape is CapsuleShape3D:
		var capsule := (hull_collision.shape as CapsuleShape3D).duplicate() as CapsuleShape3D
		capsule.height = vehicle_height-(1.0 if landing_gear_enabled else 0.0)
		hull_collision.shape = capsule
		hull_collision.position.y = -22.5+capsule.height*0.5
	if reset_state:
		dry_mass_kg = float(profile.get("dry_mass_kg",config.get("dry_mass_kg",120000.0)))
		initial_propellant_kg = float(profile.get("propellant_mass_kg",450000.0))
		propellant_remaining_kg = initial_propellant_kg
		_reset_propellant_system()
		mass = dry_mass_kg+propellant_remaining_kg
		_sync_mass_properties()
		_reset_engine_transients()
		reset_flight_test()
	return true


func set_failure_scenario(scenario_id: String) -> bool:
	var scenario := ResearchCatalog.get_failure_scenario(scenario_id)
	if scenario.is_empty():
		return false
	selected_failure_scenario_id = scenario_id
	selected_failure_scenario = scenario
	landing_feed_pressure_fraction = 1.0
	landing_gear_damage_fraction = 0.0
	post_landing_fire_active = false
	post_landing_fire_pending = false
	post_landing_fire_suppressed = false
	post_landing_fire_delay_remaining_s = 0.0
	ocean_recovery_outcome = "NOT_ATTEMPTED"
	ocean_damage_fraction = 0.0
	ocean_floating_elapsed_s = 0.0
	_sync_post_landing_fire_visual()
	return true


func get_nominal_engine_thrust_n(index: int) -> float:
	var engines: Dictionary = config.get("engines",{})
	var sea_level_thrust := float(engines.get("sea_level_thrust_n",engines.get("thrust_per_engine_n",0.0)))
	var vacuum_thrust := float(engines.get("vacuum_thrust_n",sea_level_thrust))
	if index >= 0 and index < engine_is_vacuum.size() and engine_is_vacuum[index]:
		return vacuum_thrust
	return FlightModel.pressure_interpolated_engine_thrust(sea_level_thrust,vacuum_thrust,ambient_pressure_pa)


func get_engine_specific_impulse_s(index: int) -> float:
	var engines: Dictionary = config.get("engines",{})
	if index >= 0 and index < engine_is_vacuum.size() and engine_is_vacuum[index]:
		return maxf(float(engines.get("vacuum_specific_impulse_s",config.get("specific_impulse_s",330.0))),1.0)
	return maxf(float(config.get("specific_impulse_s",330.0)),1.0)


func get_current_propellant_flow_kg_s() -> float:
	var flow := 0.0
	for i in range(engine_actual_throttle.size()):
		var engine_thrust := get_engine_available_thrust_n(i)*engine_actual_throttle[i]
		flow += FlightModel.mass_flow_rate(engine_thrust,get_engine_specific_impulse_s(i))
	if flow <= 0.001 and current_thrust_n > 0.0:
		return FlightModel.mass_flow_rate(current_thrust_n,float(config.get("specific_impulse_s",330.0)))
	return flow


func get_engine_available_thrust_n(index: int) -> float:
	var engine_mount_health := 1.0-structural_component_damage_fractions[1]*0.7 if structural_component_damage_fractions.size() > 1 else 1.0
	var thrust := get_nominal_engine_thrust_n(index) * get_propellant_feed_pressure_fraction() * engine_mount_health
	if selected_failure_scenario_id == "sn8_header_tank_pressure_shortfall" and autopilot_phase in ["FLIP","LANDING"]:
		landing_feed_pressure_fraction = float(selected_failure_scenario.get("landing_thrust_multiplier",1.0))
		thrust *= landing_feed_pressure_fraction
	var health := engine_health_fraction[index] if index >= 0 and index < engine_health_fraction.size() else 1.0
	return thrust * clampf(health,0.0,1.0)


func get_available_thrust_n() -> float:
	var total := 0.0
	for i in range(engine_running.size()):
		if engine_running[i]:
			total += get_engine_available_thrust_n(i)
	return total


func _apply_landing_start_failure() -> void:
	if selected_failure_scenario_id not in ["sn9_landing_engine_no_relight","sn11_fire_controller_hard_start"]:
		return
	var failed_index := int(selected_failure_scenario.get("engine_index",1))
	if failed_index >= 0 and failed_index < engine_running.size():
		engine_running[failed_index] = false
	last_flight_event = "LANDING_ENGINE_START_FAILURE"
	last_flight_event_detail = "scenario=%s;engine_index=%d;stable_relight=false;historical_component_identity_not_claimed" % [selected_failure_scenario_id,failed_index]
	flight_event_sequence += 1


func _update_post_landing_fire_state(delta: float) -> void:
	if not post_landing_fire_pending or autopilot_phase != "LANDED":
		return
	post_landing_fire_delay_remaining_s = maxf(post_landing_fire_delay_remaining_s-delta,0.0)
	if post_landing_fire_delay_remaining_s <= 0.0:
		post_landing_fire_pending = false
		post_landing_fire_active = true
		post_landing_fire_suppressed = false
		last_flight_event = "POST_LANDING_FIRE"
		last_flight_event_detail = "scenario=%s;fire_after_touchdown=true;trigger_delay_s=GAME_DESIGN" % selected_failure_scenario_id
		flight_event_sequence += 1
		_sync_post_landing_fire_visual()


func _sync_post_landing_fire_visual() -> void:
	if post_landing_fire_visual == null:
		return
	post_landing_fire_visual.visible = post_landing_fire_active
	var visual_scale := 0.42 if selected_failure_scenario_id == "sn15_post_landing_fire_suppression" else 1.0
	post_landing_fire_visual.scale = Vector3.ONE*visual_scale


func suppress_post_landing_fire() -> bool:
	if not post_landing_fire_active:
		return false
	post_landing_fire_active = false
	post_landing_fire_pending = false
	post_landing_fire_delay_remaining_s = 0.0
	post_landing_fire_suppressed = true
	last_flight_event = "POST_LANDING_FIRE_SUPPRESSED"
	last_flight_event_detail = "operator_fire_suppression_command=true;vehicle_remains_landed=true"
	flight_event_sequence += 1
	_sync_post_landing_fire_visual()
	return true



func _complete_ocean_splashdown() -> void:
	if autopilot_phase != "LANDING" or landing_destination_id != "OCEAN_SPLASHDOWN":
		return
	var vertical_speed := absf(linear_velocity.y)
	var lateral_speed := Vector2(linear_velocity.x,linear_velocity.z).length()
	var attitude_error := rad_to_deg(global_basis.y.angle_to(Vector3.UP))
	var result := OceanRecoveryModel.evaluate_impact(vertical_speed,lateral_speed,attitude_error,angular_velocity.length())
	ocean_recovery_outcome = str(result.get("outcome","LOST_AT_SEA"))
	ocean_damage_fraction = float(result.get("damage_fraction",1.0))
	touchdown_detected = true
	throttle_command = 0.0
	shutdown_all_engines()
	if ocean_recovery_outcome == "LOST_AT_SEA":
		autopilot_phase = "LOST_AT_SEA"
		freeze = true
		last_flight_event = "OCEAN_IMPACT_LOSS"
	else:
		autopilot_phase = "SPLASHDOWN"
		freeze = false
		sleeping = false
		last_flight_event = ocean_recovery_outcome
	last_flight_event_detail = "vertical_speed_m_s=%.3f;lateral_speed_m_s=%.3f;attitude_error_deg=%.2f;angular_rate_rad_s=%.3f;damage_fraction=%.3f;thresholds=GAME_DESIGN" % [vertical_speed,lateral_speed,attitude_error,angular_velocity.length(),ocean_damage_fraction]
	flight_event_sequence += 1


func _update_ocean_floating(delta: float,gravity: float) -> void:
	if autopilot_phase != "SPLASHDOWN":
		return
	ocean_floating_elapsed_s += delta
	# Buoyancy and damping are a low-cost flotation approximation, not CFD or a validated hull model.
	var buoyancy := OceanRecoveryModel.buoyancy_force_n(mass,gravity,1.0)
	apply_central_force(Vector3.UP*buoyancy-linear_velocity*mass*0.72)
	apply_torque(-angular_velocity*mass*0.035)


func _complete_ground_landing() -> void:
	if autopilot_phase != "LANDING" or not landing_gear_enabled:
		return
	var vertical_speed := absf(linear_velocity.y)
	var lateral_speed := Vector2(linear_velocity.x,linear_velocity.z).length()
	var attitude_error := global_basis.y.angle_to(Vector3.UP)
	# Game-tuned acceptance thresholds; not claimed as historical SpaceX limits.
	var hard_touchdown := vertical_speed > 2.5 or lateral_speed > 1.5 or attitude_error > deg_to_rad(8.0)
	autopilot_phase = "LANDED"
	touchdown_detected = true
	throttle_command = 0.0
	shutdown_all_engines()
	if hard_touchdown:
		landing_gear_damage_fraction = clampf((vertical_speed-1.0)/8.0 + lateral_speed/20.0 + attitude_error/PI,0.0,1.0)
		last_flight_event = "HARD_TOUCHDOWN"
		last_flight_event_detail = "vertical_speed_m_s=%.3f;lateral_speed_m_s=%.3f;attitude_error_deg=%.2f;damage_fraction=%.3f;thresholds=GAME_DESIGN" % [vertical_speed,lateral_speed,rad_to_deg(attitude_error),landing_gear_damage_fraction]
	else:
		last_flight_event = "SOFT_TOUCHDOWN"
		last_flight_event_detail = "vertical_speed_m_s=%.3f;lateral_speed_m_s=%.3f;attitude_error_deg=%.2f;landing_gear_contact=true" % [vertical_speed,lateral_speed,rad_to_deg(attitude_error)]
	flight_event_sequence += 1
	if selected_failure_scenario_id == "sn10_hard_touchdown_fire" and hard_touchdown:
		post_landing_fire_pending = true
		post_landing_fire_delay_remaining_s = float(selected_failure_scenario.get("fire_delay_s",120.0))
	elif selected_failure_scenario_id == "sn15_post_landing_fire_suppression" and not hard_touchdown:
		post_landing_fire_pending = true
		post_landing_fire_delay_remaining_s = float(selected_failure_scenario.get("fire_delay_s",4.0))



func _update_propellant_geometry() -> void:
	var oxidizer_fill := oxidizer_remaining_kg/maxf(oxidizer_initial_kg,0.001)
	var fuel_fill := fuel_remaining_kg/maxf(fuel_initial_kg,0.001)
	var oxidizer_centroid := PropellantSystem.tank_liquid_centroid_y(oxidizer_tank_bottom_y_m,oxidizer_tank_height_m,oxidizer_fill)
	var fuel_centroid := PropellantSystem.tank_liquid_centroid_y(fuel_tank_bottom_y_m,fuel_tank_height_m,fuel_fill)
	var centroid_y := PropellantSystem.propellant_centroid_y(oxidizer_remaining_kg,oxidizer_centroid,fuel_remaining_kg,fuel_centroid)
	propellant_center_of_mass_local = Vector3(0.0,centroid_y,0.0)


func _reset_propellant_system() -> void:
	var split := PropellantSystem.split_mass(initial_propellant_kg,propellant_oxidizer_mass_fraction)
	oxidizer_initial_kg = float(split.oxidizer_kg)
	fuel_initial_kg = float(split.fuel_kg)
	oxidizer_remaining_kg = oxidizer_initial_kg
	fuel_remaining_kg = fuel_initial_kg
	oxidizer_tank_pressure_pa = tank_nominal_pressure_pa
	fuel_tank_pressure_pa = tank_nominal_pressure_pa
	propellant_slosh_offset_local = Vector2.ZERO
	_previous_velocity_for_slosh = linear_velocity
	_update_propellant_geometry()


func _reconcile_propellant_tanks() -> void:
	var tank_total := oxidizer_remaining_kg + fuel_remaining_kg
	if absf(tank_total-propellant_remaining_kg) > 0.5:
		var split := PropellantSystem.split_mass(propellant_remaining_kg,propellant_oxidizer_mass_fraction)
		oxidizer_remaining_kg = float(split.oxidizer_kg)
		fuel_remaining_kg = float(split.fuel_kg)
		oxidizer_initial_kg = maxf(oxidizer_initial_kg,oxidizer_remaining_kg)
		fuel_initial_kg = maxf(fuel_initial_kg,fuel_remaining_kg)
		_update_propellant_geometry()


func _step_propellant_system(burn_kg: float, delta: float) -> void:
	var safe_burn := clampf(burn_kg,0.0,oxidizer_remaining_kg+fuel_remaining_kg)
	var split := PropellantSystem.split_mass(safe_burn,propellant_oxidizer_mass_fraction)
	var oxidizer_burn := minf(float(split.oxidizer_kg),oxidizer_remaining_kg)
	var fuel_burn := minf(float(split.fuel_kg),fuel_remaining_kg)
	oxidizer_remaining_kg = maxf(oxidizer_remaining_kg-oxidizer_burn,0.0)
	fuel_remaining_kg = maxf(fuel_remaining_kg-fuel_burn,0.0)
	var oxidizer_draw := oxidizer_burn/maxf(oxidizer_initial_kg*maxf(delta,0.0001),1.0)
	var fuel_draw := fuel_burn/maxf(fuel_initial_kg*maxf(delta,0.0001),1.0)
	oxidizer_tank_pressure_pa = PropellantSystem.pressure_step(
		oxidizer_tank_pressure_pa,tank_nominal_pressure_pa,oxidizer_draw,delta,tank_pressure_recovery_pa_s,tank_pressure_drawdown_pa_s
	)
	fuel_tank_pressure_pa = PropellantSystem.pressure_step(
		fuel_tank_pressure_pa,tank_nominal_pressure_pa,fuel_draw,delta,tank_pressure_recovery_pa_s,tank_pressure_drawdown_pa_s
	)
	propellant_remaining_kg = oxidizer_remaining_kg+fuel_remaining_kg
	var oxidizer_fill := oxidizer_remaining_kg/maxf(oxidizer_initial_kg,0.001)
	var fuel_fill := fuel_remaining_kg/maxf(fuel_initial_kg,0.001)
	var oxidizer_centroid := PropellantSystem.tank_liquid_centroid_y(oxidizer_tank_bottom_y_m,oxidizer_tank_height_m,oxidizer_fill)
	var fuel_centroid := PropellantSystem.tank_liquid_centroid_y(fuel_tank_bottom_y_m,fuel_tank_height_m,fuel_fill)
	var centroid_y := PropellantSystem.propellant_centroid_y(oxidizer_remaining_kg,oxidizer_centroid,fuel_remaining_kg,fuel_centroid)
	propellant_center_of_mass_local = Vector3(0.0,centroid_y,0.0)
	var lateral_acceleration := Vector2(
		(linear_velocity.x-_previous_velocity_for_slosh.x)/maxf(delta,0.0001),
		(linear_velocity.z-_previous_velocity_for_slosh.z)/maxf(delta,0.0001)
	)
	var local_lateral := global_basis.inverse() * Vector3(lateral_acceleration.x,0.0,lateral_acceleration.y)
	propellant_slosh_offset_local = PropellantSystem.slosh_offset_step(propellant_slosh_offset_local,Vector2(local_lateral.x,local_lateral.z),propellant_slosh_response_rate_per_s,propellant_maximum_slosh_m,delta)
	_previous_velocity_for_slosh = linear_velocity


func get_propellant_feed_pressure_fraction() -> float:
	var oxidizer_fraction := PropellantSystem.feed_pressure_fraction(oxidizer_tank_pressure_pa,tank_minimum_feed_pressure_pa,tank_nominal_pressure_pa)
	var fuel_fraction := PropellantSystem.feed_pressure_fraction(fuel_tank_pressure_pa,tank_minimum_feed_pressure_pa,tank_nominal_pressure_pa)
	var pressure_vessel_health := 1.0-structural_component_damage_fractions[0]*0.7 if structural_component_damage_fractions.size() > 0 else 1.0
	return minf(oxidizer_fraction,fuel_fraction)*pressure_vessel_health


func _sync_mass_properties() -> void:
	_reconcile_propellant_tanks()
	var oxidizer_fill := oxidizer_remaining_kg/maxf(oxidizer_initial_kg,0.001)
	var fuel_fill := fuel_remaining_kg/maxf(fuel_initial_kg,0.001)
	var oxidizer_centroid := PropellantSystem.tank_liquid_centroid_y(oxidizer_tank_bottom_y_m,oxidizer_tank_height_m,oxidizer_fill)
	var fuel_centroid := PropellantSystem.tank_liquid_centroid_y(fuel_tank_bottom_y_m,fuel_tank_height_m,fuel_fill)
	var properties := FlightModel.tank_mass_properties(
		dry_mass_kg,oxidizer_remaining_kg,fuel_remaining_kg,dry_center_of_mass_local.y,
		oxidizer_centroid,fuel_centroid,4.5,float(selected_vehicle_profile.get("height_m",52.1)),
		oxidizer_tank_height_m,fuel_tank_height_m,propellant_slosh_offset_local.x,propellant_slosh_offset_local.y
	)
	mass = float(properties.get("mass_kg",dry_mass_kg+propellant_remaining_kg))
	center_of_mass_local = Vector3(
		float(properties.get("center_of_mass_x_m",0.0)),
		float(properties.get("center_of_mass_y_m",0.0)),
		float(properties.get("center_of_mass_z_m",0.0))
	)
	current_inertia_kg_m2 = properties.get("inertia_kg_m2",Vector3.ZERO)
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = center_of_mass_local
	inertia = current_inertia_kg_m2


func _reset_engine_transients() -> void:
	for i in range(engine_running.size()):
		engine_actual_throttle[i] = 0.0
		engine_start_elapsed_s[i] = 0.0
		engine_restart_cooldown_remaining_s[i] = 0.0
		engine_gimbal_pitch_actual[i] = 0.0
		engine_gimbal_yaw_actual[i] = 0.0
		engine_health_fraction[i] = 1.0


func _step_engine_transients(delta: float) -> void:
	var gimbal_limit := deg_to_rad(float(config.get("engines",{}).get("gimbal_limit_degrees",8.0)))
	var target_pitch := clampf(pitch_command*gimbal_limit,-gimbal_limit,gimbal_limit)
	var target_yaw := clampf(yaw_command*gimbal_limit,-gimbal_limit,gimbal_limit)
	for i in range(engine_running.size()):
		engine_restart_cooldown_remaining_s[i] = maxf(engine_restart_cooldown_remaining_s[i]-maxf(delta,0.0),0.0)
		var target_throttle := 0.0
		if engine_running[i] and engine_restart_cooldown_remaining_s[i] <= 0.0 and propellant_remaining_kg > 0.0 and throttle_command > 0.001:
			engine_start_elapsed_s[i] += maxf(delta,0.0)
			if engine_start_elapsed_s[i] >= engine_ignition_delay_s + float(i) * engine_ignition_stagger_s:
				target_throttle = throttle_command
		else:
			if not engine_running[i] or throttle_command <= 0.001:
				engine_start_elapsed_s[i] = 0.0
		engine_actual_throttle[i] = FlightModel.engine_throttle_step(
			engine_actual_throttle[i],target_throttle,delta,engine_spool_up_rate_per_s,engine_spool_down_rate_per_s
		)
		var gimbal_target_pitch := target_pitch if engine_actual_throttle[i] > 0.01 else 0.0
		var gimbal_target_yaw := target_yaw if engine_actual_throttle[i] > 0.01 else 0.0
		var gimbal_authority := clampf(1.0-structural_damage_fraction*0.7,0.2,1.0)
		engine_gimbal_pitch_actual[i] = FlightModel.gimbal_step(engine_gimbal_pitch_actual[i],gimbal_target_pitch,engine_gimbal_rate_rad_s*gimbal_authority,delta)
		engine_gimbal_yaw_actual[i] = FlightModel.gimbal_step(engine_gimbal_yaw_actual[i],gimbal_target_yaw,engine_gimbal_rate_rad_s*gimbal_authority,delta)


func _step_tps_thermal_zones(delta: float, radiative_sink_k: float) -> void:
	for i in range(tps_zone_temperatures_k.size()):
		var zone_temperature := tps_zone_temperatures_k[i]
		var zone_convective := convective_heat_flux_w_m2*tps_zone_convective_multipliers[i]
		var radiative_loss := 0.82*5.670374419e-8*(pow(zone_temperature,4.0)-pow(radiative_sink_k,4.0))
		var net_flux := zone_convective+space_thermal_flux_w_m2-radiative_loss
		var thermal_mass := maxf(tps_zone_thermal_mass_j_m2_k[i],1.0)
		zone_temperature = clampf(zone_temperature+net_flux*maxf(delta,0.0)/thermal_mass,3.0,2800.0)
		tps_zone_temperatures_k[i] = zone_temperature
		tps_zone_damage_fractions[i] = FlightModel.heat_damage_step(
			tps_zone_damage_fractions[i],zone_temperature,tps_zone_damage_thresholds_k[i],delta,tps_zone_damage_rates[i]
		)
	tps_surface_temperature_k = 290.0
	tps_damage_fraction = 0.0
	for i in range(tps_zone_temperatures_k.size()):
		tps_surface_temperature_k = maxf(tps_surface_temperature_k,tps_zone_temperatures_k[i])
		tps_damage_fraction = maxf(tps_damage_fraction,tps_zone_damage_fractions[i])


func get_flap_thermal_authority() -> float:
	var flap_damage := tps_zone_damage_fractions[3] if tps_zone_damage_fractions.size() > 3 else 0.0
	var hinge_damage := structural_component_damage_fractions[2] if structural_component_damage_fractions.size() > 2 else 0.0
	return clampf(1.0-flap_damage*0.7-hinge_damage*0.7-structural_damage_fraction*0.2,0.2,1.0)


func begin_spawn_settling_grace(duration_s: float = 2.0) -> void:
	structural_loads_grace_remaining_s = maxf(duration_s,0.0)
	_previous_velocity_for_loads = linear_velocity


func _update_structural_loads(delta: float, gravity: float) -> void:
	if structural_failure_triggered:
		return
	if structural_loads_grace_remaining_s > 0.0:
		structural_loads_grace_remaining_s = maxf(structural_loads_grace_remaining_s-maxf(delta,0.0),0.0)
		_previous_velocity_for_loads = linear_velocity
		return
	var safe_delta := maxf(delta,0.0001)
	var measured_acceleration := (linear_velocity-_previous_velocity_for_loads)/safe_delta
	structural_last_measured_acceleration_m_s2 = measured_acceleration
	structural_last_delta_s = safe_delta
	structural_last_gravity_m_s2 = gravity
	var specific_acceleration := measured_acceleration-Vector3.DOWN*gravity
	var longitudinal_axis := global_basis.y.normalized()
	var axial_g := absf(specific_acceleration.dot(longitudinal_axis))/9.80665
	var lateral_acceleration := specific_acceleration-longitudinal_axis*specific_acceleration.dot(longitudinal_axis)
	var lateral_g := lateral_acceleration.length()/9.80665
	var q_load_fraction := dynamic_pressure_pa/maxf(structural_max_q_pa,1.0)
	var axial_load_fraction := axial_g/maxf(structural_max_axial_g,0.1)
	var lateral_load_fraction := lateral_g/maxf(structural_max_lateral_g,0.1)
	structural_load_fraction = maxf(q_load_fraction,maxf(axial_load_fraction,lateral_load_fraction))
	peak_structural_load_fraction = maxf(peak_structural_load_fraction,structural_load_fraction)
	var component_loads := [
		maxf(q_load_fraction,axial_load_fraction),
		maxf(axial_load_fraction,lateral_load_fraction*0.75),
		maxf(q_load_fraction*0.75,lateral_load_fraction),
		maxf(axial_load_fraction*0.55,lateral_load_fraction*0.8)
	]
	var component_rates := [0.04,0.045,0.05,0.035]
	for component_index in range(mini(structural_component_damage_fractions.size(),component_loads.size())):
		structural_component_damage_fractions[component_index] = FlightModel.overload_damage_step(
			structural_component_damage_fractions[component_index],component_loads[component_index],delta,component_rates[component_index]
		)
	structural_damage_fraction = FlightModel.overload_damage_step(structural_damage_fraction,structural_load_fraction,delta,0.04)
	for component_damage in structural_component_damage_fractions:
		structural_damage_fraction = maxf(structural_damage_fraction,component_damage)
	_previous_velocity_for_loads = linear_velocity
	if structural_damage_fraction >= 1.0:
		structural_failure_triggered = true
		shutdown_all_engines()
		control_mode = "MANUAL"
		autopilot_phase = "STRUCTURAL_FAILURE"
		last_flight_event = "STRUCTURAL_FAILURE"
		last_flight_event_detail = "load_fraction=%.3f;peak_load_fraction=%.3f;damage_fraction=%.3f" % [structural_load_fraction,peak_structural_load_fraction,structural_damage_fraction]
		flight_event_sequence += 1


func _physics_process(delta: float) -> void:
	var aero: Dictionary = config.get("aerodynamics", {})
	var engines: Dictionary = config.get("engines", {})
	var control: Dictionary = config.get("attitude_control", {})
	var altitude := get_altitude_m()
	var gravity := float(atmosphere_settings.gravity_m_s2)
	if flight_plan_type == "ORBITAL" and autopilot_phase not in ["IDLE","LANDED","CAUGHT"]:
		var earth_relative := global_position-EARTH_CENTRE
		var earth_radius := maxf(earth_relative.length(),EARTH_RADIUS_M)
		var radial_up := earth_relative / earth_radius
		gravity = float(atmosphere_settings.gravity_m_s2) * pow(EARTH_RADIUS_M/earth_radius,2.0)
		gravity_scale = 0.0
		apply_central_force(-radial_up * gravity * mass)
	else:
		gravity_scale = gravity / 9.81
	var wind := FlightModel.atmospheric_wind_velocity(float(atmosphere_settings.wind_speed_m_s),float(atmosphere_settings.wind_direction_degrees))
	var air_velocity := linear_velocity - wind
	var air_speed := air_velocity.length()
	var atmosphere := FlightModel.atmosphere_state(altitude,float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m))
	var density := float(atmosphere.density_kg_m3)
	ambient_pressure_pa = float(atmosphere.pressure_pa)
	ambient_temperature_k = float(atmosphere.temperature_k)
	dynamic_pressure_pa = 0.5 * density * air_speed * air_speed
	max_q_pa = maxf(max_q_pa,dynamic_pressure_pa)
	_update_structural_loads(delta,gravity)
	var speed_of_sound := float(atmosphere.speed_of_sound_m_s)
	mach_number = air_speed / maxf(speed_of_sound,1.0)
	var thermal_alignment := absf(global_basis.y.normalized().dot(air_velocity.normalized())) if air_speed > 1.0 else 1.0
	var windward_exposure := lerpf(0.72,1.0,thermal_alignment)
	convective_heat_flux_w_m2 = FlightModel.convective_heat_flux(air_speed,density,4.5) * windward_exposure
	peak_convective_heat_flux_w_m2 = maxf(peak_convective_heat_flux_w_m2,convective_heat_flux_w_m2)
	# Lumped TPS thermal state: convection in atmosphere, radiation plus solar/Earth IR in near-vacuum.
	var radiative_sink_k := ambient_temperature_k
	space_thermal_flux_w_m2 = 0.0
	if altitude >= 80000.0:
		radiative_sink_k = 3.0
		var earth_relative := global_position-EARTH_CENTRE
		var earth_distance := maxf(earth_relative.length(),EARTH_RADIUS_M)
		var radial_up := earth_relative/earth_distance
		var sun_direction := solar_direction_world.normalized()
		var sunlit := radial_up.dot(sun_direction) > 0.0
		var solar_absorbed := 885.0 if sunlit else 0.0
		var earth_infrared := 185.0*pow(EARTH_RADIUS_M/earth_distance,2.0)
		space_thermal_flux_w_m2 = solar_absorbed+earth_infrared
	_step_tps_thermal_zones(delta,radiative_sink_k)

	# Guidance runs before aerodynamics so flap and thrust-vector commands affect this physics step.
	if control_mode == "AUTOPILOT":
		_update_automated_flight(delta,gravity,float(engines.get("sea_level_thrust_n",engines.get("thrust_per_engine_n",0.0))))
	_step_engine_transients(delta)
	_step_flap_actuators(delta)

	aerodynamic_drag_n = 0.0
	if air_speed > 0.05:
		var air_direction := air_velocity / air_speed
		var longitudinal_axis := global_basis.y.normalized()
		var axis_alignment := absf(longitudinal_axis.dot(air_direction))
		var angle_of_attack := acos(clampf(axis_alignment,0.0,1.0))
		var broadside_area := float(aero.get("broadside_area_m2",420.0))
		var reference_area := float(aero.get("reference_area_m2",63.6))
		var effective_area := lerpf(broadside_area,reference_area,axis_alignment)
		var cd := lerpf(float(aero.get("broadside_drag_coefficient",1.05)),float(aero.get("drag_coefficient",0.5)),axis_alignment) * FlightModel.mach_drag_multiplier(mach_number)
		var drag_n := dynamic_pressure_pa * cd * effective_area
		aerodynamic_drag_n = drag_n
		var drag_force := FlightModel.aerodynamic_drag_force(air_velocity,altitude,cd,effective_area,float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m))
		# The drag centre of pressure is offset from the origin; force application therefore
		# produces a physical aerodynamic moment instead of an unrealistically torque-free drag.
		apply_force(drag_force,global_basis*Vector3(0.0,2.0,0.0))

		# Body lift is generated by angle of attack; it vanishes when the hull is aligned with the flow.
		var crossflow := longitudinal_axis - air_direction * longitudinal_axis.dot(air_direction)
		if crossflow.length_squared() > 0.0001:
			var lift_direction := crossflow.normalized()
			var lift_coefficient := FlightModel.lift_coefficient_from_aoa(angle_of_attack)
			var lift_n := dynamic_pressure_pa * reference_area * lift_coefficient
			apply_force(lift_direction * lift_n,global_basis*Vector3(0.0,-2.0,0.0))

		_apply_flap_aerodynamics(air_direction,dynamic_pressure_pa,float(aero.get("flap_area_m2",34.0)))

	# Each running engine uses its own published headline thrust class. Unknown early
	# Raptor performance uses the explicitly game-tuned proxy in the research profile.
	var requested_thrust := 0.0
	var flow := 0.0
	for i in range(engine_actual_throttle.size()):
		# Include residual spool-down thrust after a shutdown command so fuel flow,
		# total thrust and per-engine forces remain physically consistent. Each
		# engine class uses its own explicitly tuned Isp input.
		var engine_thrust := get_engine_available_thrust_n(i)*engine_actual_throttle[i]
		requested_thrust += engine_thrust
		flow += FlightModel.mass_flow_rate(engine_thrust,get_engine_specific_impulse_s(i))
	var burn := minf(flow * delta,propellant_remaining_kg)
	var fraction := burn / maxf(flow * delta,0.000001) if flow > 0.0 else 1.0
	current_thrust_n = requested_thrust * fraction
	for i in range(engine_running.size()):
		if i >= engine_actual_throttle.size() or engine_actual_throttle[i] <= 0.001:
			continue
		var per_engine := get_engine_available_thrust_n(i) * engine_actual_throttle[i]
		if per_engine <= 0.0:
			continue
		var gimbal_pitch := engine_gimbal_pitch_actual[i]
		var gimbal_yaw := engine_gimbal_yaw_actual[i]
		var direction := (global_basis.y + global_basis.x * tan(gimbal_yaw) + global_basis.z * tan(gimbal_pitch)).normalized()
		var engine_force := direction * per_engine * fraction
		apply_central_force(engine_force)
		var engine_lever_arm := engine_positions[i] - center_of_mass_local
		apply_torque((global_basis * engine_lever_arm).cross(engine_force))
		if i < nozzle_nodes.size():
			nozzle_nodes[i].rotation.x = gimbal_pitch
			nozzle_nodes[i].rotation.z = -gimbal_yaw
	_step_propellant_system(burn,delta)
	_sync_mass_properties()
	if propellant_remaining_kg <= 0.0:
		shutdown_all_engines()
	_apply_attitude_stability(delta,control)
	_update_visual_effects(air_speed,air_velocity)
	_update_post_landing_fire_state(delta)
	_update_autopilot_touchdown()
	_update_ocean_floating(delta,gravity)


func _step_flap_actuators(delta: float) -> void:
	if flap_pivots.is_empty():
		return
	var commands := _get_flap_commands()
	for i in range(mini(flap_pivots.size(),commands.size())):
		var target_deflection := commands[i] * deg_to_rad(30.0)
		current_flap_deflections[i] = FlightModel.rate_limit(current_flap_deflections[i],target_deflection,flap_actuator_rate_rad_s*get_flap_thermal_authority(),delta)
		flap_pivots[i].rotation.y = flap_base_angles[i] + current_flap_deflections[i]


func _apply_flap_aerodynamics(air_direction: Vector3,q_pa: float,total_flap_area_m2: float) -> void:
	if flap_pivots.is_empty():
		return
	var area_each := total_flap_area_m2 / float(maxi(flap_pivots.size(),1))
	for i in range(mini(flap_pivots.size(),current_flap_deflections.size())):
		var deflection := current_flap_deflections[i]
		if q_pa < 25.0:
			continue
		# Approximate panel normal and centre of pressure from the same hinge rotation used visually.
		var panel_normal := (global_basis * Basis(Vector3.UP,flap_base_angles[i] + deflection) * Vector3.RIGHT).normalized()
		var incidence := panel_normal.dot(air_direction)
		if absf(incidence) < 0.015:
			continue
		var force_n := -signf(incidence) * q_pa * area_each * clampf(absf(incidence) * 1.6,0.0,1.15) * get_flap_thermal_authority()
		var centre_of_pressure := flap_pivots[i].global_position + flap_pivots[i].global_basis * Vector3(0.0,0.0,2.0)
		apply_force(panel_normal * force_n,centre_of_pressure - global_position)


func _get_flap_commands() -> Array[float]:
	var pitch := pitch_command
	var yaw := yaw_command
	var roll := roll_command
	if control_mode == "AUTOPILOT" and autopilot_phase in ["BELLYFLOP","REENTRY"]:
		pitch = clampf(pitch + pilot_pitch_input * 0.25,-1.0,1.0)
		yaw = clampf(yaw + pilot_yaw_input * 0.25,-1.0,1.0)
	# Forward pair controls pitch/yaw authority; aft pair adds differential roll/yaw trim.
	return [
		clampf(pitch * 0.72 + yaw * 0.28,-1.0,1.0),
		clampf(-pitch * 0.72 + yaw * 0.28,-1.0,1.0),
		clampf(-pitch * 0.48 - yaw * 0.32 + roll * 0.38,-1.0,1.0),
		clampf(pitch * 0.48 - yaw * 0.32 - roll * 0.38,-1.0,1.0)
	]

func _apply_attitude_stability(delta: float, control: Dictionary) -> void:
	rcs_active = rcs_available and dynamic_pressure_pa < 2500.0
	if control_mode == "MANUAL":
		rcs_demand = clampf(absf(pitch_command)+absf(yaw_command)+absf(roll_command)+angular_velocity.length()*0.08,0.0,1.0)
		apply_torque((global_basis.x * pitch_command + global_basis.z * yaw_command + global_basis.y * roll_command) * float(control.get("maximum_torque_nm",65000000.0))
			+ (-angular_velocity * float(control.get("manual_rate_damping",12000000.0))))
	elif control_mode == "AUTOPILOT" and autopilot_phase in ["ASCENT","ASCENT_ENGINE_OUT","BELLYFLOP","FLIP","LANDING","ORBITAL_TURN","ORBITAL_INSERTION","ORBITAL_COAST","ORBIT_COMPLETE","REENTRY"]:
		var target_basis := Basis.IDENTITY
		if autopilot_phase in ["BELLYFLOP","REENTRY"]:
			var radial_up := _orbital_radial_up() if flight_plan_type == "ORBITAL" else Vector3.UP
			var tangent := _orbital_tangent(radial_up) if flight_plan_type == "ORBITAL" else Vector3.RIGHT
			var z_axis := tangent.cross(radial_up).normalized()
			var x_axis := tangent.cross(z_axis).normalized()
			target_basis = Basis(x_axis,tangent,z_axis).orthonormalized()
		elif autopilot_phase in ["ORBITAL_TURN","ORBITAL_INSERTION","ORBITAL_COAST","ORBIT_COMPLETE"]:
			target_basis = _orbital_target_basis()
		var current_q := global_basis.get_rotation_quaternion()
		var error_q := target_basis.get_rotation_quaternion() * current_q.inverse()
		var error_axis := Vector3(error_q.x,error_q.y,error_q.z)
		var error_angle := 2.0 * atan2(error_axis.length(),maxf(error_q.w,0.0001))
		var q_authority := clampf(dynamic_pressure_pa / 18000.0,0.0,1.0)
		var attitude_gain := lerpf(65000000.0,4500000.0,q_authority)
		if rcs_active:
			attitude_gain = maxf(attitude_gain,52000000.0)
		rcs_demand = clampf(error_angle + angular_velocity.length()*0.12,0.0,1.0)
		var attitude_torque := error_axis.normalized() * error_angle * attitude_gain if error_axis.length() > 0.0001 else Vector3.ZERO
		var pilot_torque := global_basis.x * pilot_pitch_input * 9000000.0 + global_basis.z * pilot_yaw_input * 9000000.0 + global_basis.y * pilot_roll_input * 7000000.0
		apply_torque(attitude_torque - angular_velocity * lerpf(13000000.0,3200000.0,q_authority) + pilot_torque)

func _update_automated_flight(delta: float, gravity: float, thrust_per_engine: float) -> void:
	if flight_plan_type == "ORBITAL":
		_update_orbital_flight(delta,gravity,thrust_per_engine)
		return
	if propellant_remaining_kg <= 0.0:
		autopilot_phase = "NO FUEL"
		throttle_command = 0.0
		return
	var altitude := get_altitude_m()
	var vertical_speed := linear_velocity.y
	var reserve_kg := initial_propellant_kg * landing_fuel_target_fraction
	var landing_flow := FlightModel.mass_flow_rate(get_nominal_engine_thrust_n(0) * 2.0 * 0.72,float(config.get("specific_impulse_s",350.0)))
	var landing_budget_kg := landing_flow * landing_burn_budget_seconds
	var ascent_propellant_limit := reserve_kg + landing_budget_kg
	match autopilot_phase:
		"ASCENT","ASCENT_ENGINE_OUT":
			var remaining_altitude := maxf(autopilot_target_altitude_m - altitude,0.0)
			var target_speed := minf(sqrt(2.7 * remaining_altitude),60.0)
			var desired_accel := clampf((target_speed - vertical_speed) * (0.12 if autopilot_phase == "ASCENT_ENGINE_OUT" else 0.32),-0.35 if autopilot_phase == "ASCENT_ENGINE_OUT" else -0.8,0.8 if autopilot_phase == "ASCENT_ENGINE_OUT" else 1.35)
			var active_thrust := get_available_thrust_n()
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,desired_accel,active_thrust)
			# Nominal profiles do not inject an engine-out; the training fault is opt-in.
			var two_engine_twr := (2.0*get_nominal_engine_thrust_n(0))/maxf(mass*gravity,0.001)
			if selected_failure_scenario_id == "generic_ascent_engine_out_training" and not engine_out_triggered and altitude >= 4800.0 and two_engine_twr >= 1.12 and propellant_remaining_kg > ascent_propellant_limit:
				engine_out_index = -1
				for engine_index in range(engine_running.size()):
					if engine_running[engine_index] and not engine_is_vacuum[engine_index]:
						engine_out_index = engine_index
						break
				if engine_out_index >= 0:
					engine_running[engine_out_index] = false
					engine_restart_cooldown_remaining_s[engine_out_index] = engine_restart_cooldown_s
					engine_out_triggered = true
					autopilot_phase = "ASCENT_ENGINE_OUT"
					_write_engine_out_event()
			if propellant_remaining_kg <= ascent_propellant_limit or altitude >= autopilot_target_altitude_m:
				shutdown_all_engines()
				autopilot_phase = "BELLYFLOP"
				pitch_command = 0.0
				yaw_command = 0.0
				roll_command = 0.0
				autopilot_hold_timer_s = 0.0
		"BELLYFLOP":
			throttle_command = 0.0
			# Aerodynamic drag, not an artificial downward-speed clamp, brakes the broadside descent.
			var guidance_target := target_position
			if landing_destination_id == "PRINCESS_HOUSE" and altitude > 140.0:
				guidance_target += Vector3(-250.0,0.0,0.0)
			var lateral_error := guidance_target - global_position
			var desired_x_accel := clampf(lateral_error.x * 0.025 - linear_velocity.x * 0.12,-1.8,1.8)
			var desired_z_accel := clampf(lateral_error.z * 0.025 - linear_velocity.z * 0.12,-1.8,1.8)
			apply_central_force(Vector3(desired_x_accel,0.0,desired_z_accel) * mass)
			pitch_command = clampf(lateral_error.x / 240.0 - linear_velocity.x / 140.0,-0.65,0.65)
			yaw_command = clampf(lateral_error.z / 240.0 - linear_velocity.z / 140.0,-0.65,0.65)
			roll_command = 0.0
			var required_flip_altitude := FlightModel.flip_initiation_altitude_m(vertical_speed,gravity)
			if landing_destination_id == "PRINCESS_HOUSE":
				required_flip_altitude = maxf(required_flip_altitude,220.0)
			if altitude <= required_flip_altitude and vertical_speed < -8.0:
				autopilot_phase = "FLIP"
				for i in range(engine_running.size()):
					engine_running[i] = i < selected_engine_count and not engine_is_vacuum[i] and i != engine_out_index
				_apply_landing_start_failure()
		"FLIP":
			pitch_command = clampf(-global_basis.z.dot(Vector3.UP) * 2.5,-1.0,1.0)
			yaw_command = clampf(-global_basis.x.dot(Vector3.UP) * 2.5,-1.0,1.0)
			roll_command = 0.0
			var tilt := global_basis.y.angle_to(Vector3.UP)
			var target_v := -minf(42.0,maxf(5.0,(altitude - 55.0) * 0.055))
			var accel := clampf((target_v - vertical_speed) * 0.65,-2.0,8.0)
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,get_available_thrust_n())
			if tilt < deg_to_rad(8.0):
				autopilot_phase = "LANDING"
		"LANDING":
			var lateral_error := target_position - global_position
			var lateral_force := Vector3(
				clampf(lateral_error.x * 420.0 - linear_velocity.x * 11000.0,-850000.0,850000.0),
				0.0,
				clampf(lateral_error.z * 420.0 - linear_velocity.z * 11000.0,-850000.0,850000.0)
			)
			apply_central_force(lateral_force)
			pitch_command = clampf(-linear_velocity.x * 0.012,-0.22,0.22)
			yaw_command = clampf(-linear_velocity.z * 0.012,-0.22,0.22)
			roll_command = 0.0
			var target_v := FlightModel.landing_descent_speed(maxf(altitude - 50.0,0.0),5.0,0.7,70.0)
			var accel := clampf((target_v - vertical_speed) * 0.8,-3.0,7.0)
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,get_available_thrust_n())
			# The 15% value is a reserve target, not an unsafe engine cutoff; landing guidance retains thrust authority.
		"CAUGHT","LANDED":
			throttle_command = 0.0

	if pilot_throttle_override and autopilot_phase not in ["CAUGHT","LANDED","NO FUEL"]:
		throttle_command = pilot_throttle_command

func _orbital_radial_up() -> Vector3:
	return (global_position-EARTH_CENTRE).normalized()


func _orbital_tangent(radial_up: Vector3) -> Vector3:
	var tangent := radial_up.cross(orbital_plane_normal).normalized()
	if tangent.length_squared() < 0.001:
		tangent = Vector3.RIGHT
	return tangent


func _orbital_target_basis() -> Basis:
	var radial_up := _orbital_radial_up()
	var tangent := _orbital_tangent(radial_up)
	var altitude := get_altitude_m()
	var turn_fraction := clampf((altitude-5000.0)/maxf(autopilot_target_altitude_m-5000.0,1.0),0.0,1.0)
	var turn_angle := deg_to_rad(88.0)*smoothstep(0.0,1.0,turn_fraction)
	if autopilot_phase in ["ORBITAL_INSERTION","ORBITAL_COAST","ORBIT_COMPLETE"]:
		turn_angle = deg_to_rad(90.0)
	elif autopilot_phase == "REENTRY":
		turn_angle = deg_to_rad(90.0)
	var body_axis := (radial_up*cos(turn_angle)+tangent*sin(turn_angle)).normalized()
	var z_axis := orbital_plane_normal.normalized()
	var x_axis := body_axis.cross(z_axis).normalized()
	return Basis(x_axis,body_axis,z_axis).orthonormalized()


func _update_orbital_flight(delta: float,gravity: float,thrust_per_engine: float) -> void:
	var altitude := get_altitude_m()
	var radial_up := _orbital_radial_up()
	var tangent := _orbital_tangent(radial_up)
	var radial_speed := linear_velocity.dot(radial_up)
	var tangential_speed := linear_velocity.dot(tangent)
	var total_thrust := get_available_thrust_n()
	match autopilot_phase:
		"ASCENT":
			var desired_radial_speed := minf(250.0,sqrt(maxf(2.0*gravity*altitude,0.0)))
			var desired_accel := clampf((desired_radial_speed-radial_speed)*0.22,-0.5,3.0)
			throttle_command = clampf(mass*(gravity+desired_accel)/maxf(total_thrust,1.0),0.0,1.0)
			if altitude >= 5000.0:
				autopilot_phase = "ORBITAL_TURN"
				last_flight_event = "GRAVITY_TURN"
				last_flight_event_detail = "altitude_m=%.1f;inclination_deg=%.1f" % [altitude,flight_plan_inclination_degrees]
				flight_event_sequence += 1
		"ORBITAL_TURN":
			var desired_radial_speed := 220.0
			var desired_radial_accel := clampf((desired_radial_speed-radial_speed)*0.16,-0.3,2.5)
			var body_angle := deg_to_rad(88.0)*smoothstep(0.0,1.0,clampf((altitude-5000.0)/maxf(autopilot_target_altitude_m-5000.0,1.0),0.0,1.0))
			var radial_thrust_component := maxf(cos(body_angle),0.08)
			throttle_command = clampf(mass*(gravity+desired_radial_accel)/(maxf(total_thrust*radial_thrust_component,1.0)),0.08,1.0)
			if altitude >= autopilot_target_altitude_m*0.92:
				autopilot_phase = "ORBITAL_INSERTION"
				orbital_target_speed_m_s = sqrt(EARTH_MU/maxf(EARTH_RADIUS_M+25.0+autopilot_target_altitude_m,1.0))
		"ORBITAL_INSERTION":
			if propellant_remaining_kg <= 0.0:
				throttle_command = 0.0
				autopilot_phase = "ORBITAL_INSERTION_FAILED"
				last_flight_event = "ORBIT_INSERTION_FAILED"
				last_flight_event_detail = "tangential_speed_m_s=%.1f;target_m_s=%.1f" % [tangential_speed,orbital_target_speed_m_s]
				flight_event_sequence += 1
				return
			var desired_tangent_accel := clampf((orbital_target_speed_m_s-tangential_speed)*0.035,0.0,12.0)
			# Once horizontal, thrust is used only to build orbital speed; gravity supplies
			# the centripetal acceleration after circular velocity is reached.
			throttle_command = clampf(mass*desired_tangent_accel/maxf(total_thrust,1.0),0.0,1.0)
			if tangential_speed >= orbital_target_speed_m_s*0.995 and absf(radial_speed) <= 180.0:
				shutdown_all_engines()
				orbital_insertion_complete = true
				var radius := (global_position-EARTH_CENTRE).length()
				orbital_period_s = TAU*sqrt(pow(radius,3.0)/EARTH_MU)
				orbital_coast_elapsed_s = 0.0
				autopilot_phase = "ORBITAL_COAST"
				last_flight_event = "ORBITAL_INSERTION_COMPLETE"
				last_flight_event_detail = "altitude_m=%.1f;orbital_speed_m_s=%.1f;period_s=%.1f" % [altitude,tangential_speed,orbital_period_s]
				flight_event_sequence += 1
		"ORBITAL_COAST","ORBIT_COMPLETE":
			throttle_command = 0.0
			orbital_coast_elapsed_s += delta
			if orbital_period_s > 0.0 and orbital_coast_elapsed_s >= orbital_period_s and autopilot_phase == "ORBITAL_COAST":
				autopilot_phase = "ORBIT_COMPLETE"
				last_flight_event = "FULL_ORBIT_COMPLETE"
				last_flight_event_detail = "period_s=%.1f;altitude_m=%.1f" % [orbital_period_s,altitude]
				flight_event_sequence += 1
		"REENTRY":
			throttle_command = 0.0
			if altitude <= 1200.0 and radial_speed < -8.0:
				autopilot_phase = "FLIP"
				for i in range(engine_running.size()):
					engine_running[i] = not engine_is_vacuum[i] and i != engine_out_index
		"FLIP","LANDING":
			# Reuse the terminal guidance controller after orbital re-entry.
			var saved_plan := flight_plan_type
			flight_plan_type = "SUBORBITAL"
			_update_suborbital_terminal_guidance(delta,gravity,thrust_per_engine)
			flight_plan_type = saved_plan
	if pilot_throttle_override and autopilot_phase not in ["CAUGHT","LANDED","NO FUEL","ORBITAL_COAST","ORBIT_COMPLETE"]:
		throttle_command = pilot_throttle_command


func _update_suborbital_terminal_guidance(delta: float,gravity: float,thrust_per_engine: float) -> void:
	var phase_before := autopilot_phase
	if phase_before == "FLIP":
		pitch_command = clampf(-global_basis.z.dot(Vector3.UP)*2.5,-1.0,1.0)
		yaw_command = clampf(-global_basis.x.dot(Vector3.UP)*2.5,-1.0,1.0)
		roll_command = 0.0
		var tilt := global_basis.y.angle_to(Vector3.UP)
		var target_v := -minf(42.0,maxf(5.0,(get_altitude_m()-55.0)*0.055))
		var accel := clampf((target_v-linear_velocity.y)*0.65,-2.0,8.0)
		throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,get_available_thrust_n())
		if tilt < deg_to_rad(8.0):
			autopilot_phase = "LANDING"
	elif phase_before == "LANDING":
		var target_v := FlightModel.landing_descent_speed(maxf(get_altitude_m()-50.0,0.0),5.0,0.7,70.0)
		var accel := clampf((target_v-linear_velocity.dot(_orbital_radial_up()))*0.8,-3.0,7.0)
		throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,get_available_thrust_n())


func _write_engine_out_event() -> void:
	# Event is also captured in telemetry so the scene logger can persist the exact engine failure.
	last_flight_event = "ENGINE_OUT"
	last_flight_event_detail = "engine_index=%d;altitude_m=%.1f;fuel_fraction=%.3f;two_engine_twr=%.3f" % [
		engine_out_index,get_altitude_m(),propellant_remaining_kg / maxf(initial_propellant_kg,0.001),
		(2.0 * float(config.get("engines",{}).get("thrust_per_engine_n",0.0))) / maxf(mass * float(atmosphere_settings.gravity_m_s2),0.001)
	]
	flight_event_sequence += 1
func _update_visual_effects(air_speed: float, air_velocity: Vector3) -> void:
	for rcs_plume in rcs_plume_nodes:
		rcs_plume.visible = rcs_active and rcs_demand > 0.08
	for i in range(plume_nodes.size()):
		var actual_throttle := engine_actual_throttle[i] if i < engine_actual_throttle.size() else 0.0
		var active := actual_throttle > 0.02
		plume_nodes[i].visible = active
		if active:
			var pulse := 0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.018 + float(i) * 1.7)
			plume_nodes[i].scale = Vector3(pulse, maxf(actual_throttle,0.05) * pulse, pulse)
		var engine_light := nozzle_nodes[i].get_meta("engine_light") as OmniLight3D
		if engine_light != null:
			engine_light.light_energy = actual_throttle * 2.2 if active else 0.0
	_q_ring.visible = dynamic_pressure_pa > 18000.0
	_q_ring.scale = Vector3.ONE * (1.0 + clampf((dynamic_pressure_pa - 18000.0) / 120000.0,0.0,0.8))
	_mach_ring.visible = mach_number >= 1.0 and get_altitude_m() < 30000.0
	_mach_ring.scale = Vector3.ONE * (1.0 + clampf((mach_number - 1.0) * 0.08,0.0,1.0))
	_belly_flow.visible = dynamic_pressure_pa > 2500.0 and absf(global_basis.y.dot(air_velocity.normalized())) < 0.7 if air_speed > 1.0 else false
	# Flap pivots are updated by the rate-limited actuator model before force evaluation.


func get_persistent_state() -> Dictionary:
	return {
		"position_m":[global_position.x,global_position.y,global_position.z],
		"frozen":freeze,
		"rotation_rad":[global_rotation.x,global_rotation.y,global_rotation.z],
		"linear_velocity_m_s":[linear_velocity.x,linear_velocity.y,linear_velocity.z],
		"angular_velocity_rad_s":[angular_velocity.x,angular_velocity.y,angular_velocity.z],
		"dry_mass_kg":dry_mass_kg,
		"initial_propellant_kg":initial_propellant_kg,
		"propellant_remaining_kg":propellant_remaining_kg,
		"oxidizer_remaining_kg":oxidizer_remaining_kg,
		"fuel_remaining_kg":fuel_remaining_kg,
		"oxidizer_initial_kg":oxidizer_initial_kg,
		"fuel_initial_kg":fuel_initial_kg,
		"oxidizer_tank_pressure_pa":oxidizer_tank_pressure_pa,
		"fuel_tank_pressure_pa":fuel_tank_pressure_pa,
		"propellant_slosh_offset_local_m":[propellant_slosh_offset_local.x,propellant_slosh_offset_local.y],
		"engine_running":engine_running.duplicate(),
		"engine_actual_throttle":engine_actual_throttle.duplicate(),
		"engine_start_elapsed_s":engine_start_elapsed_s.duplicate(),
		"engine_restart_cooldown_remaining_s":engine_restart_cooldown_remaining_s.duplicate(),
		"engine_gimbal_pitch_actual":engine_gimbal_pitch_actual.duplicate(),
		"engine_gimbal_yaw_actual":engine_gimbal_yaw_actual.duplicate(),
		"engine_health_fraction":engine_health_fraction.duplicate(),
		"flap_deflections_rad":current_flap_deflections.duplicate(),
		"tps_zone_temperatures_k":tps_zone_temperatures_k.duplicate(),
		"tps_zone_damage_fractions":tps_zone_damage_fractions.duplicate(),
		"structural_damage_fraction":structural_damage_fraction,
		"structural_component_damage_fractions":structural_component_damage_fractions.duplicate(),
		"peak_structural_load_fraction":peak_structural_load_fraction,
		"structural_failure_triggered":structural_failure_triggered,
		"control_mode":control_mode,
		"autopilot_phase":autopilot_phase,
		"flight_plan_type":flight_plan_type,
		"flight_plan_inclination_degrees":flight_plan_inclination_degrees,
		"orbital_plane_normal":[orbital_plane_normal.x,orbital_plane_normal.y,orbital_plane_normal.z],
		"orbital_coast_elapsed_s":orbital_coast_elapsed_s,
		"orbital_period_s":orbital_period_s,
		"orbital_target_speed_m_s":orbital_target_speed_m_s,
		"orbital_insertion_complete":orbital_insertion_complete,
		"autopilot_target_altitude_m":autopilot_target_altitude_m,
		"throttle_command":throttle_command,
		"pilot_throttle_override":pilot_throttle_override,
		"pilot_throttle_command":pilot_throttle_command,
		"pitch_command":pitch_command,
		"yaw_command":yaw_command,
		"roll_command":roll_command,
		"pilot_pitch_input":pilot_pitch_input,
		"pilot_yaw_input":pilot_yaw_input,
		"pilot_roll_input":pilot_roll_input,
		"engine_out_triggered":engine_out_triggered,
		"engine_out_index":engine_out_index,
		"vehicle_profile_id":selected_vehicle_profile_id,
		"vehicle_profile_name":str(selected_vehicle_profile.get("name","Starship V3")),
		"vehicle_height_m":float(selected_vehicle_profile.get("height_m",52.1)),
		"vehicle_diameter_m":float(selected_vehicle_profile.get("diameter_m",9.0)),
		"vehicle_dimension_evidence":str(selected_vehicle_profile.get("dimension_evidence","UNKNOWN")),
		"engine_family":str(selected_vehicle_profile.get("engine_family","unknown")),
		"failure_scenario_id":selected_failure_scenario_id,
		"landing_gear_enabled":landing_gear_enabled,
		"landing_gear_damage_fraction":landing_gear_damage_fraction,
		"landing_feed_pressure_fraction":landing_feed_pressure_fraction,
		"post_landing_fire_active":post_landing_fire_active,
		"post_landing_fire_suppressed":post_landing_fire_suppressed,
		"post_landing_fire_pending":post_landing_fire_pending,
		"post_landing_fire_delay_remaining_s":post_landing_fire_delay_remaining_s,
		"ocean_recovery_outcome":ocean_recovery_outcome,
		"ocean_damage_fraction":ocean_damage_fraction,
		"ocean_floating_elapsed_s":ocean_floating_elapsed_s,
		"catch_arms_ready":catch_arms_ready,
		"target_position_m":[target_position.x,target_position.y,target_position.z],
		"landing_destination_id":landing_destination_id,
		"catch_height_m":catch_height_m,
		"catch_body_origin_m":catch_body_origin_m,
		"flight_event_sequence":flight_event_sequence,
		"last_flight_event":last_flight_event,
		"last_flight_event_detail":last_flight_event_detail,
		"touchdown_detected":touchdown_detected,
		"atmosphere_settings":atmosphere_settings.duplicate(true)
	}


func apply_persistent_state(state: Dictionary) -> void:
	if state.is_empty():
		return
	apply_research_profile(str(state.get("vehicle_profile_id","v3_ship")),false)
	set_failure_scenario(str(state.get("failure_scenario_id","none")))
	landing_gear_damage_fraction = clampf(float(state.get("landing_gear_damage_fraction",0.0)),0.0,1.0)
	landing_feed_pressure_fraction = clampf(float(state.get("landing_feed_pressure_fraction",1.0)),0.0,1.0)
	post_landing_fire_active = bool(state.get("post_landing_fire_active",false))
	post_landing_fire_suppressed = bool(state.get("post_landing_fire_suppressed",false))
	_sync_post_landing_fire_visual()
	post_landing_fire_pending = bool(state.get("post_landing_fire_pending",false))
	post_landing_fire_delay_remaining_s = maxf(float(state.get("post_landing_fire_delay_remaining_s",0.0)),0.0)
	ocean_recovery_outcome = str(state.get("ocean_recovery_outcome","NOT_ATTEMPTED"))
	ocean_damage_fraction = clampf(float(state.get("ocean_damage_fraction",0.0)),0.0,1.0)
	ocean_floating_elapsed_s = maxf(float(state.get("ocean_floating_elapsed_s",0.0)),0.0)
	# Freeze the rigid body while restoring its transform and velocities so the
	# next physics tick cannot overwrite a partially restored World snapshot.
	freeze = true
	flight_plan_type = str(state.get("flight_plan_type","SUBORBITAL"))
	dry_mass_kg = float(state.get("dry_mass_kg",dry_mass_kg))
	initial_propellant_kg = float(state.get("initial_propellant_kg",initial_propellant_kg))
	config["propellant_mass_kg"] = initial_propellant_kg
	propellant_remaining_kg = clampf(float(state.get("propellant_remaining_kg",initial_propellant_kg)),0.0,initial_propellant_kg)
	var saved_oxidizer := float(state.get("oxidizer_remaining_kg",-1.0))
	var saved_fuel := float(state.get("fuel_remaining_kg",-1.0))
	if saved_oxidizer >= 0.0 and saved_fuel >= 0.0 and absf(saved_oxidizer+saved_fuel-propellant_remaining_kg) <= 1.0:
		oxidizer_remaining_kg = clampf(saved_oxidizer,0.0,initial_propellant_kg)
		fuel_remaining_kg = clampf(saved_fuel,0.0,initial_propellant_kg)
	else:
		var restored_split := PropellantSystem.split_mass(propellant_remaining_kg)
		oxidizer_remaining_kg = float(restored_split.oxidizer_kg)
		fuel_remaining_kg = float(restored_split.fuel_kg)
	oxidizer_initial_kg = maxf(float(state.get("oxidizer_initial_kg",oxidizer_initial_kg)),oxidizer_remaining_kg)
	fuel_initial_kg = maxf(float(state.get("fuel_initial_kg",fuel_initial_kg)),fuel_remaining_kg)
	oxidizer_tank_pressure_pa = maxf(float(state.get("oxidizer_tank_pressure_pa",tank_nominal_pressure_pa)),0.0)
	fuel_tank_pressure_pa = maxf(float(state.get("fuel_tank_pressure_pa",tank_nominal_pressure_pa)),0.0)
	var saved_slosh: Array = state.get("propellant_slosh_offset_local_m",[])
	if saved_slosh.size() >= 2:
		propellant_slosh_offset_local = Vector2(float(saved_slosh[0]),float(saved_slosh[1]))
	_update_propellant_geometry()
	_previous_velocity_for_slosh = linear_velocity
	mass = dry_mass_kg+propellant_remaining_kg
	var restored_position := global_position
	var restored_rotation := global_rotation
	var position_data: Array = state.get("position_m",[])
	if position_data.size() >= 3:
		restored_position = Vector3(float(position_data[0]),float(position_data[1]),float(position_data[2]))
	var rotation_data: Array = state.get("rotation_rad",[])
	if rotation_data.size() >= 3:
		restored_rotation = Vector3(float(rotation_data[0]),float(rotation_data[1]),float(rotation_data[2]))
	global_transform = Transform3D(Basis.from_euler(restored_rotation),restored_position)
	var velocity_data: Array = state.get("linear_velocity_m_s",[])
	if velocity_data.size() >= 3:
		linear_velocity = Vector3(float(velocity_data[0]),float(velocity_data[1]),float(velocity_data[2]))
	var angular_data: Array = state.get("angular_velocity_rad_s",[])
	if angular_data.size() >= 3:
		angular_velocity = Vector3(float(angular_data[0]),float(angular_data[1]),float(angular_data[2]))
	var saved_engines: Array = state.get("engine_running",[])
	for i in range(mini(engine_running.size(),saved_engines.size())):
		engine_running[i] = bool(saved_engines[i])
	var saved_actual_throttle: Array = state.get("engine_actual_throttle",[])
	var saved_start_elapsed: Array = state.get("engine_start_elapsed_s",[])
	var saved_restart_cooldown: Array = state.get("engine_restart_cooldown_remaining_s",[])
	var saved_gimbal_pitch: Array = state.get("engine_gimbal_pitch_actual",[])
	var saved_gimbal_yaw: Array = state.get("engine_gimbal_yaw_actual",[])
	var saved_health: Array = state.get("engine_health_fraction",[])
	structural_damage_fraction = clampf(float(state.get("structural_damage_fraction",0.0)),0.0,1.0)
	var saved_component_damage: Array = state.get("structural_component_damage_fractions",[])
	for i in range(mini(structural_component_damage_fractions.size(),saved_component_damage.size())):
		structural_component_damage_fractions[i] = clampf(float(saved_component_damage[i]),0.0,1.0)
	peak_structural_load_fraction = maxf(float(state.get("peak_structural_load_fraction",0.0)),0.0)
	structural_failure_triggered = bool(state.get("structural_failure_triggered",false))
	var saved_tps_temperatures: Array = state.get("tps_zone_temperatures_k",[])
	var saved_tps_damage: Array = state.get("tps_zone_damage_fractions",[])
	for i in range(mini(tps_zone_temperatures_k.size(),saved_tps_temperatures.size())):
		tps_zone_temperatures_k[i] = clampf(float(saved_tps_temperatures[i]),3.0,2800.0)
	for i in range(mini(tps_zone_damage_fractions.size(),saved_tps_damage.size())):
		tps_zone_damage_fractions[i] = clampf(float(saved_tps_damage[i]),0.0,1.0)
	tps_surface_temperature_k = 290.0
	tps_damage_fraction = 0.0
	for zone_temperature in tps_zone_temperatures_k:
		tps_surface_temperature_k = maxf(tps_surface_temperature_k,zone_temperature)
	for zone_damage in tps_zone_damage_fractions:
		tps_damage_fraction = maxf(tps_damage_fraction,zone_damage)
	var saved_flap_deflections: Array = state.get("flap_deflections_rad",[])
	for i in range(mini(current_flap_deflections.size(),saved_flap_deflections.size())):
		current_flap_deflections[i] = clampf(float(saved_flap_deflections[i]),-deg_to_rad(30.0),deg_to_rad(30.0))
		if i < flap_pivots.size():
			flap_pivots[i].rotation.y = flap_base_angles[i] + current_flap_deflections[i]
	for i in range(engine_running.size()):
		engine_actual_throttle[i] = clampf(float(saved_actual_throttle[i]),0.0,1.0) if i < saved_actual_throttle.size() else 0.0
		engine_start_elapsed_s[i] = maxf(float(saved_start_elapsed[i]),0.0) if i < saved_start_elapsed.size() else 0.0
		engine_restart_cooldown_remaining_s[i] = maxf(float(saved_restart_cooldown[i]),0.0) if i < saved_restart_cooldown.size() else 0.0
		engine_gimbal_pitch_actual[i] = float(saved_gimbal_pitch[i]) if i < saved_gimbal_pitch.size() else 0.0
		engine_gimbal_yaw_actual[i] = float(saved_gimbal_yaw[i]) if i < saved_gimbal_yaw.size() else 0.0
		engine_health_fraction[i] = clampf(float(saved_health[i]),0.0,1.0) if i < saved_health.size() else 1.0
	_sync_mass_properties()
	control_mode = str(state.get("control_mode","MANUAL"))
	autopilot_phase = str(state.get("autopilot_phase","IDLE"))
	flight_plan_inclination_degrees = float(state.get("flight_plan_inclination_degrees",28.5))
	var plane_data: Array = state.get("orbital_plane_normal",[])
	if plane_data.size() >= 3:
		orbital_plane_normal = Vector3(float(plane_data[0]),float(plane_data[1]),float(plane_data[2])).normalized()
	orbital_coast_elapsed_s = float(state.get("orbital_coast_elapsed_s",0.0))
	orbital_period_s = float(state.get("orbital_period_s",0.0))
	orbital_target_speed_m_s = float(state.get("orbital_target_speed_m_s",0.0))
	orbital_insertion_complete = bool(state.get("orbital_insertion_complete",false))
	autopilot_target_altitude_m = float(state.get("autopilot_target_altitude_m",6000.0))
	throttle_command = clampf(float(state.get("throttle_command",0.0)),0.0,1.0)
	pilot_throttle_override = bool(state.get("pilot_throttle_override",false))
	pilot_throttle_command = clampf(float(state.get("pilot_throttle_command",0.0)),0.0,1.0)
	pitch_command = float(state.get("pitch_command",0.0))
	yaw_command = float(state.get("yaw_command",0.0))
	roll_command = float(state.get("roll_command",0.0))
	pilot_pitch_input = float(state.get("pilot_pitch_input",0.0))
	pilot_yaw_input = float(state.get("pilot_yaw_input",0.0))
	pilot_roll_input = float(state.get("pilot_roll_input",0.0))
	engine_out_triggered = bool(state.get("engine_out_triggered",false))
	engine_out_index = int(state.get("engine_out_index",-1))
	catch_arms_ready = bool(state.get("catch_arms_ready",false))
	var target_data: Array = state.get("target_position_m",[])
	if target_data.size() >= 3:
		target_position = Vector3(float(target_data[0]),float(target_data[1]),float(target_data[2]))
	landing_destination_id = str(state.get("landing_destination_id","LAUNCH_SITE"))
	catch_height_m = float(state.get("catch_height_m",75.0))
	catch_body_origin_m = float(state.get("catch_body_origin_m",58.0))
	flight_event_sequence = int(state.get("flight_event_sequence",0))
	last_flight_event = str(state.get("last_flight_event",""))
	last_flight_event_detail = str(state.get("last_flight_event_detail",""))
	touchdown_detected = bool(state.get("touchdown_detected",false))
	var saved_atmosphere: Variant = state.get("atmosphere_settings",{})
	if saved_atmosphere is Dictionary:
		set_atmosphere_settings(saved_atmosphere)
	freeze = bool(state.get("frozen",autopilot_phase == "LOST_AT_SEA"))
	sleeping = false


func get_altitude_m() -> float:
	if flight_plan_type == "ORBITAL" and autopilot_phase not in ["IDLE"]:
		return maxf((global_position-EARTH_CENTRE).length()-EARTH_RADIUS_M-25.0,0.0)
	return maxf(global_position.y - 25.0,0.0)

func set_throttle(value: float) -> void:
	if structural_failure_triggered:
		return
	if autopilot_phase in ["SPLASHDOWN","LOST_AT_SEA"]:
		return
	pilot_throttle_command = clampf(value,0.0,1.0)
	if control_mode == "AUTOPILOT":
		pilot_throttle_override = true
	throttle_command = pilot_throttle_command


func clear_throttle_override() -> void:
	pilot_throttle_override = false
	pilot_throttle_command = 0.0

func set_attitude_commands(pitch: float,yaw: float,roll: float) -> void:
	pilot_pitch_input = clampf(pitch,-1.0,1.0)
	pilot_yaw_input = clampf(yaw,-1.0,1.0)
	pilot_roll_input = clampf(roll,-1.0,1.0)
	# Manual axes directly command the vehicle; in autopilot they are pilot torque inputs
	# layered over guidance and never change the active flight mode.
	if control_mode == "MANUAL":
		pitch_command = pilot_pitch_input
		yaw_command = pilot_yaw_input
		roll_command = pilot_roll_input

func set_control_mode(mode: String) -> void:
	if mode == "AUTOPILOT" and structural_failure_triggered:
		return
	if mode == "AUTOPILOT":
		if autopilot_phase == "IDLE":
			start_automated_test_flight()
		else:
			control_mode = "AUTOPILOT"
	elif mode == "MANUAL":
		control_mode = "MANUAL"

func set_atmosphere_settings(settings: Dictionary) -> void:
	for key in settings:
		atmosphere_settings[key] = settings[key]
	atmosphere_settings.sea_level_density_kg_m3 = clampf(float(atmosphere_settings.sea_level_density_kg_m3),0.2,2.0)
	atmosphere_settings.scale_height_m = clampf(float(atmosphere_settings.scale_height_m),3000.0,16000.0)
	atmosphere_settings.gravity_m_s2 = clampf(float(atmosphere_settings.gravity_m_s2),1.0,15.0)
	atmosphere_settings.wind_speed_m_s = clampf(float(atmosphere_settings.wind_speed_m_s),0.0,40.0)

func get_running_engine_count() -> int:
	var count := 0
	for state in engine_running:
		if state: count += 1
	return count

func is_engine_running(index: int) -> bool:
	return index >= 0 and index < engine_running.size() and engine_running[index]

func set_engine_running(index: int,running: bool) -> bool:
	if structural_failure_triggered:
		return false
	if autopilot_phase in ["SPLASHDOWN","LOST_AT_SEA"]:
		return false
	if control_mode == "AUTOPILOT":
		return false
	if index < 0 or index >= engine_running.size() or (running and propellant_remaining_kg <= 0.0):
		return false
	if running and index < engine_health_fraction.size() and engine_health_fraction[index] <= 0.0:
		return false
	if running and index == engine_out_index and engine_out_triggered:
		return false
	if running and engine_restart_cooldown_remaining_s[index] > 0.0:
		return false
	if not running and (engine_running[index] or engine_actual_throttle[index] > 0.001):
		engine_restart_cooldown_remaining_s[index] = engine_restart_cooldown_s
	engine_running[index] = running
	if running and index < engine_start_elapsed_s.size():
		engine_start_elapsed_s[index] = 0.0
	return true

func set_engine_health_fraction(index: int, health_fraction: float, reason: String = "COMPONENT_DAMAGE") -> bool:
	if index < 0 or index >= engine_health_fraction.size():
		return false
	var previous := engine_health_fraction[index]
	engine_health_fraction[index] = clampf(health_fraction,0.0,1.0)
	if engine_health_fraction[index] <= 0.0:
		engine_running[index] = false
		engine_start_elapsed_s[index] = 0.0
		engine_restart_cooldown_remaining_s[index] = engine_restart_cooldown_s
	if engine_health_fraction[index] < previous:
		last_flight_event = "ENGINE_HEALTH_DEGRADED" if engine_health_fraction[index] > 0.0 else "ENGINE_FAILED"
		last_flight_event_detail = "engine_index=%d;health_fraction=%.3f;reason=%s" % [index,engine_health_fraction[index],reason]
		flight_event_sequence += 1
	return true


func shutdown_all_engines() -> void:
	for i in range(engine_running.size()):
		if engine_running[i] or engine_actual_throttle[i] > 0.001:
			engine_restart_cooldown_remaining_s[i] = engine_restart_cooldown_s
		engine_running[i] = false
		if i < engine_start_elapsed_s.size():
			engine_start_elapsed_s[i] = 0.0
	throttle_command = 0.0
	current_thrust_n = 0.0

func start_planned_flight(plan: Dictionary) -> void:
	flight_plan_type = "ORBITAL" if str(plan.get("type","SUBORBITAL")) == "ORBITAL" else "SUBORBITAL"
	flight_plan_inclination_degrees = clampf(float(plan.get("inclination_degrees",28.5)),0.0,90.0)
	var maximum_target_altitude := 200000.0 if flight_plan_type == "ORBITAL" else 50000.0
	autopilot_target_altitude_m = clampf(float(plan.get("target_altitude_m",6000.0)),80000.0 if flight_plan_type == "ORBITAL" else 6000.0,maximum_target_altitude)
	# Pre-V3 orbital planning uses a 1,200 t generic game/reference default where
	# no variant-specific capacity is supplied. V3 uses its public 1,600 t reference.
	# The older suborbital test intentionally keeps its smaller 450 t gameplay load.
	var orbital_propellant_value: Variant = selected_vehicle_profile.get("orbital_propellant_mass_kg")
	var orbital_propellant_kg := 1600000.0 if selected_vehicle_profile_id == "v3_ship" else 1200000.0
	if orbital_propellant_value != null:
		orbital_propellant_kg = float(orbital_propellant_value)
	config["propellant_mass_kg"] = orbital_propellant_kg if flight_plan_type == "ORBITAL" else 450000.0
	initial_propellant_kg = float(config["propellant_mass_kg"])
	propellant_remaining_kg = initial_propellant_kg
	start_automated_test_flight()


func start_automated_test_flight(preserve_position: bool = false) -> void:
	reset_flight_test(preserve_position)
	if propellant_remaining_kg <= 0.0:
		autopilot_phase = "NO FUEL"
		return
	control_mode = "AUTOPILOT"
	pilot_throttle_override = false
	pilot_throttle_command = 0.0
	autopilot_phase = "ASCENT"
	if flight_plan_type == "ORBITAL":
		autopilot_target_altitude_m = clampf(autopilot_target_altitude_m,80000.0,200000.0)
		for i in range(engine_running.size()):
			engine_running[i] = true
		var radial_up := (global_position-EARTH_CENTRE).normalized()
		var heading := Vector3(cos(deg_to_rad(flight_plan_inclination_degrees)),0.0,sin(deg_to_rad(flight_plan_inclination_degrees))).normalized()
		orbital_plane_normal = heading.cross(radial_up).normalized()
		orbital_coast_elapsed_s = 0.0
		orbital_period_s = 0.0
		orbital_insertion_complete = false
	engine_out_triggered = false
	engine_out_index = -1
	last_flight_event = ""
	last_flight_event_detail = ""
	target_position = launch_site_origin
	touchdown_detected = false
	for i in range(engine_running.size()):
		engine_running[i] = flight_plan_type == "ORBITAL" or not engine_is_vacuum[i]

func request_reentry() -> void:
	if flight_plan_type != "ORBITAL" or autopilot_phase not in ["ORBITAL_COAST","ORBIT_COMPLETE"]:
		return
	control_mode = "AUTOPILOT"
	autopilot_phase = "REENTRY"
	orbital_insertion_complete = true
	for i in range(engine_running.size()):
		engine_running[i] = false
	throttle_command = 0.0
	last_flight_event = "REENTRY_INITIATED"
	last_flight_event_detail = "orbital_coast_elapsed_s=%.1f" % orbital_coast_elapsed_s
	flight_event_sequence += 1


func request_automated_landing() -> void:
	if autopilot_phase in ["CAUGHT","LANDED","SPLASHDOWN","LOST_AT_SEA"]:
		return
	if get_altitude_m() < 0.25 and absf(linear_velocity.y) < 0.5:
		autopilot_phase = "LANDED"
		touchdown_detected = true
		shutdown_all_engines()
		return
	control_mode = "AUTOPILOT"
	autopilot_phase = "FLIP" if global_basis.y.angle_to(Vector3.UP) > deg_to_rad(12.0) else "LANDING"
	for i in range(engine_running.size()):
		engine_running[i] = not engine_is_vacuum[i] and i != engine_out_index

func _create_pin_contact_sensors() -> void:
	var left_area := Area3D.new()
	left_area.name = "LeftCatchPinContactSensor"
	left_area.collision_layer = 0
	left_area.collision_mask = 1
	left_area.monitoring = true
	left_area.monitorable = true
	var left_shape := CollisionShape3D.new()
	var left_sphere := SphereShape3D.new()
	left_sphere.radius = 0.24
	left_shape.shape = left_sphere
	left_area.add_child(left_shape)
	left_area.position = Vector3(-4.74,17.0,0.0)
	add_child(left_area)
	left_pin_sensor = left_area
	left_area.body_entered.connect(_on_left_pin_body_entered)
	left_area.body_exited.connect(_on_left_pin_body_exited)

	var right_area := Area3D.new()
	right_area.name = "RightCatchPinContactSensor"
	right_area.collision_layer = 0
	right_area.collision_mask = 1
	right_area.monitoring = true
	right_area.monitorable = true
	var right_shape := CollisionShape3D.new()
	var right_sphere := SphereShape3D.new()
	right_sphere.radius = 0.24
	right_shape.shape = right_sphere
	right_area.add_child(right_shape)
	right_area.position = Vector3(4.74,17.0,0.0)
	add_child(right_area)
	right_pin_sensor = right_area
	right_area.body_entered.connect(_on_right_pin_body_entered)
	right_area.body_exited.connect(_on_right_pin_body_exited)


func _find_pad_body(sensor: Area3D, arm_name: String) -> StaticBody3D:
	if sensor == null or not is_instance_valid(sensor) or not sensor.monitoring:
		return null
	for body in sensor.get_overlapping_bodies():
		if _is_expected_catch_pad(body,arm_name):
			return body as StaticBody3D
	return null


func _is_expected_catch_pad(body: Node3D, arm_name: String) -> bool:
	if body == null or body.name != "CatchPadContactBody":
		return false
	var arm_parent := body.get_parent()
	return arm_parent != null and arm_parent.name == arm_name


func _on_left_pin_body_entered(body: Node3D) -> void:
	if _is_expected_catch_pad(body,"ChopstickArmLeft"):
		left_pin_contact_body = body as StaticBody3D


func _on_left_pin_body_exited(body: Node3D) -> void:
	if left_pin_contact_body == body:
		left_pin_contact_body = null


func _on_right_pin_body_entered(body: Node3D) -> void:
	if _is_expected_catch_pad(body,"ChopstickArmRight"):
		right_pin_contact_body = body as StaticBody3D


func _on_right_pin_body_exited(body: Node3D) -> void:
	if right_pin_contact_body == body:
		right_pin_contact_body = null


func _update_autopilot_touchdown() -> void:
	if control_mode != "AUTOPILOT" or autopilot_phase != "LANDING":
		return
	if landing_destination_id == "OCEAN_SPLASHDOWN" and str(selected_vehicle_profile.get("recovery_mode","")) in ["ocean_splashdown","tower_catch_or_ocean_splashdown"]:
		for water_contact in get_colliding_bodies():
			if water_contact != null and water_contact.name == "OceanContactSurface":
				_complete_ocean_splashdown()
				return
	if landing_gear_enabled:
		for ground_collider in get_colliding_bodies():
			if ground_collider != null and ground_collider.name == "GroundContactSurface":
				_complete_ground_landing()
				return
	if not catch_capable or not catch_arms_ready or catch_latched:
		return
	# Pin-mounted Area3D sensors report overlap with the two named pad bodies.
	# The corresponding CollisionShape3D pin proxies remain part of the rigid body,
	# so capture is only latched where the physical pin collision geometry also exists.
	left_pin_contact_body = _find_pad_body(left_pin_sensor,"ChopstickArmLeft")
	right_pin_contact_body = _find_pad_body(right_pin_sensor,"ChopstickArmRight")
	if not is_instance_valid(left_pin_contact_body) or not is_instance_valid(right_pin_contact_body):
		return
	var left_pad_body: StaticBody3D = left_pin_contact_body
	var right_pad_body: StaticBody3D = right_pin_contact_body

	var horizontal_speed := Vector2(linear_velocity.x,linear_velocity.z).length()
	var upright_error := global_basis.y.angle_to(Vector3.UP)
	if absf(linear_velocity.y) > 1.2 or horizontal_speed > 1.0 or angular_velocity.length() > 0.12 or upright_error > deg_to_rad(5.0):
		return
	if not _create_physical_catch_latch(left_pad_body,right_pad_body):
		return

	# The Ship remains a dynamic rigid body. Two locked joints transfer its residual
	# translational and rotational loads into the two chopstick pad bodies.
	catch_latched = true
	autopilot_phase = "CAUGHT"
	touchdown_detected = true
	throttle_command = 0.0
	shutdown_all_engines()
	freeze = false
	sleeping = false
	last_flight_event = "TOWER_CATCH_CONTACT"
	last_flight_event_detail = "left_pin_rigid_contact=true;right_pin_rigid_contact=true;latch_joints=2;position_preserved=true;residual_velocity_m_s=%.3f;angular_velocity_rad_s=%.3f;loads_transferred_through_constraints=true" % [linear_velocity.length(),angular_velocity.length()]
	flight_event_sequence += 1


func _create_physical_catch_latch(left_pad: StaticBody3D,right_pad: StaticBody3D) -> bool:
	if left_pad == right_pad or get_parent() == null:
		return false
	var left_joint := _create_catch_joint(left_pad,Vector3(-4.74,17.0,0.0),"Left")
	if left_joint == null:
		return false
	var right_joint := _create_catch_joint(right_pad,Vector3(4.74,17.0,0.0),"Right")
	if right_joint == null:
		left_joint.free()
		return false
	catch_latch_joints = [left_joint,right_joint]
	return true


func _create_catch_joint(pad_body: StaticBody3D,pin_local: Vector3,side: String) -> Generic6DOFJoint3D:
	if not is_instance_valid(pad_body) or not pad_body.is_inside_tree():
		return null
	var joint := Generic6DOFJoint3D.new()
	joint.name = "PhysicalMechazillaCatchJoint" + side
	get_parent().add_child(joint)
	joint.global_transform = Transform3D(global_basis,global_transform * pin_local)
	joint.node_a = joint.get_path_to(self)
	joint.node_b = joint.get_path_to(pad_body)
	joint.exclude_nodes_from_collision = false
	for axis in ["x","y","z"]:
		joint.set("linear_limit_%s/enabled" % axis,true)
		joint.set("linear_limit_%s/lower_distance" % axis,0.0)
		joint.set("linear_limit_%s/upper_distance" % axis,0.0)
		joint.set("angular_limit_%s/enabled" % axis,true)
		joint.set("angular_limit_%s/lower_angle" % axis,0.0)
		joint.set("angular_limit_%s/upper_angle" % axis,0.0)
	return joint


func _release_physical_catch_latch() -> void:
	for joint in catch_latch_joints:
		if is_instance_valid(joint):
			joint.free()
	catch_latch_joints.clear()
	catch_latched = false
	left_pin_contact_body = null
	right_pin_contact_body = null

func set_launch_site_origin(origin: Vector3) -> void:
	launch_site_origin = origin
	target_position = origin


func reset_flight_test(preserve_position: bool = false) -> void:
	freeze = true
	if not preserve_position:
		global_transform = Transform3D(Basis.IDENTITY,launch_site_origin+Vector3(-120.0,25.125,0.0))
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	sleeping = false
	dry_mass_kg = float(config.get("dry_mass_kg",120000.0))
	initial_propellant_kg = float(config.get("propellant_mass_kg",450000.0))
	propellant_remaining_kg = initial_propellant_kg
	_reset_propellant_system()
	mass = dry_mass_kg + propellant_remaining_kg
	current_thrust_n = 0.0
	dynamic_pressure_pa = 0.0
	structural_load_fraction = 0.0
	peak_structural_load_fraction = 0.0
	structural_damage_fraction = 0.0
	structural_component_damage_fractions = [0.0,0.0,0.0,0.0]
	structural_failure_triggered = false
	structural_loads_grace_remaining_s = 0.0
	_previous_velocity_for_loads = Vector3.ZERO
	ambient_pressure_pa = 101325.0
	ambient_temperature_k = 288.15
	convective_heat_flux_w_m2 = 0.0
	space_thermal_flux_w_m2 = 0.0
	peak_convective_heat_flux_w_m2 = 0.0
	tps_surface_temperature_k = 290.0
	tps_damage_fraction = 0.0
	tps_zone_temperatures_k = [290.0,290.0,290.0,290.0]
	tps_zone_damage_fractions = [0.0,0.0,0.0,0.0]
	aerodynamic_drag_n = 0.0
	mach_number = 0.0
	target_error_m = 0.0
	target_position = launch_site_origin
	for i in range(engine_running.size()):
		engine_running[i] = i < selected_engine_count
	_reset_engine_transients()
	_sync_mass_properties()
	throttle_command = 0.0
	pilot_throttle_override = false
	pilot_throttle_command = 0.0
	pitch_command = 0.0
	yaw_command = 0.0
	roll_command = 0.0
	autopilot_phase = "IDLE"
	autopilot_hold_timer_s = 0.0
	engine_out_triggered = false
	engine_out_index = -1
	flight_event_sequence = 0
	last_flight_event = ""
	last_flight_event_detail = ""
	current_flap_deflections = [0.0,0.0,0.0,0.0]
	for i in range(mini(flap_pivots.size(),flap_base_angles.size())):
		flap_pivots[i].rotation.y = flap_base_angles[i]
	_release_physical_catch_latch()
	landing_feed_pressure_fraction = 1.0
	landing_gear_damage_fraction = 0.0
	post_landing_fire_active = false
	post_landing_fire_pending = false
	post_landing_fire_suppressed = false
	post_landing_fire_delay_remaining_s = 0.0
	ocean_recovery_outcome = "NOT_ATTEMPTED"
	ocean_damage_fraction = 0.0
	ocean_floating_elapsed_s = 0.0
	_sync_post_landing_fire_visual()
	catch_arms_ready = false
	touchdown_detected = false
	max_q_pa = 0.0
	freeze = false
	sleeping = false
	control_mode = "MANUAL"
	pilot_pitch_input = 0.0
	pilot_yaw_input = 0.0
	pilot_roll_input = 0.0

func telemetry() -> Dictionary:
	var ratio := propellant_remaining_kg / maxf(mass,0.001)
	var fuel_fraction := propellant_remaining_kg / maxf(initial_propellant_kg,0.001)
	var current_flow_kg_s := get_current_propellant_flow_kg_s()
	var fuel_time_to_empty_s := propellant_remaining_kg / current_flow_kg_s if current_flow_kg_s > 0.001 else -1.0
	var reserve_status := "LOW" if fuel_fraction < landing_fuel_floor_fraction else ("BELOW TARGET" if fuel_fraction < landing_fuel_target_fraction else "ON TARGET")
	target_error_m = Vector2(global_position.x - target_position.x,global_position.z - target_position.z).length()
	return {
		"altitude_m":get_altitude_m(),"speed_m_s":linear_velocity.length(),"vertical_speed_m_s":linear_velocity.y,
		"throttle":throttle_command,"thrust_n":current_thrust_n,"engines":get_running_engine_count(),
		"external_model_loaded":external_model_loaded,
		"external_raptor_loaded":external_raptor_loaded,
		"flight_plan_type":flight_plan_type,"flight_plan_target_altitude_m":autopilot_target_altitude_m,
		"orbital_target_speed_m_s":orbital_target_speed_m_s,"orbital_coast_elapsed_s":orbital_coast_elapsed_s,
		"orbital_period_s":orbital_period_s,"orbital_insertion_complete":orbital_insertion_complete,
		"pilot_throttle_override":pilot_throttle_override,"pilot_throttle_command":pilot_throttle_command,
		"pilot_pitch_input":pilot_pitch_input,"pilot_yaw_input":pilot_yaw_input,"pilot_roll_input":pilot_roll_input,
		"engine_out_triggered":engine_out_triggered,"engine_out_index":engine_out_index,
		"flight_event_sequence":flight_event_sequence,"last_flight_event":last_flight_event,"last_flight_event_detail":last_flight_event_detail,
		"flap_deflections_rad":current_flap_deflections.duplicate(),
		"landing_fuel_target_fraction":landing_fuel_target_fraction,"landing_fuel_floor_fraction":landing_fuel_floor_fraction,
		"fuel_reserve_target_kg":initial_propellant_kg * landing_fuel_target_fraction,
		"fuel_reserve_floor_kg":initial_propellant_kg * landing_fuel_floor_fraction,
		"fuel_reserve_margin_kg":propellant_remaining_kg-initial_propellant_kg*landing_fuel_floor_fraction,
		"fuel_reserve_status":reserve_status,
		"fuel_time_to_empty_s":fuel_time_to_empty_s,
		"propellant_flow_kg_s":current_flow_kg_s,
		"oxidizer_remaining_kg":oxidizer_remaining_kg,"fuel_remaining_kg":fuel_remaining_kg,
		"oxidizer_tank_pressure_pa":oxidizer_tank_pressure_pa,"fuel_tank_pressure_pa":fuel_tank_pressure_pa,
		"oxidizer_initial_kg":oxidizer_initial_kg,"fuel_initial_kg":fuel_initial_kg,
		"propellant_feed_pressure_fraction":get_propellant_feed_pressure_fraction(),
		"propellant_slosh_offset_local_m":[propellant_slosh_offset_local.x,propellant_slosh_offset_local.y],
		"fuel_reserve_target_met":propellant_remaining_kg >= initial_propellant_kg * landing_fuel_target_fraction,
		"engine_states":engine_running.duplicate(),"engine_throttle_actual":engine_actual_throttle.duplicate(),
		"engine_restart_cooldown_remaining_s":engine_restart_cooldown_remaining_s.duplicate(),
		"engine_gimbal_pitch_actual":engine_gimbal_pitch_actual.duplicate(),"engine_gimbal_yaw_actual":engine_gimbal_yaw_actual.duplicate(),
		"engine_health_fraction":engine_health_fraction.duplicate(),"fuel_kg":propellant_remaining_kg,
		"fuel_fraction":fuel_fraction,"mode":control_mode,
		"autopilot_phase":autopilot_phase,"touchdown":touchdown_detected,
		"ocean_recovery_outcome":ocean_recovery_outcome,"ocean_damage_fraction":ocean_damage_fraction,"ocean_floating_elapsed_s":ocean_floating_elapsed_s,"catch_state":"CAUGHT" if autopilot_phase == "CAUGHT" else "APPROACH",
		"gravity_m_s2":float(atmosphere_settings.gravity_m_s2),
		"air_density_kg_m3":FlightModel.air_density(get_altitude_m(),float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m)),
		"ambient_pressure_pa":ambient_pressure_pa,"ambient_temperature_k":ambient_temperature_k,"speed_of_sound_m_s":sqrt(1.4*287.05*ambient_temperature_k),
		"convective_heat_flux_w_m2":convective_heat_flux_w_m2,"peak_convective_heat_flux_w_m2":peak_convective_heat_flux_w_m2,"space_thermal_flux_w_m2":space_thermal_flux_w_m2,
		"tps_surface_temperature_k":tps_surface_temperature_k,"tps_damage_fraction":tps_damage_fraction,
		"tps_zone_names":tps_zone_names.duplicate(),"tps_zone_temperatures_k":tps_zone_temperatures_k.duplicate(),"tps_zone_damage_fractions":tps_zone_damage_fractions.duplicate(),
		"flap_thermal_authority":get_flap_thermal_authority(),
		"structural_load_fraction":structural_load_fraction,"peak_structural_load_fraction":peak_structural_load_fraction,
		"structural_damage_fraction":structural_damage_fraction,"structural_failure_triggered":structural_failure_triggered,
		"structural_component_names":structural_component_names.duplicate(),"structural_component_damage_fractions":structural_component_damage_fractions.duplicate(),
		"mass_kg":mass,"dry_mass_kg":dry_mass_kg,"propellant_ratio":ratio,
		"center_of_mass_local_m":[center_of_mass_local.x,center_of_mass_local.y,center_of_mass_local.z],
		"propellant_center_of_mass_local_m":[propellant_center_of_mass_local.x,propellant_center_of_mass_local.y,propellant_center_of_mass_local.z],
		"inertia_kg_m2":[current_inertia_kg_m2.x,current_inertia_kg_m2.y,current_inertia_kg_m2.z],
		"thrust_to_weight":current_thrust_n / maxf(mass * float(atmosphere_settings.gravity_m_s2),0.001),
		"dynamic_pressure_kpa":dynamic_pressure_pa / 1000.0,"max_q_kpa":max_q_pa / 1000.0,
		"mach":mach_number,"target_error_m":target_error_m,"rcs_active":rcs_active,"rcs_demand":rcs_demand
	}
