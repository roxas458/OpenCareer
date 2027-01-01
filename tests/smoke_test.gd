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
	if not (attributes.has("shooting")):
		push_error(str("Smoke test assertion failed at line 24"))
		_watchdog.stop()
		quit(1)
		return
	if not (Rules.calculate_overall("ST", attributes) > 1):
		push_error(str("Smoke test assertion failed at line 25"))
		_watchdog.stop()
		quit(1)
		return
	if not (Rules.growth_factor(19) > Rules.growth_factor(29)):
		push_error(str("Smoke test assertion failed at line 26"))
		_watchdog.stop()
		quit(1)
		return
	if not (Rules.expected_training_gain(18, 64) == 2):
		push_error(str("Smoke test assertion failed at line 27"))
		_watchdog.stop()
		quit(1)
		return
	if not (Rules.expected_training_gain(25, 64) == 1):
		push_error(str("Smoke test assertion failed at line 28"))
		_watchdog.stop()
		quit(1)
		return
	if not (Rules.expected_training_gain(18, 99) == 0):
		push_error(str("Smoke test assertion failed at line 29"))
		_watchdog.stop()
		quit(1)
		return
	if not (Rules.expected_training_gain(18, 0) == 0):
		push_error(str("Smoke test assertion failed at line 30"))
		_watchdog.stop()
		quit(1)
		return
	if not (Rules.growth_factor(16) == Rules.growth_factor(-10)):
		push_error(str("Smoke test assertion failed at line 31"))
		_watchdog.stop()
		quit(1)
		return
	for position in Rules.POSITION_WEIGHTS.keys():
		var weight_total := 0.0
		for weight in Rules.POSITION_WEIGHTS[position].values():
			weight_total += float(weight)
		if not (is_equal_approx(weight_total,1.0)):
			push_error(str("Position weights must total 1.0 for %s." % str(position)))
			_watchdog.stop()
			quit(1)
			return

	var created: Dictionary = Store.create_profile(
		"OpenCareer Smoke %s" % str(Time.get_ticks_usec()),
		"ST",
		"Testland",
		"eastvale"
	)
	if not (created.get("ok", false)):
		push_error(str("Profile creation failed: %s" % str(created)))
		_watchdog.stop()
		quit(1)
		return
	var profile: Dictionary = created["profile"]
	var player: Dictionary = profile["player"]
	var primary_save := ProjectSettings.globalize_path(str(created["path"]))
	var backup_save := primary_save + ".bak"
	if not (DirAccess.rename_absolute(primary_save,backup_save) == OK):
		push_error(str("Could not stage interrupted-save recovery test."))
		_watchdog.stop()
		quit(1)
		return
	var recovered: Dictionary = Store.load_profile(str(profile["profile_id"]))
	if not (recovered.get("ok",false)):
		push_error(str("Interrupted-save backup was not recovered."))
		_watchdog.stop()
		quit(1)
		return
	profile = recovered["profile"]
	player = profile["player"]
	if not (int(player["age"]) == 18):
		push_error(str("Smoke test assertion failed at line 54"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["career"]["training_points"]) == 3):
		push_error(str("Smoke test assertion failed at line 55"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["career"]["contract"]["years_remaining"]) == 2):
		push_error(str("Smoke test assertion failed at line 56"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(player["fitness"]) == 90):
		push_error(str("Smoke test assertion failed at line 57"))
		_watchdog.stop()
		quit(1)
		return
	if not (Clubs.get_squad("eastvale").size() >= 4):
		push_error(str("Smoke test assertion failed at line 58"))
		_watchdog.stop()
		quit(1)
		return

	_test_stage = "training and player development"
	print("SMOKE: save recovery and player creation passed")
	var training_result: Dictionary = Service.set_training_plan(profile, "recovery")
	if not (training_result.get("ok", false)):
		push_error(str("Training plan selection failed."))
		_watchdog.stop()
		quit(1)
		return
	profile = training_result["profile"]
	if not (str(profile["career"]["training_plan"]) == "recovery"):
		push_error(str("Smoke test assertion failed at line 65"))
		_watchdog.stop()
		quit(1)
		return

	var trained: Dictionary = Service.train(profile, "shooting")
	if not (trained.get("ok", false)):
		push_error(str("Attribute training failed: %s" % str(trained)))
		_watchdog.stop()
		quit(1)
		return
	profile = trained["profile"]
	if not (int(profile["career"]["training_points"]) == 2):
		push_error(str("Smoke test assertion failed at line 70"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["player"]["attributes"]["shooting"]) == int(player["attributes"]["shooting"]) + 2):
		push_error(str("Smoke test assertion failed at line 71"))
		_watchdog.stop()
		quit(1)
		return

	if not (not Service.set_training_plan(profile, "unknown_plan").get("ok", false)):
		push_error(str("Smoke test assertion failed at line 73"))
		_watchdog.stop()
		quit(1)
		return
	if not (not Service.accept_transfer(profile, "not_a_real_club").get("ok", false)):
		push_error(str("Smoke test assertion failed at line 74"))
		_watchdog.stop()
		quit(1)
		return
	if not (not Service.accept_transfer(profile, "eastvale").get("ok", false)):
		push_error(str("Smoke test assertion failed at line 75"))
		_watchdog.stop()
		quit(1)
		return
	if not (not Service.renew_contract(profile, 2, 1).get("ok", false)):
		push_error(str("Smoke test assertion failed at line 76"))
		_watchdog.stop()
		quit(1)
		return

	_test_stage = "weekly match simulation"
	print("SMOKE: training and player development passed")
	var match_a: Dictionary = Match.simulate_week(profile)
	var match_b: Dictionary = Match.simulate_week(profile)
	if not (match_a.get("ok",false)):
		push_error(str("Match simulation failed."))
		_watchdog.stop()
		quit(1)
		return
	if not (match_b.get("ok",false)):
		push_error(str("Repeated match simulation failed."))
		_watchdog.stop()
		quit(1)
		return
	if not (match_a["match"] == match_b["match"]):
		push_error(str("Match simulation must be deterministic for the same career week."))
		_watchdog.stop()
		quit(1)
		return
	if not (str(match_a["match"]["opponent_id"]) != str(profile["player"]["club_id"])):
		push_error(str("A club cannot play itself."))
		_watchdog.stop()
		quit(1)
		return
	if not (match_a["profile"]["career"]["match_history"].size() == 1):
		push_error(str("Smoke test assertion failed at line 86"))
		_watchdog.stop()
		quit(1)
		return

	var week_result: Dictionary = Service.advance_week(profile)
	if not (week_result.get("ok", false)):
		push_error(str("Weekly progression failed: %s" % str(week_result)))
		_watchdog.stop()
		quit(1)
		return
	profile = week_result["profile"]
	if not (int(profile["career"]["week"]) == 2):
		push_error(str("Smoke test assertion failed at line 91"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["player"]["fitness"]) == 100):
		push_error(str("Smoke test assertion failed at line 92"))
		_watchdog.stop()
		quit(1)
		return
	if not (profile["career"]["match_history"].size() == 1):
		push_error(str("Smoke test assertion failed at line 93"))
		_watchdog.stop()
		quit(1)
		return
	if not (profile["career"].has("last_match")):
		push_error(str("Smoke test assertion failed at line 94"))
		_watchdog.stop()
		quit(1)
		return

	_test_stage = "contracts and transfers"
	print("SMOKE: weekly match simulation passed")
	var contract_result: Dictionary = Service.renew_contract(profile, 2, 600)
	if not (contract_result.get("ok", false)):
		push_error(str("Contract renewal failed: %s" % str(contract_result)))
		_watchdog.stop()
		quit(1)
		return
	profile = contract_result["profile"]
	if not (int(profile["career"]["contract"]["years_remaining"]) == 2):
		push_error(str("Smoke test assertion failed at line 101"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["career"]["contract"]["weekly_wage"]) == 600):
		push_error(str("Smoke test assertion failed at line 102"))
		_watchdog.stop()
		quit(1)
		return

	var offer_result: Dictionary = Service.transfer_offer(profile,"stoneford")
	if not (offer_result.get("ok",false)):
		push_error(str("Transfer offer calculation failed."))
		_watchdog.stop()
		quit(1)
		return
	if not (int(offer_result["offer"]["weekly_wage"]) >= int(profile["player"]["overall_rating"]) * 8):
		push_error(str("Smoke test assertion failed at line 106"))
		_watchdog.stop()
		quit(1)
		return
	if not (str(offer_result["offer"]["role"]) != ""):
		push_error(str("Smoke test assertion failed at line 107"))
		_watchdog.stop()
		quit(1)
		return
	if not (not Service.accept_transfer(profile,"stoneford",1).get("ok",false)):
		push_error(str("Below-minimum transfer wage was accepted."))
		_watchdog.stop()
		quit(1)
		return
	var transfer_result: Dictionary = Service.accept_transfer(profile, "stoneford")
	if not (transfer_result.get("ok", false)):
		push_error(str("Transfer failed: %s" % str(transfer_result)))
		_watchdog.stop()
		quit(1)
		return
	profile = transfer_result["profile"]
	if not (str(profile["player"]["club_id"]) == "stoneford"):
		push_error(str("Smoke test assertion failed at line 112"))
		_watchdog.stop()
		quit(1)
		return
	if not (profile["career"]["transfer_history"].size() == 1):
		push_error(str("Smoke test assertion failed at line 113"))
		_watchdog.stop()
		quit(1)
		return

	var loaded: Dictionary = Store.load_profile(str(profile["profile_id"]))
	if not (loaded.get("ok", false)):
		push_error(str("Profile reload failed: %s" % str(loaded)))
		_watchdog.stop()
		quit(1)
		return
	if not (int(loaded["profile"]["schema_version"]) == 4):
		push_error(str("Smoke test assertion failed at line 117"))
		_watchdog.stop()
		quit(1)
		return
	if not (str(loaded["profile"]["player"]["club_id"]) == "stoneford"):
		push_error(str("Smoke test assertion failed at line 118"))
		_watchdog.stop()
		quit(1)
		return

	_test_stage = "save schema migration"
	print("SMOKE: contracts and transfers passed")
	var legacy_v2: Dictionary = loaded["profile"].duplicate(true)
	legacy_v2["schema_version"] = 2
	for key in ["fitness","morale","form","injury","injury_weeks"]:
		legacy_v2["player"].erase(key)
	for key in ["week","training_plan","squad_role"]:
		legacy_v2["career"].erase(key)
	var migrated: Dictionary = Store._migrate_profile(legacy_v2)
	if not (int(migrated["schema_version"]) == 4):
		push_error(str("Smoke test assertion failed at line 129"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(migrated["player"]["fitness"]) == 90):
		push_error(str("Smoke test assertion failed at line 130"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(migrated["career"]["week"]) == 1):
		push_error(str("Smoke test assertion failed at line 131"))
		_watchdog.stop()
		quit(1)
		return
	var legacy_v1: Dictionary = loaded["profile"].duplicate(true)
	legacy_v1["schema_version"] = 1
	legacy_v1["player"].erase("attributes")
	legacy_v1["player"].erase("overall_rating")
	legacy_v1["career"].erase("contract")
	legacy_v1["career"].erase("week")
	legacy_v1["career"].erase("training_plan")
	legacy_v1["career"].erase("squad_role")
	var migrated_v1: Dictionary = Store._migrate_profile(legacy_v1)
	if not (int(migrated_v1["schema_version"]) == 4):
		push_error(str("Smoke test assertion failed at line 141"))
		_watchdog.stop()
		quit(1)
		return
	if not (not str(migrated_v1["player"]["club_name"]).is_empty()):
		push_error(str("Smoke test assertion failed at line 142"))
		_watchdog.stop()
		quit(1)
		return
	if not (Store._validate_profile(migrated_v1)):
		push_error(str("Version 1 profile migration did not produce a valid profile."))
		_watchdog.stop()
		quit(1)
		return
	var malformed_v3: Dictionary = loaded["profile"].duplicate(true)
	malformed_v3["career"]["contract"] = "corrupt"
	var guarded_migration: Dictionary = Store._migrate_profile(malformed_v3)
	if not (not Store._validate_profile(guarded_migration)):
		push_error(str("Malformed contract data passed profile validation."))
		_watchdog.stop()
		quit(1)
		return

	_test_stage = "training plan and season rollover"
	print("SMOKE: save schema migration passed")
	var fitness_expectations := {"balanced":89,"attacking":85,"technical":88,"defensive":87,"fitness":91,"recovery":100}
	for plan_id in fitness_expectations:
		var condition_profile: Dictionary = profile.duplicate(true)
		condition_profile["player"]["fitness"] = 90
		var plan_result: Dictionary = Service.set_training_plan(condition_profile,str(plan_id))
		if not (plan_result.get("ok",false)):
			push_error(str("Smoke test assertion failed at line 156"))
			_watchdog.stop()
			quit(1)
			return
		var condition_result: Dictionary = Service.advance_week(plan_result["profile"])
		if not (condition_result.get("ok",false)):
			push_error(str("Smoke test assertion failed at line 158"))
			_watchdog.stop()
			quit(1)
			return
		if not (int(condition_result["profile"]["player"]["fitness"]) == int(fitness_expectations[plan_id])):
			push_error(str("Unexpected fitness result for %s." % str(plan_id)))
			_watchdog.stop()
			quit(1)
			return

	for i in range(37):
		var next_week: Dictionary = Service.advance_week(profile)
		if not (next_week.get("ok", false)):
			push_error(str("Season progression failed at iteration %d." % i))
			_watchdog.stop()
			quit(1)
			return
		profile = next_week["profile"]
	if not (int(profile["career"]["season"]) == 2):
		push_error(str("Smoke test assertion failed at line 165"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["career"]["week"]) == 1):
		push_error(str("Smoke test assertion failed at line 166"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["player"]["age"]) == 19):
		push_error(str("Smoke test assertion failed at line 167"))
		_watchdog.stop()
		quit(1)
		return
	if not (int(profile["career"]["contract"]["years_remaining"]) == 2):
		push_error(str("Smoke test assertion failed at line 168"))
		_watchdog.stop()
		quit(1)
		return

	var invalid_profile := profile.duplicate(true)
	invalid_profile["profile_id"] = "../escape"
	if not (not Store.save_profile(invalid_profile).get("ok", false)):
		push_error(str("Unsafe profile ID was accepted."))
		_watchdog.stop()
		quit(1)
		return
	if not (not Store.load_profile("../escape").get("ok",false)):
		push_error(str("Unsafe load path was accepted."))
		_watchdog.stop()
		quit(1)
		return
	var invalid_data := profile.duplicate(true)
	invalid_data["player"]["age"] = 999
	if not (not Store.save_profile(invalid_data).get("ok",false)):
		push_error(str("Invalid player age was accepted for saving."))
		_watchdog.stop()
		quit(1)
		return

	var remove_error := DirAccess.remove_absolute(
		ProjectSettings.globalize_path("%s/%s.json" % [Store.SAVE_DIRECTORY, str(profile["profile_id"])])
	)
	if not (remove_error == OK):
		push_error(str("Could not remove temporary smoke-test save."))
		_watchdog.stop()
		quit(1)
		return
	_test_stage = "gameplay rating and discipline rules"
	print("SMOKE: season rollover and save validation passed")
	if not (MatchRulesScript.next_card_count(1) == 0):
		push_error(str("Smoke test assertion failed at line 184"))
		_watchdog.stop()
		quit(1)
		return
	if not (MatchRulesScript.next_card_count(2) == 1):
		push_error(str("Smoke test assertion failed at line 185"))
		_watchdog.stop()
		quit(1)
		return
	if not (MatchRulesScript.next_card_count(4) == 2):
		push_error(str("Smoke test assertion failed at line 186"))
		_watchdog.stop()
		quit(1)
		return
	var high_rating := MatchRulesScript.performance_rating({"goals":1,"assists":1,"shots":2,"shots_on_target":2,"passes":10,"completed_passes":9,"tackles":2,"fouls":0},1)
	var low_rating := MatchRulesScript.performance_rating({"shots":4,"shots_on_target":0,"passes":10,"completed_passes":2,"fouls":3},-1)
	if not (high_rating > low_rating):
		push_error(str("Smoke test assertion failed at line 189"))
		_watchdog.stop()
		quit(1)
		return
	print("OpenCareer 0.4.0 career and gameplay regression tests passed.")
	_watchdog.stop()
	quit(0)


func _on_watchdog_timeout() -> void:
	push_error("OpenCareer smoke tests timed out during: %s" % _test_stage)
	quit(1)
