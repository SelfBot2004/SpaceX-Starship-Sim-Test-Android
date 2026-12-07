extends SceneTree

const PREVIEW_SCENES := [
	"res://scenes/assets/starship_procedural_preview.tscn",
	"res://scenes/assets/super_heavy_procedural_preview.tscn",
	"res://scenes/assets/raptor_engine_procedural_preview.tscn",
	"res://scenes/assets/mechazilla_tower_procedural_preview.tscn",
	"res://scenes/assets/olm_pad2_procedural_preview.tscn",
	"res://scenes/assets/propellant_farm_procedural_preview.tscn"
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
		var mesh_count := _count_meshes(instance)
		if mesh_count <= 0:
			failures.append("%s: generated no MeshInstance3D nodes" % scene_path)
		if scene_path.contains("starship") or scene_path.contains("super_heavy") or scene_path.contains("raptor") or scene_path.contains("mechazilla"):
			if instance.get_child_count() < 5:
				failures.append("%s: expected five generated LOD holders" % scene_path)
		instance.queue_free()
		await process_frame
	if failures.is_empty():
		print("ASSET_PREVIEW_SMOKE_TEST: PASS (%d scenes)" % PREVIEW_SCENES.size())
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ASSET_PREVIEW_SMOKE_TEST: FAIL (%d issue(s))" % failures.size())
		quit(1)

func _count_meshes(node: Node) -> int:
	var total := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		total += _count_meshes(child)
	return total
