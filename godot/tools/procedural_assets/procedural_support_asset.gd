@tool
extends Node3D
class_name ProceduralSupportAsset

## Generic, clearly-labelled blockout families for support equipment and special vehicles.
enum SupportKind { TRANSPORTER, BARGE, HANGAR, SATELLITE, HLS_LANDER, INSPECTION_STAND }
@export var support_kind: SupportKind = SupportKind.TRANSPORTER:
	set(value):
		support_kind = value
		if is_inside_tree(): rebuild()
@export var detail_level := 1:
	set(value):
		detail_level = clampi(value, 0, 3)
		if is_inside_tree(): rebuild()

const STEEL := Color(0.45, 0.5, 0.54)
const DARK := Color(0.14, 0.17, 0.2)
const PAINT := Color(0.72, 0.58, 0.26)
const DECK := Color(0.28, 0.31, 0.33)
const SOLAR := Color(0.055, 0.12, 0.22)

func _ready() -> void:
	rebuild()

func _mat(c: Color, metallic := 0.55, roughness := 0.62) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metallic
	m.roughness = roughness
	return m

func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, mat: Material, rot := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var n := MeshInstance3D.new()
	n.name = name
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	n.rotation.y = rot
	parent.add_child(n)

func _cylinder(parent: Node3D, name: String, radius: float, height: float, pos: Vector3, mat: Material, sides := 24, rotation := Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	var n := MeshInstance3D.new()
	n.name = name
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	n.rotation = rotation
	parent.add_child(n)

func _beam(parent: Node3D, name: String, a: Vector3, b: Vector3, width: float, mat: Material) -> void:
	var d := b - a
	var mesh := CylinderMesh.new()
	mesh.top_radius = width
	mesh.bottom_radius = width
	mesh.height = d.length()
	mesh.radial_segments = 8 if detail_level <= 1 else 5
	var n := MeshInstance3D.new()
	n.name = name
	n.mesh = mesh
	n.material_override = mat
	n.position = (a + b) * 0.5
	n.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
	parent.add_child(n)

func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var steel := _mat(STEEL)
	var dark := _mat(DARK)
	var paint := _mat(PAINT, 0.25)
	var deck := _mat(DECK, 0.1)
	match support_kind:
		SupportKind.TRANSPORTER:
			_build_transporter(steel, dark, paint)
		SupportKind.BARGE:
			_build_barge(steel, dark, deck, paint)
		SupportKind.HANGAR:
			_build_hangar(steel, dark, paint)
		SupportKind.SATELLITE:
			_build_satellite(steel, dark)
		SupportKind.HLS_LANDER:
			_build_hls(steel, dark, paint)
		SupportKind.INSPECTION_STAND:
			_build_inspection_stand(steel, dark, paint)

func _build_transporter(steel: Material, dark: Material, paint: Material) -> void:
	_box(self, "Heavy_transporter_main_chassis", Vector3(7.0, 1.6, 34.0), Vector3(0, 2.0, 0), dark)
	_box(self, "Vehicle_support_deck", Vector3(7.5, 0.45, 34.5), Vector3(0, 3.0, 0), steel)
	for side in [-1.0, 1.0]:
		for axle in range(12):
			var z := -14.0 + float(axle) * 2.55
			_cylinder(self, "Wheel_%d_%d" % [int(side), axle], 0.72, 0.42, Vector3(side * 3.75, 0.85, z), dark, 12, Vector3(0, 0, PI / 2.0))
			if detail_level == 0:
				_cylinder(self, "Hub_%d_%d" % [int(side), axle], 0.28, 0.46, Vector3(side * 3.75, 0.85, z), paint, 12, Vector3(0, 0, PI / 2.0))
	_box(self, "Forward_operator_module", Vector3(4.2, 2.4, 3.8), Vector3(0, 4.1, 15.0), steel)
	for i in range(6):
		var x := -2.8 + float(i) * 1.12
		_box(self, "Load_support_%d" % i, Vector3(0.65, 1.2, 3.2), Vector3(x, 3.8, -4.0), paint)

func _build_barge(steel: Material, dark: Material, deck: Material, paint: Material) -> void:
	_box(self, "Barge_hull", Vector3(25.0, 4.5, 90.0), Vector3(0, 0, 0), dark)
	_box(self, "Barge_working_deck", Vector3(24.0, 0.5, 88.0), Vector3(0, 2.5, 0), deck)
	for side in [-1.0, 1.0]:
		for z in range(9):
			var p := Vector3(side * 11.4, 3.1, -40.0 + z * 10.0)
			_cylinder(self, "Mooring_bollard_%d_%d" % [int(side), z], 0.28, 0.8, p, paint, 10)
		_box(self, "Deck_rail_%d" % int(side), Vector3(0.25, 1.0, 84.0), Vector3(side * 11.6, 3.2, 0), steel)
	_box(self, "Crane_pedestal", Vector3(5.0, 4.0, 5.0), Vector3(7.0, 4.5, -28.0), dark)
	_beam(self, "Crane_boom", Vector3(7.0, 7.0, -28.0), Vector3(7.0, 28.0, -12.0), 0.8, steel)
	_box(self, "Crane_tip", Vector3(1.0, 1.0, 1.0), Vector3(7.0, 28.0, -12.0), paint)

func _build_hangar(steel: Material, dark: Material, paint: Material) -> void:
	var width := 72.0
	var depth := 110.0
	var height := 42.0
	_box(self, "Hangar_floor", Vector3(width, 1.0, depth), Vector3(0, 0, 0), dark)
	for x in [-width * 0.5, width * 0.5]:
		for z in [-depth * 0.5, depth * 0.5]:
			_beam(self, "Hangar_corner_column", Vector3(x, 0, z), Vector3(x, height, z), 0.65, steel)
	for level in [12.0, 27.0, 42.0]:
		_beam(self, "Hangar_side_beam_L", Vector3(-width * 0.5, level, -depth * 0.5), Vector3(-width * 0.5, level, depth * 0.5), 0.38, steel)
		_beam(self, "Hangar_side_beam_R", Vector3(width * 0.5, level, -depth * 0.5), Vector3(width * 0.5, level, depth * 0.5), 0.38, steel)
		_beam(self, "Hangar_front_beam", Vector3(-width * 0.5, level, -depth * 0.5), Vector3(width * 0.5, level, -depth * 0.5), 0.38, steel)
		_beam(self, "Hangar_rear_beam", Vector3(-width * 0.5, level, depth * 0.5), Vector3(width * 0.5, level, depth * 0.5), 0.38, steel)
	_box(self, "Hangar_large_bay_door", Vector3(58.0, 35.0, 0.8), Vector3(0, 18.0, -depth * 0.5), paint)
	if detail_level <= 1:
		for i in range(10):
			var x := -30.0 + i * 6.6
			_beam(self, "Roof_truss_%d" % i, Vector3(x, height, -depth * 0.5), Vector3(x, height, depth * 0.5), 0.22, dark)

func _build_satellite(steel: Material, dark: Material) -> void:
	_box(self, "Satellite_bus", Vector3(2.2, 3.0, 2.2), Vector3(0, 0, 0), steel)
	_box(self, "Payload_adapter", Vector3(1.4, 0.8, 1.4), Vector3(0, -1.9, 0), dark)
	for side in [-1.0, 1.0]:
		_box(self, "Solar_array_wing_%d" % int(side), Vector3(0.12, 0.18, 8.0), Vector3(side * 5.2, 0, 0), _mat(SOLAR, 0.25, 0.35))
		for i in range(8):
			_box(self, "Solar_cell_row_%d_%d" % [int(side), i], Vector3(0.14, 0.04, 0.92), Vector3(side * 5.2, 0.12, -3.5 + i), _mat(SOLAR, 0.25, 0.35))
	_beam(self, "Antenna_boom", Vector3(0, 1.4, 0), Vector3(0, 3.8, 0), 0.08, steel)
	_cylinder(self, "Antenna_dish_proxy", 1.1, 0.18, Vector3(0, 4.0, 0), steel, 24)

func _build_hls(steel: Material, dark: Material, paint: Material) -> void:
	_cylinder(self, "HLS_main_body", 4.5, 42.0, Vector3(0, 22.0, 0), steel, 48)
	_cylinder(self, "HLS_docking_collar", 4.1, 1.4, Vector3(0, 43.0, 0), dark, 40)
	_box(self, "HLS_surface_access_elevator_mast", Vector3(1.5, 27.0, 1.5), Vector3(0, 12.0, 4.4), dark)
	_box(self, "HLS_elevator_platform", Vector3(5.0, 0.5, 4.0), Vector3(0, 2.0, 4.4), paint)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + PI / 4.0
		var upper := Vector3(cos(angle) * 3.5, 10.0, sin(angle) * 3.5)
		var lower := Vector3(cos(angle) * 9.0, 1.2, sin(angle) * 9.0)
		_beam(self, "HLS_landing_leg_%d" % i, upper, lower, 0.38, steel)
		_box(self, "HLS_footpad_%d" % i, Vector3(2.4, 0.35, 2.4), lower, dark)
	# The interior, tanks, thermal system and detailed leg geometry remain separate future assemblies.

func _build_inspection_stand(steel: Material, dark: Material, paint: Material) -> void:
	_box(self, "Mobile_stand_base", Vector3(10.0, 0.8, 14.0), Vector3(0, 1.0, 0), dark)
	_box(self, "Inspection_platform", Vector3(12.0, 0.7, 12.0), Vector3(0, 7.0, 0), steel)
	for x in [-5.0, 5.0]:
		for z in [-5.0, 5.0]:
			_beam(self, "Stand_leg", Vector3(x, 1.0, z), Vector3(x, 7.0, z), 0.25, steel)
	for level in [2.5, 4.5, 6.5]:
		_beam(self, "Safety_rail_front", Vector3(-5.0, level, -5.0), Vector3(5.0, level, -5.0), 0.1, paint)
		_beam(self, "Safety_rail_rear", Vector3(-5.0, level, 5.0), Vector3(5.0, level, 5.0), 0.1, paint)
	_beam(self, "Access_ladder_left", Vector3(-4.0, 1.0, 6.0), Vector3(-4.0, 7.0, 6.0), 0.12, dark)
	_beam(self, "Access_ladder_right", Vector3(-2.8, 1.0, 6.0), Vector3(-2.8, 7.0, 6.0), 0.12, dark)
