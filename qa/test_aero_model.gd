extends SceneTree

const FlightBody = preload("res://simulation/flight_state.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var body: FlightBody = FlightBody.new()
	body.position_m = Vector2(0.0, 30000.0)
	body.velocity_m_s = Vector2(500.0, -100.0)
	body.attitude_rad = 0.0
	var sample: Dictionary = body.step(1.0 / 60.0, 0.0, 0.0)
	_check(absf(float(sample.angle_of_attack_rad)) > 0.1, "Flight model computes nonzero angle of attack")
	_check(absf(float(sample.lift_coefficient)) > 0.1, "Aerodynamic lift coefficient responds to angle of attack")
	_check(absf(float(sample.lift_coefficient)) <= body.maximum_lift_coefficient, "Lift coefficient remains bounded")
	body.maximum_lift_coefficient = 0.5
	sample = body.step(1.0 / 60.0, 0.0, PI / 2.0)
	_check(absf(float(sample.lift_coefficient)) <= 0.5, "Configured maximum lift coefficient is enforced")
	if failures.is_empty():
		print("AERO_MODEL_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("AERO_MODEL_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
