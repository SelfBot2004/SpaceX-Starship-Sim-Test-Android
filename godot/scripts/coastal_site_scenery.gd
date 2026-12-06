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
	road.look_at(Vector3(finish.x,road.position.y,finish.z),Vector3.UP)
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

static func build_starbase(parent: Node3D) -> void:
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
