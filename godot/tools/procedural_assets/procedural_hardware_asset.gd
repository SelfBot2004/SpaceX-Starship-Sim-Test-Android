@tool
extends Node3D
class_name ProceduralHardwareAsset

## Modular first-pass Raptor / tower blockouts. Geometry is visual scaffolding, not certified engineering data.
enum HardwareKind { RAPTOR_ENGINE, MECHAZILLA_TOWER }
@export var hardware_kind: HardwareKind = HardwareKind.RAPTOR_ENGINE:
	set(value):
		hardware_kind = value
		if is_inside_tree(): rebuild()
enum EngineVariant { RAPTOR_2_SEA_LEVEL, RAPTOR_2_VACUUM, RAPTOR_3_SEA_LEVEL, RAPTOR_3_VACUUM }
@export var engine_variant: EngineVariant = EngineVariant.RAPTOR_3_SEA_LEVEL:
	set(value):
		engine_variant = value
		if is_inside_tree(): rebuild()
@export var generate_all_lods := true:
	set(value):
		generate_all_lods = value
		if is_inside_tree(): rebuild()
@export_range(8, 96, 1) var radial_segments := 32
@export_range(35.0, 112.0, 0.5) var carriage_height := 88.0:
	set(value):
		carriage_height = value
		if is_inside_tree(): rebuild()
@export_range(-35.0, 35.0, 0.5) var chopstick_angle_degrees := 0.0:
	set(value):
		chopstick_angle_degrees = value
		if is_inside_tree(): rebuild()

const LOD_BEGIN := [0.0, 120.0, 300.0, 700.0, 1500.0]
const LOD_END := [120.0, 300.0, 700.0, 1500.0, 3500.0]
const STEEL := Color(0.58, 0.62, 0.65)
const DARK := Color(0.16, 0.19, 0.22)
const HOT := Color(0.29, 0.32, 0.35)
const YELLOW := Color(0.82, 0.62, 0.18)

func _ready() -> void:
	rebuild()

func _mat(c: Color, metallic := 0.65) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metallic
	m.roughness = 0.48
	return m

func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, mat: Material, rot := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	node.rotation.y = rot
	parent.add_child(node)

func _cylinder(parent: Node3D, name: String, radius: float, height: float, pos: Vector3, mat: Material, sides: int) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.82
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	parent.add_child(node)

func _beam(parent: Node3D, name: String, a: Vector3, b: Vector3, width: float, mat: Material) -> void:
	var d := b - a
	var mesh := CylinderMesh.new()
	mesh.top_radius = width
	mesh.bottom_radius = width
	mesh.height = d.length()
	mesh.radial_segments = 6
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = mat
	node.position = (a + b) * 0.5
	node.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
	parent.add_child(node)

func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var tiers := 5 if generate_all_lods else 1
	for lod in range(tiers):
		var tier := Node3D.new()
		tier.name = "LOD%d" % lod
		add_child(tier)
		if hardware_kind == HardwareKind.RAPTOR_ENGINE:
			_build_raptor(tier, lod)
		else:
			_build_tower(tier, lod)
		_apply_lod_ranges(tier, lod)
		if Engine.is_editor_hint():
			_assign_owner_recursive(tier, get_tree().edited_scene_root)

func _assign_owner_recursive(node: Node, scene_root: Node) -> void:
	node.owner = scene_root
	for child in node.get_children():
		_assign_owner_recursive(child, scene_root)

func _apply_lod_ranges(node: Node, lod: int) -> void:
	if node is GeometryInstance3D:
		node.visibility_range_begin = LOD_BEGIN[lod] if generate_all_lods else 0.0
		node.visibility_range_end = LOD_END[lod] if generate_all_lods else 100000.0
	for child in node.get_children():
		_apply_lod_ranges(child, lod)

func _lathe(parent: Node3D, profile: Array[Vector2], segments: int, mat: Material, node_name: String) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var descending := profile[profile.size() - 1].y < profile[0].y
	for ring in range(profile.size() - 1):
		for side in range(segments):
			var u0 := float(side) / float(segments)
			var u1 := float(side + 1) / float(segments)
			var a0 := TAU * u0
			var a1 := TAU * u1
			var p00 := Vector3(cos(a0) * profile[ring].x, profile[ring].y, sin(a0) * profile[ring].x)
			var p01 := Vector3(cos(a1) * profile[ring].x, profile[ring].y, sin(a1) * profile[ring].x)
			var p10 := Vector3(cos(a0) * profile[ring + 1].x, profile[ring + 1].y, sin(a0) * profile[ring + 1].x)
			var p11 := Vector3(cos(a1) * profile[ring + 1].x, profile[ring + 1].y, sin(a1) * profile[ring + 1].x)
			var v0 := float(ring) / float(profile.size() - 1)
			var v1 := float(ring + 1) / float(profile.size() - 1)
			if descending:
				st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
				st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
				st.set_uv(Vector2(u0, v1)); st.add_vertex(p10)
				st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
				st.set_uv(Vector2(u1, v0)); st.add_vertex(p01)
				st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
			else:
				st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
				st.set_uv(Vector2(u0, v1)); st.add_vertex(p10)
				st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
				st.set_uv(Vector2(u0, v0)); st.add_vertex(p00)
				st.set_uv(Vector2(u1, v1)); st.add_vertex(p11)
				st.set_uv(Vector2(u1, v0)); st.add_vertex(p01)
	st.generate_normals()
	var mesh := st.commit()
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = mat
	parent.add_child(instance)
	return instance

func _build_raptor(root: Node3D, lod: int) -> void:
	var steel := _mat(STEEL)
	var dark := _mat(DARK)
	var hot := _mat(HOT)
	var is_vacuum := engine_variant == EngineVariant.RAPTOR_2_VACUUM or engine_variant == EngineVariant.RAPTOR_3_VACUUM
	var is_raptor_3 := engine_variant == EngineVariant.RAPTOR_3_SEA_LEVEL or engine_variant == EngineVariant.RAPTOR_3_VACUUM
	var exit_radius := 1.08 if is_vacuum else 0.72
	var exit_y := -2.45 if is_vacuum else -1.75
	# Axisymmetric chamber, throat and bell profile; dimensions are visual study values, not released engine drawings.
	_cylinder(root, "Combustion_chamber", 0.42, 0.95, Vector3(0, 0.35, 0), steel, max(8, radial_segments >> lod))
	_lathe(root, [Vector2(0.42, 0.82), Vector2(0.38, 0.48), Vector2(0.27, 0.05), Vector2(0.24, -0.22), Vector2(0.32, -0.55), Vector2(exit_radius, exit_y)], max(12, radial_segments >> lod), dark, "Regenerative_nozzle_bell")
	_cylinder(root, "Injector_head", 0.46, 0.16, Vector3(0, 0.92, 0), hot, max(8, radial_segments >> lod))
	if not is_raptor_3:
		_box(root, "External_turbopump_module_proxy", Vector3(0.72, 0.58, 0.62), Vector3(0.58, 0.55, 0), steel)
		_box(root, "External_valve_module_proxy", Vector3(0.38, 0.34, 0.48), Vector3(-0.55, 0.62, 0.12), dark)
	else:
		# Raptor 3's externally simplified appearance is represented by integrated protected service surfaces.
		_cylinder(root, "Integrated_controller_housing_proxy", 0.5, 0.22, Vector3(0, 0.88, 0), hot, max(12, radial_segments >> lod))
	# Simplified turbomachinery / preburner study modules. Their positions and proportions are
	# intentionally schematic; public exterior imagery does not define a complete internal layout.
	if lod <= 1:
		var turbomachinery := Node3D.new()
		turbomachinery.name = "Turbomachinery_layout_study"
		root.add_child(turbomachinery)
		for side in [-1.0, 1.0]:
			var side_label := "oxidizer" if side < 0.0 else "fuel"
			_cylinder(turbomachinery, "Turbopump_%s_housing_proxy" % side_label, 0.27, 0.72, Vector3(side * 0.62, 0.52, 0.0), steel, 12, Vector3(0, 0, PI / 2.0))
			_cylinder(turbomachinery, "Preburner_%s_proxy" % side_label, 0.2, 0.38, Vector3(side * 0.45, 1.02, 0.0), hot, 10)
			_beam(turbomachinery, "Turbopump_%s_drive_shaft_proxy" % side_label, Vector3(side * 0.2, 0.48, 0.0), Vector3(side * 0.92, 0.48, 0.0), 0.07, dark)
		_cylinder(turbomachinery, "Main_injector_dome_proxy", 0.48, 0.18, Vector3(0, 0.94, 0), steel, 16)
		_cylinder(turbomachinery, "Combustion_chamber_jacket_proxy", 0.46, 0.76, Vector3(0, 0.34, 0), hot, 24)
	if lod <= 2:
		for i in range(6):
			var a := TAU * float(i) / 6.0
			var start := Vector3(cos(a) * 0.4, 0.6, sin(a) * 0.4)
			var finish := Vector3(cos(a) * 0.68, -0.12, sin(a) * 0.68)
			_beam(root, "Chamber_pipe_%d" % i, start, finish, 0.045, steel)
		_cylinder(root, "Gimbal_outer_ring", 0.86, 0.12, Vector3(0, -0.12, 0), hot, max(12, radial_segments >> lod))
		_beam(root, "Gimbal_trunnion_left", Vector3(-0.9, -0.12, 0), Vector3(-1.15, -0.12, 0), 0.09, steel)
		_beam(root, "Gimbal_trunnion_right", Vector3(0.9, -0.12, 0), Vector3(1.15, -0.12, 0), 0.09, steel)
	if lod == 0:
		for i in range(12):
			var a := TAU * float(i) / 12.0
			_beam(root, "Nozzle_stiffener_%02d" % i, Vector3(cos(a) * 0.42, -0.55, sin(a) * 0.42), Vector3(cos(a) * exit_radius, exit_y, sin(a) * exit_radius), 0.025, steel)

func _build_tower(root: Node3D, lod: int) -> void:
	var steel := _mat(STEEL)
	var dark := _mat(DARK)
	var safety := _mat(YELLOW, 0.35)
	var half := 6.0
	var height := 145.0
	var corners := [Vector3(-half, 0, -half), Vector3(half, 0, -half), Vector3(half, 0, half), Vector3(-half, 0, half)]
	for i in range(4):
		var p := corners[i]
		_beam(root, "Tower_leg_%d" % i, p, p + Vector3(0, height, 0), 0.42, steel)
		_beam(root, "Tower_foot_%d" % i, p + Vector3(-1, 0, 0), p + Vector3(1, 0, 0), 0.6, dark)
	var floors := 5 if lod < 3 else 2
	for floor_index in range(floors + 1):
		var y := height * float(floor_index) / floors
		for i in range(4):
			_beam(root, "Cross_member_%d_%d" % [floor_index, i], corners[i] + Vector3(0, y, 0), corners[(i + 1) % 4] + Vector3(0, y, 0), 0.18, steel)
			if floor_index < floors and lod <= 2:
				var next_y := height * float(floor_index + 1) / floors
				_beam(root, "X_brace_A_%d_%d" % [floor_index, i], corners[i] + Vector3(0, y, 0), corners[(i + 1) % 4] + Vector3(0, next_y, 0), 0.11, dark)
				_beam(root, "X_brace_B_%d_%d" % [floor_index, i], corners[(i + 1) % 4] + Vector3(0, y, 0), corners[i] + Vector3(0, next_y, 0), 0.11, dark)
	# Carriage, chopsticks and catch pads are separate visual articulation groups.
	# These are inspectable transforms, not a constrained multibody or cable-drive simulation.
	for rail_side in [-1.0, 1.0]:
		_beam(root, "Carriage_guide_rail_%s" % str(rail_side), Vector3(rail_side * 6.7, 22.0, -3.2), Vector3(rail_side * 6.7, 132.0, -3.2), 0.34, dark)
		_beam(root, "Carriage_roller_track_%s" % str(rail_side), Vector3(rail_side * 7.15, 22.0, -2.7), Vector3(rail_side * 7.15, 132.0, -2.7), 0.12, safety)
	var carriage := Node3D.new()
	carriage.name = "Carriage_moving_group"
	carriage.position.y = carriage_height
	root.add_child(carriage)
	_box(carriage, "Carriage_crosshead", Vector3(15.0, 5.0, 4.0), Vector3(0, 0, 0), dark)
	_box(carriage, "Carriage_left_roller_block", Vector3(2.0, 6.0, 4.8), Vector3(-6.7, 0, -3.0), steel)
	_box(carriage, "Carriage_right_roller_block", Vector3(2.0, 6.0, 4.8), Vector3(6.7, 0, -3.0), steel)
	for side in [-1.0, 1.0]:
		var stick_pivot := Node3D.new()
		stick_pivot.name = "Chopstick_%s_rotation_pivot" % ("left" if side < 0.0 else "right")
		stick_pivot.position = Vector3(side * 7.0, 2.0, -2.0)
		stick_pivot.rotation.y = deg_to_rad(chopstick_angle_degrees * side)
		carriage.add_child(stick_pivot)
		_box(stick_pivot, "Chopstick_beam", Vector3(3.0, 3.0, 32.0), Vector3(0, 0, -16.0), steel)
		_box(stick_pivot, "Catch_contact_pad", Vector3(3.4, 1.2, 4.0), Vector3(0, 0, -32.0), safety)
		_box(stick_pivot, "Contact_pad_backing", Vector3(3.8, 1.6, 4.4), Vector3(0, -0.2, -32.0), dark)
	if lod <= 1:
		_box(root, "Service_elevator", Vector3(4.0, 8.0, 4.0), Vector3(7.5, 48.0, 0), dark)
		_box(root, "Cable_and_pipe_rack", Vector3(1.1, 92.0, 1.4), Vector3(-7.0, 65.0, 4.0), safety)
		for side in [-1.0, 1.0]:
			_beam(root, "Carriage_cable_run_%s" % str(side), Vector3(side * 5.8, 24.0, 3.0), Vector3(side * 5.8, 128.0, 3.0), 0.07, steel)
