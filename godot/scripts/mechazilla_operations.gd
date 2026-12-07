extends Node3D
class_name MechazillaOperations

# Shared, site-configurable Mechazilla operations controller.
# Geometry and operating envelopes are game-scale approximations, not engineering CAD.

var site_id := "STARBASE"
var vehicle: FlightVehicle
var tower_root: Node3D
var carriage: Node3D
var arm_pivots: Array[Node3D] = []
var service_boom: Node3D
var service_hose: MeshInstance3D
var arm_extension := 0.0
var carriage_height := 75.0
var tower_height_m := 146.0
var catch_height_m := 75.0
var carriage_max_m := 132.0
var operations_state := "IDLE"
var last_phase := ""
var catch_alignment := 0.0
var catch_locked := false
var fault_reason := ""
var fuel_service_active := false
var countdown_seconds := -1.0
var launch_release_complete := false
var catch_load_estimate_n := 0.0
var fuel_transfer_rate_kg_s := 8000.0
var fuel_transferred_this_session_kg := 0.0
var arm_sweep_direction := Vector3.FORWARD
var residential_mode := false
var launch_enabled := true
var catch_enabled := true
var has_olm := true
var arm_sweep_yaw := 0.0
var facility_label := ""


func configure(parent: Node3D, bound_vehicle: FlightVehicle, selected_site: String, install_position: Vector3 = Vector3.ZERO, install_yaw: float = 0.0, is_residential: bool = false, facility_config: Dictionary = {}) -> void:
	vehicle = bound_vehicle
	site_id = selected_site
	residential_mode = is_residential
	facility_label = str(facility_config.get("label",selected_site))
	launch_enabled = bool(facility_config.get("launch_enabled",not residential_mode))
	catch_enabled = bool(facility_config.get("catch_enabled",true))
	has_olm = bool(facility_config.get("has_olm",not residential_mode))
	tower_height_m = float(facility_config.get("tower_height_m",65.0 if residential_mode else 146.0))
	catch_height_m = float(facility_config.get("catch_height_m",47.0 if residential_mode else 75.0))
	carriage_max_m = float(facility_config.get("carriage_max_m",58.0 if residential_mode else 132.0))
	arm_sweep_yaw = deg_to_rad(float(facility_config.get("arm_sweep_yaw",0.0)))
	carriage_height = catch_height_m
	position = install_position
	rotation.y = install_yaw
	name = "ResidentialMechazilla" if residential_mode else "MechazillaLaunchTower"
	parent.add_child(self)
	_build_installation()

func _mat(color: Color, metal: float = 0.65) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = 0.48
	return m

func _beam(parent: Node3D, a: Vector3, b: Vector3, thickness: float, material: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(thickness, thickness, a.distance_to(b))
	node.mesh = mesh
	node.position = (a + b) * 0.5
	node.material_override = material
	parent.add_child(node)
	var direction := (b-a).normalized()
	node.basis = Basis.looking_at(direction,Vector3.FORWARD if absf(direction.dot(Vector3.UP)) > 0.98 else Vector3.UP)

func _build_installation() -> void:
	tower_root = self
	var steel := _mat(Color(0.25,0.30,0.33),0.82)
	var dark := _mat(Color(0.07,0.09,0.11),0.72)
	var hazard := _mat(Color(0.95,0.38,0.07),0.35)
	var leg_index := 0
	for x in [-12.0,12.0]:
		for z in [-25.0,-7.0]:
			var leg_body := StaticBody3D.new()
			leg_body.name = "TowerLegCollisionBody_%02d" % leg_index
			leg_body.position = Vector3(x,tower_height_m*0.5,z)
			var leg_shape := CollisionShape3D.new()
			var leg_box := BoxShape3D.new()
			leg_box.size = Vector3(2.0,tower_height_m,2.0)
			leg_shape.shape = leg_box
			leg_body.add_child(leg_shape)
			var leg := MeshInstance3D.new()
			var leg_mesh := BoxMesh.new()
			leg_mesh.size = Vector3(2.0,tower_height_m,2.0)
			leg.mesh = leg_mesh
			leg.material_override = steel
			leg_body.add_child(leg)
			tower_root.add_child(leg_body)
			leg_index += 1
		for level in range(int(ceil(tower_height_m/14.6))):
			var y0 := float(level)*14.6
			var y1 := minf(y0+14.6,tower_height_m)
			_beam(tower_root,Vector3(x,y0,-25.0),Vector3(x,y0,-7.0),0.9,dark)
			_beam(tower_root,Vector3(x,y0,-25.0),Vector3(x,y1,-7.0),0.65,steel)
			_beam(tower_root,Vector3(x,y0,-7.0),Vector3(x,y1,-25.0),0.65,steel)
	for z in [-25.0,-7.0]:
		for level in range(int(ceil(tower_height_m/14.6))):
			var y0 := float(level)*14.6
			var y1 := minf(y0+14.6,tower_height_m)
			_beam(tower_root,Vector3(-12.0,y0,z),Vector3(12.0,y0,z),0.9,dark)
			_beam(tower_root,Vector3(-12.0,y0,z),Vector3(12.0,y1,z),0.65,steel)
			_beam(tower_root,Vector3(12.0,y0,z),Vector3(-12.0,y1,z),0.65,steel)
	for x in [-12.0,12.0]:
		_beam(tower_root,Vector3(x,4.0,-16.0),Vector3(x,tower_height_m-4.0,-16.0),0.35,dark)
	for y in [tower_height_m*0.22,tower_height_m*0.42,tower_height_m*0.62,tower_height_m*0.82]:
		var deck := MeshInstance3D.new()
		var deck_mesh := BoxMesh.new()
		deck_mesh.size = Vector3(29.0,0.7,21.0)
		deck.mesh = deck_mesh
		deck.position = Vector3(0.0,y,-16.0)
		deck.material_override = dark
		tower_root.add_child(deck)

	# Carriage is a real moving scene node on the tower rails.
	carriage = Node3D.new()
	carriage.name = "MovingCatchCarriage"
	carriage.position = Vector3(0.0,catch_height_m,-16.0)
	tower_root.add_child(carriage)
	var platform := MeshInstance3D.new()
	var platform_mesh := BoxMesh.new()
	platform_mesh.size = Vector3(29.0,3.5,8.0)
	platform.mesh = platform_mesh
	platform.material_override = steel
	carriage.add_child(platform)
	for side in [-1.0,1.0]:
		var arm := Node3D.new()
		arm.name = "ChopstickArmLeft" if side < 0.0 else "ChopstickArmRight"
		arm.position = Vector3(side*11.5,catch_height_m,0.0)
		tower_root.add_child(arm)
		var beam := MeshInstance3D.new()
		var beam_mesh := BoxMesh.new()
		beam_mesh.size = Vector3(1.8,2.4,28.0)
		beam.mesh = beam_mesh
		beam.position.z = -14.0
		beam.material_override = steel
		arm.add_child(beam)
		var ram := MeshInstance3D.new()
		var ram_mesh := CylinderMesh.new()
		ram_mesh.top_radius = 0.28
		ram_mesh.bottom_radius = 0.36
		ram_mesh.height = 6.0
		ram.mesh = ram_mesh
		ram.rotation.z = PI/2.0
		ram.position = Vector3(0.0,-1.3,-10.0)
		ram.material_override = dark
		arm.add_child(ram)
		var pad := MeshInstance3D.new()
		var pad_mesh := BoxMesh.new()
		pad_mesh.size = Vector3(1.2,1.6,2.0)
		pad.mesh = pad_mesh
		pad.position = Vector3(0.0,-0.4,0.0)
		pad.material_override = hazard
		arm.add_child(pad)
		var pad_body := StaticBody3D.new()
		pad_body.name = "CatchPadContactBody"
		var pad_shape := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.2,1.6,2.0)
		pad_shape.shape = shape
		pad_shape.position = Vector3(0.0,-0.4,0.0)
		pad_body.add_child(pad_shape)
		arm.add_child(pad_body)
		arm_pivots.append(arm)

	# Retractable launch quick-disconnect / service boom at the launch mount.
	service_boom = Node3D.new()
	service_boom.name = "RetractableQuickDisconnectBoom"
	service_boom.position = Vector3(-120.0,18.0,0.0)
	service_boom.visible = not residential_mode and launch_enabled
	add_child(service_boom)
	var boom := MeshInstance3D.new()
	var boom_mesh := BoxMesh.new()
	boom_mesh.size = Vector3(2.0,2.0,34.0)
	boom.mesh = boom_mesh
	boom.position.z = -17.0
	boom.material_override = steel
	service_boom.add_child(boom)
	service_hose = MeshInstance3D.new()
	var hose_mesh := CylinderMesh.new()
	hose_mesh.top_radius = 0.28
	hose_mesh.bottom_radius = 0.28
	hose_mesh.height = 18.0
	service_hose.mesh = hose_mesh
	service_hose.position = Vector3(0.0,0.0,-30.0)
	service_hose.material_override = hazard
	service_boom.add_child(service_hose)
	var beacon := OmniLight3D.new()
	beacon.light_color = Color(1.0,0.16,0.05)
	beacon.light_energy = 0.8
	beacon.omni_range = 18.0
	beacon.position = Vector3(0.0,tower_height_m+3.0,-16.0)
	tower_root.add_child(beacon)

func update_system(delta: float, active_vehicle: FlightVehicle) -> void:
	if active_vehicle == null:
		return
	vehicle = active_vehicle
	var propulsion_active := vehicle.throttle_command > 0.001 or vehicle.current_thrust_n > 1.0
	if fuel_service_active and not residential_mode and not propulsion_active and vehicle.autopilot_phase in ["IDLE","LANDED"]:
		var available_capacity := maxf(vehicle.initial_propellant_kg-vehicle.propellant_remaining_kg,0.0)
		var transferred := minf(available_capacity,fuel_transfer_rate_kg_s*delta)
		vehicle.propellant_remaining_kg += transferred
		vehicle.mass = vehicle.dry_mass_kg+vehicle.propellant_remaining_kg
		fuel_transferred_this_session_kg += transferred
	if operations_state == "COUNTDOWN":
		countdown_seconds = maxf(countdown_seconds-delta,0.0)
		if countdown_seconds <= 0.0:
			fuel_service_active = false
			operations_state = "LAUNCH_RELEASE"
			vehicle.start_automated_test_flight()
	var phase := str(vehicle.autopilot_phase)
	var altitude := vehicle.get_altitude_m()
	var offset := vehicle.global_position-vehicle.target_position
	var horizontal_error := Vector2(offset.x,offset.z).length()
	var speed := vehicle.linear_velocity.length()
	var upright_error := vehicle.global_basis.y.angle_to(Vector3.UP)
	var recovery_window := catch_enabled and phase == "LANDING" and altitude <= catch_height_m-27.0 and altitude >= maxf(catch_height_m-57.0,8.0)
	var capture_window := recovery_window and horizontal_error <= 18.0 and speed <= 24.0 and upright_error <= deg_to_rad(18.0)

	if phase in ["ASCENT","ASCENT_ENGINE_OUT"]:
		operations_state = "LAUNCH_RELEASE"
		fuel_service_active = false
		countdown_seconds = -1.0
		launch_release_complete = true
		arm_extension = move_toward(arm_extension,0.0,delta*0.9)
		carriage_height = move_toward(carriage_height,carriage_max_m,delta*4.0)
	elif phase in ["BELLYFLOP","FLIP","REENTRY"]:
		operations_state = "ARMS_STOWED"
		arm_extension = move_toward(arm_extension,0.0,delta*0.7)
		carriage_height = move_toward(carriage_height,catch_height_m,delta*2.5)
	elif recovery_window:
		operations_state = "CATCH_POSITIONING" if capture_window else "RECOVERY_HOLD"
		carriage_height = move_toward(carriage_height,catch_height_m,delta*3.0)
		arm_extension = move_toward(arm_extension,1.0 if capture_window else 0.0,delta*(0.45 if capture_window else 0.7))
		catch_alignment = clampf(1.0-horizontal_error/18.0,0.0,1.0)*clampf(1.0-speed/24.0,0.0,1.0)*clampf(1.0-upright_error/deg_to_rad(18.0),0.0,1.0)
	elif phase == "CAUGHT":
		operations_state = "CAPTURE_LOCKED"
		catch_locked = true
		arm_extension = 1.0
		carriage_height = catch_height_m
		catch_load_estimate_n = vehicle.mass*float(vehicle.atmosphere_settings.get("gravity_m_s2",9.81))
	elif phase in ["IDLE","LANDED","NO FUEL"]:
		operations_state = "SERVICING_READY" if launch_enabled else "RECOVERY_STANDBY"
		fuel_service_active = phase == "IDLE" and launch_enabled
		arm_extension = move_toward(arm_extension,0.0,delta*0.8)
		carriage_height = move_toward(carriage_height,catch_height_m,delta*2.0)
		if phase != "CAUGHT":
			catch_locked = false
	else:
		operations_state = "STANDBY"

	# Arms are independent, smooth, and collision geometry follows their animated parents.
	for i in range(arm_pivots.size()):
		var side := -1.0 if i == 0 else 1.0
		arm_pivots[i].position.x = side*lerpf(11.5,5.25,arm_extension)
		arm_pivots[i].position.y = carriage_height
		arm_pivots[i].rotation.y = arm_sweep_yaw + side*deg_to_rad(lerpf(42.0 if residential_mode else 8.0,0.0,arm_extension))
	vehicle.catch_arms_ready = catch_enabled and phase == "LANDING" and arm_extension >= 0.98
	carriage.position.y = carriage_height
	service_boom.rotation.y = deg_to_rad(18.0 if fuel_service_active else -72.0)
	if service_hose != null:
		service_hose.visible = fuel_service_active
	if phase != last_phase:
		last_phase = phase

func begin_countdown(seconds: float = 10.0) -> bool:
	if not launch_enabled:
		fault_reason = "This facility is configured for recovery only; launch operations are disabled."
		return false
	if vehicle == null or vehicle.autopilot_phase not in ["IDLE","LANDED"]:
		fault_reason = "Vehicle must be secured at the pad before countdown."
		return false
	var fuel_fraction := vehicle.propellant_remaining_kg / maxf(vehicle.initial_propellant_kg,0.001)
	if fuel_fraction < 0.95:
		fault_reason = "Propellant servicing must reach 95% before countdown (current " + str(snappedf(fuel_fraction*100.0,0.1)) + "%)."
		return false
	fault_reason = ""
	countdown_seconds = clampf(seconds,1.0,60.0)
	operations_state = "COUNTDOWN"
	fuel_service_active = true
	launch_release_complete = false
	return true

func tick_countdown(delta: float) -> bool:
	if operations_state != "COUNTDOWN":
		return false
	countdown_seconds = maxf(countdown_seconds-delta,0.0)
	if countdown_seconds <= 0.0:
		fuel_service_active = false
		operations_state = "RELEASE"
		return true
	return false

func command(command_name: String) -> bool:
	match command_name:
		"PREPARE":
			if not launch_enabled:
				fault_reason = "This facility is configured for recovery only; launch servicing is disabled."
				return false
			if vehicle == null or vehicle.autopilot_phase not in ["IDLE","LANDED"]:
				fault_reason = "Vehicle must be on the launch mount to prepare."
				return false
			fuel_service_active = true
			operations_state = "SERVICING"
			arm_extension = 0.0
			return true
		"COUNTDOWN":
			return begin_countdown(10.0)
		"ABORT":
			abort_operations("operator_abort")
			return true
		"ARMS_OPEN":
			if catch_enabled and vehicle != null and vehicle.autopilot_phase == "LANDING":
				arm_extension = 0.0
				operations_state = "ARMS_OPEN"
				return true
			return false
		"RESET":
			abort_operations("operator_reset")
			catch_locked = false
			catch_alignment = 0.0
			carriage_height = catch_height_m
			return true
	return false

func abort_operations(reason: String = "operator_abort") -> void:
	countdown_seconds = -1.0
	fuel_service_active = false
	operations_state = "SAFE"
	fault_reason = reason
	arm_extension = 0.0

func get_status() -> Dictionary:
	return {
		"site_id":site_id,
		"facility_label":facility_label,
		"launch_enabled":launch_enabled,
		"catch_enabled":catch_enabled,
		"has_olm":has_olm,
		"state":operations_state,
		"arm_extension":arm_extension,
		"carriage_height_m":carriage_height,
		"catch_alignment":catch_alignment,
		"catch_locked":catch_locked,
		"catch_load_estimate_n":catch_load_estimate_n,
		"fuel_service_active":fuel_service_active,
		"fuel_transferred_this_session_kg":fuel_transferred_this_session_kg,
		"countdown_seconds":countdown_seconds,
		"fault_reason":fault_reason
	}
