class_name FlightAutopilot
extends RefCounted
## State-aware ascent/attitude controller. Uses SI telemetry and returns explicit requested commands.
## This remains a simplified 2D guidance controller pending calibrated vehicle-specific profiles.

enum Mode { OFF, VERTICAL_ASCENT, GRAVITY_TURN, TARGET_ALTITUDE, HOLD_ATTITUDE }

var mode: Mode = Mode.OFF
var target_altitude_m := 100000.0
var target_pitch_rad := 0.0
var max_pitch_rate_rad_s := 0.08
var max_dynamic_pressure_pa := 35000.0
var max_throttle_change_per_s := 0.35
var integral_error := 0.0
var previous_error := 0.0
var previous_throttle := 0.0
var last_guidance_mode := "OFF"

func engage(new_mode: Mode, altitude_target_m: float = 100000.0, initial_throttle: float = 0.0) -> void:
 mode = new_mode
 target_altitude_m = maxf(0.0,altitude_target_m)
 reset_controller(initial_throttle)

func reset_controller(initial_throttle: float = 0.0) -> void:
 integral_error = 0.0
 previous_error = 0.0
 previous_throttle = clampf(initial_throttle, 0.0, 1.0)

func disengage() -> void:
 mode = Mode.OFF
 reset_controller()
 last_guidance_mode = "OFF"

func compute_commands(telemetry: Dictionary, delta_time_s: float, manual_override: bool = false) -> Dictionary:
 if mode == Mode.OFF or manual_override:
  return {"active":false,"throttle":0.0,"pitch_rad":float(telemetry.get("attitude_rad",0.0)),"mode":"OFF","manual_override":manual_override}
 var altitude := maxf(0.0,float(telemetry.get("altitude_m",0.0)))
 var vertical_speed := float(telemetry.get("vertical_speed_m_s",0.0))
 var horizontal_speed := float(telemetry.get("horizontal_speed_m_s",0.0))
 var current_pitch := float(telemetry.get("attitude_rad",0.0))
 var dynamic_pressure := maxf(0.0,float(telemetry.get("dynamic_pressure_pa",0.0)))
 var mass := maxf(1.0,float(telemetry.get("mass_kg",1.0)))
 var thrust := maxf(0.0,float(telemetry.get("available_thrust_n",telemetry.get("thrust_n",0.0))))
 var dt := clampf(delta_time_s,0.001,0.1)
 var desired_pitch := 0.0
 var requested_throttle := 1.0
 match mode:
  Mode.VERTICAL_ASCENT:
   desired_pitch = 0.0
  Mode.GRAVITY_TURN:
   var altitude_progress := clampf(altitude / maxf(1000.0,target_altitude_m),0.0,1.0)
   var schedule_pitch := deg_to_rad(85.0 * (altitude_progress * altitude_progress * (3.0 - 2.0 * altitude_progress)))
   var flight_path_pitch := atan2(horizontal_speed,maxf(1.0,vertical_speed))
   var velocity_weight := clampf(horizontal_speed / 500.0,0.0,0.85)
   desired_pitch = lerpf(schedule_pitch,flight_path_pitch,velocity_weight)
  Mode.TARGET_ALTITUDE:
   var altitude_error := target_altitude_m - altitude
   var desired_vertical_speed := clampf(altitude_error * 0.012,-120.0,350.0)
   var vertical_error := desired_vertical_speed - vertical_speed
   requested_throttle = clampf(0.55 + vertical_error * 0.004,0.0,1.0)
   desired_pitch = clampf(atan2(horizontal_speed,maxf(1.0,absf(vertical_speed))),-0.25,0.35)
  Mode.HOLD_ATTITUDE:
   desired_pitch = target_pitch_rad
 var error := wrapf(desired_pitch-current_pitch,-PI,PI)
 integral_error = clampf(integral_error + error*dt,-0.8,0.8)
 var derivative := (error-previous_error)/dt
 previous_error = error
 var correction := clampf(1.6*error + 0.05*integral_error + 0.08*derivative,-max_pitch_rate_rad_s,max_pitch_rate_rad_s)
 var commanded_pitch := wrapf(current_pitch+correction*dt,-PI,PI)
 var q_limit := maxf(1000.0,max_dynamic_pressure_pa)
 var q_fraction := dynamic_pressure/q_limit
 var q_throttle_limit := 1.0
 if q_fraction > 0.85:
  q_throttle_limit = clampf(1.0-(q_fraction-0.85)*2.5,0.35,1.0)
 requested_throttle = minf(requested_throttle,q_throttle_limit)
 if thrust <= 0.0 or mass <= 0.0:
  requested_throttle = 0.0
 var throttle_rate_limit := max_throttle_change_per_s if requested_throttle >= previous_throttle else maxf(max_throttle_change_per_s,1.2)
 var max_delta := throttle_rate_limit*dt
 var commanded_throttle := clampf(requested_throttle,previous_throttle-max_delta,previous_throttle+max_delta)
 commanded_throttle = clampf(commanded_throttle,0.0,1.0)
 previous_throttle = commanded_throttle
 last_guidance_mode = Mode.keys()[mode]
 return {
  "active":true,
  "throttle":commanded_throttle,
  "requested_throttle":requested_throttle,
  "pitch_rad":commanded_pitch,
  "desired_pitch_rad":desired_pitch,
  "pitch_error_rad":error,
  "mode":last_guidance_mode,
  "altitude_error_m":target_altitude_m-altitude,
  "dynamic_pressure_pa":dynamic_pressure,
  "dynamic_pressure_fraction":q_fraction,
  "q_limited":q_fraction>0.85,
  "control_source":"AUTOPILOT"
 }
