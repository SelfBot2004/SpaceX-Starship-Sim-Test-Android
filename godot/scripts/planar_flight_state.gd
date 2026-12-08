extends RefCounted
class_name PlanarFlightState

# Authoritative 2D flight state. Coordinates are metres in a local tangent plane:
# +X is horizontal downrange and +Y is altitude. Visual depth and axial roll
# are deliberately excluded from this state.
var position_m: Vector2 = Vector2.ZERO
var velocity_m_s: Vector2 = Vector2.ZERO
var attitude_rad: float = 0.0
var angular_velocity_rad_s: float = 0.0
var dry_mass_kg: float = 1.0
var propellant_mass_kg: float = 0.0
var mass_kg: float = 1.0
var visual_axial_roll_rad: float = 0.0

func reset() -> void:
	position_m = Vector2.ZERO
	velocity_m_s = Vector2.ZERO
	attitude_rad = 0.0
	angular_velocity_rad_s = 0.0
	visual_axial_roll_rad = 0.0
	mass_kg = maxf(dry_mass_kg, 0.001) + maxf(propellant_mass_kg, 0.0)
