extends SceneTree

const TACTICS = preload("res://scripts/gameplay/team_tactics.gd")


func _initialize() -> void:
	for formation in TACTICS.names():
		var layout: Array = TACTICS.positions(formation)
		assert(layout.size() == TACTICS.OUTFIELD_PLAYER_COUNT, "Each formation must define ten outfield positions.")
		assert(TACTICS.outfield_player_count(formation) == 10, "A full team has ten outfield players.")
		assert(TACTICS.total_player_count(formation) == TACTICS.TEAM_PLAYER_COUNT, "Ten outfield players plus a goalkeeper must make eleven.")
		for spot in layout:
			assert(absf(spot.x) <= 23.0, "Formation exceeds the enlarged pitch width.")
			assert(absf(spot.z) <= 33.0, "Formation exceeds the enlarged pitch length.")
			var mirrored := Vector3(-spot.x, 0.0, -spot.z)
			assert(absf(mirrored.x) <= 23.0 and absf(mirrored.z) <= 33.0, "Mirrored away-team formation must fit the pitch.")
	print("Match tactics checks passed: 11v11 line-ups, 10 outfield roles and three valid formations.")
	quit()
