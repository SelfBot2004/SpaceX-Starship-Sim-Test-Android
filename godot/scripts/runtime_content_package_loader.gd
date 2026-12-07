extends RefCounted
class_name RuntimeContentPackageLoader

const PayloadManifestScript = preload("res://scripts/payload_manifest.gd")

func load_package(manifest_path: String = "res://data/runtime_manifest.json") -> Dictionary:
	var manifest_result := _read_json(manifest_path)
	if not bool(manifest_result.get("ok", false)):
		return {"ok":false,"errors":[str(manifest_result.get("error","Manifest load failed."))]}
	var manifest: Dictionary = manifest_result["data"]
	if int(manifest.get("schema_version", 0)) != 1:
		return {"ok":false,"errors":["Unsupported runtime content manifest schema_version."]}
	var files: Variant = manifest.get("files", {})
	if not files is Dictionary:
		return {"ok":false,"errors":["Runtime content manifest files must be an object."]}
	var catalogs: Dictionary = {}
	var errors: Array[String] = []
	for catalog_id in files:
		var relative_path := str(files[catalog_id])
		if relative_path.is_empty() or relative_path.is_absolute_path() or relative_path.split("/", false).has(".."):
			errors.append("Unsafe catalog path for '%s'." % str(catalog_id))
			continue
		var catalog_path := manifest_path.get_base_dir().path_join(relative_path)
		var result := _read_json(catalog_path)
		if not bool(result.get("ok", false)):
			errors.append("%s: %s" % [str(catalog_id),str(result.get("error","catalog load failed"))])
			continue
		catalogs[str(catalog_id)] = result["data"]
	if not errors.is_empty():
		return {"ok":false,"errors":errors}
	if catalogs.has("payloads"):
		var payload_catalog: Dictionary = catalogs["payloads"]
		if int(payload_catalog.get("schema_version",0)) != 1 or not payload_catalog.get("entries",[]) is Array:
			return {"ok":false,"errors":["Payload catalog schema or entries are invalid."]}
		var normalized: Array = []
		for entry in payload_catalog.get("entries",[]):
			if not entry is Dictionary:
				errors.append("Payload catalog contains a non-object entry.")
				continue
			var payload: Dictionary = entry.duplicate(true)
			var dimensions: Variant = payload.get("dimensions_m",null)
			if dimensions is Array and dimensions.size() == 3:
				payload["dimensions_m"] = Vector3(float(dimensions[0]),float(dimensions[1]),float(dimensions[2]))
			normalized.append(payload)
		var validation_errors := PayloadManifestScript.validate(normalized)
		errors.append_array(validation_errors)
		if not errors.is_empty():
			return {"ok":false,"errors":errors}
		catalogs["payloads"]["entries"] = normalized
	return {"ok":true,"manifest":manifest,"catalogs":catalogs,"package_id":str(manifest.get("package_id",""))}

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok":false,"error":"File does not exist: %s" % path}
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null:
		return {"ok":false,"error":"Could not open: %s" % path}
	var parser := JSON.new()
	var error := parser.parse(file.get_as_text())
	if error != OK:
		return {"ok":false,"error":"JSON parse error in %s at line %d: %s" % [path,parser.get_error_line(),parser.get_error_message()]}
	if not parser.data is Dictionary:
		return {"ok":false,"error":"JSON root must be an object: %s" % path}
	return {"ok":true,"data":parser.data}
