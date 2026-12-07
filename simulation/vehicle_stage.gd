class_name VehicleStage
extends RefCounted
## Data-only stage definition. All values are SI units; defaults are prototype tuning.

var stage_id := "stage"
var display_name := "Stage"
var dry_mass_kg := 100000.0
var propellant_mass_kg := 100000.0
var thrust_n := 0.0
var specific_impulse_s := 330.0
var engine_count := 1
var attached := true
var engines_ignited := false
var throttle := 0.0

func total_mass_kg() -> float:
	return dry_mass_kg + propellant_mass_kg if attached else 0.0

func current_thrust_n() -> float:
	if not attached or not engines_ignited:
		return 0.0
	return maxf(0.0, thrust_n * clampf(throttle, 0.0, 1.0))

func to_dict() -> Dictionary:
	return {
		"stage_id": stage_id, "display_name": display_name,
		"dry_mass_kg": dry_mass_kg, "propellant_mass_kg": propellant_mass_kg,
		"thrust_n": thrust_n, "specific_impulse_s": specific_impulse_s,
		"engine_count": engine_count, "attached": attached,
		"engines_ignited": engines_ignited, "throttle": throttle
	}

static func from_dict(data: Dictionary) -> VehicleStage:
	var stage := VehicleStage.new()
	stage.stage_id = str(data.get("stage_id", "stage"))
	stage.display_name = str(data.get("display_name", stage.stage_id))
	stage.dry_mass_kg = maxf(0.0, float(data.get("dry_mass_kg", 0.0)))
	stage.propellant_mass_kg = maxf(0.0, float(data.get("propellant_mass_kg", 0.0)))
	stage.thrust_n = maxf(0.0, float(data.get("thrust_n", 0.0)))
	stage.specific_impulse_s = maxf(0.0, float(data.get("specific_impulse_s", 0.0)))
	stage.engine_count = maxi(0, int(data.get("engine_count", 0)))
	stage.attached = bool(data.get("attached", true))
	stage.engines_ignited = bool(data.get("engines_ignited", false))
	stage.throttle = clampf(float(data.get("throttle", 0.0)), 0.0, 1.0)
	return stage
