class_name CareerService
extends RefCounted

const MAX_MORALE := 100
const MAX_FITNESS := 100
const MatchSimulator = preload("res://scripts/app/match_simulator.gd")
const LeagueSimulator = preload("res://scripts/app/league_simulator.gd")


static func train(profile: Dictionary, attribute: String) -> Dictionary:
	var updated := profile.duplicate(true)
	var player: Dictionary = updated.get("player",{})
	var career: Dictionary = updated.get("career",{})
	if int(career.get("training_points",0)) <= 0:
		return {"ok":false,"error":"No training points remaining this season."}
	var result := CareerRules.train_attribute(player.get("attributes",{}),attribute,int(player.get("age",18)))
	if not result.get("ok",false):
		return result
	player["attributes"] = result["attributes"]
	player["overall_rating"] = CareerRules.calculate_overall(str(player.get("position","CM")),player["attributes"])
	career["training_points"] = int(career["training_points"]) - 1
	career["last_training"] = attribute
	updated["player"] = player
	updated["career"] = career
	return _save_result(updated)


static func set_training_plan(profile: Dictionary, plan_id: String) -> Dictionary:
	if not CareerRules.TRAINING_PLANS.has(plan_id):
		return {"ok":false,"error":"Unknown training plan."}
	var updated := profile.duplicate(true)
	var career: Dictionary = updated.get("career",{})
	career["training_plan"] = plan_id
	updated["career"] = career
	return _save_result(updated)


static func advance_week(profile: Dictionary, played: Dictionary = {}) -> Dictionary:
	var updated := profile.duplicate(true)
	var player: Dictionary = updated.get("player",{})
	var career: Dictionary = updated.get("career",{})
	var match_result := MatchSimulator.simulate_week(updated, played)
	if not match_result.get("ok",false):
		return match_result
	updated = match_result["profile"]
	var league_round := LeagueSimulator.apply_round(updated, match_result["match"])
	if not league_round.get("ok", false):
		return league_round
	updated = league_round["profile"]
	player = updated.get("player", {})
	career = updated.get("career", {})
	var plan_id := str(career.get("training_plan","balanced"))
	var plan := CareerRules.plan(plan_id)
	var attributes: Dictionary = player.get("attributes",{}).duplicate(true)
	var focus: Array = plan.get("focus",[])
	var growth := CareerRules.growth_factor(int(player.get("age",18)))
	if not focus.is_empty() and int(career.get("week",1)) % 4 == 0:
		var focus_index := int(floor(float(career.get("week",1) - 1) / 4.0)) % focus.size()
		var target := str(focus[focus_index])
		var current := int(attributes.get(target,1))
		if current < 99:
			var gain := 1 if growth >= 0.85 else 0
			attributes[target] = mini(current + gain,99)
	player["attributes"] = attributes
	player["overall_rating"] = CareerRules.calculate_overall(str(player.get("position","CM")),attributes)

	var fitness := clampi(int(player.get("fitness",90)) - int(plan.get("fitness_cost",5)),0,MAX_FITNESS)
	if str(player.get("injury","")) != "":
		fitness = mini(fitness + 8,MAX_FITNESS)
		player["injury_weeks"] = maxi(0,int(player.get("injury_weeks",0))-1)
		if int(player["injury_weeks"]) == 0:
			player["injury"] = ""
	else:
		fitness = mini(fitness + 4,MAX_FITNESS)
		if fitness <= 25 and int(plan.get("fitness_cost",0)) >= 7:
			player["injury"] = "Muscle strain"
			player["injury_weeks"] = 2
			player["morale"] = maxi(0, int(player.get("morale",65)) - 5)
	player["fitness"] = fitness

	var morale := clampi(int(player.get("morale",65)) + int(plan.get("morale_change",0)),0,MAX_MORALE)
	player["morale"] = morale
	var form := clampi(int(player.get("form",50)) + (2 if fitness >= 80 else -1),0,100)
	player["form"] = form

	var league_id := ClubCatalog.get_league_id_for_club(str(player.get("club_id", "")))
	var season_weeks := ClubCatalog.get_season_weeks(league_id)
	var week := int(career.get("week", 1)) + 1
	var season := int(career.get("season", 1))
	if week > season_weeks:
		career["last_season_winner"] = LeagueSimulator.season_summary(career)
		career["last_season_table"] = career.get("league_table", []).duplicate(true)
		week = 1
		season += 1
		career["training_points"] = 3
		career["league_table"] = LeagueSimulator.create_table(league_id)
		career["league_results"] = []
		career["last_round"] = {}
		_advance_contract(career)
		player["age"] = int(player.get("age",18)) + 1
	career["week"] = week
	career["season"] = season
	career["last_weekly_update_unix"] = int(Time.get_unix_time_from_system())
	updated["player"] = player
	updated["career"] = career
	return _save_result(updated)


static func renew_contract(profile: Dictionary, years: int, weekly_wage: int) -> Dictionary:
	if years < 1 or years > 5 or weekly_wage < 1:
		return {"ok":false,"error":"Contract terms are outside the allowed range."}
	var updated := profile.duplicate(true)
	var player: Dictionary = updated.get("player",{})
	var career: Dictionary = updated.get("career",{})
	var contract: Dictionary = career.get("contract",{}).duplicate(true)
	var current_wage := int(contract.get("weekly_wage",0))
	var minimum_wage := maxi(100, int(player.get("overall_rating",1)) * 8)
	if weekly_wage < minimum_wage:
		return {"ok":false,"error":"The proposed weekly wage is below the player's minimum expectation (%d)." % minimum_wage}
	if weekly_wage < current_wage and int(player.get("morale",50)) < 60:
		return {"ok":false,"error":"The player is unhappy and will not accept a wage reduction."}
	contract["years_remaining"] = years
	contract["weekly_wage"] = weekly_wage
	contract["status"] = "Active"
	contract["last_renewal_unix"] = int(Time.get_unix_time_from_system())
	career["contract"] = contract
	updated["career"] = career
	return _save_result(updated)


static func transfer_offer(profile: Dictionary, target_club_id: String) -> Dictionary:
	var target := ClubCatalog.get_by_id(target_club_id)
	if target.is_empty():
		return {"ok":false,"error":"Unknown destination club."}
	var player: Dictionary = profile.get("player",{})
	var current_club_id := str(player.get("club_id",""))
	if current_club_id.is_empty() or ClubCatalog.get_by_id(current_club_id).is_empty():
		return {"ok":false,"error":"The current club is missing or invalid."}
	if current_club_id == target_club_id:
		return {"ok":false,"error":"The player already belongs to this club."}
	var overall := clampi(int(player.get("overall_rating",1)),1,99)
	var reputation := maxi(1,int(target.get("reputation",1)))
	var wage_factor := clampf(0.85 + float(overall - reputation) * 0.01,0.65,1.35)
	var minimum_wage := maxi(100,overall * 8)
	var offered_wage := maxi(minimum_wage,roundi(float(target.get("weekly_wage",100)) * wage_factor))
	var role := "Prospect"
	if overall >= reputation - 10:
		role = "Rotation"
	if overall >= reputation + 5:
		role = "First Team"
	if overall >= reputation + 15:
		role = "Key Player"
	return {
		"ok":true,
		"offer":{
			"club_id":target_club_id,
			"club_name":str(target.get("name","Unknown")),
			"weekly_wage":offered_wage,
			"years":3,
			"role":role,
			"reputation":reputation,
			"player_overall":overall
		}
	}


static func accept_transfer(profile: Dictionary, target_club_id: String, agreed_weekly_wage: int = -1) -> Dictionary:
	var offer_result := transfer_offer(profile,target_club_id)
	if not offer_result.get("ok",false):
		return offer_result
	var offer: Dictionary = offer_result["offer"]
	var player: Dictionary = profile.get("player",{}).duplicate(true)
	var career: Dictionary = profile.get("career",{}).duplicate(true)
	var contract: Dictionary = career.get("contract",{}).duplicate(true)
	var previous_club_id := str(player.get("club_id", ""))
	var previous_league_id := ClubCatalog.get_league_id_for_club(previous_club_id)
	var target_league_id := ClubCatalog.get_league_id_for_club(target_club_id)
	var offered_wage := int(offer["weekly_wage"]) if agreed_weekly_wage < 0 else agreed_weekly_wage
	var minimum_wage := maxi(100,int(player.get("overall_rating",1)) * 8)
	if offered_wage < minimum_wage:
		return {"ok":false,"error":"The transfer wage is below the player's minimum expectation (%d)." % minimum_wage}
	var current_wage := int(contract.get("weekly_wage",0))
	if offered_wage < current_wage and int(player.get("morale",50)) < 60:
		return {"ok":false,"error":"The player will not accept a wage reduction while morale is below 60."}

	player["club_id"] = str(offer["club_id"])
	player["club_name"] = str(offer["club_name"])
	player["league_id"] = target_league_id
	player["morale"] = clampi(int(player.get("morale",60)) + 8,0,100)
	if previous_league_id != target_league_id:
		career["week"] = 1
		career["league_table"] = LeagueSimulator.create_table(target_league_id)
		career["league_results"] = []
		career["last_round"] = {}
		career["manager_trust"] = 45
	contract["club_id"] = str(offer["club_id"])
	contract["club_name"] = str(offer["club_name"])
	contract["years_remaining"] = int(offer["years"])
	contract["weekly_wage"] = offered_wage
	contract["status"] = "Active"
	contract["last_transfer_unix"] = int(Time.get_unix_time_from_system())
	career["contract"] = contract
	career["squad_role"] = str(offer["role"])
	var transfer_history: Array = career.get("transfer_history",[])
	transfer_history.append({
		"from_club_id":previous_club_id,
		"club_id":str(offer["club_id"]),
		"club_name":str(offer["club_name"]),
		"league_id":target_league_id,
		"season":int(career.get("season",1)),
		"week":int(career.get("week",1)),
		"weekly_wage":offered_wage,
		"role":str(offer["role"])
	})
	career["transfer_history"] = transfer_history
	var updated := profile.duplicate(true)
	updated["player"] = player
	updated["career"] = career
	return _save_result(updated)

static func _advance_contract(career: Dictionary) -> void:
	var contract: Dictionary = career.get("contract",{}).duplicate(true)
	if str(contract.get("status","")) == "Active":
		contract["years_remaining"] = maxi(0,int(contract.get("years_remaining",0))-1)
		if int(contract["years_remaining"]) == 0:
			contract["status"] = "Expired"
	career["contract"] = contract


static func _save_result(profile: Dictionary) -> Dictionary:
	var saved := ProfileStore.save_profile(profile)
	if not saved.get("ok",false):
		return saved
	return {"ok":true,"profile":profile}
