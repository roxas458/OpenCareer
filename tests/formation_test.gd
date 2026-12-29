extends SceneTree

const TACTICS = preload("res://scripts/gameplay/team_tactics.gd")

func _initialize() -> void:
	for formation in TACTICS.names():
		var layout: Array = TACTICS.positions(formation).slice(1)
		assert(layout.size() == 10, "Each formation must define ten outfield positions.")
		for spot in layout:
			assert(absf(spot.x) <= 24.0, "Formation exceeds the pitch width.")
			assert(absf(spot.z) <= 32.0, "Formation exceeds the pitch length.")
	print("Formation data checks passed.")
	quit()
