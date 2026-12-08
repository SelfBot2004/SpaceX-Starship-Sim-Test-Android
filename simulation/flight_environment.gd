class_name FlightEnvironment
extends RefCounted
## Deterministic atmosphere inputs for the 2D flight model.

const PROFILE_STANDARD := "earth_standard"
const PROFILES := {
 "earth_standard":{"label":"Earth standard","density_scale":1.0,"temperature_k":288.15,"pressure_scale":1.0,"wind_m_s":[0.0,0.0],"scale_height_m":8500.0},
 "earth_hot_low_density":{"label":"Hot / low density","density_scale":0.82,"temperature_k":315.0,"pressure_scale":0.92,"wind_m_s":[0.0,0.0],"scale_height_m":9000.0},
 "earth_cold_high_density":{"label":"Cold / high density","density_scale":1.12,"temperature_k":255.0,"pressure_scale":1.08,"wind_m_s":[0.0,0.0],"scale_height_m":7800.0},
 "earth_high_pressure":{"label":"High pressure","density_scale":1.18,"temperature_k":288.15,"pressure_scale":1.18,"wind_m_s":[0.0,0.0],"scale_height_m":8500.0},
 "earth_low_pressure":{"label":"Low pressure","density_scale":0.78,"temperature_k":288.15,"pressure_scale":0.78,"wind_m_s":[0.0,0.0],"scale_height_m":8500.0},
 "earth_crosswind":{"label":"Strong crosswind","density_scale":1.0,"temperature_k":288.15,"pressure_scale":1.0,"wind_m_s":[35.0,0.0],"scale_height_m":8500.0},
 "earth_turbulent":{"label":"Turbulent wind","density_scale":1.0,"temperature_k":288.15,"pressure_scale":1.0,"wind_m_s":[18.0,8.0],"scale_height_m":8500.0},
 "vacuum":{"label":"Vacuum","density_scale":0.0,"temperature_k":3.0,"pressure_scale":0.0,"wind_m_s":[0.0,0.0],"scale_height_m":8500.0}
}
var profile_id := PROFILE_STANDARD
var overrides: Dictionary = {}

func configure(new_profile_id: String, new_overrides: Dictionary = {}) -> bool:
 if not PROFILES.has(new_profile_id):
  return false
 profile_id = new_profile_id
 overrides = _validated_overrides(new_overrides)
 return true

func profile_ids() -> Array[String]:
 var ids: Array[String] = []
 for key in PROFILES.keys():
  ids.append(str(key))
 ids.sort()
 return ids

func sample(altitude_m: float) -> Dictionary:
 var profile: Dictionary = PROFILES.get(profile_id, PROFILES[PROFILE_STANDARD])
 var scale_height := maxf(100.0, float(overrides.get("scale_height_m", profile.scale_height_m)))
 var density_scale := maxf(0.0, float(overrides.get("density_scale", profile.density_scale)))
 var pressure_scale := maxf(0.0, float(overrides.get("pressure_scale", profile.pressure_scale)))
 var temperature := maxf(3.0, float(overrides.get("temperature_k", profile.temperature_k)))
 var altitude := maxf(0.0, altitude_m)
 var density := 1.225 * density_scale * exp(-altitude / scale_height)
 if altitude >= 120000.0 or density_scale <= 0.0:
  density = 0.0
 var pressure := 101325.0 * pressure_scale * exp(-altitude / scale_height)
 if density <= 0.0:
  pressure = 0.0
 var wind_data: Array = overrides.get("wind_m_s", profile.wind_m_s)
 var wind := Vector2(float(wind_data[0]), float(wind_data[1]))
 return {"profile_id":profile_id,"altitude_m":altitude,"density_kg_m3":density,"pressure_pa":pressure,"temperature_k":temperature,"wind_m_s":[wind.x,wind.y],"dynamic_pressure_pa":0.0,"scale_height_m":scale_height}

func sample_for_velocity(altitude_m: float, velocity_m_s: Vector2) -> Dictionary:
 var result := sample(altitude_m)
 var wind_data: Array = result.wind_m_s
 var relative_velocity := velocity_m_s - Vector2(float(wind_data[0]), float(wind_data[1]))
 result.dynamic_pressure_pa = 0.5 * float(result.density_kg_m3) * relative_velocity.length_squared()
 return result

func to_dict() -> Dictionary:
 return {"profile_id":profile_id,"overrides":overrides.duplicate(true)}

func from_dict(data: Dictionary) -> bool:
 var saved_overrides: Variant = data.get("overrides", {})
 return configure(str(data.get("profile_id", PROFILE_STANDARD)), saved_overrides if saved_overrides is Dictionary else {})

func _validated_overrides(source: Dictionary) -> Dictionary:
 var result: Dictionary = {}
 for key in ["density_scale","pressure_scale","temperature_k","scale_height_m"]:
  if source.has(key) and (source[key] is int or source[key] is float) and is_finite(float(source[key])):
   result[key] = maxf(0.0, float(source[key]))
 if source.has("wind_m_s") and source.wind_m_s is Array and source.wind_m_s.size() == 2:
  result.wind_m_s = [clampf(float(source.wind_m_s[0]),-150.0,150.0),clampf(float(source.wind_m_s[1]),-50.0,50.0)]
 return result
