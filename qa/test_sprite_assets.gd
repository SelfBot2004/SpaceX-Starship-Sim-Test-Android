extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var roll_sheet: Texture2D = load("res://assets/sprites/starship_roll_sheet.svg")
	var world_atlas: Texture2D = load("res://assets/sprites/world_atlas.svg")
	var parts_atlas: Texture2D = load("res://assets/sprites/vehicle_parts_atlas.svg")
	var sky: Texture2D = load("res://assets/sprites/sky_background.svg")
	var surface_detail: Texture2D = load("res://assets/sprites/vehicle_surface_detail.svg")
	var tower_atlas: Texture2D = load("res://assets/sprites/starbase_dual_tower_atlas.svg")
	var vehicle_material: CanvasTexture = load("res://assets/materials/starship_roll_canvas_texture.tres")
	var detail_material: CanvasTexture = load("res://assets/materials/vehicle_surface_detail_canvas_texture.tres")
	var parts_material: CanvasTexture = load("res://assets/materials/vehicle_parts_canvas_texture.tres")
	var vehicle_layer_script: Script = load("res://app/vehicle_sprite_layer.gd")
	_check(roll_sheet != null, "Starship and Super Heavy roll sprite atlas imports")
	_check(world_atlas != null, "Starbase world and effects sprite atlas imports")
	_check(parts_atlas != null, "Modular vehicle-parts sprite atlas imports")
	_check(sky != null, "Sky background sprite imports")
	_check(surface_detail != null, "Roll-aware vehicle surface detail overlay imports")
	_check(tower_atlas != null, "Dual Pad 1 and Pad 2 catch tower sprite atlas imports")
	_check(vehicle_material != null, "Vehicle CanvasTexture with normal/specular maps imports")
	_check(detail_material != null, "TPS detail CanvasTexture with normal/specular maps imports")
	_check(parts_material != null, "Vehicle parts CanvasTexture with normal/specular maps imports")
	_check(vehicle_layer_script != null, "Lit 2D vehicle sprite layer script imports")
	if roll_sheet != null:
		_check(roll_sheet.get_width() == 1280 and roll_sheet.get_height() == 512, "Roll atlas dimensions match 16 frames across two vehicle rows")
	if world_atlas != null:
		_check(world_atlas.get_width() == 1024 and world_atlas.get_height() == 512, "World atlas dimensions match 8 by 4 cells")
	if parts_atlas != null:
		_check(parts_atlas.get_width() == 512 and parts_atlas.get_height() == 256, "Vehicle-parts atlas dimensions match 8 by 4 cells")
	if sky != null:
		_check(sky.get_width() == 512 and sky.get_height() == 512, "Sky background dimensions are valid")
	if surface_detail != null:
		_check(surface_detail.get_width() == 1280 and surface_detail.get_height() == 512, "Surface detail overlay matches the vehicle roll atlas")
	if tower_atlas != null:
		_check(tower_atlas.get_width() == 512 and tower_atlas.get_height() == 512, "Dual catch tower atlas has expected dimensions")
	if vehicle_material != null:
		_check(vehicle_material.diffuse_texture != null and vehicle_material.normal_texture != null and vehicle_material.specular_texture != null, "Vehicle material has aligned diffuse, normal and specular maps")
		_check(vehicle_material.normal_texture.get_width() == vehicle_material.diffuse_texture.get_width() and vehicle_material.normal_texture.get_height() == vehicle_material.diffuse_texture.get_height(), "Vehicle normal map dimensions match diffuse atlas")
	if detail_material != null:
		_check(detail_material.diffuse_texture != null and detail_material.normal_texture != null and detail_material.specular_texture != null, "TPS material has diffuse, normal and specular maps")
	if parts_material != null:
		_check(parts_material.diffuse_texture != null and parts_material.normal_texture != null and parts_material.specular_texture != null, "Parts material has diffuse, normal and specular maps")
	if failures.is_empty():
		print("SPRITE ASSET TESTS PASSED")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
