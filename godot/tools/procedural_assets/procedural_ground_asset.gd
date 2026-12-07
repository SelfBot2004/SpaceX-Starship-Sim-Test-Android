@tool
extends Node3D
class_name ProceduralGroundAsset

## First-pass modular Orbital Launch Mount / propellant farm blockout.
## Dimensions are estimates unless specifically identified as public data.
enum GroundKind { OLM_PAD1_STUDY, OLM_PAD2_STUDY, TANK_FARM }
@export var ground_kind: GroundKind = GroundKind.OLM_PAD2_STUDY:
	set(value):
		ground_kind = value
		if is_inside_tree(): rebuild()
@export var detail_level := 2:
	set(value):
		detail_level = clampi(value, 0, 4)
		if is_inside_tree(): rebuild()

const STEEL := Color(0.34, 0.39, 0.43)
const CONCRETE := Color(0.34, 0.35, 0.36)
const DARK := Color(0.13, 0.16, 0.18)
const SAFETY := Color(0.82, 0.57, 0.12)
const PIPE_OX := Color(0.63, 0.76, 0.82)
const PIPE_CH4 := Color(0.73, 0.66, 0.48)

func _ready() -> void:
	rebuild()

func _mat(c: Color, metallic := 0.45, roughness := 0.7) -> StandardMaterial3D:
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

func _cylinder(parent: Node3D, name: String, radius: float, height: float, pos: Vector3, mat: Material, sides := 32) -> void:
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
	var concrete := _mat(CONCRETE, 0.05)
	var dark := _mat(DARK)
	var yellow := _mat(SAFETY, 0.25)
	var ox := _mat(PIPE_OX, 0.35)
	var methane := _mat(PIPE_CH4, 0.35)
	if ground_kind == GroundKind.TANK_FARM:
		_build_tank_farm(steel, dark, ox, methane)
	else:
		_build_olm(steel, concrete, dark, yellow, ox, methane)
	if Engine.is_editor_hint():
		_assign_owner_recursive(self, get_tree().edited_scene_root)

func _assign_owner_recursive(node: Node, scene_root: Node) -> void:
	for child in node.get_children():
		child.owner = scene_root
		_assign_owner_recursive(child, scene_root)

func _build_olm(steel: Material, concrete: Material, dark: Material, yellow: Material, ox: Material, methane: Material) -> void:
	var base := Node3D.new()
	base.name = "OLM_site_blockout"
	add_child(base)
	_box(base, "Concrete_apron", Vector3(100, 1.5, 100), Vector3(0, -1.0, 0), concrete)
	_cylinder(base, "Mount_foundation", 15.0, 2.0, Vector3(0, 0.0, 0), dark, 48)
	_cylinder(base, "Orbital_launch_mount_deck", 11.0, 1.0, Vector3(0, 1.5, 0), steel, 48)
	_cylinder(base, "Vehicle_support_ring", 5.1, 0.55, Vector3(0, 2.25, 0), yellow, 40)
	# Hold-down / support placeholders are separated so real positions can be calibrated.
	var hold_count := 6 if ground_kind == GroundKind.OLM_PAD2_STUDY else 8
	for i in range(hold_count):
		var a := TAU * float(i) / hold_count
		var p := Vector3(cos(a) * 5.7, 2.7, sin(a) * 5.7)
		_box(base, "Hold_down_module_%02d" % i, Vector3(0.9, 1.8, 1.1), p, yellow, -a)
	# Separate LOX and methane QD modules, deliberately not merged into one generic arm.
	for i in range(2):
		var x := -7.5 if i == 0 else 7.5
		var pipe_mat := ox if i == 0 else methane
		var label := "LOX" if i == 0 else "Methane"
		_box(base, label + "_QD_pedestal", Vector3(2.0, 5.0, 2.0), Vector3(x, 3.0, 0), dark)
		_beam(base, label + "_QD_arm", Vector3(x, 5.0, 0), Vector3(x * 0.55, 7.0, 0), 0.32, steel)
		_cylinder(base, label + "_umbilical_coupling", 0.48, 0.7, Vector3(x * 0.55, 7.0, 0), pipe_mat, 16)
	# Perimeter deluge header: segmented pipework, not a solid disc masquerading as a pipe.
	# The ring, risers and nozzle heads are independent visual modules for later fluid-system binding.
	for i in range(12):
		var a0 := TAU * float(i) / 12.0
		var a1 := TAU * float(i + 1) / 12.0
		var p0 := Vector3(cos(a0) * 9.4, 3.0, sin(a0) * 9.4)
		var p1 := Vector3(cos(a1) * 9.4, 3.0, sin(a1) * 9.4)
		_beam(base, "Deluge_header_pipe_segment_%02d" % i, p0, p1, 0.12, ox)
		if detail_level <= 2:
			var riser_top := p0 + Vector3(0, 2.4, 0)
			_beam(base, "Deluge_riser_%02d" % i, p0, riser_top, 0.08, ox)
			_cylinder(base, "Deluge_nozzle_head_%02d" % i, 0.16, 0.3, riser_top, steel, 10)
			_box(base, "Deluge_pipe_saddle_%02d" % i, Vector3(0.42, 0.12, 0.42), p0 + Vector3(0, -0.2, 0), dark)
	# Pad 2 study includes a bidirectional flame-diverter proxy; Pad 1 is separate.
	if ground_kind == GroundKind.OLM_PAD2_STUDY:
		_box(base, "Bidirectional_flame_diverter_body", Vector3(18, 2.4, 9), Vector3(0, 1.0, -19), dark)
		_box(base, "Top_deck_flame_deflector", Vector3(21, 0.7, 11), Vector3(0, 2.5, -19), steel)
		_box(base, "Hardened_valve_bunker_proxy", Vector3(12, 5, 8), Vector3(20, 2.5, 14), concrete)
	else:
		_box(base, "Legacy_flame_trench_proxy", Vector3(12, 2.0, 28), Vector3(0, 0.0, -20), dark)
	# Independent supply pipe corridors; routing is schematic and must be calibrated from imagery.
	for side in [-1.0, 1.0]:
		var x := side * 24.0
		_beam(base, "LOX_supply_main", Vector3(x, 1.0, -35), Vector3(x, 1.0, 35), 0.65, ox)
		_beam(base, "Methane_supply_main", Vector3(x + 2.0, 1.0, -35), Vector3(x + 2.0, 1.0, 35), 0.65, methane)
		for z in [-24.0, 0.0, 24.0]:
			_box(base, "Pipe_support", Vector3(5, 0.6, 1.2), Vector3(x + 1.0, 0.4, z), steel)

func _build_tank_farm(steel: Material, dark: Material, ox: Material, methane: Material) -> void:
	var farm := Node3D.new()
	farm.name = "Propellant_farm_blockout"
	add_child(farm)
	_box(farm, "Concrete_farm_apron", Vector3(110, 1.2, 90), Vector3(0, -0.8, 0), _mat(CONCRETE, 0.05))
	for i in range(4):
		var x := -36.0 + float(i % 2) * 72.0
		var z := -22.0 + float(i / 2) * 44.0
		var is_lox := i < 2
		var material := ox if is_lox else methane
		var label := "LOX" if is_lox else "CH4"
		_cylinder(farm, label + "_storage_vessel_%d" % i, 5.0, 27.0, Vector3(x, 13.5, z), material, 32)
		_cylinder(farm, label + "_upper_dome_%d" % i, 5.0, 2.2, Vector3(x, 28.0, z), steel, 32)
		_cylinder(farm, label + "_lower_dome_%d" % i, 5.0, 2.2, Vector3(x, -1.0, z), steel, 32)
		_cylinder(farm, label + "_safety_ring_%d" % i, 5.4, 0.28, Vector3(x, 2.0, z), dark, 32)
	# Pump/subcooler and pipe rack blocks.
	for i in range(6):
		var x := -20.0 + i * 8.0
		_box(farm, "Pump_skid_%02d" % i, Vector3(5.0, 2.8, 4.0), Vector3(x, 1.4, 34), dark)
		_cylinder(farm, "Pump_motor_%02d" % i, 0.9, 2.0, Vector3(x, 3.8, 34), steel, 12)
	_beam(farm, "LOX_pipe_rack", Vector3(-48, 6, 0), Vector3(48, 6, 0), 0.35, ox)
	_beam(farm, "Methane_pipe_rack", Vector3(-48, 7.2, 3), Vector3(48, 7.2, 3), 0.35, methane)
	_box(farm, "Electrical_substation_proxy", Vector3(14, 5, 10), Vector3(48, 2.5, 32), steel)
