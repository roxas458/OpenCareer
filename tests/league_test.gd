extends SceneTree

const Clubs = preload("res://scripts/app/club_catalog.gd")


func _initialize() -> void:
	var leagues := Clubs.all_leagues()
	if leagues.size() != 8:
		push_error("Expected eight 2026/27 top-flight leagues.")
		quit(1)
		return
	var total_clubs := 0
	for league in leagues:
		var league_id := str(league.get("id", ""))
		var clubs := Clubs.get_league_clubs(league_id)
		var expected := int(league.get("team_count", 0))
		if clubs.size() != expected:
			push_error("Incorrect club count for %s: %d / %d" % [league_id, clubs.size(), expected])
			quit(1)
			return
		total_clubs += clubs.size()
		var weeks := Clubs.get_season_weeks(league_id)
		if weeks != (clubs.size() - 1) * 2:
			push_error("Incorrect season duration for %s." % league_id)
			quit(1)
			return
		for week in range(1, weeks + 1):
			var fixtures := Clubs.get_round_fixtures(league_id, week)
			if fixtures.size() != clubs.size() / 2:
				push_error("Incorrect fixture count for %s, week %d." % [league_id, week])
				quit(1)
				return
			var seen: Dictionary = {}
			for fixture in fixtures:
				var home_id := str(fixture.get("home_id", ""))
				var away_id := str(fixture.get("away_id", ""))
				if home_id == away_id or Clubs.get_league_id_for_club(home_id) != league_id or Clubs.get_league_id_for_club(away_id) != league_id:
					push_error("A fixture crossed league boundaries or paired a club with itself.")
					quit(1)
					return
				if seen.has(home_id) or seen.has(away_id):
					push_error("A club appeared more than once in a matchweek.")
					quit(1)
					return
				seen[home_id] = true
				seen[away_id] = true
			if seen.size() != clubs.size():
				push_error("Every team must play exactly once in %s, week %d." % [league_id, week])
				quit(1)
				return
	var legacy_fixtures := Clubs.get_round_fixtures("legacy", 1)
	if legacy_fixtures.size() != 2:
		push_error("Legacy save compatibility league schedule is invalid.")
		quit(1)
		return
	if total_clubs != 148:
		push_error("The world database should contain exactly 148 clubs.")
		quit(1)
		return
	print("MULTI-LEAGUE OK: 8 leagues / 148 clubs; all home-and-away round-robin rounds are valid.")
	quit(0)
