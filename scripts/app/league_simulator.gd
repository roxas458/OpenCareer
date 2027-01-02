class_name LeagueSimulator
extends RefCounted

const ClubCatalogScript = preload("res://scripts/app/club_catalog.gd")


static func create_table(league_id: String) -> Array[Dictionary]:
	var table: Array[Dictionary] = []
	for club in ClubCatalogScript.get_league_clubs(league_id):
		table.append({
			"club_id":str(club.get("id", "")),
			"club_name":str(club.get("name", "Unknown")),
			"played":0,"won":0,"drawn":0,"lost":0,
			"goals_for":0,"goals_against":0,"goal_difference":0,"points":0
		})
	return table


static func apply_round(profile: Dictionary, player_match: Dictionary) -> Dictionary:
	var updated := profile.duplicate(true)
	var player: Dictionary = updated.get("player", {})
	var career: Dictionary = updated.get("career", {}).duplicate(true)
	var club_id := str(player.get("club_id", ""))
	var league_id := ClubCatalogScript.get_league_id_for_club(club_id)
	var week := int(career.get("week", 1))
	var fixtures := ClubCatalogScript.get_round_fixtures(league_id, week)
	if fixtures.is_empty():
		return {"ok":false,"error":"The current league round could not be generated."}
	var table: Array = career.get("league_table", [])
	if table.size() != ClubCatalogScript.get_league_clubs(league_id).size():
		table = create_table(league_id)
	var round_results: Array[Dictionary] = []
	var found_player_fixture := false
	for fixture in fixtures:
		var home_id := str(fixture.get("home_id", ""))
		var away_id := str(fixture.get("away_id", ""))
		var home := ClubCatalogScript.get_by_id(home_id)
		var away := ClubCatalogScript.get_by_id(away_id)
		var home_goals := 0
		var away_goals := 0
		if home_id == club_id:
			home_goals = int(player_match.get("team_goals", 0))
			away_goals = int(player_match.get("opponent_goals", 0))
			found_player_fixture = true
		elif away_id == club_id:
			home_goals = int(player_match.get("opponent_goals", 0))
			away_goals = int(player_match.get("team_goals", 0))
			found_player_fixture = true
		else:
			var simulated := _simulate_score(home, away, int(career.get("season", 1)), week)
			home_goals = int(simulated.get("home_goals", 0))
			away_goals = int(simulated.get("away_goals", 0))
		_update_row(table, home_id, home_goals, away_goals)
		_update_row(table, away_id, away_goals, home_goals)
		round_results.append({
			"home_id":home_id,"away_id":away_id,
			"home_name":str(fixture.get("home_name", home_id)),
			"away_name":str(fixture.get("away_name", away_id)),
			"home_goals":home_goals,"away_goals":away_goals,
			"is_player_match":home_id == club_id or away_id == club_id
		})
	if not found_player_fixture:
		return {"ok":false,"error":"The player's club has no fixture in this round."}
	table.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.get("points", 0)) != int(b.get("points", 0)):
			return int(a.get("points", 0)) > int(b.get("points", 0))
		if int(a.get("goal_difference", 0)) != int(b.get("goal_difference", 0)):
			return int(a.get("goal_difference", 0)) > int(b.get("goal_difference", 0))
		if int(a.get("goals_for", 0)) != int(b.get("goals_for", 0)):
			return int(a.get("goals_for", 0)) > int(b.get("goals_for", 0))
		return str(a.get("club_name", "")) < str(b.get("club_name", ""))
	)
	career["league_table"] = table
	var result_log: Array = career.get("league_results", []).duplicate(true)
	var round_record := {"season":int(career.get("season", 1)),"week":week,"fixtures":round_results}
	result_log.append(round_record)
	while result_log.size() > 8:
		result_log.pop_front()
	career["league_results"] = result_log
	career["last_round"] = round_record
	updated["career"] = career
	return {"ok":true,"profile":updated,"round":round_record}


static func season_summary(career: Dictionary) -> Dictionary:
	var table: Array = career.get("league_table", [])
	if table.is_empty():
		return {}
	return table[0].duplicate(true)


static func _update_row(table: Array, club_id: String, scored: int, conceded: int) -> void:
	for index in range(table.size()):
		if str(table[index].get("club_id", "")) != club_id:
			continue
		var row: Dictionary = table[index]
		row["played"] = int(row.get("played", 0)) + 1
		row["goals_for"] = int(row.get("goals_for", 0)) + scored
		row["goals_against"] = int(row.get("goals_against", 0)) + conceded
		row["goal_difference"] = int(row["goals_for"]) - int(row["goals_against"])
		if scored > conceded:
			row["won"] = int(row.get("won", 0)) + 1
			row["points"] = int(row.get("points", 0)) + 3
		elif scored == conceded:
			row["drawn"] = int(row.get("drawn", 0)) + 1
			row["points"] = int(row.get("points", 0)) + 1
		else:
			row["lost"] = int(row.get("lost", 0)) + 1
		table[index] = row
		return


static func _simulate_score(home: Dictionary, away: Dictionary, season: int, week: int) -> Dictionary:
	var home_strength := _club_strength(home)
	var away_strength := _club_strength(away)
	var home_mean := clampf(1.38 + (home_strength - away_strength) * 0.035 + 0.12, 0.35, 3.1)
	var away_mean := clampf(1.20 - (home_strength - away_strength) * 0.03, 0.25, 2.8)
	var seed := _seed("%s:%s:%s:%s" % [str(home.get("id", "")), str(away.get("id", "")), season, week])
	var home_roll := _poisson(seed, home_mean)
	var away_roll := _poisson(int(home_roll.get("seed", 1)), away_mean)
	return {"home_goals":int(home_roll.get("goals", 0)),"away_goals":int(away_roll.get("goals", 0))}


static func _club_strength(club: Dictionary) -> float:
	var squad: Array = ClubCatalogScript.get_squad(str(club.get("id", "")))
	if squad.is_empty():
		return float(club.get("reputation", 50))
	var total := 0.0
	for member in squad:
		total += float(member.get("overall", 50))
	return total / float(squad.size()) * 0.65 + float(club.get("reputation", 50)) * 0.35


static func _seed(value: String) -> int:
	var seed := 17
	for index in range(value.length()):
		seed = int(posmod(seed * 31 + value.unicode_at(index), 2147483647))
	return maxi(seed, 1)


static func _random_unit(seed: int) -> Dictionary:
	var next_seed := int(posmod(seed * 1103515245 + 12345, 2147483647))
	return {"seed":next_seed,"value":float(next_seed) / 2147483647.0}


static func _poisson(seed: int, mean: float) -> Dictionary:
	var roll := _random_unit(seed)
	seed = int(roll["seed"])
	var target := float(roll["value"])
	var probability := exp(-mean)
	var cumulative := probability
	var goals := 0
	while target > cumulative and goals < 6:
		goals += 1
		probability *= mean / float(goals)
		cumulative += probability
	return {"seed":seed,"goals":goals}
