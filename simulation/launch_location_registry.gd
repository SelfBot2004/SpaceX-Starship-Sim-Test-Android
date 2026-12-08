class_name LaunchLocationRegistry
extends RefCounted
## Persistent data-only global launch-site catalogue.

const PLACEHOLDER_IMAGE := "res://assets/sprites/launchpad_placeholder.svg"
const LOCATIONS := [
 {"id":"kennedy_space_center","name":"Kennedy Space Center","country":"United States","latitude_deg":28.5733,"longitude_deg":-80.6490,"status":"historical_and_operational","compatible_rocket_ids":["base.saturn_v"],"image":PLACEHOLDER_IMAGE},
 {"id":"cape_canaveral","name":"Cape Canaveral","country":"United States","latitude_deg":28.5619,"longitude_deg":-80.5772,"status":"operational","compatible_rocket_ids":["base.atlas_v"],"image":PLACEHOLDER_IMAGE},
 {"id":"starbase_texas","name":"Starbase","country":"United States","latitude_deg":25.9970,"longitude_deg":-97.1560,"status":"operational","compatible_rocket_ids":["base.starship_super_heavy"],"image":PLACEHOLDER_IMAGE},
 {"id":"vandenberg","name":"Vandenberg Space Force Base","country":"United States","latitude_deg":34.6320,"longitude_deg":-120.6107,"status":"operational","compatible_rocket_ids":["base.atlas_v"],"image":PLACEHOLDER_IMAGE},
 {"id":"baikonur","name":"Baikonur Cosmodrome","country":"Kazakhstan","latitude_deg":45.9650,"longitude_deg":63.3050,"status":"operational","compatible_rocket_ids":["base.soyuz_r7"],"image":PLACEHOLDER_IMAGE},
 {"id":"plesetsk","name":"Plesetsk Cosmodrome","country":"Russia","latitude_deg":62.9271,"longitude_deg":40.5777,"status":"operational","compatible_rocket_ids":["base.soyuz_r7"],"image":PLACEHOLDER_IMAGE},
 {"id":"vostochny","name":"Vostochny Cosmodrome","country":"Russia","latitude_deg":51.8840,"longitude_deg":128.3330,"status":"operational","compatible_rocket_ids":["base.soyuz_r7"],"image":PLACEHOLDER_IMAGE},
 {"id":"wenchang","name":"Wenchang Space Launch Site","country":"China","latitude_deg":19.6145,"longitude_deg":110.9510,"status":"operational","compatible_rocket_ids":["base.long_march"],"image":PLACEHOLDER_IMAGE},
 {"id":"jiuquan","name":"Jiuquan Satellite Launch Center","country":"China","latitude_deg":40.9606,"longitude_deg":100.2983,"status":"operational","compatible_rocket_ids":["base.long_march"],"image":PLACEHOLDER_IMAGE},
 {"id":"kourou","name":"Guiana Space Centre","country":"French Guiana","latitude_deg":5.2360,"longitude_deg":-52.7680,"status":"operational","compatible_rocket_ids":["base.ariane_6","base.soyuz_r7_historical"],"image":PLACEHOLDER_IMAGE},
 {"id":"saxavord","name":"SaxaVord Spaceport","country":"United Kingdom","latitude_deg":60.8220,"longitude_deg":-0.8500,"status":"developmental","compatible_rocket_ids":["base.electron"],"image":PLACEHOLDER_IMAGE},
 {"id":"tanegashima","name":"Tanegashima Space Center","country":"Japan","latitude_deg":30.4000,"longitude_deg":130.9700,"status":"operational","compatible_rocket_ids":["base.h3"],"image":PLACEHOLDER_IMAGE},
 {"id":"mahia","name":"Māhia Peninsula","country":"New Zealand","latitude_deg":-39.2610,"longitude_deg":177.8640,"status":"operational","compatible_rocket_ids":["base.electron"],"image":PLACEHOLDER_IMAGE},
 {"id":"uchinoura","name":"Uchinoura Space Center","country":"Japan","latitude_deg":31.2510,"longitude_deg":131.0790,"status":"operational","compatible_rocket_ids":["base.epsilon"],"image":PLACEHOLDER_IMAGE},
 {"id":"arnhem","name":"Arnhem Space Centre","country":"Australia","latitude_deg":-12.6810,"longitude_deg":136.8170,"status":"developmental","compatible_rocket_ids":["base.small_launch_vehicle"],"image":PLACEHOLDER_IMAGE}
]

func all_locations() -> Array[Dictionary]:
 var result: Array[Dictionary] = []
 for location in LOCATIONS:
  result.append(location.duplicate(true))
 return result

func get_location(location_id: String) -> Dictionary:
 for location in LOCATIONS:
  if str(location.id) == location_id:
   return location.duplicate(true)
 return {}

func compatible_locations(rocket_id: String, include_historical: bool = true) -> Array[Dictionary]:
 var result: Array[Dictionary] = []
 for location in LOCATIONS:
  if not location.compatible_rocket_ids.has(rocket_id):
   continue
  if not include_historical and str(location.status).contains("historical"):
   continue
  result.append(location.duplicate(true))
 return result

func latitude_rotation_speed_m_s(latitude_deg: float, planet_radius_m: float = 6371000.0) -> float:
 return 7.2921159e-5 * maxf(1.0,planet_radius_m) * cos(deg_to_rad(clampf(latitude_deg,-90.0,90.0)))

func validate_catalogue() -> bool:
 var ids: Dictionary = {}
 for location in LOCATIONS:
  var location_id := str(location.get("id",""))
  if location_id.is_empty() or ids.has(location_id):
   return false
  ids[location_id] = true
  if not is_finite(float(location.get("latitude_deg",999.0))) or absf(float(location.latitude_deg)) > 90.0:
   return false
  if not is_finite(float(location.get("longitude_deg",999.0))) or absf(float(location.longitude_deg)) > 180.0:
   return false
  if str(location.get("image","")) != PLACEHOLDER_IMAGE:
   return false
  if not location.get("compatible_rocket_ids",[]) is Array or location.compatible_rocket_ids.is_empty():
   return false
 return true
