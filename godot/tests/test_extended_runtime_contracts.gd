extends SceneTree
const PayloadScript = preload("res://scripts/payload_manifest.gd")
const PlacementScript = preload("res://scripts/facility_placement_validator.gd")
const ScenarioScript = preload("res://scripts/scenario_definition.gd")
const EventBusScript = preload("res://scripts/mission_event_bus.gd")
const OrbitalStoreScript = preload("res://scripts/orbital_object_store.gd")
const ExporterScript = preload("res://scripts/flight_data_exporter.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var payloads: Array = [
		{"id":"sat-a","mass_kg":120.0,"dimensions_m":Vector3(1.0,1.0,1.0)},
		{"id":"sat-b","mass_kg":80.0}
	]
	_expect(PayloadScript.validate(payloads, 250.0).is_empty(), "Valid payload manifest should pass.")
	_expect(is_equal_approx(PayloadScript.total_mass_kg(payloads), 200.0), "Payload mass should be summed.")
	_expect(not PayloadScript.validate([{"id":"bad","mass_kg":-1.0}], 10.0).is_empty(), "Negative payload mass should fail.")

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

	if failures.is_empty():
		print("PASS: payload, facility placement, scenario, event bus, orbital object and flight export contracts.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
