extends SceneTree

const MATCH_SCENE = preload("res://scenes/match.tscn")
const EXPECTED_TEAM_SIZE := 11


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("MATCH TEST: creating an 11v11 match with an outfield career player")
	var standard_match := MATCH_SCENE.instantiate()
	root.add_child(standard_match)
	await process_frame
	if not _assert_lineups("standard 4-4-2"):
		standard_match.queue_free()
		quit(1)
		return

	for formation_index in range(3):
		standard_match.call("_set_formation", formation_index)
		await process_frame
		var formation_name: String = ["4-4-2", "4-3-3", "4-2-3-1"][formation_index]
		if not _assert_lineups(formation_name):
			standard_match.queue_free()
			quit(1)
			return
	standard_match.queue_free()
	await process_frame

	print("MATCH TEST: creating an 11v11 match with the career player as goalkeeper")
	root.set_meta("live_career", {
		"player": {
			"name": "Test Goalkeeper",
			"club_id": "zenit",
			"position": "GK",
			"shirt_number": 1,
			"height_cm": 190,
			"weight_kg": 85
		},
		"career": {"week": 1}
	})
	var goalkeeper_match := MATCH_SCENE.instantiate()
	root.add_child(goalkeeper_match)
	await process_frame
	if not _assert_lineups("goalkeeper career"):
		goalkeeper_match.queue_free()
		quit(1)
		return

	goalkeeper_match.queue_free()
	await process_frame
	print("MATCH TEST PASSED: all formations and both player roles spawn 22 players (11 v 11).")
	quit(0)


func _assert_lineups(test_name: String) -> bool:
	var home_count := get_nodes_in_group("match_home_team").size()
	var away_count := get_nodes_in_group("match_away_team").size()
	var total_count := get_nodes_in_group("match_players").size()
	if home_count != EXPECTED_TEAM_SIZE or away_count != EXPECTED_TEAM_SIZE or total_count != 22:
		push_error("%s lineup mismatch: home=%d, away=%d, total=%d." % [
			test_name, home_count, away_count, total_count
		])
		return false
	print("MATCH TEST: %s — HOME %d / AWAY %d / TOTAL %d" % [
		test_name, home_count, away_count, total_count
	])
	return true
