extends Node2D
class_name Asterion2DMain

const NavigationScene = preload("res://scripts/asterion_navigation.gd")
const PlanarDemoScene = preload("res://scenes/planar_flight_demo.tscn")

var navigation: AsterionNavigation
var planar_demo: Node2D
var vehicle_config: Dictionary = {}

func _ready() -> void:
	vehicle_config = _default_vehicle_config()
	navigation = NavigationScene.new() as AsterionNavigation
	navigation.planar_runtime_mode = true
	add_child(navigation)
	navigation.planar_demo_requested.connect(_open_planar_demo)
	navigation.planned_flight_requested.connect(_launch_planned_flight)
	navigation.build_configuration_changed.connect(_apply_build_configuration)
	navigation.set_vehicle_data(vehicle_config, {})

func _default_vehicle_config() -> Dictionary:
	return {
		"config_id": "asterion_planar_test_vehicle",
		"display_name": "Asterion Planar Test Vehicle",
		"dry_mass_kg": 1000.0,
		"propellant_mass_kg": 300.0,
		"specific_impulse_s": 300.0,
		"dimensions_m": {"height": 20.0, "diameter": 2.0},
		"engines": {"count": 6, "thrust_per_engine_n": 3000.0},
		"aerodynamics": {"drag_coefficient": 0.35, "reference_area_m2": 8.0}
	}

func _apply_build_configuration(engine_count: int, propellant_fraction: float) -> void:
	var engines: Dictionary = vehicle_config.get("engines", {}).duplicate(true)
	engines["count"] = clampi(engine_count, 1, 6)
	vehicle_config["engines"] = engines
	navigation.set_vehicle_data(vehicle_config, {})

func _open_planar_demo() -> void:
	_open_planar_demo_with_config(vehicle_config)

func _launch_planned_flight(plan: Dictionary, automated: bool) -> void:
	var launch_config := vehicle_config.duplicate(true)
	var engines: Dictionary = launch_config.get("engines", {}).duplicate(true)
	engines["count"] = int(plan.get("engine_count", engines.get("count", 6)))
	launch_config["engines"] = engines
	launch_config["propellant_mass_kg"] = float(plan.get("propellant_mass_kg", launch_config.get("propellant_mass_kg", 100.0)))
	_open_planar_demo_with_config(launch_config)
	if automated and planar_demo != null:
		planar_demo.call("start_automated_profile", float(plan.get("target_altitude_m", 180.0)))

func _open_planar_demo_with_config(config: Dictionary) -> void:
	if planar_demo != null:
		return
	navigation.visible = false
	planar_demo = PlanarDemoScene.instantiate() as Node2D
	add_child(planar_demo)
	planar_demo.connect("exit_requested", _close_planar_demo)
	planar_demo.call("configure_vehicle", config)

func _close_planar_demo() -> void:
	if planar_demo == null:
		return
	var result: Dictionary = planar_demo.call("get_telemetry")
	navigation.set_mission_result(result, "PLANAR FLIGHT ENDED")
	planar_demo.queue_free()
	planar_demo = null
	navigation.visible = true
	navigation.show_page("HANGAR")
	navigation.set_vehicle_data(vehicle_config, result)
