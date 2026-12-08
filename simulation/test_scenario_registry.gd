class_name TestScenarioRegistry
extends RefCounted
## Deterministic, disposable QA starting states. These snapshots never write to player save files.

const Simulator = preload("res://simulation/flight_simulator.gd")
const TowerRegistry = preload("res://simulation/catch_tower_registry.gd")

const SCHEMA_VERSION := 1

const SCENARIOS := [
	{
		"id": "pad_ready",
		"title": "Launch preparation",
		"description": "Full two-stage stack on the pad, engines off and fuel loaded.",
		"checks": ["configuration", "ignition", "launch controls"]
	},
	{
		"id": "powered_ascent",
		"title": "Powered ascent",
		"description": "Live Super Heavy ascent with altitude, velocity and engine telemetry.",
		"checks": ["throttle", "pitch", "gimbal", "roll", "telemetry"]
	},
	{
		"id": "stage_separation",
		"title": "Stage separation",
		"description": "Just after separation, with independent ship and booster bodies.",
		"checks": ["separation", "independent bodies", "mass and momentum"]
	},
	{
		"id": "booster_boostback",
		"title": "Super Heavy recovery — return",
		"description": "Detached booster at high altitude, ready to exercise return guidance.",
		"checks": ["boostback guidance", "entry transition", "booster controls"]
	},
	{
		"id": "booster_terminal_catch",
		"title": "Super Heavy recovery — tower catch",
		"description": "Booster aligned with the selected tower inside the simplified catch envelope.",
		"checks": ["tower selection", "catch envelope", "catch event"]
	},
	{
		"id": "ship_bellyflop",
		"title": "Starship recovery — belly-flop",
		"description": "Ship in atmospheric descent with entry guidance enabled.",
		"checks": ["entry phase", "attitude control", "flap/entry UI"]
	},
	{
		"id": "ship_landing_burn",
		"title": "Starship recovery — landing burn",
		"description": "Ship at the landing-burn test altitude with a descending flight state.",
		"checks": ["flip/landing transition", "landing guidance", "throttle response"]
	},
	{
		"id": "ship_terminal_catch",
		"title": "Starship recovery — tower catch",
		"description": "Ship positioned in the simplified tower-catch envelope.",
		"checks": ["ship tower selection", "catch envelope", "catch event"]
	}
]

func scenario_list() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in SCENARIOS:
		result.append(item.duplicate(true))
	return result

func scenario_ids() -> Array[String]:
	var result: Array[String] = []
	for item in SCENARIOS:
		result.append(str(item.id))
	return result

func get_scenario(scenario_id: String) -> Dictionary:
	for item in SCENARIOS:
		if str(item.id) == scenario_id:
			return item.duplicate(true)
	return {}

func build_snapshot(scenario_id: String) -> Dictionary:
	var definition := get_scenario(scenario_id)
	if definition.is_empty():
		return {}
	var simulator = Simulator.new()
	match scenario_id:
		"pad_ready":
			pass
		"powered_ascent":
			_set_vehicle(simulator.vehicle, Vector2(0.0, 18000.0), Vector2(85.0, 720.0), deg_to_rad(4.0), true, 24.0)
			var booster = simulator.stack.stages[0]
			booster.engines_ignited = true
			booster.throttle = 0.82
		"stage_separation":
			_prepare_separated_stack(simulator)
			_set_vehicle(simulator.vehicle, Vector2(12000.0, 72000.0), Vector2(1350.0, 480.0), deg_to_rad(8.0), true, 95.0)
			_set_booster(simulator.booster_body, Vector2(11995.0, 71998.0), Vector2(1351.0, 479.0), deg_to_rad(8.0), true, 95.0)
		"booster_boostback":
			_prepare_separated_stack(simulator)
			_set_vehicle(simulator.vehicle, Vector2(80000.0, 115000.0), Vector2(2100.0, 30.0), 0.0, false, 260.0)
			_set_booster(simulator.booster_body, Vector2(25000.0, 60000.0), Vector2(350.0, -120.0), deg_to_rad(-8.0), true, 220.0)
			simulator.booster_recovery.reset(0.0)
			simulator.booster_recovery_active = true
			simulator.set_booster_catch_tower(TowerRegistry.TOWER_2)
		"booster_terminal_catch":
			_prepare_separated_stack(simulator)
			_set_vehicle(simulator.vehicle, Vector2(80000.0, 115000.0), Vector2(2100.0, 30.0), 0.0, false, 260.0)
			_set_booster(simulator.booster_body, Vector2(0.0, 50.0), Vector2.ZERO, 0.0, true, 80.0)
			simulator.booster_recovery.reset(0.0)
			simulator.booster_recovery_active = true
			simulator.set_booster_catch_tower(TowerRegistry.TOWER_2)
		"ship_bellyflop":
			_prepare_separated_stack(simulator)
			_set_vehicle(simulator.vehicle, Vector2(35000.0, 25000.0), Vector2(1150.0, -260.0), deg_to_rad(48.0), true, 150.0)
			_set_booster(simulator.booster_body, Vector2(0.0, 50.0), Vector2.ZERO, 0.0, false, 80.0)
			simulator.booster_caught = true
			simulator.engage_entry_guidance()
		"ship_landing_burn":
			_prepare_separated_stack(simulator)
			_set_vehicle(simulator.vehicle, Vector2(0.0, 1200.0), Vector2(0.0, -42.0), 0.0, true, 160.0)
			_set_booster(simulator.booster_body, Vector2(0.0, 50.0), Vector2.ZERO, 0.0, false, 80.0)
			simulator.booster_caught = true
			simulator.engage_entry_guidance()
		"ship_terminal_catch":
			_prepare_separated_stack(simulator)
			_set_vehicle(simulator.vehicle, Vector2(0.0, 50.0), Vector2.ZERO, 0.0, true, 100.0)
			_set_booster(simulator.booster_body, Vector2(0.0, 50.0), Vector2.ZERO, 0.0, false, 80.0)
			simulator.booster_caught = true
			simulator.set_ship_catch_tower(TowerRegistry.TOWER_2)
		_:
			return {}
	var state: Dictionary = simulator.to_dict()
	return {
		"schema_version": SCHEMA_VERSION,
		"scenario_id": scenario_id,
		"title": str(definition.title),
		"description": str(definition.description),
		"expected_checks": definition.checks.duplicate(),
		"state": state
	}

func validate_snapshot(snapshot: Dictionary) -> bool:
	if int(snapshot.get("schema_version", 0)) != SCHEMA_VERSION:
		return false
	var scenario_id := str(snapshot.get("scenario_id", ""))
	if get_scenario(scenario_id).is_empty():
		return false
	var state: Variant = snapshot.get("state", null)
	if not state is Dictionary or int(state.get("schema_version", 0)) != 1:
		return false
	return state.get("vehicle", null) is Dictionary and state.get("stack", null) is Dictionary

func _prepare_separated_stack(simulator) -> void:
	simulator.vehicle.position_m = Vector2(0.0, 70000.0)
	simulator.vehicle.velocity_m_s = Vector2(1200.0, 500.0)
	simulator.ignite_active_stage(1.0)
	simulator.separate_stage(2.0)
	simulator.booster_recovery_active = false
	simulator.booster_caught = false
	simulator.ship_caught = false

func _set_vehicle(body, position: Vector2, velocity: Vector2, attitude: float, powered: bool, time_s: float) -> void:
	body.position_m = position
	body.velocity_m_s = velocity
	body.attitude_rad = attitude
	body.thrust_direction_rad = attitude
	body.angular_velocity_rad_s = 0.0
	body.axial_roll_rad = 0.0
	body.axial_roll_rate_rad_s = 0.0
	body.powered = powered
	body.simulation_time_s = time_s
	body.flight_phase = "FLIGHT" if position.y >= 10000.0 else "ENTRY"
	body.max_q_pa = 0.0
	body.acceleration_m_s2 = Vector2.ZERO
	body.last_throttle_command = 0.0
	body.last_gimbal_command_rad = 0.0

func _set_booster(body, position: Vector2, velocity: Vector2, attitude: float, powered: bool, time_s: float) -> void:
	if body == null:
		return
	_set_vehicle(body, position, velocity, attitude, powered, time_s)
