class_name FlightDataRecorder
extends RefCounted
## Bounded in-memory QA recorder. Disk writes are explicit, never performed inside physics ticks.

var session_id := ""
var scenario_id := ""
var samples: Array[Dictionary] = []
var events: Array[Dictionary] = []
var max_samples := 3600
var sample_interval_s := 0.1
var _time_since_sample := 0.0

func begin_session(new_session_id: String, new_scenario_id: String = "") -> void:
 session_id = new_session_id
 scenario_id = new_scenario_id
 samples.clear()
 events.clear()
 _time_since_sample = 0.0

func record_step(delta_time_s: float, telemetry: Dictionary, force_sample: bool = false) -> bool:
 _time_since_sample += maxf(0.0,delta_time_s)
 if not force_sample and _time_since_sample < sample_interval_s:
  return false
 _time_since_sample = 0.0
 var sample := telemetry.duplicate(true)
 sample["session_id"] = session_id
 sample["scenario_id"] = scenario_id
 samples.append(sample)
 if samples.size() > maxi(1,max_samples):
  samples.pop_front()
 return true

func mark_event(event_name: String, simulation_time_s: float, details: Dictionary = {}) -> void:
 events.append({"event":event_name,"time_s":simulation_time_s,"details":details.duplicate(true)})
 if events.size() > 256:
  events.pop_front()

func summary() -> Dictionary:
 var peak_q := 0.0
 var peak_altitude := 0.0
 var minimum_fuel := INF
 for sample in samples:
  peak_q = maxf(peak_q,float(sample.get("dynamic_pressure_pa",0.0)))
  peak_altitude = maxf(peak_altitude,float(sample.get("altitude_m",0.0)))
  minimum_fuel = minf(minimum_fuel,float(sample.get("propellant_kg",INF)))
 return {"session_id":session_id,"scenario_id":scenario_id,"sample_count":samples.size(),"event_count":events.size(),"peak_dynamic_pressure_pa":peak_q,"peak_altitude_m":peak_altitude,"minimum_recorded_propellant_kg":minimum_fuel if is_finite(minimum_fuel) else 0.0}

func export_json(path: String) -> Error:
 var file := FileAccess.open(path,FileAccess.WRITE)
 if file == null:
  return FileAccess.get_open_error()
 file.store_string(JSON.stringify({"schema_version":1,"session_id":session_id,"scenario_id":scenario_id,"summary":summary(),"events":events,"samples":samples},"\\t"))
 var result := file.get_error()
 file.close()
 return result
