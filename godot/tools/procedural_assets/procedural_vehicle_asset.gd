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
@export_range(8, 128, 1) var preview_segments: int = 48:
	set(value):
		preview_segments = value
		if is_inside_tree(): rebuild()
@export var generate_all_lods := true:
	set(value):
		generate_all_lods = value
		if is_inside_tree(): rebuild()
@export var auto_rebuild := true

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
			_build_starship(holder, segments, lod)
		else:
			_build_booster(holder, segments, lod)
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

func _build_starship(root: Node3D, seg: int, lod: int) -> void:
	var hull := _material(STEEL)
	var dark := _material(DARK_STEEL)
	var tile := _material(TILE, 0.15, 0.82)
	var metal := _material(METAL)
	# 52 m / 9 m public V3 envelope; nose profile is a controllable reconstruction.
	var profile: Array[Vector2] = [
		Vector2(4.05, 0.0), Vector2(4.48, 0.8), Vector2(4.5, 2.0),
		Vector2(4.5, 8.0), Vector2(4.5, 20.0), Vector2(4.5, 34.0),
		Vector2(4.48, 42.0), Vector2(4.35, 44.5), Vector2(3.9, 46.5),
		Vector2(3.1, 48.5), Vector2(2.0, 50.2), Vector2(0.35, 52.0)
	]
	_lathe(root, profile, seg, hull, "Primary_pressure_hull")
	# Aft skirt and heat-shield annulus are separate replaceable parts.
	_lathe(root, [Vector2(4.53, 0.0), Vector2(4.53, 1.1), Vector2(4.43, 2.1)], seg, dark, "Aft_skirt")
	_lathe(root, [Vector2(4.54, 0.06), Vector2(4.54, 0.24)], seg, tile, "Aft_thermal_protection_band")
	# Four flap pivots remain separate nodes for later articulation/actuator binding.
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + PI / 4.0
		var radial := Vector3(cos(angle), 0, sin(angle))
		var pivot := Node3D.new()
		pivot.name = "Flap_pivot_%d" % i
		pivot.position = radial * 4.48 + Vector3.UP * (43.5 if i < 2 else 3.1)
		pivot.rotation.y = -angle
		root.add_child(pivot)
		_box(pivot, "Flap_surface", Vector3(2.0, 0.22, 5.8), Vector3(0, 0, 2.4), dark)
		_rod(pivot, "Hinge_barrel", Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0), 0.12, metal)
	# Engines are deliberately simplified visual placeholders; group 03 will replace them.
	var engine_count := 6 if lod <= 1 else 3
	for i in range(engine_count):
		var angle := TAU * float(i) / engine_count
		var radius := 1.65 if i > 2 else 2.65
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		var engine := Node3D.new()
		engine.name = "Engine_mount_%02d" % i
		engine.position = Vector3(x, -0.15, z)
		root.add_child(engine)
		_lathe(engine, [Vector2(0.34, 0.0), Vector2(0.42, -0.35), Vector2(0.52, -1.1), Vector2(0.68, -1.8)], max(8, seg >> 2), dark, "Raptor_bell_proxy")
	# Tile-field panels are modular patches, not a painted black half-cylinder.
	if lod <= 1:
		for row in range(8):
			var y := 5.0 + row * 4.0
			_box(root, "TPS_patch_%02d" % row, Vector3(0.045, 3.65, 7.8), Vector3(-4.49, y, 0), tile)

func _build_booster(root: Node3D, seg: int, lod: int) -> void:
	var steel := _material(STEEL)
	var dark := _material(DARK_STEEL)
	var metal := _material(METAL)
	# Booster height and internal tank transitions are provisional photo-reconstruction values.
	var profile: Array[Vector2] = [
		Vector2(4.45, 0.0), Vector2(4.5, 1.0), Vector2(4.5, 8.0),
		Vector2(4.5, 25.0), Vector2(4.5, 44.0), Vector2(4.5, 61.0),
		Vector2(4.48, 65.0), Vector2(4.25, 67.0), Vector2(3.7, 69.0),
		Vector2(2.2, 71.0), Vector2(0.3, 72.0)
	]
	_lathe(root, profile, seg, steel, "Booster_primary_tank_shell")
	_lathe(root, [Vector2(4.53, 0), Vector2(4.53, 1.8)], seg, dark, "Aft_thrust_skirt")
	# Tank separation and barrel weld bands remain independent visual parts.
	for y in [8.0, 25.0, 44.0, 61.0]:
		_lathe(root, [Vector2(4.515, y - 0.055), Vector2(4.515, y + 0.055)], seg, metal, "Circumferential_weld")
	# Three-fin V3 configuration; earlier booster variants need separate config assets.
	for i in range(3):
		var angle := TAU * float(i) / 3.0
		var pivot := Node3D.new()
		pivot.name = "V3_grid_fin_pivot_%d" % i
		pivot.position = Vector3(cos(angle) * 4.48, 57.0, sin(angle) * 4.48)
		pivot.rotation.y = -angle
		root.add_child(pivot)
		_box(pivot, "Grid_fin_frame", Vector3(3.0, 0.24, 3.7), Vector3(0, 0, 1.8), dark)
		if lod <= 1:
			for bar in range(5):
				var z := 0.35 + bar * 0.7
				_rod(pivot, "Lattice_long_%d" % bar, Vector3(-1.35, 0, z), Vector3(1.35, 0, z), 0.045, metal, 6)
				_rod(pivot, "Lattice_cross_%d" % bar, Vector3(-1.35 + bar * 0.67, 0, 0.25), Vector3(-1.35 + bar * 0.67, 0, 3.35), 0.045, metal, 6)
	# Engine-bay ring and engine bells; no physics or thrust simulation is embedded here.
	_lathe(root, [Vector2(4.56, 0.2), Vector2(4.56, 2.0)], seg, dark, "Engine_bay_ring")
	var engines := 33 if lod == 0 else (13 if lod == 1 else 3)
	for i in range(engines):
		var angle := TAU * float(i) / engines
		var r := 2.7 if i % 3 == 0 else 1.55
		var engine := Node3D.new()
		engine.name = "Engine_mount_%02d" % i
		engine.position = Vector3(cos(angle) * r, 0.15, sin(angle) * r)
		root.add_child(engine)
		_lathe(engine, [Vector2(0.25, 0), Vector2(0.32, -0.3), Vector2(0.48, -1.0), Vector2(0.62, -1.6)], max(8, seg >> 3), dark, "Raptor_bell_proxy")
	# Integrated V3 hot-stage deck is structurally distinct from older interstage variants.
	_lathe(root, [Vector2(4.5, 65.4), Vector2(4.5, 66.8)], seg, metal, "Integrated_hot_stage_interface")
