class_name ProfileStore
extends RefCounted

const SAVE_DIRECTORY := "user://profiles"
const PROFILE_SCHEMA_VERSION := 6
const LeagueSimulator = preload("res://scripts/app/league_simulator.gd")


static func create_profile(player_name: String, position: String, nationality: String, club_id: String, custom_data: Dictionary = {}) -> Dictionary:
	var clean_name := player_name.strip_edges()
	if clean_name.is_empty():
		return {"ok":false,"error":"Player name cannot be empty."}
	if not CareerRules.POSITION_BASE.has(position):
		return {"ok":false,"error":"Choose a valid playing position."}
	var club := ClubCatalog.get_by_id(club_id)
	if club.is_empty():
		return {"ok":false,"error":"Choose a valid starting club."}
	var age := int(custom_data.get("age", 18))
	var height_cm := int(custom_data.get("height_cm", 180))
	var weight_kg := int(custom_data.get("weight_kg", 75))
	var preferred_foot := str(custom_data.get("preferred_foot", "Right"))
	var shirt_number := int(custom_data.get("shirt_number", 10))
	if age < 16 or age > 40:
		return {"ok":false,"error":"Player age must be between 16 and 40."}
	if height_cm < 150 or height_cm > 210:
		return {"ok":false,"error":"Player height must be between 150 and 210 cm."}
	if weight_kg < 45 or weight_kg > 120:
		return {"ok":false,"error":"Player weight must be between 45 and 120 kg."}
	if not ["Left", "Right"].has(preferred_foot):
		return {"ok":false,"error":"Choose a valid preferred foot."}
	if shirt_number < 1 or shirt_number > 99:
		return {"ok":false,"error":"Shirt number must be between 1 and 99."}
	var attributes: Dictionary = CareerRules.starting_attributes(position)
	if custom_data.has("attributes"):
		var supplied_attributes: Variant = custom_data.get("attributes")
		if typeof(supplied_attributes) != TYPE_DICTIONARY:
			return {"ok":false,"error":"Player attributes must be a dictionary."}
		for key in CareerRules.ATTRIBUTE_KEYS:
			if supplied_attributes.has(key):
				attributes[key] = int(supplied_attributes[key])
	for key in CareerRules.ATTRIBUTE_KEYS:
		var value := int(attributes.get(key, 1))
		if value < 1 or value > CareerRules.MAX_ATTRIBUTE:
			return {"ok":false,"error":"Player attributes must be between 1 and 99."}
	if CareerRules.attribute_points_used(attributes) > CareerRules.ATTRIBUTE_BUDGET:
		return {"ok":false,"error":"The player exceeds the available attribute point budget."}
	var profile_id := _make_profile_id(clean_name)
	var league_id := ClubCatalog.get_league_id_for_club(club_id)
	var profile := {
		"schema_version":PROFILE_SCHEMA_VERSION,
		"profile_id":profile_id,
		"player":{
			"name":clean_name,"position":position,"nationality":nationality.strip_edges() if not nationality.strip_edges().is_empty() else "England",
			"age":age,"height_cm":height_cm,"weight_kg":weight_kg,
			"preferred_foot":preferred_foot,"shirt_number":shirt_number,
			"attributes":attributes,
			"overall_rating":CareerRules.calculate_overall(position,attributes),
			"club_id":club_id,"club_name":club["name"],"league_id":league_id,
			"fitness":90,"morale":65,"form":50,"injury":"","injury_weeks":0,
			"created_at_unix":int(Time.get_unix_time_from_system())
		},
		"career":{
			"season":1,"week":1,"appearances":0,"goals":0,"assists":0,"training_points":3,
			"training_plan":"balanced","squad_role":"Prospect","manager_trust":50,
			"league_table":LeagueSimulator.create_table(league_id),"league_results":[],"last_round":{},
			"match_history":[],"shots":0,"shots_on_target":0,"passes":0,"completed_passes":0,"tackles":0,"interceptions":0,"fouls":0,"yellow_cards":0,"offsides":0,
			"contract":{"club_id":club_id,"club_name":club["name"],"years_remaining":2,
				"weekly_wage":int(club["weekly_wage"]),"status":"Active"}
		}
	}
	var saved := save_profile(profile)
	if not saved.get("ok",false):
		return saved
	return {"ok":true,"profile":profile,"path":saved["path"]}


static func save_profile(profile: Dictionary) -> Dictionary:
	if profile.is_empty() or not profile.has("profile_id"):
		return {"ok":false,"error":"Invalid career profile."}
	var profile_id := str(profile.get("profile_id",""))
	if profile_id.is_empty() or profile_id.contains("/") or profile_id.contains("\\") or profile_id.contains(".."):
		return {"ok":false,"error":"Invalid career profile identifier."}
	var dir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIRECTORY))
	if dir_error != OK and dir_error != ERR_ALREADY_EXISTS:
		return {"ok":false,"error":"Could not create the profile directory."}

	var path := "%s/%s.json" % [SAVE_DIRECTORY,profile_id]
	var temp_path := path + ".tmp"
	var backup_path := path + ".bak"
	var absolute_temp := ProjectSettings.globalize_path(temp_path)
	var absolute_path := ProjectSettings.globalize_path(path)
	var absolute_backup := ProjectSettings.globalize_path(backup_path)
	if FileAccess.file_exists(temp_path):
		DirAccess.remove_absolute(absolute_temp)

	var save_data := profile.duplicate(true)
	save_data["schema_version"] = PROFILE_SCHEMA_VERSION
	if not _validate_profile(save_data):
		return {"ok":false,"error":"Career profile data failed validation."}
	var file := FileAccess.open(temp_path,FileAccess.WRITE)
	if file == null:
		return {"ok":false,"error":"Could not open temporary career save."}
	file.store_string(JSON.stringify(save_data,"\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(absolute_temp)
		return {"ok":false,"error":"Could not write the complete career save."}

	var had_previous_save := FileAccess.file_exists(path)
	if had_previous_save:
		if FileAccess.file_exists(backup_path):
			var stale_backup_error := DirAccess.remove_absolute(absolute_backup)
			if stale_backup_error != OK:
				DirAccess.remove_absolute(absolute_temp)
				return {"ok":false,"error":"Could not clear the previous save backup."}
		var backup_error := DirAccess.rename_absolute(absolute_path,absolute_backup)
		if backup_error != OK:
			DirAccess.remove_absolute(absolute_temp)
			return {"ok":false,"error":"Could not protect the previous career save."}

	var commit_error := DirAccess.rename_absolute(absolute_temp,absolute_path)
	if commit_error != OK:
		if had_previous_save:
			DirAccess.rename_absolute(absolute_backup,absolute_path)
		DirAccess.remove_absolute(absolute_temp)
		return {"ok":false,"error":"Could not finalize the career save; the previous save was restored when possible."}

	if had_previous_save and FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(absolute_backup)
	return {"ok":true,"path":path}

static func list_profiles() -> Array[Dictionary]:
	var profiles: Array[Dictionary] = []
	var directory := DirAccess.open(SAVE_DIRECTORY)
	if directory == null:
		return profiles
	var files := DirAccess.get_files_at(SAVE_DIRECTORY)
	for backup_name in files:
		if backup_name.ends_with(".json.bak"):
			var backup_path := "%s/%s" % [SAVE_DIRECTORY,backup_name]
			var primary_path := backup_path.trim_suffix(".bak")
			if not FileAccess.file_exists(primary_path):
				DirAccess.rename_absolute(ProjectSettings.globalize_path(backup_path),ProjectSettings.globalize_path(primary_path))
	directory.list_dir_begin()
	var file_name := directory.get_next()
	while not file_name.is_empty():
		if not directory.current_is_dir() and file_name.ends_with(".json"):
			var profile := _read_profile(SAVE_DIRECTORY + "/" + file_name)
			if not profile.is_empty() and str(profile.get("profile_id","")) == file_name.get_basename():
				var migrated := _migrate_profile(profile)
				if not migrated.is_empty() and _validate_profile(migrated):
					profiles.append(migrated)
		file_name = directory.get_next()
	directory.list_dir_end()
	profiles.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return int(a.get("player",{}).get("created_at_unix",0)) > int(b.get("player",{}).get("created_at_unix",0))
	)
	return profiles


static func load_profile(profile_id: String) -> Dictionary:
	if profile_id.is_empty() or profile_id.contains("/") or profile_id.contains("\\") or profile_id.contains(".."):
		return {"ok":false,"error":"Invalid profile identifier."}
	var profile_path := "%s/%s.json" % [SAVE_DIRECTORY,profile_id]
	var backup_path := profile_path + ".bak"
	if not FileAccess.file_exists(profile_path) and FileAccess.file_exists(backup_path):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(backup_path),ProjectSettings.globalize_path(profile_path))
	var profile := _read_profile(profile_path)
	if profile.is_empty():
		return {"ok":false,"error":"Career save could not be read."}
	var migrated := _migrate_profile(profile)
	if migrated.is_empty() or str(migrated.get("profile_id","")) != profile_id or not _validate_profile(migrated):
		return {"ok":false,"error":"Career save is invalid or does not match the requested profile."}
	return {"ok":true,"profile":migrated}


static func _read_profile(path: String) -> Dictionary:
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


static func _migrate_profile(profile: Dictionary) -> Dictionary:
	var version := int(profile.get("schema_version",1))
	if version > PROFILE_SCHEMA_VERSION:
		return {}
	if typeof(profile.get("player",{})) != TYPE_DICTIONARY or typeof(profile.get("career",{})) != TYPE_DICTIONARY:
		return {}
	var migrated := profile.duplicate(true)
	var player: Dictionary = migrated.get("player",{}).duplicate(true)
	var career: Dictionary = migrated.get("career",{}).duplicate(true)
	if version < 2:
		var position := str(player.get("position","CM"))
		if not CareerRules.POSITION_BASE.has(position):
			position = "CM"
		player["position"] = position
		var attrs := CareerRules.starting_attributes(position)
		player["attributes"] = attrs
		player["overall_rating"] = CareerRules.calculate_overall(position,attrs)
		var fallback_club := ClubCatalog.get_by_id("eastvale")
		var club_id := str(player.get("club_id",""))
		var club_name := str(player.get("club",""))
		if club_id.is_empty() or ClubCatalog.get_by_id(club_id).is_empty():
			club_id = str(fallback_club["id"])
			club_name = str(fallback_club["name"])
		player["club_id"] = club_id
		player["club_name"] = club_name
		career["training_points"] = int(career.get("training_points",3))
		var club_for_contract := ClubCatalog.get_by_id(club_id)
		if club_for_contract.is_empty():
			club_for_contract = fallback_club
		career["contract"] = {"club_id":club_id,"club_name":club_name,
			"years_remaining":2,"weekly_wage":int(club_for_contract["weekly_wage"]),"status":"Active"}
		version = 2
	if version < 3:
		player["fitness"] = int(player.get("fitness",90))
		player["morale"] = int(player.get("morale",65))
		player["form"] = int(player.get("form",50))
		player["injury"] = str(player.get("injury",""))
		player["injury_weeks"] = int(player.get("injury_weeks",0))
		career["week"] = int(career.get("week",1))
		career["training_plan"] = str(career.get("training_plan","balanced"))
		career["squad_role"] = str(career.get("squad_role","Prospect"))
		version = 3
	if version < 4:
		for stat_key in ["shots","shots_on_target","passes","completed_passes","tackles","interceptions","fouls","yellow_cards","offsides"]:
			career[stat_key] = int(career.get(stat_key,0))
		version = 4
	if version < 5:
		player["height_cm"] = int(player.get("height_cm", 180))
		player["weight_kg"] = int(player.get("weight_kg", 75))
		player["preferred_foot"] = str(player.get("preferred_foot", "Right"))
		player["shirt_number"] = int(player.get("shirt_number", 10))
		version = 5
	var normalized_club := ClubCatalog.get_by_id(str(player.get("club_id","")))
	if not normalized_club.is_empty():
		var league_id := ClubCatalog.get_league_id_for_club(str(normalized_club["id"]))
		player["club_name"] = str(normalized_club["name"])
		player["league_id"] = league_id
		if version < 6:
			career["manager_trust"] = int(career.get("manager_trust", 50))
			career["league_table"] = LeagueSimulator.create_table(league_id)
			career["league_results"] = []
			career["last_round"] = {}
			var migrated_week := int(career.get("week", 1))
			var new_season_length := ClubCatalog.get_season_weeks(league_id)
			if migrated_week > new_season_length:
				career["season"] = int(career.get("season", 1)) + 1
				career["week"] = 1
				career["training_points"] = maxi(3, int(career.get("training_points", 0)))
			version = 6
		elif typeof(career.get("league_table", null)) != TYPE_ARRAY or career.get("league_table", []).is_empty():
			career["league_table"] = LeagueSimulator.create_table(league_id)
		if typeof(career.get("league_results", null)) != TYPE_ARRAY:
			career["league_results"] = []
		if typeof(career.get("last_round", null)) != TYPE_DICTIONARY:
			career["last_round"] = {}
		career["manager_trust"] = clampi(int(career.get("manager_trust", 50)), 0, 100)
		var existing_contract: Dictionary = {}
		if typeof(career.get("contract",null)) == TYPE_DICTIONARY:
			existing_contract = career["contract"].duplicate(true)
		if str(existing_contract.get("club_id","")) == str(normalized_club["id"]):
			existing_contract["club_name"] = str(normalized_club["name"])
			career["contract"] = existing_contract
	migrated["player"] = player
	migrated["career"] = career
	migrated["schema_version"] = version
	return migrated


static func _make_profile_id(player_name: String) -> String:
	var safe_name := ""
	for character in player_name.to_lower().strip_edges().replace(" ","_"):
		if character.is_valid_identifier() or character == "_":
			safe_name += character
	if safe_name.is_empty():
		safe_name = "player"
	return "%s_%s" % [safe_name,str(Time.get_ticks_usec())]


static func _validate_profile(profile: Dictionary) -> bool:
	if str(profile.get("profile_id","")).is_empty():
		return false
	var profile_id := str(profile["profile_id"])
	if profile_id.contains("/") or profile_id.contains("\\") or profile_id.contains(".."):
		return false
	if int(profile.get("schema_version",0)) != PROFILE_SCHEMA_VERSION:
		return false
	if typeof(profile.get("player",null)) != TYPE_DICTIONARY or typeof(profile.get("career",null)) != TYPE_DICTIONARY:
		return false
	var player: Dictionary = profile["player"]
	var career: Dictionary = profile["career"]
	var position := str(player.get("position",""))
	if not CareerRules.POSITION_BASE.has(position):
		return false
	if str(player.get("name","")).strip_edges().is_empty():
		return false
	var age := int(player.get("age",0))
	if age < 16 or age > 60:
		return false
	if typeof(player.get("attributes",null)) != TYPE_DICTIONARY:
		return false
	var attributes: Dictionary = player["attributes"]
	for key in CareerRules.ATTRIBUTE_KEYS:
		if not attributes.has(key):
			return false
		var value := int(attributes[key])
		if value < 1 or value > CareerRules.MAX_ATTRIBUTE:
			return false
	if int(player.get("height_cm", 0)) < 150 or int(player.get("height_cm", 0)) > 210:
		return false
	if int(player.get("weight_kg", 0)) < 45 or int(player.get("weight_kg", 0)) > 120:
		return false
	if not ["Left", "Right"].has(str(player.get("preferred_foot", ""))):
		return false
	if int(player.get("shirt_number", 0)) < 1 or int(player.get("shirt_number", 0)) > 99:
		return false
	if ClubCatalog.get_by_id(str(player.get("club_id",""))).is_empty():
		return false
	if int(player.get("overall_rating",0)) != CareerRules.calculate_overall(position,attributes):
		return false
	for key in ["fitness","morale","form"]:
		var condition_value := int(player.get(key,-1))
		if condition_value < 0 or condition_value > 100:
			return false
	if int(player.get("injury_weeks",0)) < 0:
		return false
	if int(career.get("season",0)) < 1:
		return false
	var week := int(career.get("week", 0))
	var league_id := ClubCatalog.get_league_id_for_club(str(player.get("club_id", "")))
	if str(player.get("league_id", "")) != league_id:
		return false
	if week < 1 or week > ClubCatalog.get_season_weeks(league_id):
		return false
	var manager_trust := int(career.get("manager_trust", -1))
	if manager_trust < 0 or manager_trust > 100:
		return false
	if typeof(career.get("league_table", null)) != TYPE_ARRAY or typeof(career.get("league_results", null)) != TYPE_ARRAY:
		return false
	if int(career.get("training_points",-1)) < 0:
		return false
	if not CareerRules.TRAINING_PLANS.has(str(career.get("training_plan",""))):
		return false
	if typeof(career.get("contract",null)) != TYPE_DICTIONARY:
		return false
	var contract: Dictionary = career["contract"]
	if str(contract.get("club_id","")) != str(player.get("club_id","")):
		return false
	if ClubCatalog.get_by_id(str(contract.get("club_id",""))).is_empty():
		return false
	if int(contract.get("years_remaining",-1)) < 0 or int(contract.get("years_remaining",-1)) > 5:
		return false
	var weekly_wage := int(contract.get("weekly_wage",-1))
	if weekly_wage < 0:
		return false
	var contract_status := str(contract.get("status",""))
	if not ["Active","Expired"].has(contract_status):
		return false
	if contract_status == "Active" and (weekly_wage < 1 or int(contract.get("years_remaining",0)) < 1):
		return false
	if typeof(career.get("transfer_history",[])) != TYPE_ARRAY:
		return false
	if typeof(career.get("match_history",[])) != TYPE_ARRAY:
		return false
	if career.has("last_match") and typeof(career["last_match"]) != TYPE_DICTIONARY:
		return false
	for counter_key in ["appearances","goals","assists","shots","shots_on_target","passes","completed_passes","tackles","interceptions","fouls","yellow_cards","offsides"]:
		if int(career.get(counter_key,0)) < 0:
			return false
	if int(career.get("shots_on_target",0)) > int(career.get("shots",0)) or int(career.get("completed_passes",0)) > int(career.get("passes",0)):
		return false
	return true
