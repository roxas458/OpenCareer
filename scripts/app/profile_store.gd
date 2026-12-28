class_name ProfileStore
extends RefCounted

## Stores local career profiles in user://profiles as versioned JSON.
const SAVE_DIRECTORY := "user://profiles"
const PROFILE_SCHEMA_VERSION := 1


static func create_profile(player_name: String, position: String, nationality: String) -> Dictionary:
	var clean_name := player_name.strip_edges()
	if clean_name.is_empty():
		return {"ok": false, "error": "Player name cannot be empty."}

	var absolute_directory := ProjectSettings.globalize_path(SAVE_DIRECTORY)
	var directory_error := DirAccess.make_dir_recursive_absolute(absolute_directory)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		return {"ok": false, "error": "Could not create the profile directory."}

	var profile_id := _make_profile_id(clean_name)
	var profile := {
		"schema_version": PROFILE_SCHEMA_VERSION,
		"profile_id": profile_id,
		"player": {
			"name": clean_name,
			"position": position,
			"nationality": nationality.strip_edges(),
			"overall_rating": 60,
			"age": 18,
			"club": "",
			"created_at_unix": int(Time.get_unix_time_from_system())
		},
		"career": {
			"season": 1,
			"appearances": 0,
			"goals": 0,
			"assists": 0
		}
	}

	var file_path := "%s/%s.json" % [SAVE_DIRECTORY, profile_id]
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "Could not open the profile save file."}
	file.store_string(JSON.stringify(profile, "\t"))
	file.close()
	return {"ok": true, "profile": profile, "path": file_path}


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
				profiles.append(profile)
		file_name = directory.get_next()
	directory.list_dir_end()
	return profiles


static func _read_profile(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


static func _make_profile_id(player_name: String) -> String:
	var normalized := player_name.to_lower().strip_edges().replace(" ", "_")
	var safe_name := ""
	for character in normalized:
		if character.is_valid_identifier() or character == "_":
			safe_name += character
	if safe_name.is_empty():
		safe_name = "player"
	return "%s_%s" % [safe_name, str(Time.get_unix_time_from_system())]
