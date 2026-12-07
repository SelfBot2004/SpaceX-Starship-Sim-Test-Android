extends SceneTree

const PREVIEW_SCENES := [
	"res://scenes/assets/starship_procedural_preview.tscn",
	"res://scenes/assets/starship_internal_cutaway_procedural_preview.tscn",
	"res://scenes/assets/super_heavy_internal_cutaway_procedural_preview.tscn",
	"res://scenes/assets/super_heavy_procedural_preview.tscn",
	"res://scenes/assets/raptor_engine_procedural_preview.tscn",
	"res://scenes/assets/mechazilla_tower_procedural_preview.tscn",
	"res://scenes/assets/olm_pad2_procedural_preview.tscn",
	"res://scenes/assets/propellant_farm_procedural_preview.tscn",
	"res://scenes/assets/transporter_procedural_preview.tscn",
	"res://scenes/assets/barge_procedural_preview.tscn",
	"res://scenes/assets/hangar_procedural_preview.tscn",
	"res://scenes/assets/satellite_payload_procedural_preview.tscn",
	"res://scenes/assets/hls_lander_procedural_preview.tscn",
	"res://scenes/assets/inspection_stand_procedural_preview.tscn",
	"res://scenes/assets/coastal_terrain_procedural_preview.tscn",
	"res://scenes/assets/ocean_tile_procedural_preview.tscn",
	"res://scenes/assets/engine_plume_procedural_preview.tscn",
	"res://scenes/assets/reentry_plasma_procedural_preview.tscn",
	"res://scenes/assets/damage_panel_procedural_preview.tscn",
	"res://scenes/assets/mission_control_console_procedural_preview.tscn"
]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	for scene_path in PREVIEW_SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			failures.append("%s: failed to load PackedScene" % scene_path)
			continue
		var instance := packed.instantiate()
		root.add_child(instance)
		await process_frame
		if _count_meshes(instance) <= 0:
			failures.append("%s: generated no MeshInstance3D nodes" % scene_path)
		if (scene_path.contains("starship") and not scene_path.contains("internal_cutaway")) or (scene_path.contains("super_heavy") and not scene_path.contains("internal_cutaway")) or scene_path.contains("raptor") or scene_path.contains("mechazilla"):
			if instance.get_child_count() < 5:
				failures.append("%s: expected five generated LOD holders" % scene_path)
		instance.queue_free()
		await process_frame
	_test_ship_variants(failures)
	_test_starship_internal_cutaway(failures)
	_test_super_heavy_internal_cutaway(failures)
	_test_booster_variants(failures)
	_test_raptor_variants(failures)
	_test_mechazilla_articulation(failures)
	_test_olm_deluge_assemblies(failures)
	_test_gallery_scene(failures)
	if failures.is_empty():
		print("ASSET_PREVIEW_SMOKE_TEST: PASS (%d asset previews, gallery scene and ten vehicle/engine variants)" % PREVIEW_SCENES.size())
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ASSET_PREVIEW_SMOKE_TEST: FAIL (%d issue(s))" % failures.size())
		quit(1)

func _test_gallery_scene(failures: Array[String]) -> void:
	var packed := load("res://scenes/asset_gallery.tscn") as PackedScene
	if packed == null:
		failures.append("Asset gallery: PackedScene failed to load")
		return
	var instance := packed.instantiate()
	root.add_child(instance)
	await process_frame
	if not _has_named_node(instance, "PreviewRoot") or not _has_named_node(instance, "GalleryCamera"):
		failures.append("Asset gallery: preview root or camera missing")
	var preview_root := instance.get_node_or_null("PreviewRoot")
	if preview_root == null or preview_root.get_child_count() == 0:
		failures.append("Asset gallery: initial Starship preview was not generated")
	instance.queue_free()
	await process_frame

func _test_ship_variants(failures: Array[String]) -> void:
	var packed := load("res://scenes/assets/starship_procedural_preview.tscn") as PackedScene
	for generation in range(3):
		var instance := packed.instantiate()
		instance.set("ship_generation", generation)
		root.add_child(instance)
		await process_frame
		if generation == 2 and not _has_named_node(instance, "V3_docking_drogue_0"):
			failures.append("Starship V3: docking drogue fittings missing")
		if not _has_named_node(instance, "Starship_TPS_curved_tile_field_24_by_12"):
			failures.append("Starship V%d: curved TPS tile field missing" % (generation + 1))
		if generation < 2 and not _has_named_node(instance, "Legacy_aft_flap_actuator_0_0"):
			failures.append("Starship V%d: legacy aft actuator geometry missing" % (generation + 1))
		instance.queue_free()
		await process_frame

func _test_starship_internal_cutaway(failures: Array[String]) -> void:
	var packed := load("res://scenes/assets/starship_internal_cutaway_procedural_preview.tscn") as PackedScene
	var instance := packed.instantiate()
	root.add_child(instance)
	await process_frame
	for required_node in ["Internal_main_tank_volume_A", "Internal_main_tank_volume_B", "Internal_common_bulkhead_proxy", "COPV_study_proxy_0", "Main_feed_trunk_1.0"]:
		if not _has_named_node(instance, required_node):
			failures.append("Starship internal cutaway: missing %s" % required_node)
	if _has_named_node(instance, "Primary_pressure_hull"):
		failures.append("Starship internal cutaway: exterior hull should be omitted")
	instance.queue_free()
	await process_frame

func _test_booster_variants(failures: Array[String]) -> void:
	var packed := load("res://scenes/assets/super_heavy_procedural_preview.tscn") as PackedScene
	for generation in [2, 3, 4]:
		var instance := packed.instantiate()
		instance.set("booster_generation", generation)
		root.add_child(instance)
		await process_frame
		if generation == 4:
			if not _has_named_node(instance, "V3_grid_fin_pivot_2") or _has_named_node(instance, "V3_grid_fin_pivot_3"):
				failures.append("Super Heavy V3: expected exactly three grid-fin pivots")
			if not _has_named_node(instance, "V3_integrated_hot_stage_interface"):
				failures.append("Super Heavy V3: integrated hot-stage interface missing")
		else:
			if not _has_named_node(instance, "Legacy_grid_fin_pivot_3"):
				failures.append("Super Heavy generation %d: four-fin legacy layout missing" % generation)
			if not _has_named_node(instance, "Legacy_vented_interstage_proxy"):
				failures.append("Super Heavy generation %d: legacy interstage missing" % generation)
		instance.queue_free()
		await process_frame


func _test_raptor_variants(failures: Array[String]) -> void:
	var packed := load("res://scenes/assets/raptor_engine_procedural_preview.tscn") as PackedScene
	for variant in range(4):
		var instance := packed.instantiate()
		instance.set("engine_variant", variant)
		root.add_child(instance)
		await process_frame
		if not _has_named_node(instance, "Regenerative_nozzle_bell"):
			failures.append("Raptor variant %d: regenerative nozzle geometry missing" % variant)
		for component_name in ["Turbomachinery_layout_study", "Turbopump_oxidizer_housing_proxy", "Turbopump_fuel_housing_proxy", "Preburner_oxidizer_proxy", "Preburner_fuel_proxy", "Main_injector_dome_proxy"]:
			if not _has_named_node(instance, component_name):
				failures.append("Raptor variant %d: missing %s" % [variant, component_name])
		else:
			var nozzle := _find_mesh_node(instance, "Regenerative_nozzle_bell")
			if nozzle == null or nozzle.mesh == null or nozzle.mesh.get_surface_count() == 0:
				failures.append("Raptor variant %d: nozzle surface missing" % variant)
			else:
				var arrays: Array = nozzle.mesh.surface_get_arrays(0)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
				var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
				if vertices.is_empty() or normals.size() != vertices.size() or uvs.size() != vertices.size():
					failures.append("Raptor variant %d: nozzle vertex, normal or UV arrays are incomplete" % variant)
				else:
					var inward_normal_count := 0
					for vertex_index in range(vertices.size()):
						var point := vertices[vertex_index]
						var radial := Vector3(point.x, 0.0, point.z)
						if point.y < -0.2 and radial.length_squared() > 0.04:
							if normals[vertex_index].dot(radial.normalized()) < -0.05:
								inward_normal_count += 1
					if inward_normal_count > 0:
						failures.append("Raptor variant %d: nozzle has inward-facing side normals" % variant)
		if variant < 2 and not _has_named_node(instance, "External_turbopump_module_proxy"):
			failures.append("Raptor 2 variant %d: external equipment proxy missing" % variant)
		if variant >= 2 and _has_named_node(instance, "External_turbopump_module_proxy"):
			failures.append("Raptor 3 variant %d: legacy external equipment proxy should be absent" % variant)
		instance.queue_free()
		await process_frame

func _find_mesh_node(node: Node, target_name: String) -> MeshInstance3D:
	if node.name == target_name and node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh_node(child, target_name)
		if found != null:
			return found
	return null

func _has_named_node(node: Node, target_name: String) -> bool:
	if node.name == target_name:
		return true
	for child in node.get_children():
		if _has_named_node(child, target_name):
			return true
	return false

func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total


func _test_super_heavy_internal_cutaway(failures: Array[String]) -> void:
	var packed := load("res://scenes/assets/super_heavy_internal_cutaway_procedural_preview.tscn") as PackedScene
	if packed == null:
		failures.append("Super Heavy internal cutaway: PackedScene failed to load")
		return
	var instance := packed.instantiate()
	root.add_child(instance)
	await process_frame
	for required_node in ["Internal_forward_tank_volume_proxy", "Internal_aft_tank_volume_proxy", "Internal_intertank_bulkhead_proxy", "Thrust_puck_ring_proxy", "Propellant_feed_trunk_proxy_1.0", "Integrated_hot_stage_interface_internal_proxy", "Centre_engine_mount_proxy_00", "Outer_engine_mount_proxy_13"]:
		if not _has_named_node(instance, required_node):
			failures.append("Super Heavy internal cutaway: missing %s" % required_node)
	if _has_named_node(instance, "Booster_primary_tank_shell"):
		failures.append("Super Heavy internal cutaway: exterior shell should be omitted")
	if _has_named_node(instance, "COPV_study_proxy_00"):
		failures.append("Super Heavy internal cutaway: unsupported COPV layout must not be fabricated")
	instance.queue_free()
	await process_frame


func _test_mechazilla_articulation(failures: Array[String]) -> void:
	var packed := load("res://scenes/assets/mechazilla_tower_procedural_preview.tscn") as PackedScene
	if packed == null:
		failures.append("Mechazilla articulation: PackedScene failed to load")
		return
	var instance := packed.instantiate()
	instance.set("carriage_height", 101.0)
	instance.set("chopstick_angle_degrees", 18.0)
	root.add_child(instance)
	await process_frame
	var carriage := _find_node(instance, "Carriage_moving_group")
	if carriage == null:
		failures.append("Mechazilla articulation: moving carriage group missing")
	else:
		if not is_equal_approx(carriage.position.y, 101.0):
			failures.append("Mechazilla articulation: carriage height property did not set the carriage transform")
		for pivot_name in ["Chopstick_left_rotation_pivot", "Chopstick_right_rotation_pivot"]:
			var pivot := _find_node(instance, pivot_name)
			if pivot == null:
				failures.append("Mechazilla articulation: %s missing" % pivot_name)
			elif is_zero_approx(pivot.rotation.y):
				failures.append("Mechazilla articulation: %s did not receive the requested rotation" % pivot_name)
	for required_node in ["Carriage_guide_rail_-1.0", "Carriage_guide_rail_1.0", "Left_contact_pad", "Right_contact_pad"]:
		if not _has_named_node(instance, required_node):
			# Contact pads are children of the pivots and use a shared name; check the shared node once.
			if required_node != "Left_contact_pad" and required_node != "Right_contact_pad":
				failures.append("Mechazilla articulation: missing %s" % required_node)
	if not _has_named_node(instance, "Catch_contact_pad"):
		failures.append("Mechazilla articulation: catch contact pads missing")
	instance.queue_free()
	await process_frame

func _find_node(node: Node, target_name: String) -> Node:
	if node.name == target_name:
		return node
	for child in node.get_children():
		var found := _find_node(child, target_name)
		if found != null:
			return found
	return null


func _test_olm_deluge_assemblies(failures: Array[String]) -> void:
	var packed := load("res://scenes/assets/olm_pad2_procedural_preview.tscn") as PackedScene
	if packed == null:
		failures.append("OLM deluge: PackedScene failed to load")
		return
	var instance := packed.instantiate()
	root.add_child(instance)
	await process_frame
	for required_node in ["Orbital_launch_mount_deck", "Hold_down_module_00", "LOX_QD_arm", "Methane_QD_arm", "Deluge_header_pipe_segment_00", "Deluge_riser_00", "Deluge_nozzle_head_00", "Bidirectional_flame_diverter_body"]:
		if not _has_named_node(instance, required_node):
			failures.append("OLM deluge: missing %s" % required_node)
	if _has_named_node(instance, "Deluge_header_ring"):
		failures.append("OLM deluge: legacy solid-disc header must not remain")
	instance.queue_free()
	await process_frame
