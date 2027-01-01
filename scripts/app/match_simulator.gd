class_name MatchSimulator
extends RefCounted

const HISTORY_LIMIT := 12


static func simulate_week(profile: Dictionary, played: Dictionary = {}) -> Dictionary:
	var updated := profile.duplicate(true)
	var player: Dictionary = updated.get("player",{}).duplicate(true)
	var career: Dictionary = updated.get("career",{}).duplicate(true)
	var club_id := str(player.get("club_id",""))
	var current_club := ClubCatalog.get_by_id(club_id)
	if current_club.is_empty():
		return {"ok":false,"error":"Cannot simulate a match without a valid club."}

	var clubs := ClubCatalog.all()
	if clubs.size() < 2:
		return {"ok":false,"error":"At least two clubs are required to create a fixture."}
	var club_index := 0
	for i in range(clubs.size()):
		if str(clubs[i].get("id","")) == club_id:
			club_index = i
			break
	var week := int(career.get("week",1))
	var opponent_index := (club_index + week) % clubs.size()
	if opponent_index == club_index:
		opponent_index = (opponent_index + 1) % clubs.size()
	var opponent: Dictionary = clubs[opponent_index]

	var seed_text := "%s:%s:%s" % [
		str(profile.get("profile_id","career")),
		str(career.get("season",1)),
		str(week)
	]
	var seed := _string_seed(seed_text)

	var home := week % 2 == 1
	var player_team_strength := _club_strength(current_club)
	var opponent_strength := _club_strength(opponent)
	var strength_gap := float(player_team_strength - opponent_strength)
	var home_bonus := 4.0 if home else -4.0
	var team_goal_mean := clampf(1.25 + (strength_gap + home_bonus) * 0.035,0.35,2.8)
	var opponent_goal_mean := clampf(1.2 - (strength_gap + home_bonus) * 0.03,0.3,2.7)
	var team_roll := _roll_goals(seed,team_goal_mean)
	seed = int(team_roll["seed"])
	var opponent_roll := _roll_goals(seed,opponent_goal_mean)
	seed = int(opponent_roll["seed"])
	var team_goals := int(team_roll["goals"])
	var opponent_goals := int(opponent_roll["goals"])

	var role := str(career.get("squad_role","Prospect"))
	var appearance_chance := 0.25
	match role:
		"Key Player":
			appearance_chance = 0.97
		"First Team":
			appearance_chance = 0.88
		"Rotation":
			appearance_chance = 0.62
		"Prospect":
			appearance_chance = 0.28
	if int(player.get("fitness",90)) < 45:
		appearance_chance *= 0.55
	if str(player.get("injury","")) != "":
		appearance_chance = 0.0
	var appearance_roll := _random_unit(seed)
	seed = int(appearance_roll["seed"])
	var appeared := float(appearance_roll["value"]) <= appearance_chance
	var match_rating := 0.0
	var player_goals := 0
	var player_assists := 0
	var live_stats: Dictionary = {}
	if appeared:
		var attributes: Dictionary = player.get("attributes",{})
		var overall := int(player.get("overall_rating",1))
		var fitness_factor := float(player.get("fitness",90)) / 100.0
		var form_factor := (float(player.get("form",50)) - 50.0) * 0.025
		var performance_roll := _random_unit(seed)
		seed = int(performance_roll["seed"])
		var performance := 4.5 + float(overall) * 0.035 + fitness_factor * 1.1 + form_factor + (float(performance_roll["value"]) * 1.3 - 0.65)
		match_rating = snappedf(clampf(performance,4.0,10.0),0.1)
		var position := str(player.get("position","CM"))
		var attacking := int(attributes.get("shooting",1)) + int(attributes.get("pace",1)) + int(attributes.get("dribbling",1))
		var creativity := int(attributes.get("passing",1)) + int(attributes.get("dribbling",1))
		var goal_chance := clampf(float(attacking) / 650.0,0.04,0.38)
		var assist_chance := clampf(float(creativity) / 700.0,0.03,0.30)
		if ["ST","LW","RW"].has(position):
			goal_chance *= 1.35
		if ["CAM","CM","RW","LW"].has(position):
			assist_chance *= 1.3
		var goal_roll := _random_unit(seed)
		seed = int(goal_roll["seed"])
		if team_goals > 0 and float(goal_roll["value"]) < goal_chance:
			player_goals = 1
		var assist_roll := _random_unit(seed)
		seed = int(assist_roll["seed"])
		if team_goals > player_goals and float(assist_roll["value"]) < assist_chance:
			player_assists = 1
	if not played.is_empty():
		team_goals = maxi(0,int(played.get("team_goals",0)))
		opponent_goals = maxi(0,int(played.get("opponent_goals",0)))
		appeared = true
		player_goals = clampi(int(played.get("player_goals",0)),0,team_goals)
		player_assists = clampi(int(played.get("player_assists",0)),0,team_goals-player_goals)
		for stat_key in ["shots","shots_on_target","passes","completed_passes","tackles","interceptions","fouls","yellow_cards","offsides"]:
			live_stats[stat_key] = maxi(0,int(played.get(stat_key,0)))
		live_stats["shots_on_target"] = mini(int(live_stats["shots_on_target"]),int(live_stats["shots"]))
		live_stats["completed_passes"] = mini(int(live_stats["completed_passes"]),int(live_stats["passes"]))
		match_rating = clampf(float(played.get("rating",6.0 + player_goals*0.9 + player_assists*0.6)),1.0,10.0)
		player["form"] = clampi(int(player.get("form",50))+roundi((match_rating-6.0)*3.0),0,100)
		player["fitness"] = maxi(0,int(player.get("fitness",90))-roundi((100.0-clampf(float(played.get("stamina",100)),0,100))*0.15))
	if appeared:
		career["appearances"] = int(career.get("appearances",0)) + 1
		career["goals"] = int(career.get("goals",0)) + player_goals
		career["assists"] = int(career.get("assists",0)) + player_assists
		for stat_key in ["shots","shots_on_target","passes","completed_passes","tackles","interceptions","fouls","yellow_cards","offsides"]:
			career[stat_key] = int(career.get(stat_key,0)) + int(live_stats.get(stat_key,0))

	var outcome := "Draw"
	if team_goals > opponent_goals:
		outcome = "Win"
	elif team_goals < opponent_goals:
		outcome = "Loss"
	var match_record := {
		"season":int(career.get("season",1)),
		"week":week,
		"opponent_id":str(opponent.get("id","")),
		"opponent_name":str(opponent.get("name","Unknown")),
		"home":home,
		"team_goals":team_goals,
		"opponent_goals":opponent_goals,
		"outcome":outcome,
		"appeared":appeared,
		"player_rating":match_rating,
		"player_goals":player_goals,
		"player_assists":player_assists,
		"stats":live_stats,
		"played_live":not played.is_empty()
	}
	var history: Array = career.get("match_history",[]).duplicate(true)
	history.append(match_record)
	while history.size() > HISTORY_LIMIT:
		history.pop_front()
	career["match_history"] = history
	career["last_match"] = match_record
	updated["player"] = player
	updated["career"] = career
	return {"ok":true,"profile":updated,"match":match_record}


static func _club_strength(club: Dictionary) -> float:
	var squad: Array = club.get("squad",[])
	var total := 0.0
	for member in squad:
		total += float(member.get("overall",50))
	if squad.is_empty():
		return float(club.get("reputation",50))
	return total / float(squad.size()) * 0.65 + float(club.get("reputation",50)) * 0.35


static func _string_seed(value: String) -> int:
	var seed := 17
	for index in range(value.length()):
		seed = int(posmod(seed * 31 + value.unicode_at(index),2147483647))
	return maxi(seed,1)


static func _random_unit(seed: int) -> Dictionary:
	var next_seed := int(posmod(seed * 1103515245 + 12345,2147483647))
	return {"seed":next_seed,"value":float(next_seed) / 2147483647.0}


static func _roll_goals(seed: int, mean: float) -> Dictionary:
	var roll := _random_unit(seed)
	seed = int(roll["seed"])
	var target := float(roll["value"])
	var probability := exp(-mean)
	var cumulative := probability
	var goals := 0
	while target > cumulative and goals < 5:
		goals += 1
		probability *= mean / float(goals)
		cumulative += probability
	return {"seed":seed,"goals":goals}
