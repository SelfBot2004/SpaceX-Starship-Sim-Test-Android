@tool
extends Node3D
class_name ProceduralVehicleAsset

## First-pass procedural geometry foundation. All dimensions are metres.
## Unpublished dimensions are explicitly treated as visual estimates in the design docs.
enum VehicleKind { STARSHIP, SUPER_HEAVY }
@export var vehicle_kind: VehicleKind = VehicleKind.STARSHIP:
	set(value):
		vehicle_kind = value
		if is_inside_tree(): rebuild()
@export_enum("V1", "V2", "V3") var ship_generation: int = 2:
	set(value):
		ship_generation = value
		if is_inside_tree(): rebuild()
@export_enum("Early BN", "Flight-test", "V1", "V2", "V3") var booster_generation: int = 4:
	set(value):
		booster_generation = value
		if is_inside_tree(): rebuild()
@export_range(8, 128, 1) var preview_segments: int = 48:
	set(value):
		preview_segments = value
		if is_inside_tree(): rebuild()
@export var generate_all_lods := true:
	set(value):
		generate_all_lods = value
		if is_inside_tree(): rebuild()
@export var auto_rebuild := true
@export var internal_systems_preview := false:
	set(value):
		internal_systems_preview = value
		if is_inside_tree(): rebuild()

const LOD_SEGMENTS := [96, 64, 32, 16, 8]
const LOD_RANGES := [0.0, 180.0, 450.0, 1000.0, 2200.0]
const LOD_ENDS := [180.0, 450.0, 1000.0, 2200.0, 5000.0]
const STEEL := Color(0.62, 0.66, 0.68)
const DARK_STEEL := Color(0.19, 0.22, 0.24)
const TILE := Color(0.075, 0.085, 0.095)
const METAL := Color(0.34, 0.38, 0.41)

func _ready() -> void:
	if auto_rebuild:
		rebuild()

func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var count := 5 if generate_all_lods else 1
	for lod in range(count):
		var holder := Node3D.new()
		holder.name = "LOD%d" % lod
		add_child(holder)
		var segments := LOD_SEGMENTS[lod] if generate_all_lods else clampi(preview_segments, 8, 128)
		if vehicle_kind == VehicleKind.STARSHIP:
			_build_starship(holder, segments, lod, ship_generation)
		else:
			_build_booster(holder, segments, lod, booster_generation)
		_apply_lod_ranges(holder, lod)
		if Engine.is_editor_hint():
			_assign_owner_recursive(holder, get_tree().edited_scene_root)

func _assign_owner_recursive(node: Node, scene_root: Node) -> void:
	node.owner = scene_root
	for child in node.get_children():
		_assign_owner_recursive(child, scene_root)

func _apply_lod_ranges(node: Node, lod: int) -> void:
	if node is GeometryInstance3D:
		node.visibility_range_begin = LOD_RANGES[lod]
		node.visibility_range_end = LOD_ENDS[lod]
		node.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	for child in node.get_children():
		_apply_lod_ranges(child, lod)

func _material(color: Color, metallic: float = 0.65, roughness: float = 0.42) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

func _lathe(parent: Node3D, profile: Array[Vector2], segments: int, mat: Material, node_name: String) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in range(profile.size() - 1):
		for side in range(segments):
			var a0 := TAU * float(side) / segments
			var a1 := TAU * float(side + 1) / segments
			var p00 := Vector3(cos(a0) * profile[ring].x, profile[ring].y, sin(a0) * profile[ring].x)
			var p01 := Vector3(cos(a1) * profile[ring].x, profile[ring].y, sin(a1) * profile[ring].x)
			var p10 := Vector3(cos(a0) * profile[ring + 1].x, profile[ring + 1].y, sin(a0) * profile[ring + 1].x)
			var p11 := Vector3(cos(a1) * profile[ring + 1].x, profile[ring + 1].y, sin(a1) * profile[ring + 1].x)
			st.add_vertex(p00); st.add_vertex(p10); st.add_vertex(p11)
			st.add_vertex(p00); st.add_vertex(p11); st.add_vertex(p01)
	st.generate_normals()
	var mesh := st.commit()
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = mat
	parent.add_child(instance)
	return instance

func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, mat: Material, rot_y: float = 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = mat
	instance.position = pos
	instance.rotation.y = rot_y
	parent.add_child(instance)
	return instance

func _rod(parent: Node3D, node_name: String, a: Vector3, b: Vector3, radius: float, mat: Material, radial: int = 8) -> void:
	var delta := b - a
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = delta.length()
	mesh.radial_segments = radial
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = mat
	instance.position = (a + b) * 0.5
	instance.basis = Basis(Quaternion(Vector3.UP, delta.normalized()))
	parent.add_child(instance)

func _build_starship(root: Node3D, seg: int, lod: int, generation: int) -> void:
	var hull := _material(STEEL)
	var dark := _material(DARK_STEEL)
	var tile := _material(TILE, 0.15, 0.82)
	var metal := _material(METAL)
	var ship_heights := [50.3, 52.1, 52.0]
	var height_scale: float = ship_heights[generation] / 52.0
	# Public rounded envelope is 52 m x 9 m for V3; earlier values are reference estimates.
	var raw_profile: Array[Vector2] = [
		Vector2(4.05, 0.0), Vector2(4.48, 0.8), Vector2(4.5, 2.0),
		Vector2(4.5, 8.0), Vector2(4.5, 20.0), Vector2(4.5, 34.0),
		Vector2(4.48, 42.0), Vector2(4.35, 44.5), Vector2(3.9, 46.5),
		Vector2(3.1, 48.5), Vector2(2.0, 50.2), Vector2(0.35, 52.0)
	]
	var profile: Array[Vector2] = []
	for point in raw_profile:
		profile.append(Vector2(point.x, point.y * height_scale))
	if internal_systems_preview:
		_build_starship_internal_systems(root, seg, lod, height_scale)
	else:
		_lathe(root, profile, seg, hull, "Primary_pressure_hull")
		_lathe(root, [Vector2(4.53, 0.0), Vector2(4.53, 1.1), Vector2(4.43, 2.1)], seg, dark, "Aft_skirt")
		_lathe(root, [Vector2(4.54, 0.06), Vector2(4.54, 0.24)], seg, tile, "Aft_thermal_protection_band")
	# Four control surfaces remain independently pivoted; proportions are still photo-calibration targets.
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + PI / 4.0
		var radial := Vector3(cos(angle), 0, sin(angle))
		var pivot := Node3D.new()
		pivot.name = "Flap_pivot_%d" % i
		pivot.position = radial * 4.48 + Vector3.UP * ((43.5 if i < 2 else 3.1) * height_scale)
		pivot.rotation.y = -angle
		root.add_child(pivot)
		_box(pivot, "Flap_surface", Vector3(2.0, 0.22, 5.8 * height_scale), Vector3(0, 0, 2.4 * height_scale), dark)
		_rod(pivot, "Hinge_barrel", Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0), 0.12, metal)
	# Generation-specific aft flap actuation: V3 has one actuator with three motors per aft flap.
	if generation == 2:
		for flap in range(2):
			_box(root, "V3_aft_flap_actuator_%d" % flap, Vector3(0.42, 2.2, 0.55), Vector3(-2.1 + flap * 4.2, 4.0, -3.9), metal)
			for motor in range(3):
				_box(root, "V3_aft_flap_motor_%d_%d" % [flap, motor], Vector3(0.22, 0.48, 0.22), Vector3(-2.45 + flap * 4.2 + motor * 0.32, 4.8, -4.0), dark)
	else:
		for flap in range(2):
			for actuator in range(2):
				_box(root, "Legacy_aft_flap_actuator_%d_%d" % [flap, actuator], Vector3(0.28, 1.8, 0.38), Vector3(-2.0 + flap * 4.0 + actuator * 0.35, 3.7, -3.8), metal)
	# The six-engine ship cluster is a visual proxy: three sea-level and three vacuum bells.
	var engine_count := 6 if lod <= 1 else 3
	for i in range(engine_count):
		var slot := i % 3
		var angle := TAU * float(slot) / 3.0
		var is_vacuum := i >= 3
		var radius := 2.65 if is_vacuum else 1.45
		var engine := Node3D.new()
		engine.name = ("Raptor_VAC_" if is_vacuum else "Raptor_SL_") + "%02d" % i
		engine.position = Vector3(cos(angle) * radius, -0.15, sin(angle) * radius)
		root.add_child(engine)
		_lathe(engine, [Vector2(0.34, 0.0), Vector2(0.42, -0.35), Vector2(0.52, -1.1), Vector2(0.68 if is_vacuum else 0.58, -1.8)], max(8, seg >> 2), dark, "Raptor_bell_proxy")
	if generation < 2:
		_lathe(root, [Vector2(3.4, 0.25), Vector2(3.4, 1.2)], seg, dark, "Legacy_engine_shroud_proxy")
	else:
		# V3 has the revised aft layout and omits the previous individual engine shroud arrangement.
		_box(root, "V3_aft_service_interface_proxy", Vector3(4.8, 0.22, 0.7), Vector3(0, 2.3, -4.0), metal)
	# V3 docking drogues and transfer connections are separate inspectable fittings.
	if generation == 2:
		for i in range(4):
			var angle := TAU * float(i) / 4.0
			var direction := Vector3(cos(angle), 0, sin(angle))
			var start_point := direction * 4.42 + Vector3.UP * (28.0 * height_scale)
			var end_point := direction * 4.82 + Vector3.UP * (28.0 * height_scale)
			_rod(root, "V3_docking_drogue_%d" % i, start_point, end_point, 0.16, metal, 10)
			_box(root, "V3_propellant_transfer_cover_%d" % i, Vector3(0.36, 0.48, 0.5), direction * 4.48 + Vector3.UP * (26.5 * height_scale), dark)
		_box(root, "V3_enhanced_PEZ_actuator_proxy", Vector3(2.2, 0.5, 0.8), Vector3(0, 39.0 * height_scale, -4.1), metal)
	# A curved, gapped windward tile field replaces the former single flat-side strips.
	if lod <= 1:
		_build_curved_tps_field(root, height_scale, 24 if lod == 0 else 12, 12 if lod == 0 else 6, tile)

func _build_curved_tps_field(root: Node3D, height_scale: float, columns: int, rows: int, material: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var angle_start := PI * 0.5
	var angle_span := PI
	var y_start := 4.0 * height_scale
	var y_end := 43.0 * height_scale
	var radial_offset := 4.525
	var angular_gap := 0.009
	var vertical_gap := 0.12 * height_scale
	for row in range(rows):
		var y0 := lerpf(y_start, y_end, float(row) / rows) + vertical_gap * 0.5
		var y1 := lerpf(y_start, y_end, float(row + 1) / rows) - vertical_gap * 0.5
		for column in range(columns):
			var a0 := angle_start + angle_span * float(column) / columns + angular_gap * 0.5
			var a1 := angle_start + angle_span * float(column + 1) / columns - angular_gap * 0.5
			var p00 := Vector3(cos(a0) * radial_offset, y0, sin(a0) * radial_offset)
			var p01 := Vector3(cos(a1) * radial_offset, y0, sin(a1) * radial_offset)
			var p10 := Vector3(cos(a0) * radial_offset, y1, sin(a0) * radial_offset)
			var p11 := Vector3(cos(a1) * radial_offset, y1, sin(a1) * radial_offset)
			var u0 := float(column) / columns
			var u1 := float(column + 1) / columns
			var v0 := float(row) / rows
			var v1 := float(row + 1) / rows
			st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
			st.set_uv(Vector2(u0, v1)); st.add_vertex(p10)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
			st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
			st.set_uv(Vector2(u1, v0)); st.add_vertex(p01)
	st.generate_normals()
	var tile_mesh := st.commit()
	var tile_field := MeshInstance3D.new()
	tile_field.name = "Starship_TPS_curved_tile_field_%d_by_%d" % [columns, rows]
	tile_field.mesh = tile_mesh
	tile_field.material_override = material
	root.add_child(tile_field)


func _build_starship_internal_systems(root: Node3D, seg: int, lod: int, height_scale: float) -> void:
	var tank_shell := _material(Color(0.48, 0.55, 0.59), 0.72, 0.38)
	var bulkhead := _material(Color(0.22, 0.27, 0.3), 0.82, 0.34)
	var pipe_material := _material(Color(0.72, 0.75, 0.76), 0.68, 0.3)
	var support_material := _material(Color(0.32, 0.37, 0.4), 0.75, 0.46)
	# Two generic pressure-vessel volumes and common bulkhead: proportions are intentionally schematic.
	var aft_profile: Array[Vector2] = [
		Vector2(0.2, 3.0), Vector2(1.8, 3.1), Vector2(3.0, 3.6), Vector2(3.65, 4.5),
		Vector2(3.72, 5.2), Vector2(3.72, 19.0), Vector2(3.65, 20.0), Vector2(3.0, 20.9),
		Vector2(1.8, 21.4), Vector2(0.2, 21.5)
	]
	var forward_profile: Array[Vector2] = [
		Vector2(0.2, 22.0), Vector2(1.8, 22.1), Vector2(3.0, 22.7), Vector2(3.65, 23.5),
		Vector2(3.72, 24.2), Vector2(3.72, 39.2), Vector2(3.6, 40.2), Vector2(2.8, 41.1),
		Vector2(1.5, 41.8), Vector2(0.2, 42.0)
	]
	var scaled_aft: Array[Vector2] = []
	var scaled_forward: Array[Vector2] = []
	for point in aft_profile:
		scaled_aft.append(Vector2(point.x, point.y * height_scale))
	for point in forward_profile:
		scaled_forward.append(Vector2(point.x, point.y * height_scale))
	_lathe(root, scaled_aft, seg, tank_shell, "Internal_main_tank_volume_A")
	_lathe(root, scaled_forward, seg, tank_shell, "Internal_main_tank_volume_B")
	_lathe(root, [Vector2(0.2, 21.35 * height_scale), Vector2(3.55, 21.35 * height_scale), Vector2(3.72, 21.55 * height_scale)], seg, bulkhead, "Internal_common_bulkhead_proxy")
	_lathe(root, [Vector2(3.73, 4.8 * height_scale), Vector2(3.78, 5.0 * height_scale)], seg, bulkhead, "Aft_tank_support_ring")
	_lathe(root, [Vector2(3.73, 39.0 * height_scale), Vector2(3.78, 39.2 * height_scale)], seg, bulkhead, "Forward_tank_support_ring")
	if lod <= 1:
		for i in range(8):
			var angle := TAU * float(i) / 8.0
			var radial := Vector3(cos(angle), 0.0, sin(angle))
			_rod(root, "Longitudinal_internal_stringer_%02d" % i, radial * 3.68 + Vector3.UP * (5.0 * height_scale), radial * 3.68 + Vector3.UP * (39.0 * height_scale), 0.055, support_material, 6)
		for i in range(4):
			var angle := TAU * float(i) / 4.0
			var pos := Vector3(cos(angle) * 2.45, 44.0 * height_scale, sin(angle) * 2.45)
			var copv := CylinderMesh.new()
			copv.top_radius = 0.34
			copv.bottom_radius = 0.34
			copv.height = 3.8
			copv.radial_segments = 12
			var copv_node := MeshInstance3D.new()
			copv_node.name = "COPV_study_proxy_%02d" % i
			copv_node.mesh = copv
			copv_node.material_override = bulkhead
			copv_node.position = pos
			root.add_child(copv_node)
		for side in [-1.0, 1.0]:
			_rod(root, "Main_feed_trunk_%s" % str(side), Vector3(side * 1.25, 20.0 * height_scale, 0), Vector3(side * 1.25, 1.0, 0), 0.11, pipe_material, 10)
			_rod(root, "Forward_vent_and_fill_line_%s" % str(side), Vector3(side * 1.8, 39.0 * height_scale, 0), Vector3(side * 1.8, 23.0 * height_scale, 0), 0.075, pipe_material, 8)

func _build_booster(root: Node3D, seg: int, lod: int, generation: int) -> void:
	if internal_systems_preview:
		_build_booster_internal_systems(root, seg, lod, generation)
		return
	var steel := _material(STEEL)
	var dark := _material(DARK_STEEL)
	var metal := _material(METAL)
	# 72 m x 9 m is the current rounded public Super Heavy envelope; detailed profile remains estimated.
	var profile: Array[Vector2] = [
		Vector2(4.45, 0.0), Vector2(4.5, 1.0), Vector2(4.5, 8.0),
		Vector2(4.5, 25.0), Vector2(4.5, 44.0), Vector2(4.5, 61.0),
		Vector2(4.48, 65.0), Vector2(4.25, 67.0), Vector2(3.7, 69.0),
		Vector2(2.2, 71.0), Vector2(0.3, 72.0)
	]
	_lathe(root, profile, seg, steel, "Booster_primary_tank_shell")
	_lathe(root, [Vector2(4.53, 0), Vector2(4.53, 1.8)], seg, dark, "Aft_thrust_skirt")
	for y in [8.0, 25.0, 44.0, 61.0]:
		_lathe(root, [Vector2(4.515, y - 0.055), Vector2(4.515, y + 0.055)], seg, metal, "Circumferential_weld")
	# Earlier boosters retain four-fin study geometry; V3 uses three larger, lower, re-clocked fins.
	var fin_count := 3 if generation == 4 else 4
	var fin_y := 57.0 if generation == 4 else 58.5
	var fin_width := 3.2 if generation == 4 else 2.8
	var fin_length := 3.9 if generation == 4 else 3.4
	for i in range(fin_count):
		var angle := TAU * float(i) / fin_count
		var pivot := Node3D.new()
		pivot.name = ("V3" if generation == 4 else "Legacy") + "_grid_fin_pivot_%d" % i
		pivot.position = Vector3(cos(angle) * 4.48, fin_y, sin(angle) * 4.48)
		pivot.rotation.y = -angle
		root.add_child(pivot)
		_box(pivot, "Grid_fin_frame", Vector3(fin_width, 0.24, fin_length), Vector3(0, 0, fin_length * 0.49), dark)
		if lod <= 1:
			for bar in range(5):
				var z := 0.3 + bar * (fin_length - 0.6) / 4.0
				_rod(pivot, "Lattice_long_%d" % bar, Vector3(-fin_width * 0.45, 0, z), Vector3(fin_width * 0.45, 0, z), 0.045, metal, 6)
				var x := -fin_width * 0.45 + bar * fin_width * 0.9 / 4.0
				_rod(pivot, "Lattice_cross_%d" % bar, Vector3(x, 0, 0.2), Vector3(x, 0, fin_length - 0.2), 0.045, metal, 6)
		if generation == 4:
			_box(root, "V3_grid_fin_catch_point_%d" % i, Vector3(0.45, 0.55, 0.7), Vector3(cos(angle) * 4.72, fin_y, sin(angle) * 4.72), metal)
	# 33-engine arrangement proxy: 13 centre-group positions and 20 outer-ring positions.
	_lathe(root, [Vector2(4.56, 0.2), Vector2(4.56, 2.0)], seg, dark, "Engine_bay_ring")
	var engines := 33 if lod == 0 else (13 if lod == 1 else 3)
	for i in range(engines):
		var centre_group := i < 13
		var slot := i if centre_group else i - 13
		var ring_count := 13 if centre_group else 20
		var angle := TAU * float(slot) / ring_count
		var radius := 1.65 if centre_group else 3.05
		var engine := Node3D.new()
		engine.name = ("Centre_Raptor_" if centre_group else "Outer_Raptor_") + "%02d" % i
		engine.position = Vector3(cos(angle) * radius, 0.15, sin(angle) * radius)
		root.add_child(engine)
		_lathe(engine, [Vector2(0.25, 0), Vector2(0.32, -0.3), Vector2(0.48, -1.0), Vector2(0.62, -1.6)], max(8, seg >> 3), dark, "Raptor_bell_proxy")
	if generation == 4:
		_lathe(root, [Vector2(4.5, 65.4), Vector2(4.5, 66.8)], seg, metal, "V3_integrated_hot_stage_interface")
	else:
		_lathe(root, [Vector2(4.5, 65.0), Vector2(4.5, 67.0)], seg, dark, "Legacy_vented_interstage_proxy")
		if lod <= 1:
			for vent in range(12):
				var angle := TAU * float(vent) / 12.0
				_box(root, "Legacy_interstage_vent_%02d" % vent, Vector3(0.32, 1.1, 0.18), Vector3(cos(angle) * 4.48, 66.0, sin(angle) * 4.48), metal, -angle)


func _build_booster_internal_systems(root: Node3D, seg: int, lod: int, generation: int) -> void:
	# Sectioned engineering-study view. No complete public dimensioned internal arrangement exists;
	# tank proportions, plumbing routes and structural details below are deliberately schematic.
	var tank_material := _material(Color(0.46, 0.53, 0.57), 0.72, 0.4)
	var bulkhead_material := _material(Color(0.22, 0.27, 0.3), 0.82, 0.36)
	var structure_material := _material(Color(0.34, 0.39, 0.42), 0.78, 0.44)
	var pipe_material := _material(Color(0.72, 0.76, 0.78), 0.68, 0.3)
	var engine_material := _material(Color(0.17, 0.2, 0.23), 0.78, 0.34)
	# Separate tank barrels and domed ends are display volumes, not fluid-capacity geometry.
	_lathe(root, [Vector2(0.25, 4.0), Vector2(2.0, 4.2), Vector2(3.45, 5.0), Vector2(3.72, 6.0), Vector2(3.72, 29.0), Vector2(3.55, 30.2), Vector2(2.2, 31.1), Vector2(0.25, 31.4)], seg, tank_material, "Internal_forward_tank_volume_proxy")
	_lathe(root, [Vector2(0.25, 32.0), Vector2(2.0, 32.2), Vector2(3.45, 33.0), Vector2(3.72, 34.0), Vector2(3.72, 61.0), Vector2(3.55, 62.2), Vector2(2.2, 63.1), Vector2(0.25, 63.4)], seg, tank_material, "Internal_aft_tank_volume_proxy")
	_lathe(root, [Vector2(0.2, 31.25), Vector2(3.55, 31.25), Vector2(3.72, 31.55)], seg, bulkhead_material, "Internal_intertank_bulkhead_proxy")
	_lathe(root, [Vector2(3.73, 5.7), Vector2(3.79, 6.0)], seg, structure_material, "Forward_tank_support_ring_proxy")
	_lathe(root, [Vector2(3.73, 61.8), Vector2(3.79, 62.1)], seg, structure_material, "Aft_tank_support_ring_proxy")
	_lathe(root, [Vector2(4.1, 0.8), Vector2(4.1, 2.0)], seg, structure_material, "Thrust_puck_ring_proxy")
	_lathe(root, [Vector2(4.5, 2.0), Vector2(4.5, 3.8)], seg, structure_material, "Aft_thrust_structure_proxy")
	if lod <= 1:
		for i in range(12):
			var angle := TAU * float(i) / 12.0
			var radial := Vector3(cos(angle), 0.0, sin(angle))
			_rod(root, "Longitudinal_load_path_proxy_%02d" % i, radial * 3.62 + Vector3.UP * 6.0, radial * 3.62 + Vector3.UP * 61.5, 0.065, structure_material, 6)
		for side in [-1.0, 1.0]:
			_rod(root, "Propellant_feed_trunk_proxy_%s" % str(side), Vector3(side * 1.35, 31.0, 0.0), Vector3(side * 1.35, 3.2, 0.0), 0.13, pipe_material, 10)
			_rod(root, "Tank_vent_line_proxy_%s" % str(side), Vector3(side * 1.9, 61.0, 0.0), Vector3(side * 1.9, 33.0, 0.0), 0.075, pipe_material, 8)
		for engine_index in range(33):
			var centre_group := engine_index < 13
			var slot := engine_index if centre_group else engine_index - 13
			var ring_count := 13 if centre_group else 20
			var angle := TAU * float(slot) / float(ring_count)
			var radius := 1.55 if centre_group else 3.0
			var engine_mount := Node3D.new()
			engine_mount.name = "%s_engine_mount_proxy_%02d" % ["Centre" if centre_group else "Outer", engine_index]
			engine_mount.position = Vector3(cos(angle) * radius, 1.2, sin(angle) * radius)
			root.add_child(engine_mount)
			_lathe(engine_mount, [Vector2(0.46, -0.2), Vector2(0.5, 0.0), Vector2(0.46, 0.2)], 12, structure_material, "Engine_interface_ring")
			_lathe(engine_mount, [Vector2(0.22, 0.0), Vector2(0.34, -0.35), Vector2(0.48, -1.0), Vector2(0.6, -1.6)], 12, engine_material, "Raptor_engine_envelope_proxy")
		if generation == 4:
			_lathe(root, [Vector2(4.42, 65.0), Vector2(4.42, 66.4)], seg, structure_material, "Integrated_hot_stage_interface_internal_proxy")
		else:
			_lathe(root, [Vector2(4.42, 65.0), Vector2(4.42, 67.0)], seg, bulkhead_material, "Legacy_interstage_interface_internal_proxy")
		# COPVs are intentionally not placed: publicly available imagery does not establish a reliable
		# complete booster COPV count, location and generation-specific arrangement.
