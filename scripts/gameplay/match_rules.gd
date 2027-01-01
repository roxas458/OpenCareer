class_name MatchRules
extends RefCounted

const YELLOW_CARD_LIMIT := 2
const RED_CARD_LIMIT := 4

static func is_offside(receiver_position: Vector3, ball_position: Vector3, defenders: Array[CharacterBody3D]) -> bool:
	var lines: Array[float] = []
	for defender in defenders:
		if is_instance_valid(defender):
			lines.append(defender.global_position.z)
	if lines.size() < 2:
		return false
	lines.sort()
	return receiver_position.z < 0.0 and receiver_position.z < lines[1] and receiver_position.z < ball_position.z

static func next_card_count(fouls: int) -> int:
	if fouls >= RED_CARD_LIMIT:
		return 2
	if fouls >= YELLOW_CARD_LIMIT:
		return 1
	return 0

static func performance_rating(stats: Dictionary, goal_difference: int) -> float:
	var passes := maxi(0,int(stats.get("passes",0)))
	var completed := clampi(int(stats.get("completed_passes",0)),0,passes)
	var shots := maxi(0,int(stats.get("shots",0)))
	var on_target := clampi(int(stats.get("shots_on_target",0)),0,shots)
	var rating := 6.0 + int(stats.get("goals",0))*0.85 + int(stats.get("assists",0))*0.55
	rating += float(completed)/float(maxi(1,passes))*0.8
	rating += float(on_target)/float(maxi(1,shots))*0.45
	rating += minf(0.6,int(stats.get("tackles",0))*0.12+int(stats.get("interceptions",0))*0.08)
	rating -= minf(1.2,int(stats.get("fouls",0))*0.3)
	rating += clampf(float(goal_difference)*0.12,-0.5,0.5)
	return snappedf(clampf(rating,1.0,10.0),0.1)
