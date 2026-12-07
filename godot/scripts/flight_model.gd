extends RefCounted
class_name FlightModel

static func air_density(altitude_m: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> float:
	var altitude := maxf(altitude_m, 0.0)
	var scale_height := maxf(scale_height_m, 1.0)
	return sea_level_density_kg_m3 * exp(-altitude / scale_height)


static func drag_magnitude(speed_m_s: float, altitude_m: float, drag_coefficient: float, reference_area_m2: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> float:
	var speed := maxf(speed_m_s, 0.0)
	var density := air_density(altitude_m, sea_level_density_kg_m3, scale_height_m)
	return 0.5 * density * maxf(drag_coefficient, 0.0) * maxf(reference_area_m2, 0.0) * speed * speed


static func aerodynamic_drag_force(air_velocity: Vector3, altitude_m: float, drag_coefficient: float, reference_area_m2: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> Vector3:
	var speed := air_velocity.length()
	if speed <= 0.0001:
		return Vector3.ZERO
	return -air_velocity.normalized() * drag_magnitude(speed,altitude_m,drag_coefficient,reference_area_m2,sea_level_density_kg_m3,scale_height_m)


static func dynamic_pressure(air_speed_m_s: float, altitude_m: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> float:
	return 0.5 * air_density(altitude_m,sea_level_density_kg_m3,scale_height_m) * maxf(air_speed_m_s,0.0) * maxf(air_speed_m_s,0.0)


static func total_thrust(engine_count: int, thrust_per_engine_n: float, throttle: float) -> float:
	return float(maxi(engine_count, 0)) * maxf(thrust_per_engine_n, 0.0) * clampf(throttle, 0.0, 1.0)


static func pressure_interpolated_engine_thrust(sea_level_thrust_n: float, vacuum_thrust_n: float, ambient_pressure_pa: float, sea_level_pressure_pa: float = 101325.0) -> float:
	# Linear pressure interpolation is a lightweight game proxy, not a measured Raptor thrust curve.
	var pressure_fraction := clampf(ambient_pressure_pa/maxf(sea_level_pressure_pa,1.0),0.0,1.0)
	return lerpf(maxf(vacuum_thrust_n,0.0),maxf(sea_level_thrust_n,0.0),pressure_fraction)


static func vertical_acceleration(thrust_n: float, mass_kg: float, gravity_m_s2: float = 9.81) -> float:
	var safe_mass := maxf(mass_kg, 0.001)
	return thrust_n / safe_mass - gravity_m_s2


static func vertical_hold_torque(current_up: Vector3, angular_velocity: Vector3, gain: float, damping: float) -> Vector3:
	var safe_up := current_up.normalized()
	var attitude_error := safe_up.cross(Vector3.UP)
	return attitude_error * maxf(gain, 0.0) - angular_velocity * maxf(damping, 0.0)


static func mass_flow_rate(thrust_n: float, specific_impulse_s: float, standard_gravity_m_s2: float = 9.80665) -> float:
	var effective_isp := maxf(specific_impulse_s, 0.001)
	return maxf(thrust_n, 0.0) / (effective_isp * standard_gravity_m_s2)



static func vertical_controller_throttle(mass_kg: float, gravity_m_s2: float, desired_acceleration_m_s2: float, available_thrust_n: float) -> float:
	var safe_mass := maxf(mass_kg, 0.001)
	var required_thrust := safe_mass * maxf(gravity_m_s2 + desired_acceleration_m_s2, 0.0)
	var safe_available := maxf(available_thrust_n, 0.001)
	return clampf(required_thrust / safe_available, 0.0, 1.0)


static func flip_initiation_altitude_m(vertical_speed_m_s: float, gravity_m_s2: float = 9.81, rotation_time_s: float = 3.5, braking_accel_m_s2: float = 4.0, margin_m: float = 180.0) -> float:
	# Conservative kinematic estimate: braking distance plus altitude lost while rotating.
	var descent_speed := absf(minf(vertical_speed_m_s,0.0))
	var safe_braking_accel := maxf(braking_accel_m_s2,0.5)
	var braking_distance := descent_speed*descent_speed/(2.0*safe_braking_accel)
	var rotation_distance := descent_speed*maxf(rotation_time_s,0.0)
	var gravity_margin := maxf(gravity_m_s2,0.0)*maxf(rotation_time_s,0.0)*maxf(rotation_time_s,0.0)*0.08
	return clampf(maxf(1200.0,braking_distance+rotation_distance+maxf(margin_m,0.0)+gravity_margin),1200.0,2200.0)


static func landing_descent_speed(altitude_m: float, terminal_speed_m_s: float = 6.0, touchdown_speed_m_s: float = 0.8, flare_height_m: float = 35.0) -> float:
	var altitude := maxf(altitude_m, 0.0)
	var blend := clampf(altitude / maxf(flare_height_m, 0.1), 0.0, 1.0)
	return -lerpf(touchdown_speed_m_s, terminal_speed_m_s, blend)


static func atmospheric_wind_velocity(speed_m_s: float, direction_degrees: float) -> Vector3:
	var radians := deg_to_rad(direction_degrees)
	return Vector3(sin(radians), 0.0, cos(radians)) * maxf(speed_m_s, 0.0)


static func atmosphere_state(altitude_m: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> Dictionary:
	# Compact ISA-inspired temperature profile with a configurable exponential density profile.
	# Pressure is derived from rho*R*T so the returned state is internally consistent.
	var altitude := maxf(altitude_m,0.0)
	var temperature := maxf(216.65,288.15-0.0065*minf(altitude,11000.0))
	var density := air_density(altitude,sea_level_density_kg_m3,scale_height_m)
	var pressure := density*287.05*temperature
	var sound_speed := sqrt(1.4*287.05*temperature)
	return {"temperature_k":temperature,"density_kg_m3":density,"pressure_pa":pressure,"speed_of_sound_m_s":sound_speed}


static func convective_heat_flux(speed_m_s: float, density_kg_m3: float, nose_radius_m: float = 4.5) -> float:
	# Sutton-Graves-style Earth-air stagnation heating trend proxy; not a TPS certification model.
	var speed := maxf(speed_m_s,0.0)
	var density := maxf(density_kg_m3,0.0)
	var radius := maxf(nose_radius_m,0.05)
	return 1.83e-4*sqrt(density/radius)*speed*speed*speed


# First-order dynamic response helpers. Rates and mass geometry are explicit game-model
# parameters; these are deterministic simulation primitives, not Raptor flight data.
static func rate_limit(current: float, target: float, rate_per_second: float, delta_s: float) -> float:
	var maximum_step := maxf(rate_per_second, 0.0) * maxf(delta_s, 0.0)
	return move_toward(current, target, maximum_step)


static func engine_throttle_step(current: float, target: float, delta_s: float, spool_up_per_s: float = 1.8, spool_down_per_s: float = 2.6) -> float:
	var bounded_target := clampf(target, 0.0, 1.0)
	var rate := spool_up_per_s if bounded_target > current else spool_down_per_s
	return clampf(rate_limit(current, bounded_target, rate, delta_s), 0.0, 1.0)


static func gimbal_step(current_rad: float, target_rad: float, max_rate_rad_s: float, delta_s: float) -> float:
	return rate_limit(current_rad, target_rad, max_rate_rad_s, delta_s)


static func combined_mass_properties(dry_mass_kg: float, propellant_mass_kg: float, dry_com_y_m: float, propellant_com_y_m: float, radius_m: float = 4.5, dry_height_m: float = 52.1, propellant_height_m: float = 30.0) -> Dictionary:
	var dry_mass := maxf(dry_mass_kg, 0.001)
	var propellant_mass := maxf(propellant_mass_kg, 0.0)
	var total_mass := dry_mass + propellant_mass
	var centre_y := (dry_mass * dry_com_y_m + propellant_mass * propellant_com_y_m) / total_mass
	var radius := maxf(radius_m, 0.05)
	var dry_height := maxf(dry_height_m, 0.1)
	var propellant_height := maxf(propellant_height_m, 0.1)
	# Solid-cylinder approximations with the parallel-axis theorem. Tank slosh,
	# baffling and changing fill geometry are deliberately not represented here.
	var dry_ixz := dry_mass * (3.0 * radius * radius + dry_height * dry_height) / 12.0
	var prop_ixz := propellant_mass * (3.0 * radius * radius + propellant_height * propellant_height) / 12.0
	var dry_iy := 0.5 * dry_mass * radius * radius
	var prop_iy := 0.5 * propellant_mass * radius * radius
	var dry_offset := dry_com_y_m - centre_y
	var prop_offset := propellant_com_y_m - centre_y
	var inertia := Vector3(
		dry_ixz + dry_mass * dry_offset * dry_offset + prop_ixz + propellant_mass * prop_offset * prop_offset,
		dry_iy + prop_iy,
		dry_ixz + dry_mass * dry_offset * dry_offset + prop_ixz + propellant_mass * prop_offset * prop_offset
	)
	return {"mass_kg": total_mass, "center_of_mass_y_m": centre_y, "inertia_kg_m2": inertia}


static func heat_damage_step(current_damage: float, temperature_k: float, threshold_k: float, delta_s: float, damage_rate_per_k_s: float) -> float:
	var excess := maxf(temperature_k - threshold_k, 0.0)
	return clampf(current_damage + excess * maxf(delta_s, 0.0) * maxf(damage_rate_per_k_s, 0.0), 0.0, 1.0)


static func overload_damage_step(current_damage: float, load_fraction: float, delta_s: float, damage_rate_per_s: float = 0.04) -> float:
	var overload := maxf(load_fraction - 1.0, 0.0)
	return clampf(current_damage + overload * maxf(delta_s, 0.0) * maxf(damage_rate_per_s, 0.0), 0.0, 1.0)


# Gameplay coefficient tables interpolate between Mach/AoA anchors. They are
# explicit provisional curves, not measured Starship aerodynamic data.
static func mach_drag_multiplier(mach: float) -> float:
	var x := maxf(mach,0.0)
	var table := [
		Vector2(0.0,1.0),Vector2(0.8,1.0),Vector2(1.0,1.32),
		Vector2(1.2,1.20),Vector2(2.0,1.02),Vector2(5.0,0.90),Vector2(10.0,0.86)
	]
	for i in range(table.size()-1):
		if x <= table[i+1].x:
			var span := maxf(table[i+1].x-table[i].x,0.0001)
			return lerpf(table[i].y,table[i+1].y,clampf((x-table[i].x)/span,0.0,1.0))
	return table[table.size()-1].y


static func lift_coefficient_from_aoa(angle_of_attack_rad: float) -> float:
	var angle_deg := clampf(rad_to_deg(absf(angle_of_attack_rad)),0.0,90.0)
	var table := [
		Vector2(0.0,0.0),Vector2(5.0,0.35),Vector2(10.0,0.65),
		Vector2(20.0,0.90),Vector2(30.0,1.0),Vector2(45.0,0.85),
		Vector2(60.0,0.50),Vector2(90.0,0.0)
	]
	for i in range(table.size()-1):
		if angle_deg <= table[i+1].x:
			var span := maxf(table[i+1].x-table[i].x,0.0001)
			return lerpf(table[i].y,table[i+1].y,clampf((angle_deg-table[i].x)/span,0.0,1.0))
	return 0.0


static func tank_mass_properties(dry_mass_kg: float, oxidizer_mass_kg: float, fuel_mass_kg: float, dry_com_y_m: float, oxidizer_com_y_m: float, fuel_com_y_m: float, radius_m: float = 4.5, dry_height_m: float = 52.1, oxidizer_height_m: float = 17.0, fuel_height_m: float = 17.0, slosh_x_m: float = 0.0, slosh_z_m: float = 0.0) -> Dictionary:
	var dry_mass := maxf(dry_mass_kg,0.001)
	var oxidizer_mass := maxf(oxidizer_mass_kg,0.0)
	var fuel_mass := maxf(fuel_mass_kg,0.0)
	var total_mass := dry_mass+oxidizer_mass+fuel_mass
	var centre_x := (oxidizer_mass+fuel_mass)*slosh_x_m/total_mass
	var centre_y := (dry_mass*dry_com_y_m+oxidizer_mass*oxidizer_com_y_m+fuel_mass*fuel_com_y_m)/total_mass
	var centre_z := (oxidizer_mass+fuel_mass)*slosh_z_m/total_mass
	var radius := maxf(radius_m,0.05)
	var dry_height := maxf(dry_height_m,0.1)
	var oxidizer_height := maxf(oxidizer_height_m,0.1)
	var fuel_height := maxf(fuel_height_m,0.1)
	var dry_ixz := dry_mass*(3.0*radius*radius+dry_height*dry_height)/12.0
	var oxidizer_ixz := oxidizer_mass*(3.0*radius*radius+oxidizer_height*oxidizer_height)/12.0
	var fuel_ixz := fuel_mass*(3.0*radius*radius+fuel_height*fuel_height)/12.0
	var dry_iy := 0.5*dry_mass*radius*radius
	var oxidizer_iy := 0.5*oxidizer_mass*radius*radius
	var fuel_iy := 0.5*fuel_mass*radius*radius
	var dry_dy := dry_com_y_m-centre_y
	var oxidizer_dy := oxidizer_com_y_m-centre_y
	var fuel_dy := fuel_com_y_m-centre_y
	var dry_dx := -centre_x
	var dry_dz := -centre_z
	var liquid_dx := slosh_x_m-centre_x
	var liquid_dz := slosh_z_m-centre_z
	var inertia := Vector3(
		dry_ixz+dry_mass*(dry_dy*dry_dy+dry_dz*dry_dz)+oxidizer_ixz+oxidizer_mass*(oxidizer_dy*oxidizer_dy+liquid_dz*liquid_dz)+fuel_ixz+fuel_mass*(fuel_dy*fuel_dy+liquid_dz*liquid_dz),
		dry_iy+dry_mass*(dry_dx*dry_dx+dry_dz*dry_dz)+oxidizer_iy+oxidizer_mass*(liquid_dx*liquid_dx+liquid_dz*liquid_dz)+fuel_iy+fuel_mass*(liquid_dx*liquid_dx+liquid_dz*liquid_dz),
		dry_ixz+dry_mass*(dry_dy*dry_dy+dry_dx*dry_dx)+oxidizer_ixz+oxidizer_mass*(oxidizer_dy*oxidizer_dy+liquid_dx*liquid_dx)+fuel_ixz+fuel_mass*(fuel_dy*fuel_dy+liquid_dx*liquid_dx)
	)
	return {"mass_kg":total_mass,"center_of_mass_x_m":centre_x,"center_of_mass_y_m":centre_y,"center_of_mass_z_m":centre_z,"inertia_kg_m2":inertia}
