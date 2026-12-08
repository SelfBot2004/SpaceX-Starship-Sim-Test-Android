extends SceneTree

const Simulator = preload("res://simulation/flight_simulator.gd")
const FlightBody = preload("res://simulation/flight_state.gd")
const Stage = preload("res://simulation/vehicle_stage.gd")
const Stack = preload("res://simulation/vehicle_stack.gd")
var failures: Array[String] = []
var measurements: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	print("ASTERION_ENGINE_PERFORMANCE_START")
	var engine_info := Engine.get_version_info()
	var cpu_count := OS.get_processor_count()
	var start_memory := Performance.get_monitor(Performance.MEMORY_STATIC)
	_check(cpu_count > 0, "Runtime reports at least one logical processor")
	_check(float(engine_info.get("major", 0)) == 4.0, "Godot 4 engine is running")
	var warm := Simulator.new()
	warm.ignite_active_stage(1.0)
	for i in range(500): warm.step(1.0 / 60.0)
	_run_simulator_benchmark("nominal_simulation", 12000, true)
	_run_simulator_benchmark("telemetry_history_stress", 24000, true)
	_run_body_benchmark("flight_body_physics", 30000)
	_run_scene_load_benchmark(20)
	var end_memory := Performance.get_monitor(Performance.MEMORY_STATIC)
	var memory_delta := end_memory - start_memory
	_check(end_memory > 0.0, "Engine reports static memory usage")
	_check(memory_delta < 256.0 * 1024.0 * 1024.0, "Benchmark static-memory growth stays below 256 MiB")
	var report := {
		"engine": engine_info, "logical_processors": cpu_count,
		"static_memory_start_bytes": start_memory, "static_memory_end_bytes": end_memory,
		"static_memory_delta_bytes": memory_delta, "measurements": measurements,
		"failures": failures, "scope": "headless CPU/simulation throughput; not GPU or handset FPS"
	}
	print("ASTERION_ENGINE_PERFORMANCE_REPORT=" + JSON.stringify(report))
	if failures.is_empty():
		print("ASTERION_ENGINE_PERFORMANCE_PASS")
		quit(0)
	else:
		for failure in failures: push_error(failure)
		print("ASTERION_ENGINE_PERFORMANCE_FAIL")
		quit(1)

func _run_simulator_benchmark(label: String, count: int, ignite: bool) -> void:
	var sim = Simulator.new()
	if ignite: _check(sim.ignite_active_stage(1.0), label + " stage ignition")
	var samples: Array[int] = []
	var started := Time.get_ticks_usec()
	for i in range(count):
		var t0 := Time.get_ticks_usec()
		var sample: Dictionary = sim.step(1.0 / 60.0)
		samples.append(Time.get_ticks_usec() - t0)
		if not is_finite(float(sample.get("altitude_m", NAN))) or not is_finite(float(sample.get("speed_m_s", NAN))):
			failures.append(label + " produced non-finite telemetry at step %d" % i)
			break
	var elapsed := maxf(float(Time.get_ticks_usec() - started) / 1000000.0, 0.000001)
	samples.sort()
	var p95 := samples[mini(samples.size() - 1, int(samples.size() * 0.95))] if not samples.is_empty() else 0
	var p99 := samples[mini(samples.size() - 1, int(samples.size() * 0.99))] if not samples.is_empty() else 0
	var throughput := float(samples.size()) / elapsed
	_check(samples.size() == count, label + " completed every requested simulation step")
	_check(throughput > 0.0, label + " reports positive simulation throughput")
	_check(sim.vehicle.simulation_time_s >= float(count) / 60.0 * 0.99, label + " advances simulation time consistently")
	_check(sim.telemetry_history.size() <= sim.max_history_samples, label + " respects bounded telemetry history")
	measurements.append({"name": label, "steps": samples.size(), "elapsed_s": elapsed, "steps_per_second": throughput, "step_p95_us": p95, "step_p99_us": p99, "telemetry_samples_retained": sim.telemetry_history.size()})

func _run_body_benchmark(label: String, count: int) -> void:
	var body = FlightBody.new()
	body.position_m = Vector2(0.0, 1000.0)
	body.dry_mass_kg = 100000.0
	body.propellant_kg = 100000.0
	body.thrust_vacuum_n = 2000000.0
	var started := Time.get_ticks_usec()
	for i in range(count): body.step(1.0 / 60.0, 1.0, 0.0)
	var elapsed := maxf(float(Time.get_ticks_usec() - started) / 1000000.0, 0.000001)
	var throughput := float(count) / elapsed
	_check(is_finite(body.position_m.y) and is_finite(body.velocity_m_s.y), label + " state remains finite")
	_check(throughput > 0.0, label + " reports positive physics throughput")
	measurements.append({"name": label, "steps": count, "elapsed_s": elapsed, "steps_per_second": throughput})

func _run_scene_load_benchmark(count: int) -> void:
	var packed := load("res://scenes/flight.tscn") as PackedScene
	_check(packed != null, "Flight scene resource loads for repeated scene benchmark")
	if packed == null: return
	var started := Time.get_ticks_usec()
	for i in range(count):
		var instance = packed.instantiate()
		instance.free()
	var elapsed := maxf(float(Time.get_ticks_usec() - started) / 1000000.0, 0.000001)
	measurements.append({"name": "flight_scene_instantiate_free", "iterations": count, "elapsed_s": elapsed, "milliseconds_per_iteration": elapsed * 1000.0 / count})

func _check(condition: bool, message: String) -> void:
	if not condition: failures.append(message)
