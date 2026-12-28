class_name CareerService
extends RefCounted


static func train(profile: Dictionary, attribute: String) -> Dictionary:
	var updated := profile.duplicate(true)
	var player: Dictionary = updated.get("player",{})
	var career: Dictionary = updated.get("career",{})
	if int(career.get("training_points",0)) <= 0:
		return {"ok":false,"error":"No training points remaining this season."}
	var result := CareerRules.train_attribute(player.get("attributes",{}),attribute)
	if not result.get("ok",false):
		return result
	player["attributes"] = result["attributes"]
	player["overall_rating"] = CareerRules.calculate_overall(str(player.get("position","CM")),player["attributes"])
	career["training_points"] = int(career["training_points"]) - 1
	updated["player"] = player
	updated["career"] = career
	var saved := ProfileStore.save_profile(updated)
	if not saved.get("ok",false):
		return saved
	return {"ok":true,"profile":updated}


static func advance_season(profile: Dictionary) -> Dictionary:
	var updated := profile.duplicate(true)
	var player: Dictionary = updated.get("player",{})
	var career: Dictionary = updated.get("career",{})
	var contract: Dictionary = career.get("contract",{})
	player["age"] = int(player.get("age",18)) + 1
	career["season"] = int(career.get("season",1)) + 1
	career["training_points"] = 3
	contract["years_remaining"] = maxi(0,int(contract.get("years_remaining",0)) - 1)
	if int(contract["years_remaining"]) == 0:
		contract["status"] = "Expired"
	career["contract"] = contract
	updated["player"] = player
	updated["career"] = career
	var saved := ProfileStore.save_profile(updated)
	if not saved.get("ok",false):
		return saved
	return {"ok":true,"profile":updated}
