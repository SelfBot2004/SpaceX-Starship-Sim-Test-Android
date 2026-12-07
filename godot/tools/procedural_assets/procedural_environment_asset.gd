@tool
extends Node3D
class_name ProceduralEnvironmentAsset

## Lightweight visual study assets for terrain, atmosphere, effects and inspection UI.
enum EnvironmentKind { COASTAL_TERRAIN, OCEAN_TILE, ENGINE_PLUME, REENTRY_PLASMA, DAMAGE_PANEL, MISSION_CONTROL_CONSOLE }
@export var environment_kind: EnvironmentKind = EnvironmentKind.COASTAL_TERRAIN:
	set(value):
		environment_kind = value
		if is_inside_tree(): rebuild()
@export_range(8, 64, 1) var terrain_resolution := 24

func _ready() -> void:
	rebuild()

func _mat(color: Color, metallic := 0.0, roughness := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var n := MeshInstance3D.new()
	n.name = name
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	parent.add_child(n)

func _cylinder(parent: Node3D, name: String, top_radius: float, bottom_radius: float, height: float, pos: Vector3, mat: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 32
	var n := MeshInstance3D.new()
	n.name = name
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	parent.add_child(n)

func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	match environment_kind:
		EnvironmentKind.COASTAL_TERRAIN:
			_build_terrain()
		EnvironmentKind.OCEAN_TILE:
			_build_ocean()
		EnvironmentKind.ENGINE_PLUME:
			_build_plume()
		EnvironmentKind.REENTRY_PLASMA:
			_build_reentry()
		EnvironmentKind.DAMAGE_PANEL:
			_build_damage_panel()
		EnvironmentKind.MISSION_CONTROL_CONSOLE:
			_build_console()

func _build_terrain() -> void:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.025
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var res := clampi(terrain_resolution, 8, 64)
	var extent := 100.0
	for z in range(res):
		for x in range(res):
			var x0 := -extent * 0.5 + extent * float(x) / res
			var x1 := -extent * 0.5 + extent * float(x + 1) / res
			var z0 := -extent * 0.5 + extent * float(z) / res
			var z1 := -extent * 0.5 + extent * float(z + 1) / res
			var y00 := noise.get_noise_2d(x0, z0) * 2.8
			var y10 := noise.get_noise_2d(x1, z0) * 2.8
			var y01 := noise.get_noise_2d(x0, z1) * 2.8
			var y11 := noise.get_noise_2d(x1, z1) * 2.8
			var p00 := Vector3(x0, y00, z0)
			var p10 := Vector3(x1, y10, z0)
			var p01 := Vector3(x0, y01, z1)
			var p11 := Vector3(x1, y11, z1)
			st.add_vertex(p00); st.add_vertex(p01); st.add_vertex(p11)
			st.add_vertex(p00); st.add_vertex(p11); st.add_vertex(p10)
	st.generate_normals()
	var terrain := MeshInstance3D.new()
	terrain.name = "Coastal_scrub_heightfield_proxy"
	terrain.mesh = st.commit()
	terrain.material_override = _mat(Color(0.29, 0.31, 0.22), 0.0, 0.96)
	add_child(terrain)
	_box(self, "Concrete_access_road_proxy", Vector3(12, 0.25, 100), Vector3(30, 0.25, 0), _mat(Color(0.24, 0.25, 0.25)))
	for i in range(18):
		var x := -44.0 + float((i * 17) % 88)
		var z := -44.0 + float((i * 29) % 88)
		_cylinder(self, "Scrub_vegetation_cluster_%02d" % i, 0.25, 0.8, 1.5, Vector3(x, 0.7, z), _mat(Color(0.19, 0.25, 0.13)))

func _build_ocean() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(180, 180)
	plane.subdivide_width = 32
	plane.subdivide_depth = 32
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.035, 0.13, 0.19)
	water.metallic = 0.12
	water.roughness = 0.22
	water.clearcoat_enabled = true
	water.clearcoat = 0.45
	var ocean := MeshInstance3D.new()
	ocean.name = "Ocean_surface_tile"
	ocean.mesh = plane
	ocean.material_override = water
	add_child(ocean)

func _build_plume() -> void:
	var plume := StandardMaterial3D.new()
	plume.albedo_color = Color(1.0, 0.34, 0.055, 0.88)
	plume.emission_enabled = true
	plume.emission = Color(1.0, 0.22, 0.025)
	plume.emission_energy_multiplier = 3.2
	plume.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cylinder(self, "Engine_plume_core_proxy", 0.35, 2.8, 16.0, Vector3(0, -8.0, 0), plume)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.58, 0.12, 0.18)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.3, 0.04)
	glow.emission_energy_multiplier = 1.4
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cylinder(self, "Engine_plume_outer_glow_proxy", 0.65, 4.8, 18.0, Vector3(0, -9.0, 0), glow)

func _build_reentry() -> void:
	var shell := SphereMesh.new()
	shell.radius = 5.0
	shell.height = 10.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.22, 0.035, 0.18)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.12, 0.015)
	mat.emission_energy_multiplier = 2.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var shell_node := MeshInstance3D.new()
	shell_node.name = "Reentry_plasma_envelope_proxy"
	shell_node.mesh = shell
	shell_node.material_override = mat
	shell_node.scale = Vector3(1.0, 2.0, 1.0)
	add_child(shell_node)

func _build_damage_panel() -> void:
	var backing := _mat(Color(0.32, 0.35, 0.37), 0.7, 0.48)
	var pristine := _mat(Color(0.08, 0.09, 0.1), 0.12, 0.88)
	var chipped := _mat(Color(0.31, 0.33, 0.34), 0.45, 0.72)
	_box(self, "TPS_test_panel_backing", Vector3(8.0, 0.35, 12.0), Vector3(0, 0, 0), backing)
	for row in range(8):
		for col in range(5):
			if (row == 2 and col == 1) or (row == 5 and col == 3):
				continue
			var material: Material = chipped if (row + col) % 7 == 0 else pristine
			var y := 0.25 + (0.18 if row == 4 and col == 2 else 0.0)
			_box(self, "TPS_tile_%d_%d" % [row, col], Vector3(1.48, 0.12, 1.42), Vector3(-3.0 + col * 1.5, y, -5.2 + row * 1.48), material)

func _build_console() -> void:
	var frame := _mat(Color(0.11, 0.14, 0.17), 0.65, 0.42)
	var screen_mat := StandardMaterial3D.new()
	screen_mat.albedo_color = Color(0.025, 0.12, 0.16)
	screen_mat.emission_enabled = true
	screen_mat.emission = Color(0.02, 0.3, 0.38)
	screen_mat.emission_energy_multiplier = 0.8
	_box(self, "Mission_control_console_body", Vector3(8.0, 3.4, 2.0), Vector3(0, 1.7, 0), frame)
	_box(self, "Primary_telemetry_screen", Vector3(4.2, 2.1, 0.12), Vector3(-1.4, 3.1, -0.95), screen_mat)
	_box(self, "Secondary_status_screen", Vector3(1.8, 2.1, 0.12), Vector3(2.0, 3.1, -0.95), screen_mat)
	for i in range(8):
		var x := -3.2 + float(i) * 0.9
		_cylinder(self, "Control_button_%02d" % i, 0.18, 0.18, 0.16, Vector3(x, 2.15, -0.7), _mat(Color(0.78, 0.36, 0.08), 0.2, 0.35))
	var label := Label3D.new()
	label.text = "FLIGHT  /  TELEMETRY"
	label.font_size = 32
	label.position = Vector3(-3.2, 3.2, -1.04)
	label.modulate = Color(0.4, 0.92, 1.0)
	add_child(label)
