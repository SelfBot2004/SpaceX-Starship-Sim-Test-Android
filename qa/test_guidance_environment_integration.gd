extends SceneTree
const Autopilot = preload("res://simulation/autopilot.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
var failures: Array[String] = []
func _initialize() -> void:
 _run.call_deferred()
func _run() -> void:
 var controller = Autopilot.new()
 controller.engage(Autopilot.Mode.GRAVITY_TURN,80000.0)
 var telemetry = {"altitude_m":12000.0,"vertical_speed_m_s":600.0,"horizontal_speed_m_s":350.0,"attitude_rad":deg_to_rad(70.0),"dynamic_pressure_pa":50000.0,"mass_kg":500000.0,"available_thrust_n":70000000.0}
 var command: Dictionary = controller.compute_commands(telemetry,0.1,false)
 _check(bool(command.active),"Autopilot produces an active guidance command")
 _check(bool(command.q_limited),"Dynamic pressure limit is detected")
 _check(float(command.requested_throttle) < 1.0,"Throttle request is reduced above the max-Q threshold")
 _check(float(command.throttle) <= float(command.requested_throttle),"Slew-limited throttle does not exceed the requested limit")
 var manual: Dictionary = controller.compute_commands(telemetry,0.1,true)
 _check(not bool(manual.active) and str(manual.mode) == "OFF","Manual override suspends autopilot commands")
 controller.disengage()
 _check(controller.mode == Autopilot.Mode.OFF,"Autopilot can be disengaged")

 var simulator = Simulator.new()
 _check(simulator.flight_environment.configure("earth_crosswind"),"Simulator accepts an atmospheric test profile")
 simulator.vehicle.position_m = Vector2(0.0,1000.0)
 simulator.vehicle.velocity_m_s = Vector2(150.0,0.0)
 var sample: Dictionary = simulator.step(0.1,0.0,0.0)
 _check(str(sample.environment_profile_id) == "earth_crosswind","Flight telemetry identifies the selected atmosphere")
 _check(float(sample.air_density_kg_m3) > 0.0,"Atmospheric density reaches the active flight body")
 _check(float(sample.dynamic_pressure_pa) > 0.0,"Environment affects dynamic pressure during simulation")
 _check(float(sample.wind_m_s[0]) == 35.0,"Wind is passed into the flight dynamics")
 _check(simulator.flight_recorder.samples.size() == 1,"Flight research recorder receives the stepped telemetry")
 var saved: Dictionary = simulator.to_dict()
 var restored = Simulator.new()
 _check(restored.from_dict(saved),"Simulator snapshot restores")
 _check(restored.flight_environment.profile_id == "earth_crosswind","Atmosphere profile persists in flight snapshots")
 simulator.flight_environment.configure("vacuum")
 var vacuum_sample: Dictionary = simulator.step(0.1,0.0,0.0)
 _check(float(vacuum_sample.air_density_kg_m3) == 0.0,"Vacuum profile removes atmospheric density from flight dynamics")
 if failures.is_empty():
  print("GUIDANCE_ENVIRONMENT_INTEGRATION_TESTS_PASS")
  quit(0)
 else:
  for failure in failures:
   push_error(failure)
  print("GUIDANCE_ENVIRONMENT_INTEGRATION_TESTS_FAIL count=%d" % failures.size())
  quit(1)
func _check(condition: bool, description: String) -> void:
 if condition:
  print("PASS: " + description)
 else:
  failures.append(description)
