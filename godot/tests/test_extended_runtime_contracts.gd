extends SceneTree
const PayloadScript = preload("res://scripts/payload_manifest.gd")
const PlacementScript = preload("res://scripts/facility_placement_validator.gd")
const ScenarioScript = preload("res://scripts/scenario_definition.gd")
const EventBusScript = preload("res://scripts/mission_event_bus.gd")
const OrbitalStoreScript = preload("res://scripts/orbital_object_store.gd")
const ExporterScript = preload("res://scripts/flight_data_exporter.gd")
const PayloadDeploymentScript = preload("res://scripts/payload_deployment_controller.gd")
const RuntimeContentLoaderScript = preload("res://scripts/runtime_content_package_loader.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var content_loader = RuntimeContentLoaderScript.new()
	var content_result: Dictionary = content_loader.load_package()
	_expect(bool(content_result.get("ok",false)), "Bundled runtime content package should load and validate.")
	var runtime_payloads: Array = content_result.get("catalogs",{}).get("payloads",{}).get("entries",[])
	_expect(runtime_payloads.size() == 3, "Runtime payload catalogue should expose all three training payloads.")
	if runtime_payloads.size() == 3:
		_expect(runtime_payloads[0].get("dimensions_m",Vector3.ZERO) is Vector3, "Runtime loader should convert SI dimension arrays into Vector3 values.")
		_expect(is_equal_approx(PayloadScript.total_mass_kg(runtime_payloads),612.0), "Runtime payload catalogue mass total should match its declared entries.")
	_expect(not content_loader.load_package("res://data/missing_manifest.json").get("ok",false), "Missing runtime manifest should fail visibly.")

	var payloads: Array = [
		{"id":"sat-a","mass_kg":120.0,"dimensions_m":Vector3(1.0,1.0,1.0)},
		{"id":"sat-b","mass_kg":80.0}
	]
	_expect(PayloadScript.validate(payloads, 250.0).is_empty(), "Valid payload manifest should pass.")
	_expect(is_equal_approx(PayloadScript.total_mass_kg(payloads), 200.0), "Payload mass should be summed.")
	_expect(not PayloadScript.validate([{"id":"bad","mass_kg":-1.0}], 10.0).is_empty(), "Negative payload mass should fail.")

	var deployment = PayloadDeploymentScript.new()
	_expect(deployment.bind_world("world-1"), "Payload deployment should bind to a persistent World.")
	_expect(deployment.load_manifest([{"id":"comms-sat","mass_kg":250.0,"dimensions_m":Vector3(1.2,0.8,0.8)}], 500.0).is_empty(), "Deployable satellite manifest should validate.")
	_expect(not deployment.arm_payload("comms-sat", 70000.0, 7600.0), "Payload arming must reject an altitude below the release envelope.")
	_expect(not deployment.arm_payload("comms-sat", 120000.0, 500.0), "Payload arming must reject insufficient host speed.")
	_expect(deployment.arm_payload("comms-sat", 120000.0, 7600.0), "Payload should arm inside the release envelope.")
	var released: Dictionary = deployment.deploy_payload("comms-sat", Vector3(6771000.0,0.0,0.0), Vector3(0.0,7600.0,0.0), Vector3(0.0,0.5,0.0))
	_expect(not released.is_empty(), "Armed payload should deploy with orbital state.")
	var released_velocity: Vector3 = released.get("velocity_m_s",Vector3.ZERO)
	_expect(is_equal_approx(released_velocity.y, 7600.5), "Deployment velocity should include physical separation velocity.")
	_expect(is_equal_approx(float(released.get("deployment_altitude_m",0.0)), 400000.0), "Deployment altitude should be reported above the Earth surface.")
	_expect(deployment.get_payload("comms-sat").get("state") == "DEPLOYED", "Deployed payload state should persist.")
	var deployment_snapshot: Dictionary = deployment.snapshot()
	var restored_deployment = PayloadDeploymentScript.new()
	_expect(restored_deployment.restore(deployment_snapshot), "Payload deployment state should restore.")
	_expect(restored_deployment.get_payload("comms-sat").get("state") == "DEPLOYED", "Restored World should retain deployed payload state.")
	_expect(restored_deployment.bind_world("world-2") and restored_deployment.list_payloads().is_empty(), "Switching World must isolate payloads.")

	var placement = {
		"id":"tower-test","position_m":Vector3(10.0,0.0,20.0),
		"footprint_m":Vector2(30.0,40.0),"terrain_slope_deg":1.0,"clearance_m":100.0
	}
	_expect(PlacementScript.validate(placement, {"maximum_slope_deg":3.0,"minimum_clearance_m":50.0}).is_empty(), "Compatible facility placement should pass.")
	_expect(not PlacementScript.validate(placement, {"maximum_slope_deg":0.5}).is_empty(), "Excessive terrain slope should fail.")

	var scenario = {
		"id":"manual-hop","vehicle_id":"ship-v3","facility_id":"starbase-olm","random_seed":42,
		"initial_state":{"altitude_m":0.0,"mass_kg":570000.0,"propellant_mass_kg":450000.0},
		"weather":{"wind_speed_m_s":5.0}
	}
	_expect(ScenarioScript.validate(scenario).is_empty(), "Valid deterministic scenario should pass.")
	_expect(not ScenarioScript.validate({"id":"broken"}).is_empty(), "Incomplete scenario should fail.")

	var bus = EventBusScript.new()
	_expect(bus.bind_world("world-1"), "Event bus should bind World.")
	var event: Dictionary = bus.publish("ENGINE_START", 12.5, {"engine_count":6}, "INFO")
	_expect(event.get("sequence") == 0 and event.get("world_id") == "world-1", "Events should be sequenced and World-scoped.")
	_expect(bus.history().size() == 1, "Event history should retain published events.")
	bus.bind_world("world-2")
	_expect(bus.history().is_empty(), "Event history must not leak across Worlds.")

	var orbital_store = OrbitalStoreScript.new()
	orbital_store.bind_world("world-1")
	_expect(orbital_store.add_object({"id":"sat-1","position_m":Vector3(6771000.0,0.0,0.0),"velocity_m_s":Vector3(0.0,7670.0,0.0)}), "Valid orbital object should register.")
	_expect(not orbital_store.add_object({"id":"bad","position_m":Vector3.ZERO,"velocity_m_s":Vector3.ZERO}), "Invalid orbital position should be rejected.")
	orbital_store.bind_world("world-2")
	_expect(orbital_store.list_objects().is_empty(), "Orbital objects must be World-isolated.")

	var samples: Array[Dictionary] = [
		{"sequence":0,"time_s":0.0,"channel":"propulsion","source":"simulation","values":{"throttle":0.5}},
		{"sequence":1,"time_s":0.1,"channel":"event","source":"event_bus","values":{"event_id":"MECO"}}
	]
	var csv := ExporterScript.to_csv(samples)
	_expect(csv.begins_with("sequence,time_s,channel,source,values_json"), "CSV export should include a stable header.")
	_expect(ExporterScript.to_json(samples, {"build":"qa"}).contains("\"format_version\": 1"), "JSON export should include format version.")
	var jsonl := ExporterScript.to_jsonl(samples, {"build":"qa","units":"SI","seed":42})
	var jsonl_lines := jsonl.strip_edges().split("\\n")
	_expect(jsonl_lines.size() == 3, "JSONL export should emit one metadata line and one line per telemetry record.")
	var metadata_parser := JSON.new()
	var first_parse := metadata_parser.parse(jsonl_lines[0])
	_expect(first_parse == OK and metadata_parser.data.get("record_type","") == "metadata", "JSONL first line should be a parseable metadata record.")
	var telemetry_parser := JSON.new()
	var second_parse := telemetry_parser.parse(jsonl_lines[1])
	_expect(second_parse == OK and telemetry_parser.data.get("record_type","") == "telemetry", "JSONL telemetry lines should be independently parseable.")
	if second_parse == OK:
		var jsonl_record: Dictionary = telemetry_parser.data.get("record",{})
		_expect(jsonl_record.get("sequence",-1) == 0 and jsonl_record.get("values",{}).get("throttle",0.0) == 0.5, "JSONL should preserve sequence and telemetry values.")

	if failures.is_empty():
		print("PASS: payload manifest and deployment, facility placement, scenario, event bus, orbital object and flight export contracts.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
