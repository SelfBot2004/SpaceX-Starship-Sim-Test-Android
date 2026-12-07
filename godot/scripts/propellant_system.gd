extends RefCounted
class_name StarshipPropellantSystem

# Deterministic two-propellant tank/feed model for gameplay simulation.
# All pressure values and response rates are explicit tuning parameters, not
# published Starship tank operating limits or a reconstruction of its plumbing.

static func split_mass(total_propellant_kg: float, oxidizer_mass_fraction: float = 0.783) -> Dictionary:
	var total := maxf(total_propellant_kg,0.0)
	var oxidizer_fraction := clampf(oxidizer_mass_fraction,0.0,1.0)
	return {
		"oxidizer_kg":total*oxidizer_fraction,
		"fuel_kg":total*(1.0-oxidizer_fraction)
	}


static func tank_liquid_centroid_y(bottom_y_m: float, tank_height_m: float, fill_fraction: float) -> float:
	var height := maxf(tank_height_m,0.0)
	var fill := clampf(fill_fraction,0.0,1.0)
	return bottom_y_m + height*fill*0.5


static func pressure_step(current_pressure_pa: float, target_pressure_pa: float, draw_fraction_per_s: float, delta_s: float, recovery_rate_pa_s: float, depletion_rate_pa_s: float) -> float:
	var dt := maxf(delta_s,0.0)
	var draw := clampf(draw_fraction_per_s,0.0,1.0)
	var pressure := maxf(current_pressure_pa,0.0)
	var target := maxf(target_pressure_pa,0.0)
	var recovery := move_toward(pressure,target,maxf(recovery_rate_pa_s,0.0)*dt)
	return maxf(recovery-maxf(depletion_rate_pa_s,0.0)*draw*dt,0.0)


static func feed_pressure_fraction(pressure_pa: float, minimum_pressure_pa: float, nominal_pressure_pa: float) -> float:
	var minimum := maxf(minimum_pressure_pa,0.0)
	var nominal := maxf(nominal_pressure_pa,minimum+1.0)
	return clampf((pressure_pa-minimum)/(nominal-minimum),0.0,1.0)


static func propellant_centroid_y(oxidizer_mass_kg: float, oxidizer_centroid_y_m: float, fuel_mass_kg: float, fuel_centroid_y_m: float) -> float:
	var oxidizer := maxf(oxidizer_mass_kg,0.0)
	var fuel := maxf(fuel_mass_kg,0.0)
	var total := oxidizer+fuel
	if total <= 0.0001:
		return 0.0
	return (oxidizer*oxidizer_centroid_y_m+fuel*fuel_centroid_y_m)/total


static func slosh_offset_step(current_offset_m: Vector2, lateral_acceleration_m_s2: Vector2, response_rate_per_s: float, max_offset_m: float, delta_s: float) -> Vector2:
	var maximum := maxf(max_offset_m,0.0)
	var target := Vector2(
		clampf(-lateral_acceleration_m_s2.x/9.80665,-1.0,1.0)*maximum,
		clampf(-lateral_acceleration_m_s2.y/9.80665,-1.0,1.0)*maximum
	)
	if target.length() > maximum and maximum > 0.0:
		target = target.normalized()*maximum
	var current := current_offset_m
	if current.length() > maximum and maximum > 0.0:
		current = current.normalized()*maximum
	var rate := maxf(response_rate_per_s,0.0)*maxf(delta_s,0.0)
	var next := Vector2(
		move_toward(current.x,target.x,rate),
		move_toward(current.y,target.y,rate)
	)
	if next.length() > maximum and maximum > 0.0:
		next = next.normalized()*maximum
	return next
