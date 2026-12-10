extends SceneTree

const MANIFEST_PATH := "res://data/assets/sprite_visual_manifest.json"
const ROLL_PATH := "res://assets/sprites/starship_roll_sheet.svg"
const PARTS_PATH := "res://assets/sprites/vehicle_parts_atlas.svg"
const WORLD_PATH := "res://assets/sprites/world_atlas.svg"
const SKY_PATH := "res://assets/sprites/sky_background.svg"

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	_check(file != null, "Sprite visual manifest exists")
	if file == null:
		_finish()
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	_check(parsed is Dictionary, "Sprite visual manifest is valid JSON object")
	if not parsed is Dictionary:
		_finish()
		return
	var manifest: Dictionary = parsed
	_check(str(manifest.get("schema_version", "")) == "1.0.0", "Manifest schema version is present")
	_check(manifest.get("renderer", "") == "Godot 2D CanvasItem / sprite-only 2.5D", "Renderer contract remains 2D sprite-only")
	var view_contract: Dictionary = manifest.get("directional_view_contract", {})
	_check(view_contract.get("azimuth_views", []).size() == 8, "Eight directional view slots are defined")
	_check(int(view_contract.get("hero_roll_frames", 0)) == 16, "Hero axial roll uses 16 authored frames")
	_check(not bool(view_contract.get("stretch_unrelated_silhouettes", true)), "Unrelated silhouettes are never stretched")
	var evidence: Array = manifest.get("evidence_classes", [])
	for required in ["PUBLISHED", "OBSERVED", "MEASURED_ESTIMATE", "INFERRED", "FICTIONAL_GAMEPLAY"]:
		_check(evidence.has(required), "Evidence class %s is defined" % required)
	var families: Array = manifest.get("production_asset_families", [])
	for required_id in ["SHIP-V1", "SHIP-V2", "SHIP-V3", "BOOSTER-V1", "BOOSTER-V2", "BOOSTER-V3", "RAPTOR-R1", "RAPTOR-R2", "RAPTOR-R3", "TOWER-1-PAD1", "TOWER-2-PAD2", "OLM-PAD1", "OLM-PAD2"]:
		var found := false
		for family in families:
			if str(family.get("id", "")) == required_id:
				found = true
				break
		_check(found, "Variant-specific family %s exists" % required_id)
	_check(int(manifest.get("rights_policy", {}).get("checked_in_photographic_reference_files", -1)) == 0, "Reference photo rights are not assumed")
	for entry in manifest.get("current_blockout_assets", []):
		var path := str(entry.get("path", ""))
		_check(ResourceLoader.exists("res://" + path), "Blockout sprite resource exists: %s" % path)
	for material in manifest.get("material_resources", []):
		var material_path := str(material.get("path", ""))
		_check(ResourceLoader.exists("res://" + material_path), "CanvasTexture material resource exists: %s" % material_path)
		for channel in ["diffuse", "normal", "specular"]:
			var channel_path := str(material.get(channel, ""))
			_check(ResourceLoader.exists("res://" + channel_path), "Material %s map exists: %s" % [channel, channel_path])
	for path in [ROLL_PATH, PARTS_PATH, WORLD_PATH, SKY_PATH]:
		_check(ResourceLoader.load(path) != null, "Sprite resource imports: %s" % path)
	_finish()

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _finish() -> void:
	if failures.is_empty():
		print("SPRITE VISUAL MANIFEST TESTS PASSED")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
