extends SceneTree

const Rules = preload("res://scripts/app/career_rules.gd")
const Clubs = preload("res://scripts/app/club_catalog.gd")
const Store = preload("res://scripts/app/profile_store.gd")
const Service = preload("res://scripts/app/career_service.gd")
const Match = preload("res://scripts/app/match_simulator.gd")
const MatchRulesScript = preload("res://scripts/gameplay/match_rules.gd")

var _test_stage := "initialization"


func _initialize() -> void:
	print("SMOKE: starting career regression suite")
	_test_stage = "career rules and player creation"
	var attributes: Dictionary = Rules.starting_attributes("ST")
	if not (attributes.has("shooting")):
		push_error(str("Smoke test assertion failed at line 24"))
		quit(1)
		return
	if not (Rules.calculate_overall("ST", attributes) > 1):
		push_error(str("Smoke test assertion failed at line 25"))
		quit(1)
		return
	if not (Rules.growth_factor(19) > Rules.growth_factor(29)):
		push_error(str("Smoke test assertion failed at line 26"))
		quit(1)
		return
	if not (Rules.expected_training_gain(18, 64) == 2):
		push_error(str("Smoke test assertion failed at line 27"))
		quit(1)
		return
	if not (Rules.expected_training_gain(25, 64) == 1):
		push_error(str("Smoke test assertion failed at line 28"))
		quit(1)
		return
	if not (Rules.expected_training_gain(18, 99) == 0):
		push_error(str("Smoke test assertion failed at line 29"))
		quit(1)
		return
	if not (Rules.expected_training_gain(18, 0) == 0):
		push_error(str("Smoke test assertion failed at line 30"))
		quit(1)
		return
	if not (Rules.growth_factor(16) == Rules.growth_factor(-10)):
		push_error(str("Smoke test assertion failed at line 31"))
		quit(1)
		return
	for position in Rules.POSITION_WEIGHTS.keys():
		var weight_total := 0.0
		for weight in Rules.POSITION_WEIGHTS[position].values():
			weight_total += float(weight)
		if not (is_equal_approx(weight_total,1.0)):
			push_error(str("Position weights must total 1.0 for %s." % str(position)))
			quit(1)
			return

	var created: Dictionary = Store.create_profile(
		"OpenCareer Smoke %s" % str(Time.get_ticks_usec()),
		"ST",
		"Testland",
		"zenit",
		{
			"height_cm": 188,
			"weight_kg": 82,
			"preferred_foot": "Left",
			"shirt_number": 9
		}
	)
	if not (created.get("ok", false)):
		push_error(str("Profile creation failed: %s" % str(created)))
		quit(1)
		return
	var profile: Dictionary = created["profile"]
	var player: Dictionary = profile["player"]
	var primary_save := ProjectSettings.globalize_path(str(created["path"]))
	var backup_save := primary_save + ".bak"
	if not (DirAccess.rename_absolute(primary_save,backup_save) == OK):
		push_error(str("Could not stage interrupted-save recovery test."))
		quit(1)
		return
	var recovered: Dictionary = Store.load_profile(str(profile["profile_id"]))
	if not (recovered.get("ok",false)):
		push_error(str("Interrupted-save backup was not recovered."))
		quit(1)
		return
	profile = recovered["profile"]
	player = profile["player"]
	if not (int(player["age"]) == 18):
		push_error(str("Smoke test assertion failed at line 54"))
		quit(1)
		return
	if not (int(profile["career"]["training_points"]) == 3):
		push_error(str("Smoke test assertion failed at line 55"))
		quit(1)
		return
	if not (int(profile["career"]["contract"]["years_remaining"]) == 2):
		push_error(str("Smoke test assertion failed at line 56"))
		quit(1)
		return
	if not (int(player["fitness"]) == 90):
		push_error(str("Smoke test assertion failed at line 57"))
		quit(1)
		return
	if not (int(player["height_cm"]) == 188 and int(player["weight_kg"]) == 82):
		push_error("Custom player body profile was not saved.")
		quit(1)
		return
	if not (str(player["preferred_foot"]) == "Left" and int(player["shirt_number"]) == 9):
		push_error("Custom player foot or shirt number was not saved.")
		quit(1)
		return
	if not (Clubs.get_squad("zenit").size() == 22):
		push_error(str("Smoke test assertion failed at line 58"))
		quit(1)
		return

	if not (Clubs.all().size() == 148):
		push_error(str("The 2026/27 database must contain exactly 148 clubs."))
		quit(1)
		return
	var expected_league_sizes := {"rpl":16,"premier_league":20,"laliga":20,"bundesliga":18,"serie_a":20,"ligue_1":18,"eredivisie":18,"primeira_liga":18}
	if Clubs.all_leagues().size() != expected_league_sizes.size():
		push_error("The competition catalog must contain eight top-flight leagues.")
		quit(1)
		return
	for league_id in expected_league_sizes:
		var league_clubs := Clubs.get_league_clubs(str(league_id))
		if league_clubs.size() != int(expected_league_sizes[league_id]):
			push_error("Incorrect participant count for %s." % str(league_id))
			quit(1)
			return
		var first_round := Clubs.get_round_fixtures(str(league_id), 1)
		if first_round.size() != int(expected_league_sizes[league_id]) / 2:
			push_error("Round one fixture count is incorrect for %s." % str(league_id))
			quit(1)
			return
	if not (not Clubs.get_by_id("rodina").is_empty() and not Clubs.get_by_id("fakel").is_empty()):
		push_error(str("RPL club catalog is missing expected clubs."))
		quit(1)
		return
	if not (Clubs.get_squad("zenit").size() == 22):
		push_error(str("A generated RPL squad must include 22 players."))
		quit(1)
		return
	if Clubs.generate_player_name().split(" ", false).size() != 2:
		push_error("The random player-name generator must return an English-style first and last name.")
		quit(1)
		return
	if Clubs.get_manager("zenit").is_empty() or Clubs.get_stadium("zenit").is_empty():
		push_error("The RPL club must have a manager and home ground assigned.")
		quit(1)
		return
	if not (not Clubs.get_by_id("eastvale").is_empty()):
		push_error(str("Legacy club mapping must remain available for old saves."))
		quit(1)
		return

	_test_stage = "training and player development"
	print("SMOKE: save recovery and player creation passed")
	var training_result: Dictionary = Service.set_training_plan(profile, "recovery")
	if not (training_result.get("ok", false)):
		push_error(str("Training plan selection failed."))
		quit(1)
		return
	profile = training_result["profile"]
	if not (str(profile["career"]["training_plan"]) == "recovery"):
		push_error(str("Smoke test assertion failed at line 65"))
		quit(1)
		return

	var trained: Dictionary = Service.train(profile, "shooting")
	if not (trained.get("ok", false)):
		push_error(str("Attribute training failed: %s" % str(trained)))
		quit(1)
		return
	profile = trained["profile"]
	if not (int(profile["career"]["training_points"]) == 2):
		push_error(str("Smoke test assertion failed at line 70"))
		quit(1)
		return
	if not (int(profile["player"]["attributes"]["shooting"]) == int(player["attributes"]["shooting"]) + 2):
		push_error(str("Smoke test assertion failed at line 71"))
		quit(1)
		return

	if not (not Service.set_training_plan(profile, "unknown_plan").get("ok", false)):
		push_error(str("Smoke test assertion failed at line 73"))
		quit(1)
		return
	if not (not Service.accept_transfer(profile, "not_a_real_club").get("ok", false)):
		push_error(str("Smoke test assertion failed at line 74"))
		quit(1)
		return
	if not (not Service.accept_transfer(profile, "zenit").get("ok", false)):
		push_error(str("Smoke test assertion failed at line 75"))
		quit(1)
		return
	if not (not Service.renew_contract(profile, 2, 1).get("ok", false)):
		push_error(str("Smoke test assertion failed at line 76"))
		quit(1)
		return

	_test_stage = "weekly match simulation"
	print("SMOKE: training and player development passed")
	var match_a: Dictionary = Match.simulate_week(profile)
	var match_b: Dictionary = Match.simulate_week(profile)
	if not (match_a.get("ok",false)):
		push_error(str("Match simulation failed."))
		quit(1)
		return
	if not (match_b.get("ok",false)):
		push_error(str("Repeated match simulation failed."))
		quit(1)
		return
	if not (match_a["match"] == match_b["match"]):
		push_error(str("Match simulation must be deterministic for the same career week."))
		quit(1)
		return
	if not (str(match_a["match"]["opponent_id"]) != str(profile["player"]["club_id"])):
		push_error(str("A club cannot play itself."))
		quit(1)
		return
	if not (match_a["profile"]["career"]["match_history"].size() == 1):
		push_error(str("Smoke test assertion failed at line 86"))
		quit(1)
		return

	var week_result: Dictionary = Service.advance_week(profile)
	if not (week_result.get("ok", false)):
		push_error(str("Weekly progression failed: %s" % str(week_result)))
		quit(1)
		return
	profile = week_result["profile"]
	if not (int(profile["career"]["week"]) == 2):
		push_error(str("Smoke test assertion failed at line 91"))
		quit(1)
		return
	if not (int(profile["player"]["fitness"]) == 100):
		push_error(str("Smoke test assertion failed at line 92"))
		quit(1)
		return
	if not (profile["career"]["match_history"].size() == 1):
		push_error(str("Smoke test assertion failed at line 93"))
		quit(1)
		return
	if not (profile["career"].has("last_match")):
		push_error(str("Smoke test assertion failed at line 94"))
		quit(1)
		return
	if profile["career"]["league_table"].size() != 16:
		push_error("The RPL standings table should contain every club.")
		quit(1)
		return
	for table_row in profile["career"]["league_table"]:
		if int(table_row.get("played", 0)) != 1:
			push_error("Every RPL club should have one result after the first matchday.")
			quit(1)
			return
	if str(profile["player"].get("league_id", "")) != "rpl":
		push_error("The player's league identifier was not saved.")
		quit(1)
		return

	_test_stage = "contracts and transfers"
	print("SMOKE: weekly match simulation passed")
	var contract_result: Dictionary = Service.renew_contract(profile, 2, 600)
	if not (contract_result.get("ok", false)):
		push_error(str("Contract renewal failed: %s" % str(contract_result)))
		quit(1)
		return
	profile = contract_result["profile"]
	if not (int(profile["career"]["contract"]["years_remaining"]) == 2):
		push_error(str("Smoke test assertion failed at line 101"))
		quit(1)
		return
	if not (int(profile["career"]["contract"]["weekly_wage"]) == 600):
		push_error(str("Smoke test assertion failed at line 102"))
		quit(1)
		return

	var offer_result: Dictionary = Service.transfer_offer(profile,"arsenal")
	if not (offer_result.get("ok",false)):
		push_error(str("Transfer offer calculation failed."))
		quit(1)
		return
	if not (int(offer_result["offer"]["weekly_wage"]) >= int(profile["player"]["overall_rating"]) * 8):
		push_error(str("Smoke test assertion failed at line 106"))
		quit(1)
		return
	if not (str(offer_result["offer"]["role"]) != ""):
		push_error(str("Smoke test assertion failed at line 107"))
		quit(1)
		return
	if not (not Service.accept_transfer(profile,"arsenal",1).get("ok",false)):
		push_error(str("Below-minimum transfer wage was accepted."))
		quit(1)
		return
	var transfer_result: Dictionary = Service.accept_transfer(profile, "arsenal")
	if not (transfer_result.get("ok", false)):
		push_error(str("Transfer failed: %s" % str(transfer_result)))
		quit(1)
		return
	profile = transfer_result["profile"]
	if not (str(profile["player"]["club_id"]) == "arsenal"):
		push_error(str("Smoke test assertion failed at line 112"))
		quit(1)
		return
	if not (profile["career"]["transfer_history"].size() == 1):
		push_error(str("Smoke test assertion failed at line 113"))
		quit(1)
		return
	if str(profile["player"].get("league_id", "")) != "premier_league":
		push_error("A cross-border transfer did not switch the player's league.")
		quit(1)
		return
	if int(profile["career"].get("week", 0)) != 1 or profile["career"]["league_table"].size() != 20:
		push_error("A cross-border transfer did not reset the new competition calendar.")
		quit(1)
		return

	var loaded: Dictionary = Store.load_profile(str(profile["profile_id"]))
	if not (loaded.get("ok", false)):
		push_error(str("Profile reload failed: %s" % str(loaded)))
		quit(1)
		return
	if not (int(loaded["profile"]["schema_version"]) == 6):
		push_error(str("Smoke test assertion failed at line 117"))
		quit(1)
		return
	if not (str(loaded["profile"]["player"]["club_id"]) == "arsenal"):
		push_error(str("Smoke test assertion failed at line 118"))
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
	if not (int(migrated["schema_version"]) == 6):
		push_error(str("Smoke test assertion failed at line 129"))
		quit(1)
		return
	if not (int(migrated["player"]["fitness"]) == 90):
		push_error(str("Smoke test assertion failed at line 130"))
		quit(1)
		return
	if not (int(migrated["career"]["week"]) == 1):
		push_error(str("Smoke test assertion failed at line 131"))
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
	if not (int(migrated_v1["schema_version"]) == 6):
		push_error(str("Smoke test assertion failed at line 141"))
		quit(1)
		return
	if not (not str(migrated_v1["player"]["club_name"]).is_empty()):
		push_error(str("Smoke test assertion failed at line 142"))
		quit(1)
		return
	if not (Store._validate_profile(migrated_v1)):
		push_error(str("Version 1 profile migration did not produce a valid profile."))
		quit(1)
		return
	var malformed_v3: Dictionary = loaded["profile"].duplicate(true)
	malformed_v3["career"]["contract"] = "corrupt"
	var guarded_migration: Dictionary = Store._migrate_profile(malformed_v3)
	if not (not Store._validate_profile(guarded_migration)):
		push_error(str("Malformed contract data passed profile validation."))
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
			quit(1)
			return
		var condition_result: Dictionary = Service.advance_week(plan_result["profile"])
		if not (condition_result.get("ok",false)):
			push_error(str("Smoke test assertion failed at line 158"))
			quit(1)
			return
		if not (int(condition_result["profile"]["player"]["fitness"]) == int(fitness_expectations[plan_id])):
			push_error(str("Unexpected fitness result for %s." % str(plan_id)))
			quit(1)
			return

	for i in range(38):
		var next_week: Dictionary = Service.advance_week(profile)
		if not (next_week.get("ok", false)):
			push_error(str("Season progression failed at iteration %d." % i))
			quit(1)
			return
		profile = next_week["profile"]
	if not (int(profile["career"]["season"]) == 2):
		push_error(str("Smoke test assertion failed at line 165"))
		quit(1)
		return
	if not (int(profile["career"]["week"]) == 1):
		push_error(str("Smoke test assertion failed at line 166"))
		quit(1)
		return
	if not (int(profile["player"]["age"]) == 19):
		push_error(str("Smoke test assertion failed at line 167"))
		quit(1)
		return
	if not (int(profile["career"]["contract"]["years_remaining"]) == 2):
		push_error(str("Smoke test assertion failed at line 168"))
		quit(1)
		return

	var invalid_profile := profile.duplicate(true)
	invalid_profile["profile_id"] = "../escape"
	if not (not Store.save_profile(invalid_profile).get("ok", false)):
		push_error(str("Unsafe profile ID was accepted."))
		quit(1)
		return
	if not (not Store.load_profile("../escape").get("ok",false)):
		push_error(str("Unsafe load path was accepted."))
		quit(1)
		return
	var invalid_data := profile.duplicate(true)
	invalid_data["player"]["age"] = 999
	if not (not Store.save_profile(invalid_data).get("ok",false)):
		push_error(str("Invalid player age was accepted for saving."))
		quit(1)
		return

	var remove_error := DirAccess.remove_absolute(
		ProjectSettings.globalize_path("%s/%s.json" % [Store.SAVE_DIRECTORY, str(profile["profile_id"])])
	)
	if not (remove_error == OK):
		push_error(str("Could not remove temporary smoke-test save."))
		quit(1)
		return
	_test_stage = "gameplay rating and discipline rules"
	print("SMOKE: season rollover and save validation passed")
	if not (MatchRulesScript.next_card_count(1) == 0):
		push_error(str("Smoke test assertion failed at line 184"))
		quit(1)
		return
	if not (MatchRulesScript.next_card_count(2) == 1):
		push_error(str("Smoke test assertion failed at line 185"))
		quit(1)
		return
	if not (MatchRulesScript.next_card_count(4) == 2):
		push_error(str("Smoke test assertion failed at line 186"))
		quit(1)
		return
	var high_rating := MatchRulesScript.performance_rating({"goals":1,"assists":1,"shots":2,"shots_on_target":2,"passes":10,"completed_passes":9,"tackles":2,"fouls":0},1)
	var low_rating := MatchRulesScript.performance_rating({"shots":4,"shots_on_target":0,"passes":10,"completed_passes":2,"fouls":3},-1)
	if not (high_rating > low_rating):
		push_error(str("Smoke test assertion failed at line 189"))
		quit(1)
		return
	print("OpenCareer 0.9.0 career, multi-league catalog, standings and gameplay regression tests passed.")
	quit(0)
