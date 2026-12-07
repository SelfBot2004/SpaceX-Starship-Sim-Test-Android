extends RefCounted
class_name CoastalSiteScenery

# Lightweight, deterministic Starbase/Boca Chica environment dressing.
# Public FAA/TCEQ material grounds the broad relationships; exact local
# building coordinates are intentionally treated as approximate game layout.

static func _material(color: Color, roughness: float = 0.9, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

static func _box(parent: Node3D, name: String, position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = position
	node.material_override = material
	parent.add_child(node)
	return node

static func _cylinder(parent: Node3D, name: String, position: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	node.mesh = mesh
	node.position = position
	node.material_override = material
	parent.add_child(node)
	return node

static func _road(parent: Node3D, name: String, start: Vector3, finish: Vector3, width: float, material: Material) -> void:
	var road := MeshInstance3D.new()
	road.name = name
	var mesh := BoxMesh.new()
	var length := Vector2(finish.x-start.x,finish.z-start.z).length()
	mesh.size = Vector3(width,0.12,length)
	road.mesh = mesh
	road.position = (start+finish)*0.5
	road.position.y = 0.025
	var road_direction := Vector3(finish.x-start.x,0.0,finish.z-start.z).normalized()
	road.basis = Basis.looking_at(road_direction,Vector3.UP)
	road.material_override = material
	parent.add_child(road)

static func _scrub(parent: Node3D, position: Vector3, scale: float, green: Material, dry: Material) -> void:
	var trunk := _cylinder(parent,"CoastalScrubStem",position+Vector3(0.0,0.55*scale,0.0),0.10*scale,1.1*scale,dry)
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var crown := MeshInstance3D.new()
	crown.name = "LowCoastalScrub"
	var mesh := SphereMesh.new()
	mesh.radius = 0.75*scale
	mesh.height = 1.25*scale
	mesh.radial_segments = 7
	mesh.rings = 4
	crown.mesh = mesh
	crown.position = position+Vector3(0.0,1.15*scale,0.0)
	crown.scale = Vector3(1.25,0.72,1.0)
	crown.material_override = green
	parent.add_child(crown)

static func build_starbase(parent: Node3D) -> Node3D:
	var site := Node3D.new()
	site.name = "BocaChicaStarbaseIndustrialAndCoastalScenery"
	parent.add_child(site)
	var water := MeshInstance3D.new()
	water.name = "GulfCoastOceanBackdrop"
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(24000.0,24000.0)
	water.mesh = water_mesh
	water.position = Vector3(0.0,-0.72,0.0)
	var water_mat := _material(Color(0.035,0.19,0.25),0.24,0.18)
	water_mat.metallic_specular = 0.72
	water.material_override = water_mat
	site.add_child(water)

	var asphalt := _material(Color(0.105,0.12,0.13),0.96)
	var concrete := _material(Color(0.40,0.42,0.41),0.94)
	var white := _material(Color(0.70,0.72,0.70),0.88)
	var roof := _material(Color(0.29,0.32,0.32),0.82)
	var steel := _material(Color(0.28,0.33,0.35),0.55,0.55)
	var tank_white := _material(Color(0.76,0.78,0.76),0.42,0.24)
	var scrub_green := _material(Color(0.23,0.31,0.20),1.0)
	var scrub_dry := _material(Color(0.34,0.28,0.18),1.0)

	# Broad service-road geometry; not a survey-accurate cadastral overlay.
	_road(site,"Highway4AccessSpine",Vector3(-1150.0,0.0,-360.0),Vector3(1450.0,0.0,-360.0),15.0,asphalt)
	_road(site,"ProductionCampusAccessRoad",Vector3(340.0,0.0,-360.0),Vector3(340.0,0.0,-1180.0),11.0,asphalt)
	_road(site,"LaunchAreaServiceRoad",Vector3(-420.0,0.0,-360.0),Vector3(-420.0,0.0,520.0),10.0,concrete)

	# Industrial/production zone west of the launch area: recognisable massing,
	# with deliberately restrained detail to protect mobile rendering budgets.
	var production := Node3D.new()
	production.name = "SpaceXManufacturingAndProductionCampus"
	production.position = Vector3(620.0,0.0,-850.0)
	site.add_child(production)
	for i in range(4):
		var x := float(i)*112.0
		var hall := _box(production,"ProductionHall_%02d"%i,Vector3(x,13.0,0.0),Vector3(94.0,26.0,170.0),white if i%2==0 else concrete)
		_box(production,"ProductionHallRoof_%02d"%i,Vector3(x,26.5,0.0),Vector3(94.0,1.0,170.0),roof)
		for bay in range(5):
			_box(production,"LoadingDoor_%02d_%02d"%[i,bay],Vector3(x-34.0+float(bay)*17.0,7.0,85.7),Vector3(12.0,13.0,0.8),roof)
	# Stargate / launch and landing control centre, shown as a two-storey low-rise block.
	var stargate := _box(site,"StargateLaunchLandingControlCentre",Vector3(220.0,7.0,-570.0),Vector3(74.0,14.0,42.0),white)
	_box(site,"StargateUpperControlRoom",Vector3(220.0,16.0,-570.0),Vector3(54.0,5.0,34.0),roof)
	_box(site,"StargateDarkWindowBand",Vector3(220.0,15.0,-548.4),Vector3(49.0,2.2,0.5),steel)
	stargate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	# Tank farm and process equipment near the launch infrastructure.
	var tank_positions := [Vector3(-250.0,0.0,-260.0),Vector3(-205.0,0.0,-260.0),Vector3(-160.0,0.0,-260.0),Vector3(-115.0,0.0,-260.0),Vector3(-250.0,0.0,-205.0),Vector3(-205.0,0.0,-205.0)]
	for i in range(tank_positions.size()):
		var p: Vector3 = tank_positions[i]
		_cylinder(site,"CryogenicStorageTank_%02d"%i,p+Vector3(0.0,12.0,0.0),13.0,24.0,tank_white)
		_cylinder(site,"TankFoundation_%02d"%i,p+Vector3(0.0,0.5,0.0),14.0,1.0,concrete)
	for i in range(3):
		_cylinder(site,"WaterTowerLeg_%02d"%i,Vector3(980.0+float(i)*32.0,7.0,-570.0),1.1,14.0,steel)
	_cylinder(site,"IndustrialWaterTank",Vector3(1012.0,17.0,-570.0),12.0,12.0,tank_white)

	# Retention basins / drainage ponds represented as shallow water surfaces.
	for i in range(2):
		var basin := MeshInstance3D.new()
		basin.name = "StormwaterRetentionBasin_%02d"%i
		var basin_mesh := PlaneMesh.new()
		basin_mesh.size = Vector2(125.0,72.0)
		basin.mesh = basin_mesh
		basin.position = Vector3(1050.0,-0.25,-250.0-float(i)*105.0)
		basin.material_override = water_mat
		site.add_child(basin)

	# Barrier-island scrub is sparse and low; avoid a lush inland-forest look at Boca Chica.
	for i in range(46):
		var x := -1450.0+float((i*173)%2850)
		var z := 650.0+float((i*97)%1150)
		if Vector2(x+120.0,z).length() < 340.0:
			continue
		_scrub(site,Vector3(x,0.0,z),0.75+float(i%4)*0.18,scrub_green,scrub_dry)
	for i in range(28):
		var x := 1120.0+float((i*71)%900)
		var z := -1200.0+float((i*113)%1900)
		_scrub(site,Vector3(x,0.0,z),0.8+float(i%3)*0.2,scrub_green,scrub_dry)

	# Low sand-dune forms add a readable coastal horizon without a costly heightfield.
	var dune_mat := _material(Color(0.43,0.39,0.29),1.0)
	for i in range(12):
		var dune := MeshInstance3D.new()
		dune.name = "CoastalDune_%02d"%i
		var dune_mesh := SphereMesh.new()
		dune_mesh.radius = 1.0
		dune_mesh.height = 1.0
		dune_mesh.radial_segments = 12
		dune_mesh.rings = 6
		dune.mesh = dune_mesh
		dune.scale = Vector3(85.0+float(i%3)*22.0,5.0+float(i%2)*2.0,42.0+float(i%4)*8.0)
		dune.position = Vector3(-1350.0+float(i)*225.0,1.0,1350.0+float(i%3)*105.0)
		dune.material_override = dune_mat
		site.add_child(dune)

	# Seven additional pads / stands extend the active game-world property boundary.
	_build_expanded_launch_complexes(site)
	return site


static func _build_expanded_launch_complexes(site: Node3D) -> void:
	var concrete := _material(Color(0.38,0.41,0.42),0.92)
	var dark := _material(Color(0.08,0.11,0.13),0.78,0.35)
	var steel := _material(Color(0.28,0.34,0.37),0.5,0.72)
	var white := _material(Color(0.72,0.75,0.74),0.7,0.18)
	var hazard := _material(Color(0.95,0.36,0.07),0.62,0.2)
	var amber := _material(Color(0.95,0.58,0.12),0.68,0.12)
	var facilities := [
		{"id":"OLM_COMPLEX_NORTH","position":Vector3(-980.0,0.0,180.0),"modern":true,"height":145.0},
		{"id":"OLM_COMPLEX_EAST","position":Vector3(-420.0,0.0,780.0),"modern":true,"height":145.0},
		{"id":"OLM_COMPLEX_SOUTH","position":Vector3(420.0,0.0,780.0),"modern":true,"height":145.0},
		{"id":"OLM_COMPLEX_COAST","position":Vector3(1030.0,0.0,260.0),"modern":true,"height":145.0},
		{"id":"LEGACY_TEST_STAND_A","position":Vector3(-1250.0,0.0,1050.0),"modern":false,"height":82.0},
		{"id":"CATCH_TOWER_WEST","position":Vector3(-250.0,0.0,1390.0),"modern":false,"height":112.0},
		{"id":"CATCH_TOWER_EAST","position":Vector3(850.0,0.0,1260.0),"modern":false,"height":112.0}
	]
	for facility in facilities:
		var id := str(facility.id)
		var origin: Vector3 = facility.position
		var modern := bool(facility.modern)
		var height := float(facility.height)
		var complex := Node3D.new()
		complex.name = id
		complex.position = origin
		site.add_child(complex)
		_box(complex,"ReinforcedLaunchHardstand",Vector3(0.0,0.0,0.0),Vector3(150.0,0.8,150.0),concrete)
		_box(complex,"FlameTrenchApron",Vector3(0.0,0.2,48.0),Vector3(54.0,0.5,70.0),dark)
		_box(complex,"ServiceApron",Vector3(-92.0,0.1,-15.0),Vector3(42.0,0.4,110.0),concrete)
		# Each new complex has a low-poly structural tower and a distinct top silhouette.
		for x in [-18.0,18.0]:
			for z in [-22.0,22.0]:
				_box(complex,"TowerLeg",Vector3(x,height*0.5,z),Vector3(2.6,height,2.6),steel)
		for level in range(int(ceil(height/14.0))):
			var y := minf(float(level)*14.0,height)
			for z in [-22.0,22.0]:
				_box(complex,"TowerCrossMember",Vector3(0.0,y,z),Vector3(39.0,0.9,0.9),dark)
			for x in [-18.0,18.0]:
				_box(complex,"TowerSideMember",Vector3(x,y,0.0),Vector3(0.9,0.9,46.0),dark)
				_box(complex,"TowerDiagonal",Vector3(x,y+6.0,0.0),Vector3(0.65,13.0,0.65),steel)
		for deck_y in [height*0.25,height*0.5,height*0.75]:
			_box(complex,"TowerServiceDeck",Vector3(0.0,deck_y,-22.0),Vector3(43.0,0.9,49.0),dark)
		if modern:
			# Modern OLM-style mount: support ring, pipework, fluid interfaces and twin service towers.
			_box(complex,"OrbitalLaunchMountDeck",Vector3(0.0,7.0,0.0),Vector3(34.0,3.0,34.0),steel)
			_box(complex,"FlameDeflector",Vector3(0.0,1.0,42.0),Vector3(42.0,1.4,38.0),dark)
			for x in [-15.0,15.0]:
				_box(complex,"OLMServiceColumn",Vector3(x,18.0,-3.0),Vector3(2.4,28.0,2.4),steel)
				_box(complex,"QuickDisconnectArm",Vector3(x*1.8,34.0,-9.0),Vector3(2.0,2.0,20.0),amber)
			for pipe_x in [-27.0,-22.0,22.0,27.0]:
				_cylinder(complex,"OLMFluidPipe",Vector3(pipe_x,9.0,-4.0),0.65,18.0,white)
			for arm_side in [-1.0,1.0]:
				_box(complex,"ChopstickCatchArm",Vector3(arm_side*24.0,height-5.0,-17.0),Vector3(2.8,3.0,45.0),hazard)
				_box(complex,"ChopstickTip",Vector3(arm_side*24.0,height-5.0,-39.0),Vector3(4.0,4.0,4.0),amber)
			_box(complex,"TowerCrownBridge",Vector3(0.0,height-2.0,-22.0),Vector3(43.0,3.0,3.0),steel)
		else:
			# Legacy test stands and catch-only towers: no OLM deck or vehicle hold-down mount.
			# Their open centre is retained for a vehicle suspended in the catch envelope.
			for side in [-1.0,1.0]:
				_box(complex,"OpenCatchArm",Vector3(side*23.0,height-4.0,-17.0),Vector3(3.0,3.4,48.0),steel)
				_box(complex,"CatchContactHead",Vector3(side*23.0,height-4.0,-40.0),Vector3(4.5,4.0,5.0),hazard)
			_box(complex,"LegacyInstrumentDeck",Vector3(0.0,height*0.42,-22.0),Vector3(48.0,1.2,48.0),dark)
			if id == "LEGACY_TEST_STAND_A":
				_box(complex,"LegacyStaticTestMount",Vector3(0.0,5.0,0.0),Vector3(18.0,8.0,18.0),steel)
		# Low-detail service buildings and tank clusters distinguish each operating area.
		_box(complex,"EquipmentShelter",Vector3(-62.0,5.0,-48.0),Vector3(32.0,10.0,24.0),white)
		for tank_index in range(3):
			_cylinder(complex,"LocalCryogenicTank_%d"%tank_index,Vector3(62.0+float(tank_index)*13.0,8.0,-42.0),5.0,16.0,white)
		var collision := StaticBody3D.new()
		collision.name = "LaunchComplexCollisionEnvelope"
		var collision_shape := CollisionShape3D.new()
		var collision_box := BoxShape3D.new()
		collision_box.size = Vector3(155.0,height+8.0,155.0)
		collision_shape.shape = collision_box
		collision_shape.position.y = (height+8.0)*0.5
		collision.add_child(collision_shape)
		complex.add_child(collision)
	# Extend the simulated property boundary around the expanded coastal campus.
	var fence_mat := _material(Color(0.24,0.29,0.30),0.82,0.45)
	var fence_points := [Vector3(-1600.0,0.0,-520.0),Vector3(1550.0,0.0,-520.0),Vector3(1550.0,0.0,1580.0),Vector3(-1600.0,0.0,1580.0)]
	for i in range(fence_points.size()):
		var a: Vector3 = fence_points[i]
		var b: Vector3 = fence_points[(i+1)%fence_points.size()]
		_road(site,"ExpandedPropertyPerimeter_%d"%i,a+Vector3(0.0,2.0,0.0),b+Vector3(0.0,2.0,0.0),0.45,fence_mat)
	for gate_pos in [Vector3(-1400.0,3.0,-520.0),Vector3(340.0,3.0,-520.0),Vector3(1500.0,3.0,700.0)]:
		_box(site,"SecurityGatehouse",gate_pos,Vector3(18.0,6.0,12.0),white)