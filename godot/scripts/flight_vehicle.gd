extends RigidBody3D
class_name FlightVehicle

const FlightModel = preload("res://scripts/flight_model.gd")

var config: Dictionary = {}
var throttle_command := 0.0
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
var current_thrust_n := 0.0
var dry_mass_kg := 120000.0
var propellant_remaining_kg := 450000.0
var initial_propellant_kg := 450000.0
var atmosphere_settings := {"sea_level_density_kg_m3":1.225,"scale_height_m":8500.0,"gravity_m_s2":9.81,"wind_speed_m_s":0.0,"wind_direction_degrees":0.0}
var autopilot_phase := "IDLE"
var autopilot_target_altitude_m := 6000.0
var autopilot_hold_timer_s := 0.0
var engine_out_triggered := false
var engine_out_index := -1
var landing_fuel_target_fraction := 0.18
var landing_fuel_floor_fraction := 0.15
var landing_burn_budget_seconds := 35.0
var current_flap_deflections: Array[float] = [0.0,0.0,0.0,0.0]
var flight_event_sequence := 0
var last_flight_event := ""
var last_flight_event_detail := ""
var touchdown_detected := false
var max_q_pa := 0.0
var mach_number := 0.0
var target_error_m := 0.0
var target_position := Vector3.ZERO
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
var _leg_nodes: Array[Node3D] = []
var _landing_leg_colliders: Array[CollisionShape3D] = []

func _ready() -> void:
	_load_configuration()
	dry_mass_kg = float(config.get("dry_mass_kg", 120000.0))
	initial_propellant_kg = float(config.get("propellant_mass_kg", 450000.0))
	propellant_remaining_kg = initial_propellant_kg
	mass = dry_mass_kg + propellant_remaining_kg
	linear_damp = 0.0
	angular_damp = 0.025
	gravity_scale = 1.0
	_build_textures()
	_build_vehicle_visuals()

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
			var circumferential_weld := (y % 64 < 2) or (y % 64 > 61)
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

func _build_vehicle_visuals() -> void:
	var hull_material := StandardMaterial3D.new()
	hull_material.albedo_texture = _hull_texture
	hull_material.metallic = 0.58
	hull_material.roughness = 0.27
	hull_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR

	# V3 public-envelope target: 9 m diameter and approximately 52.1 m overall ship height.
	# Barrel runs from -22.5 m to +22.5 m; the ogive continues to +29.6 m.
	var hull := MeshInstance3D.new()
	var hull_mesh := CylinderMesh.new()
	hull_mesh.top_radius = 4.5
	hull_mesh.bottom_radius = 4.5
	hull_mesh.height = 45.0
	hull_mesh.radial_segments = 64
	hull_mesh.rings = 12
	hull.mesh = hull_mesh
	hull.material_override = hull_material
	add_child(hull)

	var nose_profile: Array[Vector2] = [
		Vector2(4.5, 22.45), Vector2(4.46, 23.0), Vector2(4.30, 24.0),
		Vector2(3.98, 25.0), Vector2(3.48, 26.0), Vector2(2.78, 27.0),
		Vector2(1.90, 28.0), Vector2(0.92, 28.9), Vector2(0.0, 29.6)
	]
	var nose := MeshInstance3D.new()
	nose.mesh = _make_revolved_profile(nose_profile, 64)
	nose.material_override = hull_material
	add_child(nose)

	# Fine circumferential ring joints, not oversized cartoon stripes.
	var seam_material := StandardMaterial3D.new()
	seam_material.albedo_color = Color(0.42, 0.45, 0.47)
	seam_material.metallic = 0.65
	seam_material.roughness = 0.42
	for y in [-18.0, -10.0, -2.0, 6.0, 14.0, 21.8]:
		var seam := MeshInstance3D.new()
		var seam_mesh := TorusMesh.new()
		seam_mesh.inner_radius = 4.475
		seam_mesh.outer_radius = 4.505
		seam_mesh.ring_segments = 64
		seam.mesh = seam_mesh
		seam.rotation.x = PI / 2.0
		seam.position.y = y
		seam.material_override = seam_material
		add_child(seam)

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
	add_child(aft_skirt)

	# Windward thermal-protection coverage: a curved ~210-degree barrel sector plus the nose.
	var tile_material := StandardMaterial3D.new()
	tile_material.albedo_texture = _tile_texture
	tile_material.metallic = 0.08
	tile_material.roughness = 0.88
	tile_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var barrel_tiles := MeshInstance3D.new()
	barrel_tiles.mesh = _make_cylinder_sector_mesh(4.535, -22.35, 22.35, -105.0, 105.0, 64)
	barrel_tiles.material_override = tile_material
	add_child(barrel_tiles)
	var tiled_nose_profile: Array[Vector2] = []
	for profile_point in nose_profile:
		tiled_nose_profile.append(Vector2(profile_point.x + 0.035, profile_point.y))
	var nose_tiles := MeshInstance3D.new()
	nose_tiles.mesh = _make_profile_sector_mesh(tiled_nose_profile, -128.0, 128.0, 48)
	nose_tiles.material_override = tile_material
	add_child(nose_tiles)

	# Cryogenic frost patches around tank shoulders and service lines.
	var frost_material := StandardMaterial3D.new()
	frost_material.albedo_texture = _frost_texture
	frost_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	frost_material.roughness = 0.42
	var frost_sleeve := MeshInstance3D.new()
	frost_sleeve.mesh = _make_cylinder_sector_mesh(4.548, 15.5, 21.8, -180.0, 180.0, 96)
	frost_sleeve.material_override = frost_material
	add_child(frost_sleeve)
	var aft_frost := MeshInstance3D.new()
	aft_frost.mesh = _make_cylinder_sector_mesh(4.548, -17.5, -13.8, -180.0, 180.0, 96)
	aft_frost.material_override = frost_material
	add_child(aft_frost)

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
	var forward_outline: Array[Vector2] = [
		Vector2(-1.7, 0.0), Vector2(2.65, 0.0), Vector2(3.65, 3.8), Vector2(-0.75, 3.8)
	]
	var aft_outline: Array[Vector2] = [
		Vector2(-4.4, 0.0), Vector2(2.0, 0.0), Vector2(4.2, 4.0), Vector2(-2.45, 4.0)
	]
	var flap_definitions := [
		{"kind":"FORWARD","angle":110.0,"y":14.2,"outline":forward_outline},
		{"kind":"FORWARD","angle":250.0,"y":14.2,"outline":forward_outline},
		{"kind":"AFT","angle":90.0,"y":-14.2,"outline":aft_outline},
		{"kind":"AFT","angle":270.0,"y":-14.2,"outline":aft_outline}
	]
	for definition in flap_definitions:
		var angle_deg := float(definition.angle)
		var angle := deg_to_rad(angle_deg)
		var radial := Vector3(sin(angle), 0.0, cos(angle))
		var pivot := Node3D.new()
		pivot.position = radial * 4.34 + Vector3(0.0, float(definition.y), 0.0)
		pivot.rotation.y = angle
		add_child(pivot)
		var flap := MeshInstance3D.new()
		flap.mesh = _make_flap_mesh(definition.outline, 0.30 if definition.kind == "FORWARD" else 0.48)
		flap.material_override = aft_flap_material
		pivot.add_child(flap)
		# Longitudinal hinge barrel and small actuator fairing.
		var hinge := MeshInstance3D.new()
		var hinge_mesh := CylinderMesh.new()
		hinge_mesh.top_radius = 0.16
		hinge_mesh.bottom_radius = 0.16
		hinge_mesh.height = 1.35 if definition.kind == "FORWARD" else 1.8
		hinge.mesh = hinge_mesh
		hinge.material_override = dark
		pivot.add_child(hinge)
		var actuator := MeshInstance3D.new()
		var actuator_mesh := CylinderMesh.new()
		actuator_mesh.top_radius = 0.07
		actuator_mesh.bottom_radius = 0.10
		actuator_mesh.height = 1.2
		actuator.mesh = actuator_mesh
		actuator.position = Vector3(0.0, 0.0, 0.55)
		actuator.rotation.x = deg_to_rad(24.0)
		actuator.material_override = seam_material
		pivot.add_child(actuator)
		flap_pivots.append(pivot)

	# Test-only contact feet remain a prototype aid; they are not represented as V3 flight hardware.
	for i in range(4):
		var leg := Node3D.new()
		leg.visible = false # Hidden prototype contact helpers; Starship is recovered by tower catch, not legs.
		var a := TAU * float(i) / 4.0 + PI / 4.0
		leg.position = Vector3(cos(a) * 3.7, -19.0, sin(a) * 3.7)
		add_child(leg)
		var strut := MeshInstance3D.new()
		var strut_mesh := CylinderMesh.new()
		strut_mesh.top_radius = 0.16
		strut_mesh.bottom_radius = 0.22
		strut_mesh.height = 5.5
		strut.mesh = strut_mesh
		strut.position = Vector3(cos(a) * 1.0, -3.0, sin(a) * 1.0)
		strut.rotation.z = -cos(a) * 0.18
		strut.rotation.x = sin(a) * 0.18
		strut.material_override = dark
		leg.add_child(strut)
		var foot := MeshInstance3D.new()
		var foot_mesh := BoxMesh.new()
		foot_mesh.size = Vector3(1.3, 0.25, 0.8)
		foot.mesh = foot_mesh
		foot.position = Vector3(cos(a) * 2.0, -6.1, sin(a) * 2.0)
		foot.material_override = dark
		leg.add_child(foot)
		_leg_nodes.append(leg)
		var leg_contact := CollisionShape3D.new()
		var contact_shape := BoxShape3D.new()
		contact_shape.size = Vector3(1.3, 0.25, 0.8)
		leg_contact.shape = contact_shape
		leg_contact.position = Vector3(cos(a) * 5.7, -25.0, sin(a) * 5.7)
		leg_contact.rotation.y = -a
		add_child(leg_contact)
		_landing_leg_colliders.append(leg_contact)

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
		var bell_profile: Array[Vector2]
		if is_vacuum:
			bell_profile = [Vector2(0.94,-2.75),Vector2(0.88,-2.55),Vector2(0.68,-1.85),Vector2(0.43,-0.95),Vector2(0.34,-0.25),Vector2(0.36,-0.02)]
		else:
			bell_profile = [Vector2(0.62,-1.75),Vector2(0.58,-1.58),Vector2(0.43,-1.05),Vector2(0.29,-0.42),Vector2(0.31,-0.02)]
		bell.mesh = _make_revolved_profile(bell_profile, 32)
		bell.material_override = dark
		nozzle.add_child(bell)
		var lip := MeshInstance3D.new()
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


func _make_flap_mesh(outline: Array[Vector2], thickness: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := thickness * 0.5
	# Front and rear faces of a tapered, swept flap panel.
	for i in range(1, outline.size() - 1):
		for x in [-half, half]:
			var a := Vector3(x, outline[0].x, outline[0].y)
			var b := Vector3(x, outline[i].x, outline[i].y)
			var c := Vector3(x, outline[i + 1].x, outline[i + 1].y)
			var uv_a := Vector2(outline[0].y / 4.5, (outline[0].x + 5.0) / 10.0)
			var uv_b := Vector2(outline[i].y / 4.5, (outline[i].x + 5.0) / 10.0)
			var uv_c := Vector2(outline[i + 1].y / 4.5, (outline[i + 1].x + 5.0) / 10.0)
			if x < 0.0:
				surface.set_uv(uv_a); surface.add_vertex(a)
				surface.set_uv(uv_b); surface.add_vertex(b)
				surface.set_uv(uv_c); surface.add_vertex(c)
			else:
				surface.set_uv(uv_a); surface.add_vertex(a)
				surface.set_uv(uv_c); surface.add_vertex(c)
				surface.set_uv(uv_b); surface.add_vertex(b)
	for i in range(outline.size()):
		var j := (i + 1) % outline.size()
		var a := Vector3(-half, outline[i].x, outline[i].y)
		var b := Vector3(-half, outline[j].x, outline[j].y)
		var c := Vector3(half, outline[j].x, outline[j].y)
		var d := Vector3(half, outline[i].x, outline[i].y)
		surface.set_uv(Vector2(0.0, 0.0)); surface.add_vertex(a)
		surface.set_uv(Vector2(1.0, 0.0)); surface.add_vertex(b)
		surface.set_uv(Vector2(1.0, 1.0)); surface.add_vertex(c)
		surface.set_uv(Vector2(0.0, 0.0)); surface.add_vertex(a)
		surface.set_uv(Vector2(1.0, 1.0)); surface.add_vertex(c)
		surface.set_uv(Vector2(0.0, 1.0)); surface.add_vertex(d)
	surface.generate_normals()
	return surface.commit()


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
	gravity_scale = gravity / 9.81
	var wind := FlightModel.atmospheric_wind_velocity(float(atmosphere_settings.wind_speed_m_s),float(atmosphere_settings.wind_direction_degrees))
	var air_velocity := linear_velocity - wind
	var air_speed := air_velocity.length()
	var density := FlightModel.air_density(altitude,float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m))
	dynamic_pressure_pa = 0.5 * density * air_speed * air_speed
	max_q_pa = maxf(max_q_pa,dynamic_pressure_pa)
	var local_temperature := maxf(216.65,288.15 - 0.0065 * minf(altitude,11000.0))
	var speed_of_sound := sqrt(1.4 * 287.05 * local_temperature)
	mach_number = air_speed / maxf(speed_of_sound,1.0)

	# Guidance runs before aerodynamics so flap and thrust-vector commands affect this physics step.
	if control_mode == "AUTOPILOT":
		_update_automated_flight(delta,gravity,float(engines.get("thrust_per_engine_n",0.0)))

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
	var per_engine := float(engines.get("thrust_per_engine_n",0.0)) * throttle_command
	var requested_thrust := float(running) * per_engine
	var isp := float(config.get("specific_impulse_s",350.0))
	var flow := FlightModel.mass_flow_rate(requested_thrust,isp)
	var burn := minf(flow * delta,propellant_remaining_kg)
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
	mass = dry_mass_kg + propellant_remaining_kg
	if propellant_remaining_kg <= 0.0:
		shutdown_all_engines()
	_apply_attitude_stability(delta,control)
	_update_visual_effects(air_speed,air_velocity)
	_update_autopilot_touchdown()


func _apply_flap_aerodynamics(air_direction: Vector3,q_pa: float,total_flap_area_m2: float) -> void:
	if q_pa < 25.0 or flap_pivots.is_empty():
		return
	var commands := _get_flap_commands()
	var area_each := total_flap_area_m2 / float(maxi(flap_pivots.size(),1))
	for i in range(mini(flap_pivots.size(),commands.size())):
		var deflection := commands[i] * deg_to_rad(28.0)
		current_flap_deflections[i] = deflection
		var pivot := flap_pivots[i]
		var base_orientation := global_basis * Basis(Vector3.UP,pivot.rotation.y)
		var local_normal := base_orientation * Vector3(0.0,sin(deflection),cos(deflection))
		var force_normal := local_normal - air_direction * local_normal.dot(air_direction)
		if force_normal.length_squared() < 0.0001:
			continue
		var signed_authority := sin(deflection) * 2.0
		var force_n := q_pa * area_each * clampf(signed_authority,-1.0,1.0)
		apply_force(force_normal.normalized() * force_n,pivot.global_position - global_position)


func _get_flap_commands() -> Array[float]:
	var pitch := pitch_command
	var yaw := yaw_command
	var roll := roll_command
	if control_mode == "AUTOPILOT" and autopilot_phase == "BELLYFLOP":
		# Keep all four surfaces actively trimming the broadside descent, with differential control.
		pitch = clampf(pitch + pilot_pitch_input * 0.25,-1.0,1.0)
		yaw = clampf(yaw + pilot_yaw_input * 0.25,-1.0,1.0)
	return [
		clampf(pitch * 0.70 + yaw * 0.30,-1.0,1.0),
		clampf(-pitch * 0.70 + yaw * 0.30,-1.0,1.0),
		clampf(-pitch * 0.60 - yaw * 0.40 + roll * 0.20,-1.0,1.0),
		clampf(pitch * 0.60 - yaw * 0.40 - roll * 0.20,-1.0,1.0)
	]

func _apply_attitude_stability(delta: float, control: Dictionary) -> void:
	if control_mode == "MANUAL":
		apply_torque((global_basis.x * pitch_command + global_basis.z * yaw_command + global_basis.y * roll_command) * float(control.get("maximum_torque_nm",65000000.0))
			+ (-angular_velocity * float(control.get("manual_rate_damping",12000000.0))))
	elif control_mode == "AUTOPILOT" and autopilot_phase in ["ASCENT","ASCENT_ENGINE_OUT","BELLYFLOP","FLIP","LANDING"]:
		var target_basis := Basis.IDENTITY
		if autopilot_phase == "BELLYFLOP":
			target_basis = Basis(Vector3(0.0,1.0,0.0),Vector3(-1.0,0.0,0.0),Vector3(0.0,0.0,1.0))
		var current_q := global_basis.get_rotation_quaternion()
		var error_q := target_basis.get_rotation_quaternion() * current_q.inverse()
		var error_axis := Vector3(error_q.x,error_q.y,error_q.z)
		var error_angle := 2.0 * atan2(error_axis.length(),maxf(error_q.w,0.0001))
		var q_authority := clampf(dynamic_pressure_pa / 18000.0,0.0,1.0)
		var attitude_gain := lerpf(65000000.0,4500000.0,q_authority)
		var attitude_torque := error_axis.normalized() * error_angle * attitude_gain if error_axis.length() > 0.0001 else Vector3.ZERO
		var pilot_torque := global_basis.x * pilot_pitch_input * 9000000.0 + global_basis.z * pilot_yaw_input * 9000000.0 + global_basis.y * pilot_roll_input * 7000000.0
		apply_torque(attitude_torque - angular_velocity * lerpf(13000000.0,3200000.0,q_authority) + pilot_torque)

func _update_automated_flight(delta: float, gravity: float, thrust_per_engine: float) -> void:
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
			var target_speed := 125.0 if autopilot_phase == "ASCENT_ENGINE_OUT" else minf(sqrt(2.0 * 1.1 * remaining_altitude),125.0)
			var desired_accel := clampf((target_speed - vertical_speed) * (0.12 if autopilot_phase == "ASCENT_ENGINE_OUT" else 0.32),-0.35 if autopilot_phase == "ASCENT_ENGINE_OUT" else -0.8,0.75 if autopilot_phase == "ASCENT_ENGINE_OUT" else 1.35)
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


func _write_engine_out_event() -> void:
	# Event is also captured in telemetry so the scene logger can persist the exact engine failure.
	last_flight_event = "ENGINE_OUT"
	last_flight_event_detail = "engine_index=%d;altitude_m=%.1f;fuel_fraction=%.3f;two_engine_twr=%.3f" % [
		engine_out_index,get_altitude_m(),propellant_remaining_kg / maxf(initial_propellant_kg,0.001),
		(2.0 * float(config.get("engines",{}).get("thrust_per_engine_n",0.0))) / maxf(mass * float(atmosphere_settings.gravity_m_s2),0.001)
	]
	flight_event_sequence += 1
func _update_visual_effects(air_speed: float, air_velocity: Vector3) -> void:
	for i in range(plume_nodes.size()):
		var active := engine_running[i] and throttle_command > 0.02
		plume_nodes[i].visible = active
		if active:
			var pulse := 0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.018 + float(i) * 1.7)
			plume_nodes[i].scale = Vector3(pulse, maxf(throttle_command,0.05) * pulse, pulse)
		var engine_light := nozzle_nodes[i].get_meta("engine_light") as OmniLight3D
		if engine_light != null:
			engine_light.light_energy = throttle_command * 2.2 if active else 0.0
	_q_ring.visible = dynamic_pressure_pa > 18000.0
	_q_ring.scale = Vector3.ONE * (1.0 + clampf((dynamic_pressure_pa - 18000.0) / 120000.0,0.0,0.8))
	_mach_ring.visible = mach_number >= 1.0 and get_altitude_m() < 30000.0
	_mach_ring.scale = Vector3.ONE * (1.0 + clampf((mach_number - 1.0) * 0.08,0.0,1.0))
	_belly_flow.visible = dynamic_pressure_pa > 2500.0 and absf(global_basis.y.dot(air_velocity.normalized())) < 0.7 if air_speed > 1.0 else false
	# Display the same per-surface deflection used by the aerodynamic force model.
	var flap_commands := _get_flap_commands()
	for i in range(mini(flap_pivots.size(),flap_commands.size())):
		var deflection := flap_commands[i] * deg_to_rad(28.0)
		current_flap_deflections[i] = deflection
		flap_pivots[i].rotation.x = deflection

func get_altitude_m() -> float:
	return maxf(global_position.y - 25.0,0.0)

func set_throttle(value: float) -> void:
	throttle_command = clampf(value,0.0,1.0)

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

func start_automated_test_flight() -> void:
	if propellant_remaining_kg <= 0.0:
		autopilot_phase = "NO FUEL"
		return
	reset_flight_test()
	control_mode = "AUTOPILOT"
	autopilot_phase = "ASCENT"
	autopilot_target_altitude_m = 6000.0
	engine_out_triggered = false
	engine_out_index = -1
	last_flight_event = ""
	last_flight_event_detail = ""
	target_position = Vector3.ZERO
	touchdown_detected = false
	for i in range(engine_running.size()):
		engine_running[i] = not engine_is_vacuum[i]

func request_automated_landing() -> void:
	if autopilot_phase == "CAUGHT":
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
	if control_mode != "AUTOPILOT" or autopilot_phase != "LANDING":
		return
	# Prototype recovery: settle into a Mechazilla-style two-arm catch envelope, not on ground legs.
	var horizontal_speed := Vector2(linear_velocity.x, linear_velocity.z).length()
	var upright_error := global_basis.y.angle_to(Vector3.UP)
	var horizontal_error := Vector2(global_position.x - target_position.x,global_position.z - target_position.z).length()
	if get_altitude_m() >= 43.0 and get_altitude_m() <= 52.0 and absf(linear_velocity.y) <= 1.6 and horizontal_speed <= 2.0 and horizontal_error <= 4.0 and upright_error <= deg_to_rad(8.0):
		autopilot_phase = "CAUGHT"
		global_position.y = 75.0
		touchdown_detected = true
		throttle_command = 0.0
		shutdown_all_engines()
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO
		freeze = true
		sleeping = true

func reset_flight_test() -> void:
	freeze = true
	global_transform = Transform3D(Basis.IDENTITY,Vector3(-120.0,25.125,0.0))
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
	for i in range(engine_running.size()):
		engine_running[i] = true
	throttle_command = 0.0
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
		"gravity_m_s2":float(atmosphere_settings.gravity_m_s2),
		"air_density_kg_m3":FlightModel.air_density(get_altitude_m(),float(atmosphere_settings.sea_level_density_kg_m3),float(atmosphere_settings.scale_height_m)),
		"mass_kg":mass,"dry_mass_kg":dry_mass_kg,"propellant_ratio":ratio,
		"thrust_to_weight":current_thrust_n / maxf(mass * float(atmosphere_settings.gravity_m_s2),0.001),
		"dynamic_pressure_kpa":dynamic_pressure_pa / 1000.0,"max_q_kpa":max_q_pa / 1000.0,
		"mach":mach_number,"target_error_m":target_error_m
	}
