extends Control
## Orthographic 2D flight renderer. Planar physics stay authoritative; sprite frames
## communicate the cylindrical vehicle's axial roll without introducing 3D physics.

const WORLD_SPRITE_ATLAS: Texture2D = preload("res://assets/sprites/world_atlas.svg")
const SKY_BACKGROUND: Texture2D = preload("res://assets/sprites/sky_background.svg")
const DUAL_TOWER_ATLAS: Texture2D = preload("res://assets/sprites/starbase_dual_tower_atlas.svg")
const VehicleSpriteLayer = preload("res://app/vehicle_sprite_layer.gd")

var ship_sprite_layer: Node2D
var booster_sprite_layer: Node2D

var simulator

func _ready() -> void:
	ship_sprite_layer = VehicleSpriteLayer.new()
	ship_sprite_layer.name = "ShipSpriteLayer"
	ship_sprite_layer.z_index = 10
	add_child(ship_sprite_layer)
	booster_sprite_layer = VehicleSpriteLayer.new()
	booster_sprite_layer.name = "BoosterSpriteLayer"
	booster_sprite_layer.z_index = 9
	add_child(booster_sprite_layer)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_texture_rect(SKY_BACKGROUND, Rect2(Vector2.ZERO, size), false)
	var sim_time: float = float(simulator.vehicle.simulation_time_s) if simulator != null else 0.0
	_draw_world_sprites(w, h, sim_time)
	var altitude := 0.0
	var attitude := 0.0
	var axial_roll := 0.0
	var speed := 0.0
	var downrange := 0.0
	var camera_scale := 1.0
	if simulator != null and simulator.vehicle != null:
		altitude = maxf(0.0, simulator.vehicle.position_m.y)
		attitude = simulator.vehicle.attitude_rad
		axial_roll = simulator.vehicle.axial_roll_rad
		speed = simulator.vehicle.velocity_m_s.length()
		downrange = simulator.vehicle.position_m.x
		camera_scale = lerpf(1.0, 0.62, clampf(altitude / 150000.0, 0.0, 1.0))
	var horizon_y := h * 0.78 + clampf(altitude / 250000.0, 0.0, 1.0) * h * 0.12
	_draw_environment_sprites(w, h, horizon_y, downrange, altitude)
	var craft_center := Vector2(w * 0.5, h * 0.53)
	if simulator != null:
		var is_saturn_v: bool = simulator.selected_vehicle_variant_id == "saturn.saturn_v"
		if is_saturn_v:
			ship_sprite_layer.visible = false
			booster_sprite_layer.visible = false
			_draw_saturn_v_assembly(craft_center, attitude, sim_time, camera_scale)
			_draw_saturn_v_detached_stages(craft_center, attitude, sim_time, camera_scale)
		else:
			ship_sprite_layer.visible = true
			booster_sprite_layer.visible = true
			var active_stage = simulator.stack.active_stage()
			var is_booster: bool = active_stage != null and (active_stage.stage_role == "booster" or active_stage.stage_id == "super_heavy")
			var active_throttle: float = float(active_stage.throttle) if active_stage != null else 0.5
			var active_variant_id := str(simulator.selected_booster_variant_id if is_booster else simulator.selected_ship_variant_id)
			if active_variant_id.is_empty():
				active_variant_id = str(simulator.selected_vehicle_variant_id)
			var active_engine_count: int = int(active_stage.engine_count) if active_stage != null else 6
			ship_sprite_layer.configure(craft_center, attitude, axial_roll, is_booster, simulator.vehicle.powered, simulator.vehicle.propellant_kg, active_throttle, camera_scale, sim_time, active_variant_id, active_engine_count, str(simulator.selected_hot_stage_interface), int(active_stage.sea_level_engine_count) if active_stage != null else 0, int(active_stage.vacuum_engine_count) if active_stage != null else 0)
			if simulator.booster_body != null:
				var separation := Vector2(-w * 0.19, clampf((simulator.vehicle.position_m.y - simulator.booster_body.position_m.y) * 0.0008, -h * 0.2, h * 0.2))
				var detached_booster_engine_count := 33
				if not simulator.detached_stage_bodies.is_empty():
					var detached_booster_id := str(simulator.detached_stage_bodies.back().get("stage_id", ""))
					for detached_stage in simulator.stack.stages:
						if detached_stage.stage_id == detached_booster_id:
							detached_booster_engine_count = int(detached_stage.engine_count)
							break
				booster_sprite_layer.configure(craft_center + separation, simulator.booster_body.attitude_rad, simulator.booster_body.axial_roll_rad, true, simulator.booster_body.powered, simulator.booster_body.propellant_kg, 0.5, camera_scale, sim_time, str(simulator.selected_booster_variant_id), detached_booster_engine_count)
			else:
				booster_sprite_layer.visible = false
		if speed > 80.0:
			_draw_motion_streaks(craft_center, speed, sim_time)
	else:
		ship_sprite_layer.visible = false
		booster_sprite_layer.visible = false
	_draw_hud_text(Vector2(24, 34), "KENNEDY LC-39A / SATURN V" if simulator != null and simulator.selected_vehicle_variant_id == "saturn.saturn_v" else "STARBASE FLIGHT TEST  /  2D FLIGHT PLANE", 17, Color(0.72, 0.85, 0.91))
	_draw_hud_text(Vector2(24, 60), "ALT  %s   SPEED  %s   Q  %s" % [_format_number(altitude) + " m", _format_number(speed) + " m/s", _format_number(simulator.vehicle.max_q_pa) + " Pa" if simulator != null else "0 Pa"], 14, Color(0.48, 0.75, 0.77))
	_draw_hud_text(Vector2(24, 84), "PITCH  %+.1f°   AXIAL ROLL  %+.1f°" % [rad_to_deg(attitude), rad_to_deg(axial_roll)], 13, Color(0.72, 0.8, 0.84))
	if simulator != null:
		_draw_trajectory_map(Vector2(w - 252.0, 20.0), simulator.telemetry_history)
	_draw_hud_text(Vector2(24, h - 22), "2D PHYSICS  /  SPRITE-ANIMATED ROLL  /  NOT TO SCALE", 12, Color(0.5, 0.62, 0.68))



func _draw_kennedy_lc39a(w: float, ground_y: float, visual_scale: float) -> void:
	# Fixed service structure and mobile launch platform; no Starbase chopsticks.
	var platform_width := 172.0 * visual_scale
	var platform_height := 22.0 * visual_scale
	var tower_x := w * 0.76
	var tower_width := 38.0 * visual_scale
	var tower_height := 268.0 * visual_scale
	draw_rect(Rect2(w * 0.5 - platform_width * 0.5, ground_y - platform_height, platform_width, platform_height), Color(0.20, 0.24, 0.27))
	draw_rect(Rect2(w * 0.5 - platform_width * 0.42, ground_y - platform_height * 1.8, platform_width * 0.84, platform_height * 0.8), Color(0.32, 0.35, 0.36))
	draw_rect(Rect2(tower_x - tower_width * 0.5, ground_y - tower_height, tower_width, tower_height), Color(0.30, 0.34, 0.37))
	for level in range(9):
		var level_y := ground_y - tower_height + float(level) * tower_height / 8.0
		draw_line(Vector2(tower_x - tower_width * 0.65, level_y), Vector2(tower_x + tower_width * 0.65, level_y), Color(0.52, 0.57, 0.59), 2.0 * visual_scale)
		draw_line(Vector2(tower_x - tower_width * 0.5, level_y), Vector2(tower_x + tower_width * 0.5, level_y - tower_height / 8.0), Color(0.43, 0.48, 0.50), 1.2 * visual_scale)
	for arm_y in [0.28, 0.47, 0.66, 0.84]:
		var arm_y_position: float = ground_y - tower_height * float(arm_y)
		draw_rect(Rect2(tower_x - tower_width * 0.9 - w * 0.18, arm_y_position - 3.0 * visual_scale, w * 0.18, 6.0 * visual_scale), Color(0.48, 0.53, 0.55))
	draw_rect(Rect2(w * 0.5 - 95.0 * visual_scale, ground_y - 4.0 * visual_scale, 190.0 * visual_scale, 4.0 * visual_scale), Color(0.12, 0.15, 0.17))
	_draw_hud_text(Vector2(w * 0.69, ground_y + 14.0), "LC-39A", 10, Color(0.76, 0.83, 0.86))


func _draw_saturn_v_assembly(center: Vector2, attitude: float, sim_time: float, camera_scale: float) -> void:
	var attached_stages: Array = []
	var total_height := 0.0
	var max_diameter := 10.1
	for stage in simulator.stack.stages:
		if not stage.attached:
			continue
		attached_stages.append(stage)
		total_height += maxf(0.0, stage.height_m)
		max_diameter = maxf(max_diameter, stage.diameter_m)
		for component in stage.attached_component_dimensions:
			if str(component.get("position", "")) == "above":
				total_height += maxf(0.0, float(component.get("height_m", 0.0)))
	if total_height <= 0.0:
		total_height = 110.9
	var px_per_m := minf(size.y * 0.56 / total_height, size.x * 0.14 / max_diameter) * camera_scale
	var cursor_y := -total_height * 0.5
	var active_stage = simulator.stack.active_stage()
	draw_set_transform(center, attitude, Vector2(px_per_m, px_per_m))
	for stage_index in range(attached_stages.size() - 1, -1, -1):
		var stage = attached_stages[stage_index]
		for component in stage.attached_component_dimensions:
			if str(component.get("position", "")) != "above":
				continue
			var component_height := float(component.get("height_m", 0.0))
			var component_width := float(component.get("diameter_m", 0.0))
			draw_rect(Rect2(-component_width * 0.5, cursor_y, component_width, component_height), Color(0.30, 0.33, 0.35))
			draw_rect(Rect2(-component_width * 0.5, cursor_y, component_width, 0.12), Color(0.08, 0.10, 0.12))
			cursor_y += component_height
		var stage_height := maxf(1.0, stage.height_m)
		var stage_width := maxf(1.0, stage.diameter_m)
		if stage.stage_role == "payload":
			# Apollo 16 stack: launch escape tower, command module, service module and SLA.
			# Proportions are a renderer envelope, not a replacement for a detailed 3D spacecraft model.
			var payload_top: float = cursor_y
			var les_height: float = stage_height * 0.27
			var cm_height: float = stage_height * 0.14
			var sm_height: float = stage_height * 0.25
			var sla_height: float = stage_height - les_height - cm_height - sm_height
			var module_width: float = stage_width * 0.58
			var cm_top: float = payload_top + les_height
			var sm_top: float = cm_top + cm_height
			var sla_top: float = sm_top + sm_height
			# Launch escape tower lattice and the abort motor at its apex.
			draw_rect(Rect2(-module_width * 0.055, payload_top, module_width * 0.11, les_height * 0.12), Color(0.25, 0.27, 0.29))
			draw_line(Vector2(-module_width * 0.055, payload_top + les_height * 0.12), Vector2(-module_width * 0.055, cm_top), Color(0.72, 0.73, 0.70), maxf(0.035, stage_width * 0.009))
			draw_line(Vector2(module_width * 0.055, payload_top + les_height * 0.12), Vector2(module_width * 0.055, cm_top), Color(0.72, 0.73, 0.70), maxf(0.035, stage_width * 0.009))
			draw_line(Vector2(-module_width * 0.055, payload_top + les_height * 0.12), Vector2(module_width * 0.055, cm_top), Color(0.45, 0.47, 0.46), maxf(0.025, stage_width * 0.006))
			draw_line(Vector2(module_width * 0.055, payload_top + les_height * 0.12), Vector2(-module_width * 0.055, cm_top), Color(0.45, 0.47, 0.46), maxf(0.025, stage_width * 0.006))
			# Command module: blunt conical heat shield, dark windows and metallic shell.
			draw_colored_polygon(PackedVector2Array([
				Vector2(-module_width * 0.16, cm_top + cm_height),
				Vector2(-module_width * 0.21, cm_top + cm_height * 0.52),
				Vector2(0.0, cm_top),
				Vector2(module_width * 0.21, cm_top + cm_height * 0.52),
				Vector2(module_width * 0.16, cm_top + cm_height)
			]), Color(0.82, 0.83, 0.80))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-module_width * 0.16, cm_top + cm_height * 0.90),
				Vector2(module_width * 0.16, cm_top + cm_height * 0.90),
				Vector2(module_width * 0.19, cm_top + cm_height),
				Vector2(-module_width * 0.19, cm_top + cm_height)
			]), Color(0.19, 0.21, 0.23))
			draw_rect(Rect2(-module_width * 0.095, cm_top + cm_height * 0.47, module_width * 0.07, cm_height * 0.10), Color(0.12, 0.20, 0.24))
			draw_rect(Rect2(module_width * 0.025, cm_top + cm_height * 0.47, module_width * 0.07, cm_height * 0.10), Color(0.12, 0.20, 0.24))
			# Service module cylindrical shell with alternating radiator panels.
			draw_rect(Rect2(-module_width * 0.5, sm_top, module_width, sm_height), Color(0.68, 0.70, 0.68))
			for panel_index in range(1, 7):
				var panel_y: float = sm_top + sm_height * float(panel_index) / 7.0
				draw_line(Vector2(-module_width * 0.5, panel_y), Vector2(module_width * 0.5, panel_y), Color(0.37, 0.40, 0.40), maxf(0.025, stage_width * 0.006))
			for side_sign in [-1.0, 1.0]:
				draw_rect(Rect2(side_sign * module_width * 0.34 - module_width * 0.12, sm_top + sm_height * 0.18, module_width * 0.12, sm_height * 0.55), Color(0.34, 0.39, 0.40))
				draw_line(Vector2(side_sign * module_width * 0.34, sm_top + sm_height * 0.18), Vector2(side_sign * module_width * 0.46, sm_top + sm_height * 0.18), Color(0.81, 0.82, 0.78), maxf(0.025, stage_width * 0.006))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-module_width * 0.12, sm_top + sm_height),
				Vector2(module_width * 0.12, sm_top + sm_height),
				Vector2(module_width * 0.075, sm_top + sm_height + sla_height * 0.04),
				Vector2(-module_width * 0.075, sm_top + sm_height + sla_height * 0.04)
			]), Color(0.22, 0.24, 0.26))
			# SLA conical adapter. The four panel seams imply the enclosed lunar module.
			draw_colored_polygon(PackedVector2Array([
				Vector2(-stage_width * 0.5, sla_top + sla_height),
				Vector2(-stage_width * 0.34, sla_top),
				Vector2(stage_width * 0.34, sla_top),
				Vector2(stage_width * 0.5, sla_top + sla_height)
			]), Color(0.73, 0.74, 0.70))
			for panel_index in range(1, 4):
				var panel_x: float = -stage_width * 0.5 + stage_width * float(panel_index) * 0.25
				draw_line(Vector2(panel_x * 0.70, sla_top + sla_height * 0.04), Vector2(panel_x, sla_top + sla_height), Color(0.34, 0.37, 0.38), maxf(0.025, stage_width * 0.006))
			draw_rect(Rect2(-stage_width * 0.5, sla_top + sla_height * 0.91, stage_width, sla_height * 0.09), Color(0.24, 0.27, 0.29))
		else:
			var body_color := Color(0.82, 0.83, 0.80)
			if stage.stage_id == "stage.saturn_v.s_ic":
				body_color = Color(0.78, 0.79, 0.76)
			draw_rect(Rect2(-stage_width * 0.5, cursor_y, stage_width, stage_height), body_color)
			var seam_color := Color(0.12, 0.14, 0.16)
			draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.12, stage_width, stage_height * 0.035), seam_color)
			draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.88, stage_width, stage_height * 0.12), Color(0.22, 0.24, 0.26))
			for panel_index in range(1, 4):
				var panel_x: float = -stage_width * 0.5 + stage_width * float(panel_index) * 0.25
				draw_line(Vector2(panel_x, cursor_y + stage_height * 0.16), Vector2(panel_x, cursor_y + stage_height * 0.86), Color(0.66, 0.68, 0.67, 0.52), maxf(0.025, stage_width * 0.003))
			if stage.stage_id == "stage.saturn_v.s_ic":
				# S-IC's high-contrast black roll-pattern bands distinguish the F-1 first stage.
				draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.22, stage_width, stage_height * 0.055), seam_color)
				draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.62, stage_width, stage_height * 0.055), seam_color)
				draw_rect(Rect2(-stage_width * 0.075, cursor_y + stage_height * 0.275, stage_width * 0.15, stage_height * 0.345), seam_color)
			elif stage.stage_id == "stage.saturn_v.s_ii":
				draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.20, stage_width, stage_height * 0.045), seam_color)
				draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.79, stage_width, stage_height * 0.045), seam_color)
			elif stage.stage_id == "stage.saturn_v.s_ivb":
				draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.72, stage_width, stage_height * 0.035), seam_color)
				draw_rect(Rect2(-stage_width * 0.5, cursor_y + stage_height * 0.08, stage_width, stage_height * 0.025), Color(0.48, 0.50, 0.49))
			var engine_count: int = maxi(1, stage.engine_count)
			var engine_positions: Array[Vector2] = [Vector2(-0.22, 0.0), Vector2(0.0, 0.18), Vector2(0.22, 0.0), Vector2(0.0, -0.18), Vector2.ZERO] if engine_count == 5 else [Vector2.ZERO]
			for engine_index in range(engine_count):
				var engine_offset: Vector2 = engine_positions[engine_index] if engine_count == 5 else Vector2.ZERO
				var engine_x: float = engine_offset.x * stage_width
				var nozzle_y: float = cursor_y + stage_height + engine_offset.y * stage_width * 0.08
				var nozzle_half_width: float = stage_width * (0.035 if engine_count == 5 else 0.055)
				var nozzle_depth: float = stage_width * 0.07
				draw_colored_polygon(PackedVector2Array([
					Vector2(engine_x - nozzle_half_width, nozzle_y),
					Vector2(engine_x + nozzle_half_width, nozzle_y),
					Vector2(engine_x + nozzle_half_width * 0.72, nozzle_y + nozzle_depth),
					Vector2(engine_x - nozzle_half_width * 0.72, nozzle_y + nozzle_depth)
				]), Color(0.24, 0.27, 0.29))
				draw_line(Vector2(engine_x - nozzle_half_width, nozzle_y), Vector2(engine_x + nozzle_half_width, nozzle_y), Color(0.58, 0.60, 0.59), maxf(0.025, stage_width * 0.004))
				if stage == active_stage and stage.engines_ignited and stage.throttle > 0.0:
					var flame_length: float = (3.0 + 2.0 * absf(sin(sim_time * 26.0 + float(engine_index) * 1.7))) * stage.throttle
					var flame_width: float = stage_width * 0.055
					var flame_flicker: float = 0.53 + 0.18 * sin(sim_time * 22.0 + float(engine_index) * 1.3)
					draw_colored_polygon(PackedVector2Array([Vector2(engine_x - flame_width, nozzle_y + nozzle_depth), Vector2(engine_x + flame_width, nozzle_y + nozzle_depth), Vector2(engine_x, nozzle_y + nozzle_depth + flame_length)]), Color(1.0, flame_flicker, 0.12, 0.92))
		cursor_y += stage_height
		draw_rect(Rect2(-stage_width * 0.5, cursor_y - 0.12, stage_width, 0.12), Color(0.12, 0.14, 0.16))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_saturn_v_detached_stages(center: Vector2, _attitude: float, _sim_time: float, camera_scale: float) -> void:
	var px_per_m := minf(size.y * 0.56 / 110.9, size.x * 0.14 / 10.1) * camera_scale
	for record in simulator.detached_stage_bodies:
		var stage_id := str(record.get("stage_id", ""))
		var body = record.get("body")
		var stage = null
		for candidate in simulator.stack.stages:
			if candidate.stage_id == stage_id:
				stage = candidate
				break
		if stage == null or body == null:
			continue
		var delta: Vector2 = body.position_m - simulator.vehicle.position_m
		var draw_position := center + Vector2(delta.x * px_per_m, -delta.y * px_per_m)
		draw_set_transform(draw_position, body.attitude_rad, Vector2(px_per_m, px_per_m))
		draw_rect(Rect2(-stage.diameter_m * 0.5, -stage.height_m * 0.5, stage.diameter_m, stage.height_m), Color(0.68, 0.70, 0.68))
		draw_rect(Rect2(-stage.diameter_m * 0.5, stage.height_m * 0.35, stage.diameter_m, stage.height_m * 0.15), Color(0.18, 0.20, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_world_sprites(w: float, h: float, sim_time: float) -> void:
	# Starfield and cloud layers are atlas sprites; positions scroll at different rates.
	for i in range(42):
		var x := fposmod(float(i * 173 + 29) - sim_time * (2.0 + float(i % 3)), maxf(1.0, w))
		var y := fposmod(float(i * 83 + 17), maxf(1.0, h * 0.72))
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(x, y, 7.0, 7.0), Rect2(640.0, 128.0, 128.0, 128.0))
	for i in range(4):
		var x := fposmod(float(i) * (w * 0.38) - sim_time * (3.0 + float(i)), w + 180.0) - 90.0
		var y := 55.0 + float((i * 67) % maxi(1, int(h * 0.3)))
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(x, y, 128.0, 64.0), Rect2(768.0, 0.0, 128.0, 128.0))

func _draw_environment_sprites(w: float, h: float, horizon_y: float, downrange: float, altitude: float) -> void:
	var ground_y := horizon_y
	for i in range(10):
		var gx := fposmod(float(i) * 128.0 - downrange * 0.012, w + 128.0) - 64.0
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(gx, ground_y, 128.0, 128.0), Rect2(0.0, 384.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.56, ground_y + 12.0, w * 0.5, h - ground_y), Rect2(128.0, 384.0, 128.0, 128.0))
	var scale := clampf(1.0 - altitude / 180000.0, 0.45, 1.0)
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.08, ground_y - 54.0, 86.0, 70.0), Rect2(384.0, 384.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.77, ground_y - 58.0, 96.0, 72.0), Rect2(512.0, 256.0, 128.0, 128.0))
	if simulator != null and simulator.selected_launchpad_id == "saturn.kennedy_lc39a":
		_draw_kennedy_lc39a(w, ground_y, scale)
	else:
		_draw_dual_catch_towers(w, ground_y, scale)


func _draw_dual_catch_towers(w: float, ground_y: float, visual_scale: float) -> void:
	# Two distinct, independent catch installations: historic Pad 1 and updated Pad 2.
	# Each receives its own tower silhouette, launch mount and articulated chopstick pair.
	var tower_width := 112.0 * visual_scale
	var tower_height := 224.0 * visual_scale
	var pad_width := 112.0 * visual_scale
	var pad_height := 36.0 * visual_scale
	var catch_y := ground_y - 150.0 * visual_scale
	var arm_length := 94.0 * visual_scale
	var arm_height := 22.0 * visual_scale
	var left_x := w * 0.22
	var right_x := w * 0.78
	var tower_rect_left := Rect2(left_x - tower_width * 0.5, ground_y - tower_height, tower_width, tower_height)
	var tower_rect_right := Rect2(right_x - tower_width * 0.5, ground_y - tower_height, tower_width, tower_height)
	draw_texture_rect_region(DUAL_TOWER_ATLAS, tower_rect_left, Rect2(0.0, 0.0, 128.0, 256.0))
	draw_texture_rect_region(DUAL_TOWER_ATLAS, tower_rect_right, Rect2(128.0, 0.0, 128.0, 256.0))
	draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(left_x - pad_width * 0.5, ground_y - pad_height, pad_width, pad_height), Rect2(0.0, 256.0, 128.0, 256.0))
	draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(right_x - pad_width * 0.5, ground_y - pad_height, pad_width, pad_height), Rect2(128.0, 256.0, 128.0, 256.0))
	# Left tower arms point inward; right tower arms are mirrored by a 180-degree pivot.
	for arm_index in range(2):
		var vertical_offset := (float(arm_index) - 0.5) * 13.0 * visual_scale
		var left_pivot := Vector2(left_x + tower_width * 0.28, catch_y + vertical_offset)
		draw_set_transform(left_pivot, (0.06 if arm_index == 0 else -0.06), Vector2.ONE)
		draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(0.0, -arm_height * 0.5, arm_length, arm_height), Rect2(256.0, 45.0, 128.0, 40.0))
		var right_pivot := Vector2(right_x - tower_width * 0.28, catch_y + vertical_offset)
		draw_set_transform(right_pivot, PI + (-0.06 if arm_index == 0 else 0.06), Vector2.ONE)
		draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(0.0, -arm_height * 0.5, arm_length, arm_height), Rect2(256.0, 0.0, 128.0, 128.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_hud_text(Vector2(left_x - 31.0, ground_y + 13.0), "PAD 1", 9, Color(0.74, 0.82, 0.86))
	_draw_hud_text(Vector2(right_x - 31.0, ground_y + 13.0), "PAD 2", 9, Color(0.74, 0.82, 0.86))

func _draw_trajectory_map(origin: Vector2, history: Array[Dictionary]) -> void:
	var panel := Rect2(origin, Vector2(228.0, 128.0))
	draw_rect(panel, Color(0.015, 0.03, 0.045, 0.86))
	draw_rect(panel, Color(0.24, 0.47, 0.53, 0.75), false, 1.0)
	_draw_hud_text(origin + Vector2(10.0, 17.0), "FLIGHT PATH  /  LOCAL 2D", 10, Color(0.65, 0.8, 0.84))
	var plot := Rect2(origin + Vector2(10.0, 25.0), Vector2(208.0, 91.0))
	draw_line(plot.position + Vector2(0.0, plot.size.y), plot.position + plot.size, Color(0.35, 0.55, 0.59, 0.75), 1.0)
	draw_line(plot.position, plot.position + Vector2(0.0, plot.size.y), Color(0.35, 0.55, 0.59, 0.75), 1.0)
	if history.size() < 2:
		_draw_hud_text(plot.position + Vector2(8.0, 45.0), "AWAITING FLIGHT DATA", 9, Color(0.48, 0.61, 0.65))
		return
	var max_downrange := 1.0
	var max_altitude := 1.0
	for sample in history:
		var position: Array = sample.get("position_m", [0.0, 0.0])
		if position.size() == 2:
			max_downrange = maxf(max_downrange, absf(float(position[0])))
			max_altitude = maxf(max_altitude, float(position[1]))
	# Keep one pixel scale for both SI axes so the inset never distorts trajectory angles.
	var world_to_pixel := minf(plot.size.x / max_downrange, plot.size.y / max_altitude)
	var path := PackedVector2Array()
	for sample in history:
		var position: Array = sample.get("position_m", [0.0, 0.0])
		if position.size() != 2:
			continue
		var px := float(position[0]) * world_to_pixel
		var py := plot.size.y - float(position[1]) * world_to_pixel
		px = clampf(px, 0.0, plot.size.x)
		py = clampf(py, 0.0, plot.size.y)
		path.append(plot.position + Vector2(px, py))
	if path.size() >= 2:
		draw_polyline(path, Color(0.37, 0.88, 0.77, 0.95), 2.0, true)
	if not path.is_empty():
		draw_circle(path[path.size() - 1], 3.0, Color(0.95, 0.75, 0.35))

func _draw_motion_streaks(center: Vector2, speed: float, sim_time: float) -> void:
	var intensity := clampf((speed - 80.0) / 1200.0, 0.0, 1.0)
	for i in range(8):
		var phase := fposmod(sim_time * (90.0 + speed * 0.12) + float(i) * 61.0, 150.0)
		var y := center.y - 95.0 + float(i % 4) * 42.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := center.x + side * (55.0 + phase)
		var streak := Rect2(x if side > 0.0 else x - 30.0, y, 30.0 + intensity * 24.0, 3.0)
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, streak, Rect2(256.0, 384.0, 128.0, 128.0))

func _draw_hud_text(position: Vector2, value: String, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	if font != null:
		draw_string(font, position, value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)

func _format_number(value: float) -> String:
	if absf(value) >= 1000000.0:
		return "%.2fM" % (value / 1000000.0)
	if absf(value) >= 1000.0:
		return "%.1fk" % (value / 1000.0)
	return "%.0f" % value
