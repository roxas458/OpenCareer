extends SceneTree

const Rules = preload("res://scripts/app/career_rules.gd")
const Clubs = preload("res://scripts/app/club_catalog.gd")
const Store = preload("res://scripts/app/profile_store.gd")
const Service = preload("res://scripts/app/career_service.gd")
const Match = preload("res://scripts/app/match_simulator.gd")
const MatchRulesScript = preload("res://scripts/gameplay/match_rules.gd")

var _test_stage := "initialization"
var _watchdog: Timer


func _initialize() -> void:
	_watchdog = Timer.new()
	_watchdog.one_shot = true
	_watchdog.wait_time = 60.0
	_watchdog.timeout.connect(_on_watchdog_timeout)
	root.add_child(_watchdog)
	_watchdog.start()
	print("SMOKE: starting career regression suite")
	_test_stage = "career rules and player creation"
	var attributes: Dictionary = Rules.starting_attributes("ST")
	assert(attributes.has("shooting"))
	assert(Rules.calculate_overall("ST", attributes) > 1)
	assert(Rules.growth_factor(19) > Rules.growth_factor(29))
	assert(Rules.expected_training_gain(18, 64) == 2)
	assert(Rules.expected_training_gain(25, 64) == 1)
	assert(Rules.expected_training_gain(18, 99) == 0)
	assert(Rules.expected_training_gain(18, 0) == 0)
	assert(Rules.growth_factor(16) == Rules.growth_factor(-10))
	for position in Rules.POSITION_WEIGHTS.keys():
		var weight_total := 0.0
		for weight in Rules.POSITION_WEIGHTS[position].values():
			weight_total += float(weight)
		assert(is_equal_approx(weight_total,1.0), "Position weights must total 1.0 for %s." % str(position))

	var created: Dictionary = Store.create_profile(
		"OpenCareer Smoke %s" % str(Time.get_ticks_usec()),
		"ST",
		"Testland",
		"eastvale"
	)
	assert(created.get("ok", false), "Profile creation failed: %s" % str(created))
	var profile: Dictionary = created["profile"]
	var player: Dictionary = profile["player"]
	var primary_save := ProjectSettings.globalize_path(str(created["path"]))
	var backup_save := primary_save + ".bak"
	assert(DirAccess.rename_absolute(primary_save,backup_save) == OK, "Could not stage interrupted-save recovery test.")
	var recovered: Dictionary = Store.load_profile(str(profile["profile_id"]))
	assert(recovered.get("ok",false), "Interrupted-save backup was not recovered.")
	profile = recovered["profile"]
	player = profile["player"]
	assert(int(player["age"]) == 18)
	assert(int(profile["career"]["training_points"]) == 3)
	assert(int(profile["career"]["contract"]["years_remaining"]) == 2)
	assert(int(player["fitness"]) == 90)
	assert(Clubs.get_squad("eastvale").size() >= 4)

	_test_stage = "training and player development"
	print("SMOKE: save recovery and player creation passed")
	var training_result: Dictionary = Service.set_training_plan(profile, "recovery")
	assert(training_result.get("ok", false), "Training plan selection failed.")
	profile = training_result["profile"]
	assert(str(profile["career"]["training_plan"]) == "recovery")

	var trained: Dictionary = Service.train(profile, "shooting")
	assert(trained.get("ok", false), "Attribute training failed: %s" % str(trained))
	profile = trained["profile"]
	assert(int(profile["career"]["training_points"]) == 2)
	assert(int(profile["player"]["attributes"]["shooting"]) == int(player["attributes"]["shooting"]) + 2)

	assert(not Service.set_training_plan(profile, "unknown_plan").get("ok", false))
	assert(not Service.accept_transfer(profile, "not_a_real_club").get("ok", false))
	assert(not Service.accept_transfer(profile, "eastvale").get("ok", false))
	assert(not Service.renew_contract(profile, 2, 1).get("ok", false))

	_test_stage = "weekly match simulation"
	print("SMOKE: training and player development passed")
	var match_a: Dictionary = Match.simulate_week(profile)
	var match_b: Dictionary = Match.simulate_week(profile)
	assert(match_a.get("ok",false), "Match simulation failed.")
	assert(match_b.get("ok",false), "Repeated match simulation failed.")
	assert(match_a["match"] == match_b["match"], "Match simulation must be deterministic for the same career week.")
	assert(str(match_a["match"]["opponent_id"]) != str(profile["player"]["club_id"]), "A club cannot play itself.")
	assert(match_a["profile"]["career"]["match_history"].size() == 1)

	var week_result: Dictionary = Service.advance_week(profile)
	assert(week_result.get("ok", false), "Weekly progression failed: %s" % str(week_result))
	profile = week_result["profile"]
	assert(int(profile["career"]["week"]) == 2)
	assert(int(profile["player"]["fitness"]) == 100)
	assert(profile["career"]["match_history"].size() == 1)
	assert(profile["career"].has("last_match"))

	_test_stage = "contracts and transfers"
	print("SMOKE: weekly match simulation passed")
	var contract_result: Dictionary = Service.renew_contract(profile, 2, 600)
	assert(contract_result.get("ok", false), "Contract renewal failed: %s" % str(contract_result))
	profile = contract_result["profile"]
	assert(int(profile["career"]["contract"]["years_remaining"]) == 2)
	assert(int(profile["career"]["contract"]["weekly_wage"]) == 600)

	var offer_result: Dictionary = Service.transfer_offer(profile,"stoneford")
	assert(offer_result.get("ok",false), "Transfer offer calculation failed.")
	assert(int(offer_result["offer"]["weekly_wage"]) >= int(profile["player"]["overall_rating"]) * 8)
	assert(str(offer_result["offer"]["role"]) != "")
	assert(not Service.accept_transfer(profile,"stoneford",1).get("ok",false), "Below-minimum transfer wage was accepted.")
	var transfer_result: Dictionary = Service.accept_transfer(profile, "stoneford")
	assert(transfer_result.get("ok", false), "Transfer failed: %s" % str(transfer_result))
	profile = transfer_result["profile"]
	assert(str(profile["player"]["club_id"]) == "stoneford")
	assert(profile["career"]["transfer_history"].size() == 1)

	var loaded: Dictionary = Store.load_profile(str(profile["profile_id"]))
	assert(loaded.get("ok", false), "Profile reload failed: %s" % str(loaded))
	assert(int(loaded["profile"]["schema_version"]) == 4)
	assert(str(loaded["profile"]["player"]["club_id"]) == "stoneford")

	_test_stage = "save schema migration"
	print("SMOKE: contracts and transfers passed")
	var legacy_v2: Dictionary = loaded["profile"].duplicate(true)
	legacy_v2["schema_version"] = 2
	for key in ["fitness","morale","form","injury","injury_weeks"]:
		legacy_v2["player"].erase(key)
	for key in ["week","training_plan","squad_role"]:
		legacy_v2["career"].erase(key)
	var migrated: Dictionary = Store._migrate_profile(legacy_v2)
	assert(int(migrated["schema_version"]) == 4)
	assert(int(migrated["player"]["fitness"]) == 90)
	assert(int(migrated["career"]["week"]) == 1)
	var legacy_v1: Dictionary = loaded["profile"].duplicate(true)
	legacy_v1["schema_version"] = 1
	legacy_v1["player"].erase("attributes")
	legacy_v1["player"].erase("overall_rating")
	legacy_v1["career"].erase("contract")
	legacy_v1["career"].erase("week")
	legacy_v1["career"].erase("training_plan")
	legacy_v1["career"].erase("squad_role")
	var migrated_v1: Dictionary = Store._migrate_profile(legacy_v1)
	assert(int(migrated_v1["schema_version"]) == 4)
	assert(not str(migrated_v1["player"]["club_name"]).is_empty())
	assert(Store._validate_profile(migrated_v1), "Version 1 profile migration did not produce a valid profile.")
	var malformed_v3: Dictionary = loaded["profile"].duplicate(true)
	malformed_v3["career"]["contract"] = "corrupt"
	var guarded_migration: Dictionary = Store._migrate_profile(malformed_v3)
	assert(not Store._validate_profile(guarded_migration), "Malformed contract data passed profile validation.")

	_test_stage = "training plan and season rollover"
	print("SMOKE: save schema migration passed")
	var fitness_expectations := {"balanced":89,"attacking":85,"technical":88,"defensive":87,"fitness":91,"recovery":100}
	for plan_id in fitness_expectations:
		var condition_profile: Dictionary = profile.duplicate(true)
		condition_profile["player"]["fitness"] = 90
		var plan_result: Dictionary = Service.set_training_plan(condition_profile,str(plan_id))
		assert(plan_result.get("ok",false))
		var condition_result: Dictionary = Service.advance_week(plan_result["profile"])
		assert(condition_result.get("ok",false))
		assert(int(condition_result["profile"]["player"]["fitness"]) == int(fitness_expectations[plan_id]), "Unexpected fitness result for %s." % str(plan_id))

	for i in range(37):
		var next_week: Dictionary = Service.advance_week(profile)
		assert(next_week.get("ok", false), "Season progression failed at iteration %d." % i)
		profile = next_week["profile"]
	assert(int(profile["career"]["season"]) == 2)
	assert(int(profile["career"]["week"]) == 1)
	assert(int(profile["player"]["age"]) == 19)
	assert(int(profile["career"]["contract"]["years_remaining"]) == 2)

	var invalid_profile := profile.duplicate(true)
	invalid_profile["profile_id"] = "../escape"
	assert(not Store.save_profile(invalid_profile).get("ok", false), "Unsafe profile ID was accepted.")
	assert(not Store.load_profile("../escape").get("ok",false), "Unsafe load path was accepted.")
	var invalid_data := profile.duplicate(true)
	invalid_data["player"]["age"] = 999
	assert(not Store.save_profile(invalid_data).get("ok",false), "Invalid player age was accepted for saving.")

	var remove_error := DirAccess.remove_absolute(
		ProjectSettings.globalize_path("%s/%s.json" % [Store.SAVE_DIRECTORY, str(profile["profile_id"])])
	)
	assert(remove_error == OK, "Could not remove temporary smoke-test save.")
	_test_stage = "gameplay rating and discipline rules"
	print("SMOKE: season rollover and save validation passed")
	assert(MatchRulesScript.next_card_count(1) == 0)
	assert(MatchRulesScript.next_card_count(2) == 1)
	assert(MatchRulesScript.next_card_count(4) == 2)
	var high_rating := MatchRulesScript.performance_rating({"goals":1,"assists":1,"shots":2,"shots_on_target":2,"passes":10,"completed_passes":9,"tackles":2,"fouls":0},1)
	var low_rating := MatchRulesScript.performance_rating({"shots":4,"shots_on_target":0,"passes":10,"completed_passes":2,"fouls":3},-1)
	assert(high_rating > low_rating)
	print("OpenCareer 0.4.0 career and gameplay regression tests passed.")
	_watchdog.stop()
	quit(0)


func _on_watchdog_timeout() -> void:
	push_error("OpenCareer smoke tests timed out during: %s" % _test_stage)
	quit(1)
