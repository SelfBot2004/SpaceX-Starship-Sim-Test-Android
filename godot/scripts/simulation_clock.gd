extends RefCounted
class_name SimulationClock

var simulation_time_s: float = 0.0
var time_scale: float = 1.0
var fixed_step_s: float = 1.0 / 60.0
var max_catch_up_steps: int = 8
var _accumulator_s: float = 0.0
var paused: bool = false

func configure(step_s: float, max_steps: int = 8) -> void:
	fixed_step_s = maxf(step_s, 0.0001)
	max_catch_up_steps = maxi(max_steps, 1)
	_accumulator_s = minf(_accumulator_s, fixed_step_s * float(max_catch_up_steps))

func advance_frame(real_delta_s: float) -> Array[float]:
	var steps: Array[float] = []
	if paused:
		return steps
	var safe_scale := clampf(time_scale, 0.0, 100.0)
	var accepted_delta := clampf(real_delta_s, 0.0, 0.25) * safe_scale
	_accumulator_s += accepted_delta
	while _accumulator_s + 0.0000001 >= fixed_step_s and steps.size() < max_catch_up_steps:
		_accumulator_s -= fixed_step_s
		simulation_time_s += fixed_step_s
		steps.append(fixed_step_s)
	if steps.size() >= max_catch_up_steps:
		_accumulator_s = minf(_accumulator_s, fixed_step_s * float(max_catch_up_steps))
	return steps

func set_time_scale(value: float) -> void:
	time_scale = clampf(value, 0.0, 100.0)

func set_simulation_time(value_s: float) -> void:
	simulation_time_s = maxf(value_s, 0.0)
	_accumulator_s = 0.0

func reset() -> void:
	simulation_time_s = 0.0
	_accumulator_s = 0.0
	time_scale = 1.0
	paused = false
