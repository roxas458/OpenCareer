class_name ProfileStore
extends RefCounted

const SAVE_DIRECTORY := "user://profiles"
const PROFILE_SCHEMA_VERSION := 3


static func create_profile(player_name: String, position: String, nationality: String, club_id: String) -> Dictionary:
	var clean_name := player_name.strip_edges()
	if clean_name.is_empty():
		return {"ok":false,"error":"Player name cannot be empty."}
	if not CareerRules.POSITION_BASE.has(position):
		return {"ok":false,"error":"Choose a valid playing position."}
	var club := ClubCatalog.get_by_id(club_id)
	if club.is_empty():
		return {"ok":false,"error":"Choose a valid starting club."}
	var attributes := CareerRules.starting_attributes(position)
	var profile_id := _make_profile_id(clean_name)
	var profile := {
		"schema_version":PROFILE_SCHEMA_VERSION,
		"profile_id":profile_id,
		"player":{
			"name":clean_name,"position":position,"nationality":nationality.strip_edges(),
			"age":18,"attributes":attributes,
			"overall_rating":CareerRules.calculate_overall(position,attributes),
			"club_id":club_id,"club_name":club["name"],
			"fitness":90,"morale":65,"form":50,"injury":"","injury_weeks":0,
			"created_at_unix":int(Time.get_unix_time_from_system())
		},
		"career":{
			"season":1,"week":1,"appearances":0,"goals":0,"assists":0,"training_points":3,
			"training_plan":"balanced","squad_role":"Prospect",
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
	directory.list_dir_begin()
	var file_name := directory.get_next()
	while not file_name.is_empty():
		if not directory.current_is_dir() and file_name.ends_with(".json"):
			var profile := _read_profile(SAVE_DIRECTORY + "/" + file_name)
			if not profile.is_empty():
				var migrated := _migrate_profile(profile)
				if not migrated.is_empty():
					profiles.append(migrated)
		file_name = directory.get_next()
	directory.list_dir_end()
	profiles.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return int(a.get("player",{}).get("created_at_unix",0)) > int(b.get("player",{}).get("created_at_unix",0))
	)
	return profiles


static func load_profile(profile_id: String) -> Dictionary:
	if profile_id.is_empty() or profile_id.contains("/") or profile_id.contains("\\"):
		return {"ok":false,"error":"Invalid profile identifier."}
	var profile := _read_profile("%s/%s.json" % [SAVE_DIRECTORY,profile_id])
	if profile.is_empty():
		return {"ok":false,"error":"Career save could not be read."}
	var migrated := _migrate_profile(profile)
	if migrated.is_empty():
		return {"ok":false,"error":"Unsupported career save format."}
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
	var migrated := profile.duplicate(true)
	var player: Dictionary = migrated.get("player",{}).duplicate(true)
	var career: Dictionary = migrated.get("career",{}).duplicate(true)
	if version < 2:
		var position := str(player.get("position","CM"))
		var attrs := CareerRules.starting_attributes(position)
		player["attributes"] = attrs
		player["overall_rating"] = CareerRules.calculate_overall(position,attrs)
		var fallback_club := ClubCatalog.get_by_id("eastvale")
		var club_id := str(player.get("club_id",""))
		var club_name := str(player.get("club",""))
		if club_id.is_empty():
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
