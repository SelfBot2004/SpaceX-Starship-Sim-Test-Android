extends SceneTree

const OceanRecoveryModel = preload("res://scripts/ocean_recovery_model.gd")


func _initialize() -> void:
	var soft := OceanRecoveryModel.evaluate_impact(4.0,1.0,5.0,0.08)
	_expect(soft.outcome == "CONTROLLED_SPLASHDOWN","Low-energy upright water contact should be a controlled splashdown.")
	_expect(soft.remains_afloat and is_zero_approx(float(soft.damage_fraction)),"Controlled splashdown should remain recoverable without structural damage.")
	var hard := OceanRecoveryModel.evaluate_impact(10.0,4.0,20.0,0.4)
	_expect(hard.outcome == "HARD_SPLASHDOWN","Marginal impact should be recorded as a hard but recoverable splashdown.")
	_expect(hard.remains_afloat and float(hard.damage_fraction) > 0.0,"Hard splashdown should retain recoverability and record damage.")
	var lost := OceanRecoveryModel.evaluate_impact(16.0,1.0,5.0,0.1)
	_expect(lost.outcome == "LOST_AT_SEA" and not lost.remains_afloat,"Severe impact should not be reported as a successful recovery.")
	_expect(is_equal_approx(OceanRecoveryModel.buoyancy_force_n(100000.0,9.81,0.5),490500.0),"Buoyancy helper should scale with mass, gravity and immersion.")
	_expect(is_zero_approx(OceanRecoveryModel.buoyancy_force_n(100000.0,9.81,0.0)),"A dry vehicle should receive no buoyancy force.")
	if failures.is_empty():
		print("PASS: ocean splashdown impact classification, recoverability, damage and buoyancy calculations.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


var failures: Array[String] = []


func _expect(condition: bool,message: String) -> void:
	if not condition:
		failures.append(message)
