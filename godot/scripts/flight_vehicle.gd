extends RigidBody3D
class_name FlightVehicle

const FlightModel = preload("res://scripts/flight_model.gd")
const VariantCatalog = preload("res://scripts/vehicle_variant_catalog.gd")
const SequenceCatalog = preload("res://scripts/flight_sequence_catalog.gd")
const EARTH_RADIUS_M := 6371000.0
const EARTH_CENTRE := Vector3(0.0,-6371000.0,0.0)
const EARTH_MU := 3.986004418e14

var config: Dictionary = {}
var selected_variant_id := "starship_v3_solo_bellyflop_test"
var variant_config: Dictionary = {}
var selected_flight_type := "STARSHIP_HOP"
var selected_autopilot_mode := "STARSHIP_FULL"
var active_stage_id := "primary"
var active_stage_order := 0
var pending_stage_resume_phase := ""
var generic_visual_root: Node3D
var starship_engine_running: Array[bool] = []
var starship_engine_is_vacuum: Array[bool] = []
var starship_engine_positions: Array[Vector3] = []
var starship_nozzle_nodes: Array[Node3D] = []
var starship_plume_nodes: Array[MeshInstance3D] = []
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
var current_thrust_n := 0.0
var dry_mass_kg := 120000.0
var propellant_remaining_kg := 450000.0
var initial_propellant_kg := 450000.0
var atmosphere_settings := {"sea_level_density_kg_m3":1.225,"sea_level_pressure_pa":101325.0,"scale_height_m":8500.0,"gravity_m_s2":9.81,"wind_speed_m_s":0.0,"wind_direction_degrees":0.0}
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
var flight_event_sequence := 0
var last_flight_event := ""
var last_flight_event_detail := ""
var active_flight_sequence_profile: Dictionary = {}
var active_flight_sequence_template: Dictionary = {}
var mission_elapsed_s := 0.0
var next_sequence_event_index := 0
var pending_stage_ignition_t_plus_s := -1.0
var pending_stage_transition: Dictionary = {}
var active_stage_mass_accounting := false
var active_stage_dry_mass_kg := 0.0
var active_stage_propellant_remaining_kg := 0.0
var active_stage_expected_residual_propellant_kg := -1.0
var capsule_separated := false
var capsule_return_active := false
var capsule_parachute_deployed := false
var capsule_landed := false
var saturn_guidance_mode := "PRELAUNCH"
var saturn_ullage_motors_active := false
var mach_1_reached := false
var max_q_reached := false
var active_stage_thrust_sea_level_n := 0.0
var active_stage_thrust_vacuum_n := 0.0
var active_stage_isp_sea_level_s := -1.0
var active_stage_isp_vacuum_s := -1.0
var touchdown_detected := false
var max_q_pa := 0.0
var mach_number := 0.0
var target_error_m := 0.0
var target_position := Vector3.ZERO
var launch_site_origin := Vector3.ZERO
var dynamic_pressure_pa := 0.0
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
var external_model_loaded := false
var external_raptor_loaded := false

func _ready() -> void:
	_load_configuration()
	selected_variant_id = str(get_meta("selected_variant_id", "starship_v3_solo_bellyflop_test"))
	if selected_variant_id != "starship_v3_solo_bellyflop_test":
		_apply_variant_configuration(selected_variant_id, false)
	dry_mass_kg = float(config.get("dry_mass_kg", 120000.0))
	initial_propellant_kg = float(config.get("propellant_mass_kg", 450000.0))
	propellant_remaining_kg = initial_propellant_kg
	mass = dry_mass_kg + propellant_remaining_kg
	linear_damp = 0.0
	angular_damp = 0.025
	gravity_scale = 1.0
	_build_textures()
	_build_vehicle_visuals()
	if selected_variant_id == "starship_v3_solo_bellyflop_test":
		starship_engine_running = engine_running.duplicate()
		starship_engine_is_vacuum = engine_is_vacuum.duplicate()
		starship_engine_positions = engine_positions.duplicate()
		starship_nozzle_nodes = nozzle_nodes.duplicate()
		starship_plume_nodes = plume_nodes.duplicate()
		_load_external_visual_asset()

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

func _build_textures() -> void:
	var hull_image := Image.create(256, 512, false, Image.FORMAT_RGBA8)
	for y in range(512):
		for x in range(256):
			var circumferential_weld := (y % 24 < 2) or (y % 24 > 21)
			var longitudinal_weld := (x % 64 < 1)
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
	# Source model bounds: ship group y=14.5..25.1 within a 25.1-unit full stack.
	# Scale that 10.6-unit ship envelope to 52.1 m and align skirt/nose to our physics origin.
	var model_scale := 52.1/(25.1-14.5)
	imported_stack.scale = Vector3.ONE*model_scale
	imported_stack.position.y = -22.5-14.5*model_scale
	_hide_external_subassembly(imported_stack)
	imported_stack.name = "LicensedStarshipV3Exterior"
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
	if selected_variant_id != "starship_v3_solo_bellyflop_test":
		_build_generic_vehicle_visuals()
		return
	body_visual_root = Node3D.new()
	body_visual_root.name = "ProceduralBodyFallback"
	var hull_material := StandardMaterial3D.new()
	hull_material.albedo_texture = _hull_texture
	hull_material.metallic = 0.58
	hull_material.roughness = 0.27
	hull_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR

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
	hull.material_override = hull_material
	body_visual_root.add_child(hull)

	var nose_profile: Array[Vector2] = [
		Vector2(4.5,15.9),Vector2(4.5,17.5),Vector2(4.35,18.5),Vector2(4.0,20.0),
		Vector2(3.55,21.0),Vector2(3.1,22.0),Vector2(2.7,23.0),
		Vector2(2.2,26.1),Vector2(1.2,28.0),Vector2(0.0,29.6)
	]
	var nose := MeshInstance3D.new()
	nose.mesh = _make_revolved_profile(nose_profile, 64)
	nose.material_override = hull_material
	body_visual_root.add_child(nose)

	# Fine circumferential ring joints, not oversized cartoon stripes.
	var seam_material := StandardMaterial3D.new()
	seam_material.albedo_color = Color(0.42, 0.45, 0.47)
	seam_material.metallic = 0.65
	seam_material.roughness = 0.42
	for y in [-20.7,-18.9,-17.1,-15.3,-13.5,-11.7,-9.9,-8.1,-6.3,-4.5,-2.7,-0.9,0.9,2.7,4.5,6.3,8.1,9.9,11.7,13.5,15.3]:
		var seam := MeshInstance3D.new()
		var seam_mesh := TorusMesh.new()
		seam_mesh.inner_radius = 4.475
		seam_mesh.outer_radius = 4.505
		seam_mesh.ring_segments = 64
		seam.mesh = seam_mesh
		seam.rotation.x = PI / 2.0
		seam.position.y = y
		seam.material_override = seam_material
		body_visual_root.add_child(seam)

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
		body_visual_root.add_child(pin_fairing)
		var pin_bar := MeshInstance3D.new()
		var pin_mesh := CylinderMesh.new()
		pin_mesh.top_radius = 0.075
		pin_mesh.bottom_radius = 0.075
		pin_mesh.height = 0.52
		pin_bar.mesh = pin_mesh
		pin_bar.rotation.z = PI/2.0
		pin_bar.position = Vector3(side*4.75,16.92,0.0)
		pin_bar.material_override = catch_pin_material
		body_visual_root.add_child(pin_bar)
		var pin_pad := MeshInstance3D.new()
		var pad_mesh := BoxMesh.new()
		pad_mesh.size = Vector3(0.26,0.10,0.34)
		pin_pad.mesh = pad_mesh
		pin_pad.position = Vector3(side*4.92,16.89,0.0)
		pin_pad.material_override = catch_pin_material
		body_visual_root.add_child(pin_pad)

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
	body_visual_root.add_child(nose_tiles)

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
		pivot.rotation.y = hinge_angle
		add_child(pivot)
		var flap := MeshInstance3D.new()
		var is_forward := str(definition.kind) == "FORWARD"
		var root_offsets: Array[float] = []
		if is_forward:
			for outline_point in definition.outline:
				root_offsets.append(_nose_radius_at_y(nose_profile,float(definition.y)+outline_point.x)-float(definition.radius))
		var windward_face_side := -1 if rad_to_deg(angle) < 180.0 else 1
		flap.mesh = _make_flap_mesh(definition.outline,0.18 if is_forward else 0.70,0.18 if is_forward else 0.35,root_offsets,windward_face_side,is_forward,aft_flap_material,hull_material,seam_material)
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


func _number_or(value: Variant, fallback: float) -> float:
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return float(value)
	return fallback


func _build_generic_vehicle_visuals() -> void:
	engine_running.clear()
	engine_is_vacuum.clear()
	engine_positions.clear()
	nozzle_nodes.clear()
	plume_nodes.clear()
	flap_pivots.clear()
	flap_base_angles.clear()
	rcs_plume_nodes.clear()
	var dimensions: Dictionary = variant_config.get("dimensions_m", {})
	var height := maxf(_number_or(dimensions.get("height", null), 30.0), 4.0)
	var diameter := maxf(_number_or(dimensions.get("diameter", null), 3.0), 0.8)
	var count := maxi(int(config.get("engines", {}).get("count", variant_config.get("primary_stage_engine_count", 1))), 1)
	var stages: Array = variant_config.get("stages", [])
	generic_visual_root = Node3D.new()
	generic_visual_root.name = "VariantVehicleVisual"
	add_child(generic_visual_root)
	var hull_material := StandardMaterial3D.new()
	hull_material.albedo_color = Color(0.70,0.73,0.76)
	hull_material.metallic = 0.42
	hull_material.roughness = 0.34
	var seam_material := StandardMaterial3D.new()
	seam_material.albedo_color = Color(0.22,0.25,0.28)
	seam_material.metallic = 0.65
	var stage_count := maxi(stages.size(), 1)
	for i in range(stage_count):
		var stage_height := height / float(stage_count)
		var stage_diameter := diameter * (1.0 - float(i) * 0.035)
		var body := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = stage_diameter * 0.5
		mesh.bottom_radius = stage_diameter * 0.5
		mesh.height = stage_height
		mesh.radial_segments = 32
		body.mesh = mesh
		body.position.y = stage_height * (float(i) + 0.5)
		body.material_override = hull_material
		generic_visual_root.add_child(body)
		var seam := MeshInstance3D.new()
		var seam_mesh := TorusMesh.new()
		seam_mesh.inner_radius = stage_diameter * 0.49
		seam_mesh.outer_radius = stage_diameter * 0.505
		seam.mesh = seam_mesh
		seam.rotation.x = PI * 0.5
		seam.position.y = stage_height * float(i + 1)
		seam.material_override = seam_material
		generic_visual_root.add_child(seam)
	var fairing := MeshInstance3D.new()
	var fairing_mesh := CylinderMesh.new()
	fairing_mesh.top_radius = 0.0
	fairing_mesh.bottom_radius = diameter * 0.5
	fairing_mesh.height = minf(height * 0.12, diameter * 1.8)
	fairing_mesh.radial_segments = 32
	fairing.mesh = fairing_mesh
	fairing.position.y = height - fairing_mesh.height * 0.5
	fairing.material_override = hull_material
	generic_visual_root.add_child(fairing)
	var plume_material := StandardMaterial3D.new()
	plume_material.albedo_color = Color(1.0,0.43,0.12,0.82)
	plume_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	plume_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plume_material.emission_enabled = true
	plume_material.emission = Color(1.0,0.28,0.06)
	for i in range(count):
		var angle := TAU * float(i) / float(count)
		var radius := diameter * (0.08 if count == 1 else 0.30)
		var p := Vector3(cos(angle) * radius, 0.4, sin(angle) * radius)
		engine_positions.append(p)
		engine_running.append(true)
		engine_is_vacuum.append(false)
		var nozzle := Node3D.new()
		nozzle.position = p
		nozzle.name = "VariantEngine_%02d" % i
		generic_visual_root.add_child(nozzle)
		var bell := MeshInstance3D.new()
		var bell_mesh := CylinderMesh.new()
		bell_mesh.top_radius = diameter * 0.045
		bell_mesh.bottom_radius = diameter * 0.075
		bell_mesh.height = diameter * 0.28
		bell.mesh = bell_mesh
		bell.position.y = -diameter * 0.12
		bell.material_override = seam_material
		nozzle.add_child(bell)
		var plume := MeshInstance3D.new()
		var plume_mesh := CylinderMesh.new()
		plume_mesh.top_radius = diameter * 0.045
		plume_mesh.bottom_radius = diameter * 0.22
		plume_mesh.height = diameter * 1.5
		plume.mesh = plume_mesh
		plume.position.y = -diameter * 0.95
		plume.material_override = plume_material
		plume.visible = false
		nozzle.add_child(plume)
		nozzle_nodes.append(nozzle)
		plume_nodes.append(plume)
	var collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision != null:
		var shape := CapsuleShape3D.new()
		shape.radius = diameter * 0.5
		shape.height = height
		collision.shape = shape
		collision.position.y = height * 0.5
	for pin_name in ["CatchPinCollisionLeft","CatchPinCollisionRight"]:
		var pin := get_node_or_null(pin_name) as CollisionShape3D
		if pin != null:
			pin.disabled = true


func _apply_variant_configuration(identifier: String, rebuild_visuals: bool = true) -> bool:
	if identifier == "starship_v3_solo_bellyflop_test":
		selected_variant_id = identifier
		active_stage_mass_accounting = false
		active_stage_dry_mass_kg = 0.0
		active_stage_propellant_remaining_kg = 0.0
		active_stage_thrust_sea_level_n = 0.0
		active_stage_thrust_vacuum_n = 0.0
		active_stage_isp_sea_level_s = -1.0
		active_stage_isp_vacuum_s = -1.0
		var file := FileAccess.open("res://config/prototype_ship.json", FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				config = parsed
		variant_config = {}
		selected_flight_type = "STARSHIP_HOP"
		selected_autopilot_mode = "STARSHIP_FULL"
		if rebuild_visuals and generic_visual_root != null:
			generic_visual_root.queue_free()
			generic_visual_root = null
			if body_visual_root != null: body_visual_root.visible = true
			for node in starship_nozzle_nodes: node.visible = true
			engine_running = starship_engine_running.duplicate()
			engine_is_vacuum = starship_engine_is_vacuum.duplicate()
			engine_positions = starship_engine_positions.duplicate()
			nozzle_nodes = starship_nozzle_nodes.duplicate()
			plume_nodes = starship_plume_nodes.duplicate()
			var collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
			if collision != null:
				var shape := CapsuleShape3D.new()
				shape.radius = 4.5
				shape.height = 52.1
				collision.shape = shape
				collision.position.y = 3.55
			for pin_name in ["CatchPinCollisionLeft","CatchPinCollisionRight"]:
				var pin := get_node_or_null(pin_name) as CollisionShape3D
				if pin != null: pin.disabled = false
		return true
	var next_config := VariantCatalog.load_variant(identifier)
	if next_config.is_empty():
		push_warning("Unknown vehicle variant: " + identifier)
		return false
	var was_starship := selected_variant_id == "starship_v3_solo_bellyflop_test"
	selected_variant_id = identifier
	active_stage_mass_accounting = false
	active_stage_dry_mass_kg = 0.0
	active_stage_propellant_remaining_kg = 0.0
	active_stage_thrust_sea_level_n = 0.0
	active_stage_thrust_vacuum_n = 0.0
	active_stage_isp_sea_level_s = -1.0
	active_stage_isp_vacuum_s = -1.0
	variant_config = next_config
	var supported_flights: Array = next_config.get("flight_types", [])
	var supported_modes: Array = next_config.get("autopilot_modes", [])
	selected_flight_type = str(supported_flights[0]) if not supported_flights.is_empty() else "ORBITAL_INSERTION"
	selected_autopilot_mode = str(supported_modes[0]) if not supported_modes.is_empty() else "ASCENT_AND_STAGING"
	var tuning: Dictionary = next_config.get("simulation_tuning", {})
	var published_mass := _number_or(next_config.get("published_launch_mass_kg", null), 0.0)
	var dry := _number_or(tuning.get("dry_mass_kg", null), 0.0)
	var propellant := _number_or(tuning.get("propellant_mass_kg", null), 0.0)
	if dry <= 0.0 or propellant <= 0.0:
		var fallback_mass := published_mass if published_mass > 0.0 else 100000.0
		dry = fallback_mass * 0.18
		propellant = fallback_mass * 0.82
	var stages: Array = next_config.get("stages", [])
	var first_stage: Dictionary = stages[0] if not stages.is_empty() else {}
	var engine_count := maxi(int(next_config.get("primary_stage_engine_count", first_stage.get("engine_count", 1))), 1)
	var total_thrust := _number_or(next_config.get("primary_stage_total_thrust_n", null), 0.0)
	var thrust_each := total_thrust / float(engine_count) if total_thrust > 0.0 else _number_or(tuning.get("thrust_per_engine_n", first_stage.get("thrust_each_n", null)), 0.0)
	var dimensions: Dictionary = next_config.get("dimensions_m", {})
	var diameter := maxf(_number_or(dimensions.get("diameter", null), 3.0), 0.8)
	var height := maxf(_number_or(dimensions.get("height", null), 30.0), 4.0)
	config = {
		"config_id": identifier,
		"display_name": str(next_config.get("name", identifier)),
		"dry_mass_kg": dry,
		"propellant_mass_kg": propellant,
		"specific_impulse_s": _number_or(tuning.get("specific_impulse_s", null), 300.0),
		"engines": {"count":engine_count,"thrust_per_engine_n":thrust_each,"gimbal_limit_degrees":6.0,"positions_m":[]},
		"aerodynamics": {"drag_coefficient":0.42,"reference_area_m2":PI*diameter*diameter*0.25,"broadside_drag_coefficient":1.05,"broadside_area_m2":height*diameter,"flap_area_m2":0.0},
		"attitude_control": {"maximum_torque_nm":maxf(dry*diameter*120.0,100000.0),"manual_rate_damping":maxf(dry*diameter*20.0,10000.0)}
	}
	for i in range(engine_count):
		var angle := TAU * float(i) / float(engine_count)
		config.engines.positions_m.append({"x":cos(angle)*diameter*0.30,"z":sin(angle)*diameter*0.30,"type":"SEA_LEVEL"})
	dry_mass_kg = dry
	initial_propellant_kg = propellant
	propellant_remaining_kg = propellant
	mass = dry + propellant
	rcs_available = false
	_configure_variant_stage(0,false)
	if rebuild_visuals:
		if was_starship:
			if body_visual_root != null: body_visual_root.visible = false
			for node in starship_nozzle_nodes:
				node.visible = false
		if generic_visual_root != null:
			generic_visual_root.queue_free()
			generic_visual_root = null
		_build_generic_vehicle_visuals()
	return true


func _has_stage_landing_guidance(stage_id: String = "") -> bool:
	for stage in variant_config.get("stages", []):
		if (stage_id.is_empty() or str(stage.get("id", "")) == stage_id) and bool(stage.get("landing_guidance", false)):
			return true
	return false


func _variant_landing_allowed() -> bool:
	if selected_autopilot_mode not in ["BOOSTER_RECOVERY","MULTI_CORE_RECOVERY","EXPERIMENTAL_BOOSTER_RECOVERY"]:
		return false
	for stage in variant_config.get("stages", []):
		if int(stage.get("stage_order", 0)) != active_stage_order or not bool(stage.get("landing_guidance", false)):
			continue
		if str(variant_config.get("family", "")) == "falcon-heavy":
			if selected_flight_type == "SIDE_BOOSTER_RECOVERY" and str(stage.get("role", "")) != "side_booster": continue
			if selected_flight_type == "CENTRE_CORE_RECOVERY" and str(stage.get("role", "")) != "centre_core": continue
			if selected_flight_type not in ["SIDE_BOOSTER_RECOVERY","CENTRE_CORE_RECOVERY"]: continue
		return true
	return false



func _profile_stage_transition(next_order: int) -> Dictionary:
	for transition in active_flight_sequence_template.get("stage_transitions", []):
		if int(transition.get("from_stage_order", -1)) == active_stage_order and int(transition.get("to_stage_order", -1)) == next_order:
			return transition
	return {}


func _profile_stage_transition_due(next_order: int, fallback_altitude_m: float) -> bool:
	var transition := _profile_stage_transition(next_order)
	if not transition.is_empty():
		if transition.get("t_plus_s", null) != null:
			return mission_elapsed_s >= float(transition.get("t_plus_s", 0.0))
		if transition.get("altitude_m", null) != null:
			return get_altitude_m() >= float(transition.get("altitude_m", fallback_altitude_m))
	return get_altitude_m() >= fallback_altitude_m


func _advance_profile_events() -> void:
	var events: Array = active_flight_sequence_template.get("events", [])
	while next_sequence_event_index < events.size():
		var event: Dictionary = events[next_sequence_event_index]
		if not event.has("t_plus_s") or event.get("t_plus_s", null) == null:
			next_sequence_event_index += 1
			continue
		if mission_elapsed_s < float(event.get("t_plus_s", 0.0)):
			break
		_execute_profile_event(event)
		next_sequence_event_index += 1


func _execute_profile_event(event: Dictionary) -> void:
	var action := str(event.get("action", ""))
	var event_name := str(event.get("event", "FLIGHT_EVENT"))
	last_flight_event = event_name
	last_flight_event_detail = "profile=%s;T_plus_s=%.2f;action=%s;altitude_m=%.1f" % [str(active_flight_sequence_profile.get("sequence_template_id", "")), float(event.get("t_plus_s", mission_elapsed_s)), action, get_altitude_m()]
	flight_event_sequence += 1
	match action:
		"CENTER_ENGINE_CUTOFF":
			if int(event.get("stage_order", active_stage_order)) == active_stage_order and not engine_running.is_empty():
				engine_running[0] = false
		"OUTBOARD_ENGINE_CUTOFF", "ENGINE_CUTOFF", "BOOSTER_CUTOFF":
			if int(event.get("stage_order", active_stage_order)) == active_stage_order:
				shutdown_all_engines()
				if selected_autopilot_mode in ["BOOSTER_RECOVERY","MULTI_CORE_RECOVERY","EXPERIMENTAL_BOOSTER_RECOVERY"]:
					autopilot_phase = "RECOVERY_COAST" if str(variant_config.get("family","")) == "electron" else "BOOSTER_COAST"
		"STAGE_COMPONENT_JETTISON":
			if int(event.get("stage_order",active_stage_order)) == active_stage_order:
				var component_dry := _number_or(event.get("dry_mass_kg",null),0.0)
				var component_propellant := _number_or(event.get("propellant_kg",null),0.0)
				dry_mass_kg = maxf(dry_mass_kg-component_dry,1.0)
				propellant_remaining_kg = maxf(propellant_remaining_kg-component_propellant,0.0)
				mass = dry_mass_kg + propellant_remaining_kg
				last_flight_event_detail += ";component_dry_jettison_kg=%.2f;component_propellant_jettison_kg=%.2f" % [component_dry,component_propellant]
		"SATURN_GUIDANCE_PHASE":
			if selected_variant_id == "saturn_v_apollo":
				saturn_guidance_mode = str(event.get("guidance_phase","SATURN_GUIDANCE"))
		"STAGE_START_COMMAND":
			if selected_variant_id == "saturn_v_apollo":
				saturn_guidance_mode = "STAGE_START_COMMAND"
		"STAGE_IGNITION_SEQUENCE":
			if selected_variant_id == "saturn_v_apollo":
				saturn_guidance_mode = "STAGE_IGNITION_SEQUENCE"
		"SIC_ENGINE_CANT":
			if selected_variant_id == "saturn_v_apollo":
				saturn_guidance_mode = "S_IC_OUTBOARD_ENGINE_CANT"
		"ULLAGE_MOTOR_IGNITION":
			saturn_ullage_motors_active = true
		"MACH_MARKER":
			mach_1_reached = true
		"MARK_MAX_Q":
			max_q_reached = true
		"ORBIT_INSERTION":
			if selected_variant_id == "saturn_v_apollo":
				saturn_guidance_mode = "PARKING_ORBIT_INSERTION"
		"LUNAR_INJECTION":
			if selected_variant_id == "saturn_v_apollo":
				saturn_guidance_mode = "TRANSLUNAR_INJECTION"
		"STAGE_SEPARATION":
			if selected_autopilot_mode in ["BOOSTER_RECOVERY","MULTI_CORE_RECOVERY","EXPERIMENTAL_BOOSTER_RECOVERY"] and not _profile_has_timed_event("BOOSTER_FLIP"):
				autopilot_phase = "FLIP"
		"STAGE_IGNITION":
			if int(event.get("stage_order", active_stage_order)) == active_stage_order:
				for i in range(engine_running.size()): engine_running[i] = true
		"UPPER_STAGE_RESTART":
			if int(event.get("stage_order", active_stage_order)) == active_stage_order:
				for i in range(engine_running.size()): engine_running[i] = true
				if selected_flight_type == "LUNAR_INJECTION":
					autopilot_phase = "LUNAR_INJECTION"
					throttle_command = 1.0
		"BOOSTER_FLIP":
			shutdown_all_engines()
			autopilot_phase = "FLIP"
		"BOOSTBACK_BURN":
			autopilot_phase = "BOOSTBACK"
			autopilot_hold_timer_s = 0.0
			for i in range(engine_running.size()): engine_running[i] = true
		"BOOSTER_COAST", "RECOVERY_COAST", "GRID_FIN_GUIDANCE":
			shutdown_all_engines()
			if selected_autopilot_mode in ["BOOSTER_RECOVERY", "MULTI_CORE_RECOVERY", "EXPERIMENTAL_BOOSTER_RECOVERY"]:
				autopilot_phase = "ENTRY"
		"ENTRY_BURN":
			for i in range(engine_running.size()): engine_running[i] = true
			autopilot_phase = "ENTRY_BURN"
			autopilot_hold_timer_s = 0.0
		"LANDING_BURN", "BOOSTER_LANDING_BURN":
			for i in range(engine_running.size()): engine_running[i] = true
			autopilot_phase = "LANDING"
		"CAPSULE_LANDED":
			if selected_variant_id.begins_with("new_shepard_"):
				capsule_landed = true
				capsule_return_active = false
			else:
				shutdown_all_engines()
				autopilot_phase = "LANDED"
				touchdown_detected = true
		"BOOSTER_CAPTURE", "SHIP_CAPTURE", "HELICOPTER_CAPTURE":
			pass
		"BOOSTBACK_CUTOFF":
			shutdown_all_engines()
			autopilot_phase = "ENTRY"
		"DROGUE_DEPLOY", "MAIN_PARACHUTE":
			shutdown_all_engines()
			autopilot_phase = "PARACHUTE_DESCENT"
			linear_damp = 0.45
		"CAPSULE_SEPARATION":
			if selected_variant_id.begins_with("new_shepard_"):
				shutdown_all_engines()
				capsule_separated = true
				capsule_return_active = true
				if selected_flight_type in ["CREWED_SUBORBITAL","PAYLOAD_SUBORBITAL"]:
					autopilot_phase = "BOOSTER_COAST"
		"CAPSULE_DESCENT":
			if selected_variant_id.begins_with("new_shepard_"):
				capsule_return_active = true
			else:
				shutdown_all_engines()
				autopilot_phase = "PARACHUTE_DESCENT"
		"CAPSULE_PARACHUTE":
			if selected_variant_id.begins_with("new_shepard_"):
				capsule_parachute_deployed = true
			else:
				shutdown_all_engines()
				autopilot_phase = "PARACHUTE_DESCENT"

		"ORBIT_INSERTION":
			orbital_insertion_complete = true
		"LUNAR_INJECTION":
			shutdown_all_engines()
			autopilot_phase = "LUNAR_TRANSFER"


func _variant_stage_orders() -> Array[int]:
	var orders: Array[int] = []
	for stage in variant_config.get("stages", []):
		if bool(stage.get("optional", false)) and not selected_flight_type.contains("FREGAT") and not selected_flight_type.contains("KICK_STAGE") and not selected_flight_type.contains("MULTI_PLANE"):
			continue
		if bool(stage.get("separate_body", false)):
			continue
		var order := int(stage.get("stage_order", 0))
		if not orders.has(order): orders.append(order)
	orders.sort()
	return orders


func _configure_variant_stage(order: int, rebuild_visuals: bool = true) -> void:
	var modules: Array = []
	for stage in variant_config.get("stages", []):
		if int(stage.get("stage_order", 0)) == order and not bool(stage.get("separate_body", false)):
			if bool(stage.get("optional", false)) and not selected_flight_type.contains("FREGAT") and not selected_flight_type.contains("KICK_STAGE") and not selected_flight_type.contains("MULTI_PLANE"):
				continue
			if str(variant_config.get("family", "")) == "falcon-heavy" and order == 0:
				if selected_flight_type == "SIDE_BOOSTER_RECOVERY" and str(stage.get("role", "")) != "side_booster": continue
				if selected_flight_type == "CENTRE_CORE_RECOVERY" and str(stage.get("role", "")) != "centre_core": continue
			modules.append(stage)
	var count := 0
	var thrust_total := 0.0
	var thrust_sl_total := 0.0
	var thrust_vac_total := 0.0
	var isp_sl_weighted := 0.0
	var isp_vac_weighted := 0.0
	var isp_sl_weight := 0.0
	var isp_vac_weight := 0.0
	var stage_dry_total := 0.0
	var stage_propellant_total := 0.0
	var expected_residual_total := 0.0
	var has_expected_residual := true
	var all_stage_mass_data := not modules.is_empty()
	var names: Array[String] = []
	for stage in modules:
		var engine_count := int(stage.get("engine_count", 0))
		count += engine_count
		var base_thrust := _number_or(stage.get("thrust_each_n", null), 0.0)
		thrust_total += base_thrust * engine_count
		thrust_sl_total += _number_or(stage.get("thrust_sea_level_n", null),base_thrust) * engine_count
		thrust_vac_total += _number_or(stage.get("thrust_vacuum_n", null),base_thrust) * engine_count
		var isp_sl := _number_or(stage.get("specific_impulse_sea_level_s",null),_number_or(stage.get("specific_impulse_s",null),-1.0))
		var isp_vac := _number_or(stage.get("specific_impulse_vacuum_s",null),_number_or(stage.get("specific_impulse_s",null),-1.0))
		if isp_sl > 0.0:
			isp_sl_weighted += isp_sl * engine_count
			isp_sl_weight += engine_count
		if isp_vac > 0.0:
			isp_vac_weighted += isp_vac * engine_count
			isp_vac_weight += engine_count
		if stage.get("dry_mass_kg",null) == null or stage.get("usable_propellant_kg",null) == null:
			all_stage_mass_data = false
		else:
			stage_dry_total += _number_or(stage.get("jettison_dry_mass_kg",stage.get("dry_mass_kg",null)),0.0)
			stage_propellant_total += _number_or(stage.get("usable_propellant_kg",null),0.0)
			if stage.get("expected_residual_propellant_kg",null) == null:
				has_expected_residual = false
			else:
				expected_residual_total += _number_or(stage.get("expected_residual_propellant_kg",null),0.0)
		names.append(str(stage.get("id", "stage")))
	if count <= 0: return
	active_stage_mass_accounting = all_stage_mass_data and stage_dry_total > 0.0 and stage_propellant_total > 0.0
	active_stage_dry_mass_kg = stage_dry_total if active_stage_mass_accounting else 0.0
	active_stage_propellant_remaining_kg = stage_propellant_total if active_stage_mass_accounting else 0.0
	active_stage_expected_residual_propellant_kg = expected_residual_total if active_stage_mass_accounting and has_expected_residual else -1.0
	active_stage_thrust_sea_level_n = thrust_sl_total / float(count) if thrust_sl_total > 0.0 else 0.0
	active_stage_thrust_vacuum_n = thrust_vac_total / float(count) if thrust_vac_total > 0.0 else 0.0
	active_stage_isp_sea_level_s = isp_sl_weighted / isp_sl_weight if isp_sl_weight > 0.0 else -1.0
	active_stage_isp_vacuum_s = isp_vac_weighted / isp_vac_weight if isp_vac_weight > 0.0 else -1.0
	active_stage_order = order
	active_stage_id = "+".join(names)
	config.engines.count = count
	config.engines.thrust_per_engine_n = thrust_total / float(count) if thrust_total > 0.0 else 0.0
	if active_stage_isp_vacuum_s > 0.0: config["specific_impulse_s"] = active_stage_isp_vacuum_s
	engine_running.clear()
	engine_is_vacuum.clear()
	engine_positions.clear()
	var center_engine_layout := names.has("S-IC") or names.has("S-II")
	for i in range(count):
		engine_running.append(false)
		engine_is_vacuum.append(false)
		if center_engine_layout and i == 0:
			engine_positions.append(Vector3.ZERO)
		else:
			var slot := i - 1 if center_engine_layout else i
			var slot_count := count - 1 if center_engine_layout else count
			var angle := TAU * float(slot) / float(maxi(slot_count,1))
			engine_positions.append(Vector3(cos(angle)*_number_or(variant_config.dimensions_m.get("diameter", null),3.0)*0.3,0.0,sin(angle)*_number_or(variant_config.dimensions_m.get("diameter", null),3.0)*0.3))
	if rebuild_visuals and generic_visual_root != null:
		generic_visual_root.queue_free()
		generic_visual_root = null
		_build_generic_vehicle_visuals()



func _current_thrust_per_engine_n(altitude_m: float) -> float:
	if active_stage_thrust_vacuum_n <= 0.0:
		return float(config.get("engines",{}).get("thrust_per_engine_n",0.0))
	if active_stage_thrust_sea_level_n <= 0.0:
		return active_stage_thrust_vacuum_n
	var sea_level_pressure := float(atmosphere_settings.get("sea_level_pressure_pa",101325.0))
	var ambient_pressure := FlightModel.atmospheric_pressure(altitude_m,sea_level_pressure,float(atmosphere_settings.get("scale_height_m",8500.0)))
	var pressure_fraction := clampf(ambient_pressure/maxf(sea_level_pressure,1.0),0.0,1.0)
	return lerpf(active_stage_thrust_vacuum_n,active_stage_thrust_sea_level_n,pressure_fraction)

func _current_specific_impulse_s(altitude_m: float) -> float:
	if active_stage_isp_vacuum_s <= 0.0 and active_stage_isp_sea_level_s <= 0.0:
		return float(config.get("specific_impulse_s",350.0))
	if active_stage_isp_sea_level_s <= 0.0:
		return active_stage_isp_vacuum_s
	if active_stage_isp_vacuum_s <= 0.0:
		return active_stage_isp_sea_level_s
	var ambient_pressure := FlightModel.atmospheric_pressure(altitude_m,float(atmosphere_settings.get("sea_level_pressure_pa",101325.0)),float(atmosphere_settings.get("scale_height_m",8500.0)))
	var pressure_fraction := clampf(ambient_pressure/float(atmosphere_settings.get("sea_level_pressure_pa",101325.0)),0.0,1.0)
	return lerpf(active_stage_isp_vacuum_s,active_stage_isp_sea_level_s,pressure_fraction)


func _jettison_active_variant_stage_mass() -> void:
	if not active_stage_mass_accounting: return
	var jettison_dry := active_stage_dry_mass_kg
	var jettison_propellant := active_stage_propellant_remaining_kg
	dry_mass_kg = maxf(dry_mass_kg-jettison_dry,1.0)
	propellant_remaining_kg = maxf(propellant_remaining_kg-jettison_propellant,0.0)
	mass = dry_mass_kg+propellant_remaining_kg
	last_flight_event_detail += ";jettison_dry_kg=%.2f;jettison_residual_propellant_kg=%.2f;expected_residual_propellant_kg=%.2f" % [jettison_dry,jettison_propellant,active_stage_expected_residual_propellant_kg]
	active_stage_mass_accounting = false
	active_stage_dry_mass_kg = 0.0
	active_stage_propellant_remaining_kg = 0.0
	active_stage_expected_residual_propellant_kg = -1.0


func _next_variant_stage_order() -> int:
	for order in _variant_stage_orders():
		if order > active_stage_order: return order
	return -1


func _begin_variant_stage_separation(next_order: int, resume_phase: String) -> void:
	pending_stage_resume_phase = resume_phase
	pending_stage_transition = _profile_stage_transition(next_order)
	pending_stage_ignition_t_plus_s = _number_or(pending_stage_transition.get("ignition_t_plus_s",null),-1.0)
	if pending_stage_ignition_t_plus_s < 0.0 and pending_stage_transition.has("ignition_delay_s"):
		pending_stage_ignition_t_plus_s = mission_elapsed_s + _number_or(pending_stage_transition.get("ignition_delay_s",null),1.0)
	autopilot_phase = "STAGE_SEPARATION"
	autopilot_hold_timer_s = 0.0
	last_flight_event = "STAGE_SEPARATION"
	last_flight_event_detail = "from_order=%d;to_order=%d;stage=%s" % [active_stage_order,next_order,active_stage_id]
	_jettison_active_variant_stage_mass()
	flight_event_sequence += 1
	# Dry-mass jettison is withheld until this variant has a sourced stage dry mass.


func _update_variant_flight(delta: float, gravity: float, thrust_per_engine: float) -> void:
	if autopilot_phase == "LUNAR_INJECTION":
		throttle_command = 1.0
		return
	if autopilot_phase == "LUNAR_TRANSFER":
		throttle_command = 0.0
		return
	if selected_variant_id.begins_with("new_shepard_") and ((selected_flight_type == "BOOSTER_RECOVERY" and selected_autopilot_mode == "BOOSTER_RECOVERY") or (selected_flight_type in ["CREWED_SUBORBITAL","PAYLOAD_SUBORBITAL"] and capsule_separated)):
		_update_new_shepard_booster_recovery(delta,gravity,thrust_per_engine)
		return
	if str(variant_config.get("family","")) == "electron" and selected_flight_type == "EXPERIMENTAL_BOOSTER_RECOVERY" and selected_autopilot_mode == "EXPERIMENTAL_BOOSTER_RECOVERY":
		_update_electron_recovery(delta,gravity)
		return
	if autopilot_phase == "STAGE_SEPARATION":
		throttle_command = 0.0
		autopilot_hold_timer_s += delta
		var ignition_ready := pending_stage_ignition_t_plus_s < 0.0 or mission_elapsed_s >= pending_stage_ignition_t_plus_s
		if autopilot_hold_timer_s >= 1.0 and ignition_ready:
			var next_order := _next_variant_stage_order()
			if next_order >= 0:
				_configure_variant_stage(next_order)
				for i in range(engine_running.size()): engine_running[i] = true
			autopilot_phase = pending_stage_resume_phase if not pending_stage_resume_phase.is_empty() else "ASCENT"
			pending_stage_resume_phase = ""
			pending_stage_ignition_t_plus_s = -1.0
			pending_stage_transition = {}
		return
	if selected_autopilot_mode == "CAPSULE_ABORT" and autopilot_phase != "PARACHUTE_DESCENT":
		shutdown_all_engines()
		autopilot_phase = "CAPSULE_ABORT"
		linear_damp = 0.05
		if autopilot_hold_timer_s < 1.5:
			apply_central_force(Vector3.UP * mass * (gravity + 28.0))
			autopilot_hold_timer_s += delta
		else:
			autopilot_phase = "PARACHUTE_DESCENT"
			linear_velocity.y = maxf(linear_velocity.y, -8.0)
			autopilot_hold_timer_s = 0.0
		return
	if selected_autopilot_mode == "CAPSULE_PARACHUTE" or autopilot_phase == "PARACHUTE_DESCENT":
		shutdown_all_engines()
		autopilot_phase = "PARACHUTE_DESCENT"
		linear_damp = 0.45
		var target_descent := -6.0
		var correction := clampf((target_descent-linear_velocity.y)*0.8,-gravity,gravity*1.5)
		apply_central_force(Vector3.UP * mass * correction)
		if get_altitude_m() <= 1.0 and absf(linear_velocity.y) <= 2.0:
			autopilot_phase = "LANDED"
			touchdown_detected = true
		return
	if selected_autopilot_mode in ["BOOSTER_RECOVERY","MULTI_CORE_RECOVERY","EXPERIMENTAL_BOOSTER_RECOVERY"] and _variant_landing_allowed():
		match autopilot_phase:
			"ASCENT":
				var target_speed := minf(sqrt(2.0*gravity*maxf(autopilot_target_altitude_m-get_altitude_m(),0.0)),65.0)
				throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,clampf((target_speed-linear_velocity.y)*0.25,-0.5,1.5),float(get_running_engine_count())*thrust_per_engine)
				if get_altitude_m() >= autopilot_target_altitude_m:
					shutdown_all_engines()
					autopilot_phase = ("BOOSTER_COAST" if _profile_has_timed_event("BOOSTER_FLIP") else ("FLIP" if _profile_has_action("BOOSTER_FLIP") else "BOOSTBACK"))
			"BOOSTER_COAST":
				throttle_command = 0.0
			"FLIP":
				throttle_command = 0.0
				if global_basis.y.angle_to(Vector3.DOWN) <= deg_to_rad(4.0):
					autopilot_phase = "BOOSTBACK"
			"BOOSTBACK":
				for i in range(engine_running.size()): engine_running[i] = true
				autopilot_hold_timer_s += delta
				throttle_command = 0.42
				var horizontal_error := Vector3(target_position.x-global_position.x,0.0,target_position.z-global_position.z)
				apply_central_force(horizontal_error.normalized() * mass * minf(horizontal_error.length()*0.02,2.0) if horizontal_error.length() > 1.0 else Vector3.ZERO)
				var boostback_cutoff := _profile_event_time("BOOSTBACK_CUTOFF")
				if (boostback_cutoff >= 0.0 and mission_elapsed_s >= boostback_cutoff) or (boostback_cutoff < 0.0 and autopilot_hold_timer_s >= 2.5):
					shutdown_all_engines()
					autopilot_phase = "ENTRY"
					autopilot_hold_timer_s = 0.0
			"ENTRY_BURN":
				for i in range(engine_running.size()): engine_running[i] = true
				autopilot_hold_timer_s += delta
				throttle_command = 0.72
				if autopilot_hold_timer_s >= 11.0:
					shutdown_all_engines()
					autopilot_phase = "ENTRY"
					autopilot_hold_timer_s = 0.0
			"ENTRY":
				throttle_command = 0.0
				if get_altitude_m() <= 2500.0:
					autopilot_phase = "LANDING"
					for i in range(engine_running.size()): engine_running[i] = true
			"LANDING":
				var target_v := FlightModel.landing_descent_speed(get_altitude_m(),5.0,0.8,70.0)
				var accel := clampf((target_v-linear_velocity.y)*0.8,-2.0,7.0)
				throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count())*thrust_per_engine)
			"LANDED":
				throttle_command = 0.0
			_:
				throttle_command = 0.0
		return
	if flight_plan_type == "ORBITAL":
		var next_order := _next_variant_stage_order()
		var orders := _variant_stage_orders()
		if next_order >= 0:
			var threshold := 5000.0 if active_stage_order == 0 else autopilot_target_altitude_m * (float(active_stage_order + 1) / float(maxi(orders.size(),2)))
			if _profile_stage_transition_due(next_order,threshold):
				_begin_variant_stage_separation(next_order, "ASCENT" if get_altitude_m() < 5000.0 else "ORBITAL_TURN")
				return
		_update_orbital_flight(delta,gravity,thrust_per_engine)
		return
	match autopilot_phase:
		"ASCENT":
			var next_order := _next_variant_stage_order()
			var orders := _variant_stage_orders()
			var stage_threshold := autopilot_target_altitude_m * (float(active_stage_order + 1) / float(maxi(orders.size(),1)))
			if next_order >= 0 and _profile_stage_transition_due(next_order,stage_threshold):
				_begin_variant_stage_separation(next_order, "ASCENT")
				return
			var remaining := maxf(autopilot_target_altitude_m-get_altitude_m(),0.0)
			var target_speed := minf(sqrt(2.0*gravity*remaining),80.0)
			var accel := clampf((target_speed-linear_velocity.y)*0.22,-0.4,1.8)
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count())*thrust_per_engine)
			if get_altitude_m() >= autopilot_target_altitude_m or propellant_remaining_kg <= initial_propellant_kg*0.05:
				shutdown_all_engines()
				autopilot_phase = "MECO"
				autopilot_hold_timer_s = 0.0
		"MECO":
			throttle_command = 0.0
			autopilot_hold_timer_s += delta
			if autopilot_hold_timer_s >= 2.0:
				autopilot_phase = "COAST_COMPLETE"
		"COAST_COMPLETE","LANDED":
			throttle_command = 0.0
		_:
			throttle_command = 0.0




func _apply_kord_engine_monitoring() -> void:
	if active_stage_order != 0 or engine_running.size() < 30 or autopilot_phase != "ASCENT": return
	for i in range(15):
		var opposite := i + 15
		if engine_running[i] != engine_running[opposite]:
			engine_running[i] = false
			engine_running[opposite] = false
			last_flight_event = "KORD_PAIRED_ENGINE_SHUTDOWN"
			last_flight_event_detail = "failed_pair=%d_%d;T_plus_s=%.2f" % [i+1,opposite+1,mission_elapsed_s]
			flight_event_sequence += 1



func _profile_has_action(action_name: String) -> bool:
	for event in active_flight_sequence_template.get("events",[]):
		if str(event.get("action","")) == action_name or str(event.get("event","")) == action_name:
			return true
	return false


func _profile_has_timed_event(event_name: String) -> bool:
	for event in active_flight_sequence_template.get("events",[]):
		if str(event.get("event","")) == event_name and event.get("t_plus_s",null) != null:
			return true
	return false


func _profile_event_time(event_name: String) -> float:
	for event in active_flight_sequence_template.get("events",[]):
		if str(event.get("event","")) == event_name and event.get("t_plus_s",null) != null:
			return float(event.get("t_plus_s",0.0))
	return -1.0


func _update_new_shepard_booster_recovery(delta: float, gravity: float, thrust_per_engine: float) -> void:
	match autopilot_phase:
		"ASCENT":
			var remaining := maxf(autopilot_target_altitude_m-get_altitude_m(),0.0)
			var target_speed := minf(sqrt(2.0*gravity*remaining),75.0)
			var accel := clampf((target_speed-linear_velocity.y)*0.25,-0.4,1.5)
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count())*thrust_per_engine)
			if get_altitude_m() >= autopilot_target_altitude_m:
				shutdown_all_engines()
				autopilot_phase = "BOOSTER_COAST"
		"BOOSTER_COAST":
			throttle_command = 0.0
			if linear_velocity.y <= 0.0:
				autopilot_phase = "FLIP"
		"FLIP":
			throttle_command = 0.0
			if global_basis.y.angle_to(Vector3.UP) <= deg_to_rad(4.0):
				for i in range(engine_running.size()): engine_running[i] = true
				autopilot_phase = "LANDING"
		"LANDING":
			var target_v := FlightModel.landing_descent_speed(get_altitude_m(),5.0,0.8,70.0)
			var accel := clampf((target_v-linear_velocity.y)*0.8,-2.0,7.0)
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count())*thrust_per_engine)
			if get_altitude_m() <= 1.0 and absf(linear_velocity.y) <= 1.5:
				shutdown_all_engines()
				autopilot_phase = "LANDED"
				touchdown_detected = true
		"LANDED":
			throttle_command = 0.0
		_:
			throttle_command = 0.0



func _update_electron_recovery(delta: float, gravity: float) -> void:
	if autopilot_phase == "ASCENT":
		var remaining := maxf(autopilot_target_altitude_m-get_altitude_m(),0.0)
		var target_speed := minf(sqrt(2.0*gravity*remaining),75.0)
		var accel := clampf((target_speed-linear_velocity.y)*0.25,-0.4,1.5)
		throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count())*float(config.engines.thrust_per_engine_n))
	elif autopilot_phase == "RECOVERY_COAST":
		throttle_command = 0.0
	elif autopilot_phase == "PARACHUTE_DESCENT":
		shutdown_all_engines()
		linear_damp = 0.45
		var target_descent := -8.0
		var correction := clampf((target_descent-linear_velocity.y)*0.8,-gravity,gravity*1.5)
		apply_central_force(Vector3.UP*mass*correction)
		if get_altitude_m() <= 1.0 and absf(linear_velocity.y) <= 2.0:
			autopilot_phase = "LANDED"
			touchdown_detected = true
	else:
		throttle_command = 0.0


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
	var density := FlightModel.air_density(altitude,float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m))
	var thrust_per_engine := _current_thrust_per_engine_n(altitude)
	dynamic_pressure_pa = 0.5 * density * air_speed * air_speed
	max_q_pa = maxf(max_q_pa,dynamic_pressure_pa)
	var local_temperature := maxf(216.65,288.15 - 0.0065 * minf(altitude,11000.0))
	var speed_of_sound := sqrt(1.4 * 287.05 * local_temperature)
	mach_number = air_speed / maxf(speed_of_sound,1.0)

	if control_mode == "AUTOPILOT" and autopilot_phase not in ["IDLE","LANDED","CAUGHT","GUIDANCE_UNAVAILABLE"]:
		mission_elapsed_s += delta
		if selected_variant_id != "starship_v3_solo_bellyflop_test":
			_advance_profile_events()
			if selected_autopilot_mode == "KORD_ENGINE_MONITORING":
				_apply_kord_engine_monitoring()

	# Guidance runs before aerodynamics so flap and thrust-vector commands affect this physics step.
	if control_mode == "AUTOPILOT":
		if selected_variant_id == "starship_v3_solo_bellyflop_test":
			_update_automated_flight(delta,gravity,float(engines.get("thrust_per_engine_n",0.0)))
		else:
			_update_variant_flight(delta,gravity,thrust_per_engine)

	aerodynamic_drag_n = 0.0
	if air_speed > 0.05:
		var air_direction := air_velocity / air_speed
		var longitudinal_axis := global_basis.y.normalized()
		var axis_alignment := absf(longitudinal_axis.dot(air_direction))
		var broadside_area := float(aero.get("broadside_area_m2",420.0))
		var reference_area := float(aero.get("reference_area_m2",63.6))
		var effective_area := lerpf(broadside_area,reference_area,axis_alignment)
		var cd := lerpf(float(aero.get("broadside_drag_coefficient",1.05)),float(aero.get("drag_coefficient",0.5)),axis_alignment)
		var drag_n := dynamic_pressure_pa * cd * effective_area
		aerodynamic_drag_n = drag_n
		apply_central_force(FlightModel.aerodynamic_drag_force(air_velocity,altitude,cd,effective_area,float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m)))

		# Body lift is generated by angle of attack; it vanishes when the hull is aligned with the flow.
		var crossflow := longitudinal_axis - air_direction * longitudinal_axis.dot(air_direction)
		if crossflow.length_squared() > 0.0001:
			var lift_direction := crossflow.normalized()
			var lift_coefficient := clampf(crossflow.length() * 1.25,-1.0,1.0)
			var lift_n := dynamic_pressure_pa * reference_area * lift_coefficient
			apply_central_force(lift_direction * lift_n)

		_apply_flap_aerodynamics(air_direction,dynamic_pressure_pa,float(aero.get("flap_area_m2",34.0)))

	# Engine thrust and propellant flow use the live engine roster.
	var running := get_running_engine_count()
	var per_engine := (float(engines.get("thrust_per_engine_n",0.0)) if selected_variant_id == "starship_v3_solo_bellyflop_test" else thrust_per_engine) * throttle_command
	var requested_thrust := float(running) * per_engine
	var isp := float(config.get("specific_impulse_s",350.0)) if selected_variant_id == "starship_v3_solo_bellyflop_test" else _current_specific_impulse_s(altitude)
	var flow := FlightModel.mass_flow_rate(requested_thrust,isp)
	var burn_limit := propellant_remaining_kg
	if active_stage_mass_accounting:
		burn_limit = minf(burn_limit,active_stage_propellant_remaining_kg)
	var burn := minf(flow * delta,burn_limit)
	var fraction := burn / maxf(flow * delta,0.000001) if flow > 0.0 else 1.0
	current_thrust_n = requested_thrust * fraction
	var gimbal_limit := deg_to_rad(float(engines.get("gimbal_limit_degrees",8.0)))
	var gimbal_pitch := clampf(pitch_command * gimbal_limit,-gimbal_limit,gimbal_limit)
	var gimbal_yaw := clampf(yaw_command * gimbal_limit,-gimbal_limit,gimbal_limit)
	for i in range(engine_running.size()):
		if not engine_running[i] or per_engine <= 0.0:
			continue
		var direction := (global_basis.y + global_basis.x * tan(gimbal_yaw) + global_basis.z * tan(gimbal_pitch)).normalized()
		var engine_force := direction * per_engine * fraction
		apply_central_force(engine_force)
		apply_torque((global_basis * engine_positions[i]).cross(engine_force))
		if i < nozzle_nodes.size():
			nozzle_nodes[i].rotation.x = gimbal_pitch
			nozzle_nodes[i].rotation.z = -gimbal_yaw
	propellant_remaining_kg = maxf(propellant_remaining_kg - burn,0.0)
	if active_stage_mass_accounting:
		active_stage_propellant_remaining_kg = maxf(active_stage_propellant_remaining_kg - burn,0.0)
	mass = dry_mass_kg + propellant_remaining_kg
	if propellant_remaining_kg <= 0.0:
		shutdown_all_engines()
	_apply_attitude_stability(delta,control)
	_update_visual_effects(air_speed,air_velocity)
	_update_autopilot_touchdown()


func _apply_flap_aerodynamics(air_direction: Vector3,q_pa: float,total_flap_area_m2: float) -> void:
	if flap_pivots.is_empty():
		return
	var commands := _get_flap_commands()
	var area_each := total_flap_area_m2 / float(maxi(flap_pivots.size(),1))
	for i in range(mini(flap_pivots.size(),commands.size())):
		var deflection := commands[i] * deg_to_rad(30.0)
		current_flap_deflections[i] = deflection
		flap_pivots[i].rotation.y = flap_base_angles[i] + deflection
		if q_pa < 25.0:
			continue
		# Approximate panel normal and centre of pressure from the same hinge rotation used visually.
		var panel_normal := (global_basis * Basis(Vector3.UP,flap_base_angles[i] + deflection) * Vector3.RIGHT).normalized()
		var incidence := panel_normal.dot(air_direction)
		if absf(incidence) < 0.015:
			continue
		var force_n := -signf(incidence) * q_pa * area_each * clampf(absf(incidence) * 1.6,0.0,1.15)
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
	elif control_mode == "AUTOPILOT" and autopilot_phase in ["ASCENT","ASCENT_ENGINE_OUT","BELLYFLOP","FLIP","LANDING","BOOSTBACK","ENTRY","PARACHUTE_DESCENT","MECO","COAST_COMPLETE","ORBITAL_TURN","ORBITAL_INSERTION","ORBITAL_COAST","ORBIT_COMPLETE","REENTRY"]:
		var target_basis := Basis.IDENTITY
		if autopilot_phase in ["BELLYFLOP","REENTRY"]:
			var radial_up := _orbital_radial_up() if flight_plan_type == "ORBITAL" else Vector3.UP
			var tangent := _orbital_tangent(radial_up) if flight_plan_type == "ORBITAL" else Vector3.RIGHT
			var z_axis := tangent.cross(radial_up).normalized()
			var x_axis := tangent.cross(z_axis).normalized()
			target_basis = Basis(x_axis,tangent,z_axis).orthonormalized()
		elif autopilot_phase in ["ORBITAL_TURN","ORBITAL_INSERTION","ORBITAL_COAST","ORBIT_COMPLETE"]:
			target_basis = _orbital_target_basis()
		elif autopilot_phase in ["FLIP","BOOSTBACK"] and str(variant_config.get("family","")) in ["falcon-9","falcon-heavy","new-glenn"]:
			target_basis = Basis(Vector3.RIGHT,Vector3.DOWN,Vector3.FORWARD).orthonormalized()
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
	var landing_flow := FlightModel.mass_flow_rate(thrust_per_engine * 2.0 * 0.72,float(config.get("specific_impulse_s",350.0)))
	var landing_budget_kg := landing_flow * landing_burn_budget_seconds
	var ascent_propellant_limit := reserve_kg + landing_budget_kg
	match autopilot_phase:
		"ASCENT","ASCENT_ENGINE_OUT":
			var remaining_altitude := maxf(autopilot_target_altitude_m - altitude,0.0)
			var target_speed := minf(sqrt(2.7 * remaining_altitude),60.0)
			var desired_accel := clampf((target_speed - vertical_speed) * (0.12 if autopilot_phase == "ASCENT_ENGINE_OUT" else 0.32),-0.35 if autopilot_phase == "ASCENT_ENGINE_OUT" else -0.8,0.8 if autopilot_phase == "ASCENT_ENGINE_OUT" else 1.35)
			var active_engines := float(get_running_engine_count())
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,desired_accel,active_engines * thrust_per_engine)
			# A controlled engine-out is introduced only once two Raptors can sustain a positive climb.
			var two_engine_twr := (2.0 * thrust_per_engine) / maxf(mass * gravity,0.001)
			if not engine_out_triggered and altitude >= 4800.0 and two_engine_twr >= 1.12 and propellant_remaining_kg > ascent_propellant_limit:
				engine_out_index = -1
				for i in range(engine_running.size()):
					if engine_running[i] and not engine_is_vacuum[i]:
						engine_out_index = i
						break
				if engine_out_index >= 0:
					engine_running[engine_out_index] = false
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
			var lateral_error := target_position - global_position
			var desired_x_accel := clampf(lateral_error.x * 0.025 - linear_velocity.x * 0.12,-1.8,1.8)
			var desired_z_accel := clampf(lateral_error.z * 0.025 - linear_velocity.z * 0.12,-1.8,1.8)
			apply_central_force(Vector3(desired_x_accel,0.0,desired_z_accel) * mass)
			pitch_command = clampf(lateral_error.x / 240.0 - linear_velocity.x / 140.0,-0.65,0.65)
			yaw_command = clampf(lateral_error.z / 240.0 - linear_velocity.z / 140.0,-0.65,0.65)
			roll_command = 0.0
			if altitude <= 1200.0 and vertical_speed < -8.0:
				autopilot_phase = "FLIP"
				for i in range(engine_running.size()):
					engine_running[i] = not engine_is_vacuum[i] and i != engine_out_index
		"FLIP":
			pitch_command = clampf(-global_basis.z.dot(Vector3.UP) * 2.5,-1.0,1.0)
			yaw_command = clampf(-global_basis.x.dot(Vector3.UP) * 2.5,-1.0,1.0)
			roll_command = 0.0
			var tilt := global_basis.y.angle_to(Vector3.UP)
			var target_v := -minf(42.0,maxf(5.0,(altitude - 55.0) * 0.055))
			var accel := clampf((target_v - vertical_speed) * 0.65,-2.0,8.0)
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count()) * thrust_per_engine)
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
			throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count()) * thrust_per_engine)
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
	var total_thrust := float(get_running_engine_count())*thrust_per_engine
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
		throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count())*thrust_per_engine)
		if tilt < deg_to_rad(8.0):
			autopilot_phase = "LANDING"
	elif phase_before == "LANDING":
		var target_v := FlightModel.landing_descent_speed(maxf(get_altitude_m()-50.0,0.0),5.0,0.7,70.0)
		var accel := clampf((target_v-linear_velocity.dot(_orbital_radial_up()))*0.8,-3.0,7.0)
		throttle_command = FlightModel.vertical_controller_throttle(mass,gravity,accel,float(get_running_engine_count())*thrust_per_engine)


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
		var active := engine_running[i] and throttle_command > 0.02
		plume_nodes[i].visible = active
		if active:
			var pulse := 0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.018 + float(i) * 1.7)
			plume_nodes[i].scale = Vector3(pulse, maxf(throttle_command,0.05) * pulse, pulse)
		var engine_light: OmniLight3D = null
		if nozzle_nodes[i].has_meta("engine_light"):
			engine_light = nozzle_nodes[i].get_meta("engine_light") as OmniLight3D
		if engine_light != null:
			engine_light.light_energy = throttle_command * 2.2 if active else 0.0
	if _q_ring != null:
		_q_ring.visible = dynamic_pressure_pa > 18000.0
		_q_ring.scale = Vector3.ONE * (1.0 + clampf((dynamic_pressure_pa - 18000.0) / 120000.0,0.0,0.8))
	if _mach_ring != null:
		_mach_ring.visible = mach_number >= 1.0 and get_altitude_m() < 30000.0
		_mach_ring.scale = Vector3.ONE * (1.0 + clampf((mach_number - 1.0) * 0.08,0.0,1.0))
	if _belly_flow != null:
		_belly_flow.visible = dynamic_pressure_pa > 2500.0 and absf(global_basis.y.dot(air_velocity.normalized())) < 0.7 if air_speed > 1.0 else false
	# Display the same per-surface deflection used by the aerodynamic force model.
	var flap_commands := _get_flap_commands()
	for i in range(mini(flap_pivots.size(),flap_commands.size())):
		var deflection := flap_commands[i] * deg_to_rad(30.0)
		current_flap_deflections[i] = deflection
		flap_pivots[i].rotation.y = flap_base_angles[i] + deflection


func get_persistent_state() -> Dictionary:
	return {
		"position_m":[global_position.x,global_position.y,global_position.z],
		"rotation_rad":[global_rotation.x,global_rotation.y,global_rotation.z],
		"linear_velocity_m_s":[linear_velocity.x,linear_velocity.y,linear_velocity.z],
		"angular_velocity_rad_s":[angular_velocity.x,angular_velocity.y,angular_velocity.z],
		"dry_mass_kg":dry_mass_kg,
		"initial_propellant_kg":initial_propellant_kg,
		"propellant_remaining_kg":propellant_remaining_kg,
		"engine_running":engine_running.duplicate(),
		"selected_variant_id":selected_variant_id,
		"selected_flight_type":selected_flight_type,
		"selected_autopilot_mode":selected_autopilot_mode,
		"active_stage_id":active_stage_id,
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
		"catch_arms_ready":catch_arms_ready,
		"target_position_m":[target_position.x,target_position.y,target_position.z],
		"flight_event_sequence":flight_event_sequence,
		"last_flight_event":last_flight_event,
		"last_flight_event_detail":last_flight_event_detail,
		"touchdown_detected":touchdown_detected,
		"atmosphere_settings":atmosphere_settings.duplicate(true)
	}


func apply_persistent_state(state: Dictionary) -> void:
	if state.is_empty():
		return
	# Freeze the rigid body while restoring its transform and velocities so the
	# next physics tick cannot overwrite a partially restored World snapshot.
	freeze = true
	var saved_variant := str(state.get("selected_variant_id", selected_variant_id))
	if saved_variant != selected_variant_id: _apply_variant_configuration(saved_variant, true)
	selected_flight_type = str(state.get("selected_flight_type", selected_flight_type))
	selected_autopilot_mode = str(state.get("selected_autopilot_mode", selected_autopilot_mode))
	active_stage_id = str(state.get("active_stage_id", active_stage_id))
	flight_plan_type = str(state.get("flight_plan_type","SUBORBITAL"))
	dry_mass_kg = float(state.get("dry_mass_kg",dry_mass_kg))
	initial_propellant_kg = float(state.get("initial_propellant_kg",initial_propellant_kg))
	config["propellant_mass_kg"] = initial_propellant_kg
	propellant_remaining_kg = clampf(float(state.get("propellant_remaining_kg",initial_propellant_kg)),0.0,initial_propellant_kg)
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
	flight_event_sequence = int(state.get("flight_event_sequence",0))
	last_flight_event = str(state.get("last_flight_event",""))
	last_flight_event_detail = str(state.get("last_flight_event_detail",""))
	touchdown_detected = bool(state.get("touchdown_detected",false))
	var saved_atmosphere: Variant = state.get("atmosphere_settings",{})
	if saved_atmosphere is Dictionary:
		set_atmosphere_settings(saved_atmosphere)
	freeze = false
	sleeping = false


func get_altitude_m() -> float:
	if flight_plan_type == "ORBITAL" and autopilot_phase not in ["IDLE"]:
		return maxf((global_position-EARTH_CENTRE).length()-EARTH_RADIUS_M-25.0,0.0)
	return maxf(global_position.y - 25.0,0.0)

func set_throttle(value: float) -> void:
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
	if control_mode == "AUTOPILOT":
		return false
	if index < 0 or index >= engine_running.size() or (running and propellant_remaining_kg <= 0.0):
		return false
	engine_running[index] = running
	return true

func shutdown_all_engines() -> void:
	for i in range(engine_running.size()):
		engine_running[i] = false
	throttle_command = 0.0
	current_thrust_n = 0.0

func _variant_flight_profile(flight_id: String) -> Dictionary:
	for profile in variant_config.get("flight_profiles", []):
		if str(profile.get("flight_type_id", "")) == flight_id:
			return profile
	return {}


func start_planned_flight(plan: Dictionary) -> void:
	var requested_variant := str(plan.get("vehicle_variant_id", "starship_v3_solo_bellyflop_test"))
	if requested_variant != selected_variant_id:
		if not _apply_variant_configuration(requested_variant, true):
			push_warning("Flight plan rejected: unknown vehicle variant " + requested_variant)
			return
	var default_flight_type := ("ORBITAL_INSERTION" if str(plan.get("type", "SUBORBITAL")) == "ORBITAL" else "STARSHIP_HOP") if selected_variant_id == "starship_v3_solo_bellyflop_test" else str(variant_config.get("flight_types", ["ORBITAL_INSERTION"])[0])
	selected_flight_type = str(plan.get("flight_type", default_flight_type))
	if selected_variant_id != "starship_v3_solo_bellyflop_test":
		var supported_flights: Array = variant_config.get("flight_types", [])
		if not supported_flights.has(selected_flight_type):
			push_warning("Unsupported flight type %s for %s; using first supported profile." % [selected_flight_type, selected_variant_id])
			selected_flight_type = str(supported_flights[0]) if not supported_flights.is_empty() else "ORBITAL_INSERTION"
		var profile := _variant_flight_profile(selected_flight_type)
		var allowed_modes: Array = profile.get("autopilot_modes", [])
		var preferred_mode := "ASCENT_AND_STAGING"
		match str(profile.get("mission_class", "")):
			"RECOVERY": preferred_mode = "BOOSTER_RECOVERY" if allowed_modes.has("BOOSTER_RECOVERY") else ("MULTI_CORE_RECOVERY" if allowed_modes.has("MULTI_CORE_RECOVERY") else ("EXPERIMENTAL_BOOSTER_RECOVERY" if allowed_modes.has("EXPERIMENTAL_BOOSTER_RECOVERY") else "BOOSTER_RECOVERY_DESIGN"))
			"CAPSULE_ABORT": preferred_mode = "CAPSULE_ABORT"
			"CAPSULE": preferred_mode = "ASCENT_AND_STAGING"
			"BALLISTIC": preferred_mode = "BALLISTIC_GUIDANCE"
			"TEST": preferred_mode = "KORD_ENGINE_MONITORING" if allowed_modes.has("KORD_ENGINE_MONITORING") else "ASCENT_AND_STAGING"
			"SUBORBITAL": preferred_mode = "SUBORBITAL_TEST_GUIDANCE" if allowed_modes.has("SUBORBITAL_TEST_GUIDANCE") else "ASCENT_AND_STAGING"
			_: preferred_mode = "ORBITAL_INSERTION" if str(profile.get("trajectory_class", "")) == "ORBITAL" else "ASCENT_AND_STAGING"
		if not allowed_modes.has(preferred_mode):
			preferred_mode = str(allowed_modes[0]) if not allowed_modes.is_empty() else "ASCENT_AND_STAGING"
		selected_autopilot_mode = str(plan.get("autopilot_mode", preferred_mode))
		if not allowed_modes.has(selected_autopilot_mode):
			push_warning("Autopilot %s is not valid for %s / %s; using %s." % [selected_autopilot_mode, selected_variant_id, selected_flight_type, preferred_mode])
			selected_autopilot_mode = preferred_mode
		flight_plan_type = str(profile.get("trajectory_class", "SUBORBITAL"))
		active_flight_sequence_profile = SequenceCatalog.load_variant_profile(selected_variant_id,selected_flight_type)
		active_flight_sequence_template = active_flight_sequence_profile.get("sequence_template",{})
	else:
		selected_autopilot_mode = str(plan.get("autopilot_mode", "STARSHIP_FULL" if selected_flight_type == "STARSHIP_HOP" else "ORBITAL_INSERTION"))
		flight_plan_type = "ORBITAL" if _variant_flight_type_is_orbital(selected_flight_type) else "SUBORBITAL"
		active_flight_sequence_profile = SequenceCatalog.load_variant_profile(selected_variant_id,selected_flight_type)
		active_flight_sequence_template = active_flight_sequence_profile.get("sequence_template",{})
	flight_plan_inclination_degrees = clampf(float(plan.get("inclination_degrees",28.5)),0.0,90.0)
	var maximum_target_altitude := 200000.0 if flight_plan_type == "ORBITAL" else 120000.0
	autopilot_target_altitude_m = clampf(float(plan.get("target_altitude_m",6000.0)),80000.0 if flight_plan_type == "ORBITAL" else 6000.0,maximum_target_altitude)
	if selected_variant_id == "starship_v3_solo_bellyflop_test":
		config["propellant_mass_kg"] = 1200000.0 if flight_plan_type == "ORBITAL" else 450000.0
		initial_propellant_kg = float(config["propellant_mass_kg"])
		propellant_remaining_kg = initial_propellant_kg
	start_automated_test_flight()


func _variant_flight_type_is_orbital(identifier: String) -> bool:
	var definition: Array = VehicleVariantCatalog.load_catalog().get("flight_type_definitions", [])
	for item in definition:
		if str(item.get("id", "")) == identifier:
			return str(item.get("trajectory_class", "SUBORBITAL")) == "ORBITAL"
	return identifier.contains("ORBITAL") or identifier.contains("LUNAR") or identifier.contains("FREGAT") or identifier.contains("MULTI_PLANE") or identifier.contains("INTERPLANETARY") or identifier.contains("HOSTED")


func start_automated_test_flight() -> void:
	reset_flight_test()
	mission_elapsed_s = 0.0
	next_sequence_event_index = 0
	capsule_separated = false
	capsule_return_active = false
	capsule_parachute_deployed = false
	capsule_landed = false
	saturn_guidance_mode = "PRELAUNCH"
	saturn_ullage_motors_active = false
	mach_1_reached = false
	max_q_reached = false
	pending_stage_ignition_t_plus_s = -1.0
	pending_stage_transition = {}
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
	if selected_variant_id != "starship_v3_solo_bellyflop_test":
		active_stage_order = 0
		_configure_variant_stage(0, true)
		for i in range(engine_running.size()): engine_running[i] = true
	last_flight_event = ""
	last_flight_event_detail = ""
	target_position = launch_site_origin
	touchdown_detected = false
	for i in range(engine_running.size()):
		engine_running[i] = flight_plan_type == "ORBITAL" or not engine_is_vacuum[i]
	if selected_variant_id != "starship_v3_solo_bellyflop_test":
		if selected_autopilot_mode == "CAPSULE_ABORT" or (selected_autopilot_mode == "CAPSULE_PARACHUTE" and selected_flight_type == "CAPSULE_DESCENT_TEST"):
			for i in range(engine_running.size()): engine_running[i] = false
			global_position.y = maxf(global_position.y, 5025.0)
			linear_velocity = Vector3(0.0,-20.0 if selected_autopilot_mode == "CAPSULE_ABORT" else -35.0,0.0)
		elif selected_autopilot_mode in ["BOOSTER_RECOVERY","MULTI_CORE_RECOVERY","EXPERIMENTAL_BOOSTER_RECOVERY"] and not _variant_landing_allowed():
			control_mode = "MANUAL"
			autopilot_phase = "GUIDANCE_UNAVAILABLE"
			push_warning("Selected variant has no landing-capable stage for this autopilot mode.")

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
	if autopilot_phase == "CAUGHT":
		return
	if selected_variant_id != "starship_v3_solo_bellyflop_test" and not _variant_landing_allowed():
		push_warning("Landing guidance is unavailable for the selected vehicle/stage.")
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

func _update_autopilot_touchdown() -> void:
	if selected_variant_id != "starship_v3_solo_bellyflop_test":
		if control_mode == "AUTOPILOT" and autopilot_phase == "LANDING" and _variant_landing_allowed() and get_altitude_m() <= 1.0 and absf(linear_velocity.y) <= 1.5:
			global_position.y = 25.0
			shutdown_all_engines()
			autopilot_phase = "LANDED"
			touchdown_detected = true
		return
	if control_mode != "AUTOPILOT" or autopilot_phase != "LANDING" or not catch_arms_ready:
		return
	# The Ship origin is 17 m below its catch-pin plane; the tower contact pads sit at 75 m.
	# Both independent pin points must be inside their corresponding closed chopstick pads.
	var horizontal_speed := Vector2(linear_velocity.x,linear_velocity.z).length()
	var upright_error := global_basis.y.angle_to(Vector3.UP)
	var horizontal_error := Vector2(global_position.x-target_position.x,global_position.z-target_position.z).length()
	var pin_y := global_position.y + 17.0
	var left_pin := global_transform * Vector3(-4.74,17.0,0.0)
	var right_pin := global_transform * Vector3(4.74,17.0,0.0)
	var left_pad := target_position + Vector3(-5.25,75.0,0.0)
	var right_pad := target_position + Vector3(5.25,75.0,0.0)
	var left_contact := absf(left_pin.x-left_pad.x) <= 1.0 and absf(left_pin.y-left_pad.y) <= 1.1 and absf(left_pin.z-left_pad.z) <= 1.25
	var right_contact := absf(right_pin.x-right_pad.x) <= 1.0 and absf(right_pin.y-right_pad.y) <= 1.1 and absf(right_pin.z-right_pad.z) <= 1.25
	if left_contact and right_contact and absf(pin_y-75.0) <= 1.1 and absf(global_position.y-58.0) <= 1.1 and absf(linear_velocity.y) <= 1.2 and horizontal_speed <= 1.0 and horizontal_error <= 1.0 and upright_error <= deg_to_rad(5.0):
		autopilot_phase = "CAUGHT"
		global_position = Vector3(target_position.x,58.0,target_position.z)
		touchdown_detected = true
		throttle_command = 0.0
		shutdown_all_engines()
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO
		freeze = true
		sleeping = true
		last_flight_event = "TOWER_CATCH_CONTACT"
		last_flight_event_detail = "left_pin_contact=true;right_pin_contact=true;ship_centre_y=58.0m;pin_plane_y=75.0m"
		flight_event_sequence += 1

func set_launch_site_origin(origin: Vector3) -> void:
	launch_site_origin = origin
	target_position = origin


func reset_flight_test() -> void:
	freeze = true
	global_transform = Transform3D(Basis.IDENTITY,launch_site_origin+Vector3(-120.0,25.125,0.0))
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	sleeping = false
	dry_mass_kg = float(config.get("dry_mass_kg",120000.0))
	initial_propellant_kg = float(config.get("propellant_mass_kg",450000.0))
	propellant_remaining_kg = initial_propellant_kg
	mass = dry_mass_kg + propellant_remaining_kg
	current_thrust_n = 0.0
	dynamic_pressure_pa = 0.0
	aerodynamic_drag_n = 0.0
	mach_number = 0.0
	target_error_m = 0.0
	target_position = launch_site_origin
	for i in range(engine_running.size()):
		engine_running[i] = true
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
	target_error_m = Vector2(global_position.x - target_position.x,global_position.z - target_position.z).length()
	return {
		"altitude_m":get_altitude_m(),"speed_m_s":linear_velocity.length(),"vertical_speed_m_s":linear_velocity.y,
		"throttle":throttle_command,"thrust_n":current_thrust_n,"engines":get_running_engine_count(),
		"external_model_loaded":external_model_loaded,
		"external_raptor_loaded":external_raptor_loaded,
		"flight_plan_type":flight_plan_type,"flight_plan_target_altitude_m":autopilot_target_altitude_m,
		"vehicle_variant_id":selected_variant_id,"vehicle_name":str(variant_config.get("name",config.get("display_name","Starship V3"))),
		"variant_status":str(variant_config.get("variant_status","flown_reference")),
		"flight_type":selected_flight_type,"autopilot_mode":selected_autopilot_mode,
		"landing_guidance_enabled":selected_variant_id == "starship_v3_solo_bellyflop_test" or _variant_landing_allowed(),
		"active_stage_id":active_stage_id,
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
		"fuel_reserve_target_met":propellant_remaining_kg >= initial_propellant_kg * landing_fuel_target_fraction,
		"engine_states":engine_running.duplicate(),"fuel_kg":propellant_remaining_kg,
		"fuel_fraction":propellant_remaining_kg / maxf(initial_propellant_kg,0.001),"mode":control_mode,
		"autopilot_phase":autopilot_phase,"touchdown":touchdown_detected,"catch_state":"CAUGHT" if autopilot_phase == "CAUGHT" else "APPROACH",
		"vehicle_variant_id":selected_variant_id,"vehicle_variant_name":str(variant_config.get("name",selected_variant_id)),
		"vehicle_family":str(variant_config.get("family","starship")),"active_stage_id":active_stage_id,"active_stage_order":active_stage_order,
		"saturn_guidance_mode":saturn_guidance_mode,"mach_1_reached":mach_1_reached,"max_q_reached":max_q_reached,
		"capsule_separated":capsule_separated,"capsule_parachute_deployed":capsule_parachute_deployed,"capsule_landed":capsule_landed,
		"gravity_m_s2":float(atmosphere_settings.gravity_m_s2),
		"air_density_kg_m3":FlightModel.air_density(get_altitude_m(),float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m)),
		"mass_kg":mass,"dry_mass_kg":dry_mass_kg,"propellant_ratio":ratio,
		"thrust_to_weight":current_thrust_n / maxf(mass * float(atmosphere_settings.gravity_m_s2),0.001),
		"dynamic_pressure_kpa":dynamic_pressure_pa / 1000.0,"max_q_kpa":max_q_pa / 1000.0,
		"mach":mach_number,"target_error_m":target_error_m,"rcs_active":rcs_active,"rcs_demand":rcs_demand
	}
