extends SceneTree
const FlightEnvironment = preload("res://simulation/flight_environment.gd")
const Locations = preload("res://simulation/launch_location_registry.gd")
const Recorder = preload("res://simulation/flight_data_recorder.gd")
var failures: Array[String] = []
func _initialize() -> void:
 _run.call_deferred()
func _run() -> void:
 var environment = FlightEnvironment.new()
 _check(environment.profile_ids().size() >= 8,"Eight deterministic atmosphere profiles are registered")
 var standard: Dictionary = environment.sample_for_velocity(0.0,Vector2(100.0,0.0))
 _check(is_equal_approx(float(standard.density_kg_m3),1.225),"Standard Earth sea-level density is 1.225 kg/m3")
 _check(float(environment.sample(120000.0).density_kg_m3) == 0.0,"Atmosphere reaches the defined upper cutoff")
 _check(float(standard.dynamic_pressure_pa) > 0.0,"Dynamic pressure derives from relative airspeed")
 _check(environment.configure("earth_crosswind"),"Crosswind profile can be selected")
 _check(float(environment.sample(0.0).wind_m_s[0]) == 35.0,"Crosswind profile supplies deterministic wind")
 var restored = Environment.new()
 _check(restored.from_dict(environment.to_dict()) and restored.profile_id == "earth_crosswind","Environment settings survive save/restore")
 _check(not restored.configure("unknown_profile"),"Unknown atmosphere profile is rejected")
 var locations = Locations.new()
 _check(locations.validate_catalogue(),"Launch location catalogue validates")
 _check(locations.all_locations().size() == 15,"Original locations and commercial additions are retained")
 _check(locations.get_location("starbase_texas").country == "United States","Starbase is mapped to the United States")
 _check(float(locations.get_location("kourou").latitude_deg) < 6.0,"Kourou uses its low-latitude geographical position")
 _check(locations.latitude_rotation_speed_m_s(0.0) > locations.latitude_rotation_speed_m_s(60.0),"Surface rotation speed varies with latitude")
 _check(locations.get_location("arnhem").image == Locations.PLACEHOLDER_IMAGE,"All sites use the shared temporary launchpad image")
 _check(locations.compatible_locations("base.atlas_v").size() == 2,"Atlas V is mapped only to Cape Canaveral and Vandenberg")
 _check(locations.compatible_locations("base.soyuz_r7").size() == 3,"Soyuz / R-7 is mapped to Baikonur, Plesetsk and Vostochny")
 _check(locations.compatible_locations("base.electron").size() == 1 and str(locations.compatible_locations("base.electron")[0].id) == "mahia","Electron is mapped to Māhia, not SaxaVord")
 _check(locations.get_location("saxavord").compatible_rocket_ids.is_empty(),"SaxaVord remains visible without an unsupported candidate assignment")
 _check(locations.compatible_locations("base.soyuz_r7_historical").size() == 1,"Kourou records Soyuz as a historical capability")
 var recorder = Recorder.new()
 recorder.begin_session("qa-test-001","powered_ascent")
 recorder.sample_interval_s = 0.1
 _check(recorder.record_step(0.1,{"altitude_m":1000.0,"dynamic_pressure_pa":1200.0,"propellant_kg":900.0}),"Recorder captures a due telemetry sample")
 recorder.mark_event("IGNITION",0.1,{"stage":"booster"})
 _check(recorder.summary().sample_count == 1 and recorder.summary().event_count == 1,"Recorder summarises samples and event markers")
 recorder.max_samples = 2
 recorder.record_step(0.1,{"altitude_m":2000.0})
 recorder.record_step(0.1,{"altitude_m":3000.0})
 _check(recorder.samples.size() == 2 and float(recorder.samples[0].altitude_m) == 2000.0,"Recorder enforces bounded memory")
 if failures.is_empty():
  print("FLIGHT_ENVIRONMENT_LOCATION_TESTS_PASS")
  quit(0)
 else:
  for failure in failures:
   push_error(failure)
  print("FLIGHT_ENVIRONMENT_LOCATION_TESTS_FAIL count=%d" % failures.size())
  quit(1)
func _check(condition: bool, description: String) -> void:
 if condition:
  print("PASS: " + description)
 else:
  failures.append(description)
