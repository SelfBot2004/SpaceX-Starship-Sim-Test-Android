extends SceneTree

const VehicleCatalogModel = preload("res://simulation/vehicle_catalog.gd")
const ContentRegistryModel = preload("res://simulation/content_registry.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog = VehicleCatalogModel.new()
	_check(catalog.load_from_file(), "Vehicle family catalog loads and validates")
	print("VEHICLE_CATALOG_PROGRESS: family catalogue loaded")
	_check(catalog.load_stack_presets(), "Starship stack pairing presets load and validate")
	print("VEHICLE_CATALOG_PROGRESS: stack presets loaded")
	var registry = ContentRegistryModel.new()
	var registry_report: Dictionary = registry.load_all(false)
	_check(registry_report.get("errors", []).is_empty(), "Content registry loads the vehicle catalogue and stack presets without errors")
	_check(bool(registry.resolve_vehicle_stack("starship.v2_ship.v1_booster").get("valid", false)), "Content registry exposes generation-specific Starship stack resolution")
	_check(catalog.stack_presets.size() == 3, "Three generation-specific Starship stack pairings are registered")
	var v1_pair = catalog.resolve_stack_preset("starship.v1.v1")
	var v2_pair = catalog.resolve_stack_preset("starship.v2_ship.v1_booster")
	var v3_pair = catalog.resolve_stack_preset("starship.v3.v3")
	_check(bool(v1_pair.get("valid", false)) and bool(v2_pair.get("valid", false)) and bool(v3_pair.get("valid", false)), "All three Starship generation pairings resolve both independent vehicle variants")
	for pairing in [v1_pair, v2_pair, v3_pair]:
		var ship_id := str(pairing.get("ship", {}).get("variant_id", ""))
		var booster_id := str(pairing.get("booster", {}).get("variant_id", ""))
		var ship_runtime := catalog.runtime_readiness(ship_id)
		var booster_runtime := catalog.runtime_readiness(booster_id)
		_check(bool(ship_runtime.get("ready", false)), "Starship Ship variant has complete simulator mass and propulsion inputs: " + str(ship_runtime.get("missing", [])))
		_check(bool(booster_runtime.get("ready", false)), "Super Heavy variant has complete simulator mass and propulsion inputs: " + str(booster_runtime.get("missing", [])))
		var paired_sim = Simulator.new()
		var pad: Dictionary = registry.launchpads.get("base.starbase_pad_2", {})
		var profile: Dictionary = registry.mission_profiles.get("base.profile.full_mission", {})
		var configured := paired_sim.configure_catalog_stack(
			str(pairing.get("stack_id", "")),
			ship_id,
			ship_id,
			ship_runtime,
			booster_id,
			booster_runtime,
			"base.starship_super_heavy",
			str(pairing.get("display_name", "Starship stack")),
			pad,
			"base.profile.full_mission",
			profile.get("features", []),
			{},
			str(pairing.get("hot_stage_interface", ""))
		)
		_check(configured and paired_sim.stack.stages.size() == 2, "Starship pairing assembles one booster and one ship from independently resolved catalogue variants")
		if configured:
			_check(paired_sim.stack.stages[0].stage_role == "booster" and paired_sim.stack.stages[1].stage_role == "propulsive", "Paired Starship stack preserves booster-first and ship-second stage roles")
			_check(paired_sim.stack.stages[0].engine_count == 33 and paired_sim.stack.stages[1].engine_count == 6, "Paired Starship stack retains the 33-engine booster and six-engine Ship clusters")
			_check(paired_sim.stack.stages[1].sea_level_engine_count == 3 and paired_sim.stack.stages[1].vacuum_engine_count == 3, "Starship Ship runtime distinguishes three sea-level Raptors from three Raptor Vacuum engines")
			_check(paired_sim.stack.stages[0].height_m > paired_sim.stack.stages[1].height_m and is_equal_approx(paired_sim.stack.stages[0].diameter_m, paired_sim.stack.stages[1].diameter_m), "Generation-matched stack uses the taller Super Heavy stage and common nine-metre vehicle diameter")
			_check(paired_sim.selected_ship_variant_id == ship_id and paired_sim.selected_booster_variant_id == booster_id, "Paired Starship stack retains exact Ship and Super Heavy generation IDs")
			_check(paired_sim.selected_hot_stage_interface == str(pairing.get("hot_stage_interface", "")), "Generation pairing retains its specific hot-stage interface")
			var paired_snapshot: Dictionary = paired_sim.to_dict()
			var paired_restore = Simulator.new()
			_check(paired_restore.from_dict(paired_snapshot) and paired_restore.selected_vehicle_stack_id == str(pairing.get("stack_id", "")), "Starship stack pairing identity survives flight save and restore")
	print("VEHICLE_CATALOG_PROGRESS: all three generation pairings assembled and restored")
	var mixed_generation_stack: Dictionary = catalog.resolve_stack_preset("starship.v2_ship.v1_booster")
	_check(bool(mixed_generation_stack.get("valid", false)) and str(mixed_generation_stack.get("historical_status", "")) == "flown_mixed_generation_pairing", "V2 Ship plus V1 Booster is represented as an explicit historical mixed-generation pairing")
	_check(catalog.family_ids().size() == 24, "Catalog contains 24 indexed vehicle families")
	var total_variants := 0
	for family_id in catalog.family_ids():
		total_variants += catalog.variant_ids_for_family(family_id).size()
	_check(total_variants == 81, "Catalog contains 81 indexed vehicle variants")
	_check(not catalog.family_ids().has("space_shuttle"), "Space Shuttle remains excluded")
	_check(catalog.components.size() >= 89, "Research-backed shared component library is loaded")
	print("VEHICLE_CATALOG_PROGRESS: family counts and shared component library checked")
	var saturn_v: Dictionary = catalog.resolve_variant("saturn.saturn_v")
	_check(bool(saturn_v.get("valid", false)) and str(saturn_v.get("assembly_base_id", "")) == "saturn_v.apollo16_reference", "Saturn V resolves its research-backed Apollo 16 assembly")
	_check(int(saturn_v.get("component_instances", []).size()) == 7, "Saturn V assembly reuses its three stages and instrument unit as component instances")
	var saturn_v_runtime: Dictionary = catalog.runtime_readiness("saturn.saturn_v")
	_check(bool(saturn_v_runtime.get("ready", false)), "Saturn V published stage data resolves into a runtime-ready three-stage vehicle")
	_check(saturn_v_runtime.get("stages", []).size() == 4, "Saturn V runtime contains S-IC, S-II and S-IVB in stage order")
	var saturn_runtime_stages: Array = saturn_v_runtime.get("stages", [])
	_check(float(saturn_runtime_stages[0].get("propellant_mass_kg", 0.0)) == 2114639.0 and float(saturn_runtime_stages[1].get("propellant_mass_kg", 0.0)) == 467930.0 and float(saturn_runtime_stages[2].get("propellant_mass_kg", 0.0)) == 106821.0, "Saturn V propellant loads derive exactly from published fuelled mass minus dry mass")
	_check(float(saturn_runtime_stages[1].get("dry_mass_kg", 0.0)) == 42401.0 and float(saturn_runtime_stages[2].get("dry_mass_kg", 0.0)) == 17054.0 and saturn_runtime_stages[2].get("attached_component_ids", []).has("stage.saturn_v.instrument_unit") and saturn_runtime_stages[1].get("attached_component_ids", []).has("interstage.saturn_v.s_ic_s_ii") and saturn_runtime_stages[2].get("attached_component_ids", []).has("interstage.saturn_v.s_ii_s_ivb"), "Saturn interstages and Instrument Unit are included in their attached upper-stage dry masses")
	_check(int(saturn_runtime_stages[0].get("engine_count", 0)) == 5 and int(saturn_runtime_stages[1].get("engine_count", 0)) == 5 and int(saturn_runtime_stages[2].get("engine_count", 0)) == 1, "Saturn V runtime preserves the five-five-one F-1/J-2 engine sequence")
	var starship_v3_ship_runtime: Dictionary = catalog.runtime_readiness("starship.ship_v3")
	var starship_v3_booster_runtime: Dictionary = catalog.runtime_readiness("starship.booster_v3")
	var v3_ship_stages: Array = starship_v3_ship_runtime.get("stages", [])
	var v3_booster_stages: Array = starship_v3_booster_runtime.get("stages", [])
	_check(not v3_ship_stages.is_empty() and str(v3_ship_stages[0].get("mass_evidence", "")) == "RECONCILED_RESEARCH_ESTIMATE" and not str(v3_ship_stages[0].get("mass_estimate_basis", "")).is_empty(), "Starship V3 dry-mass extrapolation is labelled and its derivation remains visible in the runtime report")
	_check(not v3_booster_stages.is_empty() and str(v3_booster_stages[0].get("mass_evidence", "")) == "RECONCILED_RESEARCH_ESTIMATE" and not str(v3_booster_stages[0].get("performance_note", "")).is_empty(), "Super Heavy V3 mass estimate and Raptor 3 performance uncertainty remain visible in runtime data")
	var v3_full_stack_mass_kg := float(v3_ship_stages[0].get("dry_mass_kg", 0.0)) + float(v3_ship_stages[0].get("propellant_mass_kg", 0.0)) + float(v3_booster_stages[0].get("dry_mass_kg", 0.0)) + float(v3_booster_stages[0].get("propellant_mass_kg", 0.0))
	_check(is_equal_approx(v3_full_stack_mass_kg, 5533000.0), "V3 stack mass reconciles to SpaceX's published 5,533-tonne full vehicle mass")
	_check(bool(saturn_runtime_stages[2].get("engine_restart_capable", false)) and int(saturn_runtime_stages[2].get("max_engine_restarts", 0)) == 1, "Saturn V S-IVB receives its single documented mission restart capability from the J-2 engine definition")
	_check(bool(saturn_runtime_stages[1].get("engine_restart_capable", false)) and int(saturn_runtime_stages[1].get("max_engine_restarts", 0)) == 0, "S-II retains J-2 hardware restart capability but has no restart allowance in the Apollo 16 stage profile")
	_check(str(saturn_runtime_stages[0].get("thrust_reference_condition", "")) == "sea_level" and str(saturn_runtime_stages[1].get("thrust_reference_condition", "")) == "vacuum" and str(saturn_runtime_stages[2].get("thrust_reference_condition", "")) == "vacuum", "Saturn V stage thrust references retain their sea-level and vacuum conditions")
	_check(float(saturn_runtime_stages[0].get("thrust_sea_level_n", 0.0)) == 34360000.0 and float(saturn_runtime_stages[0].get("thrust_vacuum_n", 0.0)) > 38000000.0, "Saturn V S-IC retains its published sea-level thrust and NASA F-1 vacuum thrust reference")
	_check(str(saturn_runtime_stages[3].get("stage_role", "")) == "payload" and float(saturn_runtime_stages[3].get("dry_mass_kg", 0.0)) > 52000.0, "Saturn V includes the Apollo 16 spacecraft launch mass as a separate non-propulsive payload stage")
	_check(float(saturn_runtime_stages[0].get("height_m", 0.0)) == 42.1 and float(saturn_runtime_stages[0].get("diameter_m", 0.0)) == 10.1 and float(saturn_runtime_stages[3].get("height_m", 0.0)) > 24.9, "Saturn V stage and spacecraft envelope dimensions are retained for the 2D renderer")
	_check(saturn_runtime_stages[2].get("attached_component_dimensions", []).size() == 1 and str(saturn_runtime_stages[2].get("attached_component_dimensions", [])[0].get("position", "")) == "above", "Instrument Unit placement and dimensions are passed to the procedural Saturn V renderer")
	_check(float(saturn_runtime_stages[0].get("specific_impulse_sea_level_s", 0.0)) == 265.4 and float(saturn_runtime_stages[0].get("specific_impulse_s", 0.0)) == 304.1, "Saturn V F-1 runtime carries separate sea-level and vacuum specific impulse values")
	print("VEHICLE_CATALOG_PROGRESS: Saturn V runtime and component records checked")
	var falcon_heavy: Dictionary = catalog.resolve_variant("falcon.falcon_heavy")
	_check(bool(falcon_heavy.get("valid", false)), "Falcon Heavy assembly resolves")
	var fh_instances: Array = falcon_heavy.get("component_instances", [])
	_check(int(fh_instances[0].get("count", 0)) == 2 and str(fh_instances[0].get("component_id", "")) == "stage.falcon9.block5.first", "Falcon Heavy reuses two identical Falcon-derived side booster modules")
	var soyuz: Dictionary = catalog.resolve_variant("r7.soyuz")
	_check(int(soyuz.get("component_instances", [])[0].get("count", 0)) == 4, "Soyuz uses four instances of one shared strap-on booster component")
	_check(str(soyuz.get("component_instances", [])[2].get("component_id", "")) == "stage.soyuz.third.rd0110", "Soyuz-2.1a uses its RD-0110 third stage")
	var soyuz_21b: Dictionary = catalog.resolve_variant("r7.soyuz_2_1b")
	_check(str(soyuz_21b.get("component_instances", [])[2].get("component_id", "")) == "stage.soyuz.third.rd0124", "Soyuz-2.1b uses its distinct RD-0124 third stage")
	var new_glenn_9x4: Dictionary = catalog.resolve_variant("new_glenn.9x4")
	_check(int(new_glenn_9x4.get("component_instances", [])[0].get("count", 0)) == 1 and str(new_glenn_9x4.get("component_instances", [])[0].get("component_id", "")) == "stage.newglenn.first.9x4", "New Glenn 9x4 uses distinct announced first-stage configuration")
	var falcon_early: Dictionary = catalog.resolve_variant("falcon.falcon9_v10")
	_check(str(falcon_early.get("component_instances", [])[0].get("component_id", "")) == "stage.falcon9.v10.first", "Falcon 9 v1.0 uses its distinct short first-stage assembly")
	var saturn_ib: Dictionary = catalog.resolve_variant("saturn.saturn_ib")
	_check(str(saturn_ib.get("component_instances", [])[0].get("component_id", "")) == "stage.saturn.s_ib", "Saturn IB uses its purpose-built S-IB stage")
	var titan_missile: Dictionary = catalog.resolve_variant("titan.titan_ii_missile")
	_check(bool(titan_missile.get("valid", false)) and str(titan_missile.get("assembly", {}).get("mission", "")) == "ballistic_missile", "Titan II missile remains distinct from Gemini Titan II GLV")
	var soyuz_21v: Dictionary = catalog.resolve_variant("r7.soyuz_2_1v")
	_check(str(soyuz_21v.get("component_instances", [])[0].get("component_id", "")) == "stage.soyuz_2_1v.first", "Soyuz-2.1v uses a separate no-strap-on first stage")
	_check(bool(catalog.components["stage.starship.v1.ship"].get("engine_restart_capable", false)) and int(catalog.components["stage.starship.v1.ship"].get("max_engine_restarts", 0)) == 4 and bool(catalog.components["stage.starship.v3.ship"].get("engine_restart_capable", false)), "Starship Ship Raptor generations support bounded simulator relight cycles")
	_check(int(catalog.components["stage.starship.v1.booster"].get("max_engine_restarts", 0)) == 3 and str(catalog.components["stage.starship.v1.booster"].get("restart_limit_basis", "")).contains("not a manufacturer"), "Super Heavy restart allowance is identified as a simulator policy, not an undocumented manufacturer limit")
	print("VEHICLE_CATALOG_PROGRESS: remaining family-specific variant assertions checked")
	var starship_v3: Dictionary = catalog.resolve_variant("starship.ship_v3")
	_check(str(starship_v3.get("component_instances", [])[0].get("component_id", "")) == "stage.starship.v3.ship", "Starship V3 uses its distinct Raptor 3 and revised hardware component")
	var n1_stack: Dictionary = catalog.resolve_variant("n1.n1_l3_lunar_stack")
	_check(bool(n1_stack.get("valid", false)), "N1-L3 planned lunar stack resolves separately from flown N1 test articles")
	_check(str(n1_stack.get("assembly", {}).get("historical_status", "")) == "unflown_planned_mission_architecture", "N1-L3 is explicitly labelled as planned and unflown")
	_check(int(n1_stack.get("component_instances", [])[0].get("count", 0)) == 1 and str(n1_stack.get("component_instances", [])[0].get("component_id", "")) == "stage.n1.block_a", "N1-L3 inherits the distinct three-stage N1 booster base")
	_check(int(n1_stack.get("component_instances", [])[0].get("count", 0)) == 1 and int(catalog.components["stage.n1.block_a"].get("engine_count", 0)) == 30, "N1 Block A preserves its 30-engine cluster as one reusable stage definition")
	var electron: Dictionary = catalog.resolve_variant("electron.electron_standard")
	_check(bool(electron.get("valid", false)) and electron.get("component_instances", []).size() == 3, "Electron resolves its two stages and composite fairing")
	_check(int(catalog.components["stage.electron.first"].get("engine_count", 0)) == 9, "Electron first stage uses nine Rutherford engines")
	var electron_kick: Dictionary = catalog.resolve_variant("electron.electron_kick_stage")
	_check(electron_kick.get("component_instances", []).size() == 4, "Electron Kick Stage is an optional additional component")
	var new_shepard: Dictionary = catalog.resolve_variant("new_shepard.new_shepard_reusable")
	_check(bool(new_shepard.get("valid", false)) and str(new_shepard.get("assembly", {}).get("vehicle_class", "")) == "reusable_suborbital", "New Shepard is classified as a reusable suborbital system, not an orbital launcher")
	_check(int(new_shepard.get("component_instances", []).size()) == 3, "New Shepard assembly keeps booster, capsule and abort propulsion separate")
	_check(str(catalog.resolve_variant("neutron.revision_a_2021").get("component_instances", [])[2].get("component_id", "")) == "fairing.neutron.hungry_hippo.2021", "Neutron 2021 keeps its early multi-panel fairing geometry")
	_check(str(catalog.resolve_variant("neutron.revision_b_2022").get("component_instances", [])[2].get("component_id", "")) == "fairing.neutron.hungry_hippo.2022", "Neutron 2022 uses a distinct two-hinge fairing revision")
	_check(str(catalog.resolve_variant("neutron.revision_c_2025").get("component_instances", [])[2].get("component_id", "")) == "fairing.neutron.hungry_hippo.2025", "Neutron 2025 uses its own PUG fairing component geometry")
	_check(float(catalog.components["stage.neutron.first.2025"].get("thrust_sea_level_n", 0.0)) == 6600000.0 and float(catalog.components["stage.neutron.second"].get("thrust_vacuum_n", 0.0)) == 900000.0, "Neutron 2025 stage-total thrust matches the Payload User's Guide")
	_check(float(catalog.components["engine.neutron.archimedes.2025"].get("minimum_throttle_fraction", 0.0)) == 0.65 and bool(catalog.components["engine.neutron.archimedes.2025"].get("restart_capable", false)), "Neutron Archimedes minimum throttle and restart capability are represented")
	_check(str(catalog.resolve_variant("neutron.revision_c_2025").get("assembly", {}).get("development_status", {}).get("first_launch_target", "")) == "2027", "Neutron launch schedule reflects the October 2026 manufacturer update")
	var neutron_2021: Dictionary = catalog.resolve_variant("neutron.revision_a_2021")
	_check(bool(neutron_2021.get("valid", false)), "Neutron 2021 concept resolves as a dated design revision")
	_check(int(catalog.components["stage.neutron.first.2021"].get("engine_count", 0)) == 7, "Neutron 2021 preserves the early seven-engine concept")
	_check(str(catalog.components["stage.neutron.first.2021"].get("engine_component_id", "")) == "engine.neutron.archimedes.2021", "Neutron 2021 uses its own dated Archimedes engine definition")
	var neutron_2022: Dictionary = catalog.resolve_variant("neutron.revision_b_2022")
	_check(bool(neutron_2022.get("valid", false)) and int(catalog.components["stage.neutron.first.2022"].get("engine_count", 0)) == 9, "Neutron 2022 redesign uses its nine-engine first-stage cluster")
	_check(str(catalog.components["stage.neutron.first.2022"].get("engine_component_id", "")) == "engine.neutron.archimedes.2022", "Neutron 2022 uses a separate revised Archimedes engine definition")
	var neutron_2025: Dictionary = catalog.resolve_variant("neutron.revision_c_2025")
	_check(bool(neutron_2025.get("valid", false)), "Neutron 2025 Payload User's Guide baseline resolves")
	_check(float(neutron_2025.get("assembly", {}).get("overall", {}).get("height_m", 0.0)) == 43.0 and float(neutron_2025.get("assembly", {}).get("overall", {}).get("diameter_m", 0.0)) == 7.0, "Neutron 2025 published height and body diameter are retained")
	_check(int(catalog.components["stage.neutron.first.2025"].get("engine_count", 0)) == 9 and int(catalog.components["stage.neutron.second"].get("engine_count", 0)) == 1, "Neutron 2025 uses nine sea-level engines and one vacuum upper-stage engine")
	_check(str(catalog.components["stage.neutron.first.2025"].get("engine_component_id", "")) == "engine.neutron.archimedes.2025" and str(catalog.components["stage.neutron.second"].get("engine_component_id", "")) == "engine.neutron.archimedes_vac.2025", "Neutron 2025 uses its current sea-level and vacuum engine definitions")
	_check(float(neutron_2025.get("assembly", {}).get("performance", {}).get("leo_payload_kg_reusable", 0.0)) == 13000.0 and float(neutron_2025.get("assembly", {}).get("performance", {}).get("leo_payload_kg_expendable", 0.0)) == 15000.0, "Neutron reusable and expendable LEO design targets remain distinct")
	_check(str(catalog.components["fairing.neutron.hungry_hippo.2025"].get("architecture", "")).contains("not jettisoned"), "Neutron Hungry Hippo fairing is modelled as retained with the first stage")
	var neutron_readiness: Dictionary = catalog.runtime_readiness("neutron.revision_c_2025")
	_check(not bool(neutron_readiness.get("ready", true)), "Neutron cannot enter runtime simulation while its stage mass and specific impulse remain unpublished")
	_check(neutron_readiness.get("missing", []).size() >= 4, "Neutron runtime readiness reports each missing physical parameter instead of inventing values")
	var runtime_test_data := {
		"schema_version": 1,
		"components": [
			{"component_id": "engine.test", "component_type": "rocket_engine", "thrust_sea_level_n": 100000.0, "specific_impulse_s": 300.0},
			{"component_id": "stage.test", "component_type": "stage", "display_name": "Test Stage", "dry_mass_kg": 1000.0, "fuelled_mass_kg": 6000.0, "thrust_reference_n": 100000.0, "thrust_reference_condition": "sea_level", "engine_count": 1, "engine_component_id": "engine.test"}
		],
		"families": [{"family_id": "runtime_test", "variants": [{"variant_id": "runtime_test.vehicle", "display_name": "Runtime Test Vehicle", "inherits": null, "variant_patch": {}, "component_instances": [{"component_id": "stage.test", "count": 2}]}]}]
	}
	var runtime_test_catalog = VehicleCatalogModel.new()
	_check(runtime_test_catalog.load_data(runtime_test_data), "Complete runtime test vehicle catalogue loads")
	var runtime_report: Dictionary = runtime_test_catalog.runtime_readiness("runtime_test.vehicle")
	_check(bool(runtime_report.get("ready", false)), "Complete physical stage data passes runtime readiness")
	_check(float(runtime_report.get("stages", [])[0].get("dry_mass_kg", 0.0)) == 2000.0 and float(runtime_report.get("stages", [])[0].get("propellant_mass_kg", 0.0)) == 10000.0, "Repeated component instances scale physical stage mass without duplicating definitions")
	_check(float(runtime_report.get("stages", [])[0].get("thrust_n", 0.0)) == 200000.0, "Runtime stage thrust is derived from the engine rating and engine count")
	_check(runtime_report.get("stages", [])[0].get("derived_fields", []).has("propellant_mass_kg=fuelled_mass_kg-dry_mass_kg"), "Runtime report identifies derived propellant mass rather than presenting it as a directly published field")

	var sample_data := {
		"schema_version": 1,
		"components": [
			{"component_id": "engine.common", "component_type": "engine"},
			{"component_id": "tank.common", "component_type": "tank"},
			{"component_id": "booster.common", "component_type": "booster"}
		],
		"families": [{
			"family_id": "test",
			"variants": [
				{
					"variant_id": "test.base",
					"display_name": "Test Base",
					"inherits": null,
					"variant_patch": {"stages": [{"stage_id": "core", "propellant_kg": 100.0}], "metadata": {"generation": 1}},
					"component_instances": [{"component_id": "engine.common", "count": 1}, {"component_id": "tank.common", "count": 1}, {"component_id": "booster.common", "count": 1}]
				},
				{
					"variant_id": "test.heavy",
					"display_name": "Test Heavy",
					"inherits": "test.base",
					"variant_patch": {"metadata": {"generation": 2}},
					"component_instance_operations": [{"op": "set_count", "component_id": "engine.common", "count": 3}, {"op": "add", "component_id": "tank.common", "count": 1}, {"op": "set_count", "component_id": "booster.common", "count": 2}]
				}
			]
		}]
	}
	var patch_catalog = VehicleCatalogModel.new()
	_check(patch_catalog.load_data(sample_data), "Catalog accepts valid component-backed family data")
	var resolved: Dictionary = patch_catalog.resolve_variant("test.heavy")
	_check(bool(resolved.get("valid", false)), "Variant resolves through its family base model")
	_check(int(resolved.get("assembly", {}).get("metadata", {}).get("generation", 0)) == 2, "Variant patch overrides only the changed base field")
	_check(float(resolved.get("assembly", {}).get("stages", [])[0].get("propellant_kg", 0.0)) == 100.0, "Unchanged base-stage data is inherited")
	var instances: Array = resolved.get("component_instances", [])
	_check(int(instances[0].get("count", 0)) == 3, "Repeated engines use one component definition with a higher instance count")
	_check(instances.size() == 4, "Variant can add repeated shared component instances")
	_check(int(instances[2].get("count", 0)) == 2, "Heavy vehicle duplicates the same booster component instead of copying its model")
	var cycle_data := sample_data.duplicate(true)
	cycle_data["families"][0]["variants"][0]["inherits"] = "test.heavy"
	_check(not VehicleCatalogModel.new().load_data(cycle_data), "Catalog rejects cyclic variant inheritance")
	if failures.is_empty():
		print("VEHICLE_CATALOG_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("VEHICLE_CATALOG_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
