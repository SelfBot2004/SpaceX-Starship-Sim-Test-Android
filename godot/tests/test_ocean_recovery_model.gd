extends SceneTree

const OceanRecoveryModel = preload("res://scripts/ocean_recovery_model.gd")


func _initialize() -> void:
	var soft := OceanRecoveryModel.evaluate_impact(4.0,1.0,5.0,0.08)
	_expect(soft.outcome == "CONTROLLED_SPLASHDOWN","Low-energy upright water contact should be a controlled splashdown.")
	_expect(soft.remains_afloat and is_zero_approx(float(soft.damage_fraction)),"Controlled splashdown should remain afloat without structural damage.")
	var hard := OceanRecoveryModel.evaluate_impact(10.0,4.0,20.0,0.4)
	_expect(hard.outcome == "HARD_SPLASHDOWN","Marginal impact should be recorded as a hard splashdown with flotation.")
	_expect(hard.remains_afloat and float(hard.damage_fraction) > 0.0,"Hard splashdown should remain afloat and record damage.")
	var lost := OceanRecoveryModel.evaluate_impact(16.0,1.0,5.0,0.1)
	_expect(lost.outcome == "LOST_AT_SEA" and not lost.remains_afloat,"Severe impact should not be reported as a controlled splashdown.")
	_expect(OceanRecoveryModel.evaluate_impact(1.0,8.0,0.0,0.0).outcome == "LOST_AT_SEA","Excessive lateral impact speed should cause loss at sea.")
	_expect(OceanRecoveryModel.evaluate_impact(1.0,0.0,35.0,0.0).outcome == "LOST_AT_SEA","Excessive attitude error should cause loss at sea.")
	_expect(OceanRecoveryModel.evaluate_impact(1.0,0.0,0.0,0.8).outcome == "LOST_AT_SEA","Excessive angular rate should cause loss at sea.")
	_expect(OceanRecoveryModel.evaluate_impact(8.0,3.0,15.0,0.25).outcome == "CONTROLLED_SPLASHDOWN","The documented game-design soft-impact boundary should remain inclusive.")
	_expect(is_equal_approx(OceanRecoveryModel.buoyancy_force_n(100000.0,9.81,0.5),490500.0),"Buoyancy helper should scale with mass, gravity and immersion.")
	_expect(is_zero_approx(OceanRecoveryModel.buoyancy_force_n(100000.0,9.81,0.0)),"A dry vehicle should receive no buoyancy force.")
	if failures.is_empty():
		print("PASS: ocean splashdown impact classification, afloat status, damage and buoyancy calculations.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


var failures: Array[String] = []


func _expect(condition: bool,message: String) -> void:
	if not condition:
		failures.append(message)
