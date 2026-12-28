extends SceneTree

func _initialize() -> void:
	var attributes := CareerRules.starting_attributes("ST")
	assert(attributes.has("shooting"))
	assert(CareerRules.calculate_overall("ST", attributes) > 1)

	var created := ProfileStore.create_profile(
		"OpenCareer Smoke %s" % str(Time.get_ticks_usec()),
		"ST",
		"Testland",
		"eastvale"
	)
	assert(created.get("ok", false), "Profile creation failed: %s" % str(created))
	var profile: Dictionary = created["profile"]
	var player: Dictionary = profile["player"]
	var career: Dictionary = profile["career"]
	assert(int(player["age"]) == 18)
	assert(int(career["training_points"]) == 3)
	assert(int(career["contract"]["years_remaining"]) == 2)

	var before_training := int(player["attributes"]["shooting"])
	var trained := CareerService.train(profile, "shooting")
	assert(trained.get("ok", false), "Training failed: %s" % str(trained))
	profile = trained["profile"]
	assert(int(profile["player"]["attributes"]["shooting"]) == before_training + 1)
	assert(int(profile["career"]["training_points"]) == 2)

	var advanced := CareerService.advance_season(profile)
	assert(advanced.get("ok", false), "Season advancement failed: %s" % str(advanced))
	profile = advanced["profile"]
	assert(int(profile["player"]["age"]) == 19)
	assert(int(profile["career"]["season"]) == 2)
	assert(int(profile["career"]["training_points"]) == 3)
	assert(int(profile["career"]["contract"]["years_remaining"]) == 1)

	var loaded := ProfileStore.load_profile(str(profile["profile_id"]))
	assert(loaded.get("ok", false), "Profile reload failed: %s" % str(loaded))
	assert(int(loaded["profile"]["player"]["age"]) == 19)

	var remove_error := DirAccess.remove_absolute(
		ProjectSettings.globalize_path(str(created["path"]))
	)
	assert(remove_error == OK, "Could not remove temporary smoke-test save.")
	print("OpenCareer smoke tests passed.")
	quit(0)
