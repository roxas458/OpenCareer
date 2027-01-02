class_name OpponentAI
extends CharacterBody3D

const MODEL_FACTORY = preload("res://scripts/gameplay/player_model_factory.gd")

const FIELD_WIDTH := 76.0
const FIELD_LENGTH := 112.0

var ball: RigidBody3D
var goal_position := Vector3(0.0,0.0,54.0)
var attack_direction := Vector3(0.0,0.0,1.0)
var move_speed := 5.0
var home_position := Vector3.ZERO
var team_color := Color("#e66b62")
var shirt_number := 0
var player_name := ""
var pressing := false
var mark_target: CharacterBody3D
var team_id := "away"
var teammates: Array[CharacterBody3D] = []
var opponents: Array[CharacterBody3D] = []
var _visual: MeshInstance3D
var _left_leg: Node3D
var _right_leg: Node3D
var _stride := 0.0
var _kick_cooldown := 0.0
var stamina := 100.0
var completed_passes := 0
var tactical_role := "MIDFIELD"
var _animation_quality := 2


func _ready() -> void:
	floor_snap_length = 0.25
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	_animation_quality = int(GameSettings.get_setting("animation_quality", 2))
	var progress := home_position.dot(attack_direction)
	if progress > 12.0:
		tactical_role = "ATTACK"
	elif progress < -10.0:
		tactical_role = "DEFENCE"
	elif absf(home_position.x) > 14.0:
		tactical_role = "WIDE"
	else:
		tactical_role = "MIDFIELD"
	var model: Dictionary = MODEL_FACTORY.create(team_color, false, shirt_number, player_name)
	add_child(model["root"])
	_visual = model["torso"]
	_left_leg = model["left_leg"]
	_right_leg = model["right_leg"]


func _physics_process(delta: float) -> void:
	_kick_cooldown = maxf(0.0, _kick_cooldown - delta)
	if ball == null or not is_instance_valid(ball):
		return

	var owner: Variant = ball.get("ball_owner")
	var owner_team := ""
	if owner != null and is_instance_valid(owner):
		owner_team = str(owner.get("team_id"))

	var running: bool = pressing or owner == self or global_position.distance_to(ball.global_position) < 11.0
	if running:
		stamina = maxf(0.0, stamina - 8.0 * delta)
	else:
		stamina = minf(100.0, stamina + 7.0 * delta)

	if owner == self:
		_play_with_ball(delta)
	elif owner != null and owner_team == team_id:
		_support_attack(owner, delta)
	else:
		_defend_or_chase(owner, delta)

	_update_gait(delta)


func _play_with_ball(delta: float) -> void:
	var to_goal := goal_position - global_position
	to_goal.y = 0.0
	var goal_distance := to_goal.length()
	var goal_direction := attack_direction
	if to_goal.length_squared() > 0.01:
		goal_direction = to_goal.normalized()

	var pressure := _nearest_opponent()
	var pressure_distance := INF
	if pressure != null:
		pressure_distance = global_position.distance_to(pressure.global_position)

	# Take a shot when the carrier reaches a credible shooting area and has a lane.
	if goal_distance < 21.0 and absf(global_position.x) < 19.0 and pressure_distance > 3.2:
		_shoot_at_goal(goal_direction, goal_distance)
		return

	var receiver := _select_pass_target()
	if receiver != null and (pressure_distance < 5.2 or (goal_distance > 25.0 and pressure_distance < 8.0)):
		_pass_to_receiver(receiver)
		return

	# Keep the ball moving toward goal, but angle away from an approaching defender.
	var dribble_direction := goal_direction
	if pressure != null and pressure_distance < 5.5:
		var pressure_vector := pressure.global_position - global_position
		pressure_vector.y = 0.0
		if pressure_vector.length_squared() > 0.01:
			var escape := Vector3(-pressure_vector.z, 0.0, pressure_vector.x).normalized()
			if signf(home_position.x) < 0.0:
				escape = -escape
			dribble_direction = (goal_direction + escape * 0.34).normalized()
	_move_to_target(global_position + dribble_direction * 5.5, move_speed * 1.04, delta)


func _support_attack(owner: CharacterBody3D, delta: float) -> void:
	var ball_progress := ball.global_position.dot(attack_direction)
	var shift := clampf(ball_progress * 0.22, -9.0, 9.0)
	var target := home_position + attack_direction * shift
	var owner_position := owner.global_position

	match tactical_role:
		"ATTACK":
			target += attack_direction * 5.0
		"DEFENCE":
			target -= attack_direction * 2.0
		"WIDE":
			var wide_x := signf(home_position.x) * maxf(20.0, absf(home_position.x))
			target.x = lerpf(target.x, wide_x, 0.55)
		_:
			target.x = lerpf(target.x, owner_position.x, 0.18)

	var owner_progress := owner_position.dot(attack_direction)
	var target_progress := target.dot(attack_direction)
	var maximum_progress := owner_progress + 6.0
	if target_progress > maximum_progress:
		target -= attack_direction * (target_progress - maximum_progress)
	if target.distance_to(owner_position) > 29.0:
		target = target.lerp(owner_position, 0.18)
	target.x = clampf(target.x, -FIELD_WIDTH * 0.5 + 3.0, FIELD_WIDTH * 0.5 - 3.0)
	target.z = clampf(target.z, -FIELD_LENGTH * 0.5 + 3.0, FIELD_LENGTH * 0.5 - 3.0)
	_move_to_target(target, move_speed * 0.92, delta)


func _defend_or_chase(owner: Variant, delta: float) -> void:
	var target := home_position
	var ball_progress := ball.global_position.dot(attack_direction)
	target += attack_direction * clampf(ball_progress * 0.20, -9.0, 9.0)

	if owner == null or not is_instance_valid(owner):
		# One player attacks the loose ball; the rest protect useful passing lanes.
		if pressing:
			target = ball.global_position
		else:
			target.x = lerpf(target.x, ball.global_position.x, 0.18)
	elif pressing:
		target = owner.global_position
	else:
		var marker := mark_target
		if marker != null and is_instance_valid(marker):
			# Stay goal-side instead of blindly following the opponent.
			target = marker.global_position - attack_direction * 2.7
			target.x = lerpf(target.x, home_position.x, 0.25)
		else:
			target.x = lerpf(target.x, owner.global_position.x, 0.14)

	target.x = clampf(target.x, -FIELD_WIDTH * 0.5 + 2.8, FIELD_WIDTH * 0.5 - 2.8)
	target.z = clampf(target.z, -FIELD_LENGTH * 0.5 + 2.8, FIELD_LENGTH * 0.5 - 2.8)
	var chase_speed := move_speed * (1.18 if pressing else 0.86)
	_move_to_target(target, chase_speed, delta)
	_try_win_ball(owner)


func _move_to_target(target: Vector3, desired_speed: float, delta: float) -> void:
	var offset := target - global_position
	offset.y = 0.0
	var distance := offset.length()
	var direction := offset / distance if distance > 0.05 else Vector3.ZERO
	var stamina_factor := lerpf(0.72, 1.0, stamina / 100.0)
	var speed := desired_speed * stamina_factor
	if distance < 0.65:
		speed = 0.0
	elif distance < 2.0:
		speed *= clampf((distance - 0.4) / 1.6, 0.0, 1.0)
	velocity.x = move_toward(velocity.x, direction.x * speed, 17.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, 17.0 * delta)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = -0.5
	if direction.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-10.0 * delta))
	move_and_slide()


func _try_win_ball(owner: Variant) -> void:
	var distance := global_position.distance_to(ball.global_position)
	if distance > 1.65 or _kick_cooldown > 0.0:
		return
	if owner != null and is_instance_valid(owner) and str(owner.get("team_id")) != team_id:
		ball.call("release")
		ball.set("last_touch_team", team_id)
		var won: bool = ball.call("claim", self)
		if won:
			_kick_cooldown = 0.55
	elif owner == null and ball.linear_velocity.length() < 11.5:
		ball.set("last_touch_team", team_id)
		var collected: bool = ball.call("claim", self)
		if collected:
			_kick_cooldown = 0.35


func _select_pass_target() -> CharacterBody3D:
	var defenders: Array[float] = []
	for rival in opponents:
		if is_instance_valid(rival):
			defenders.append(rival.global_position.dot(attack_direction))
	defenders.sort()
	var second_last_defender := -INF
	if defenders.size() >= 2:
		second_last_defender = defenders[defenders.size() - 2]

	var ball_progress := ball.global_position.dot(attack_direction)
	var best: CharacterBody3D
	var best_score := -INF
	for teammate in teammates:
		if not is_instance_valid(teammate) or teammate == self:
			continue
		var offset := teammate.global_position - ball.global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance < 5.0 or distance > 29.0:
			continue
		var progress := attack_direction.dot(offset.normalized())
		if progress < -0.10:
			continue
		var receiver_progress := teammate.global_position.dot(attack_direction)
		if receiver_progress > ball_progress + 1.0 and receiver_progress > second_last_defender + 1.0:
			continue
		var space := _nearest_opponent_distance_to(teammate.global_position)
		var score := progress * 4.0 + minf(space, 12.0) * 0.18 - absf(distance - 15.0) * 0.05
		if score > best_score:
			best_score = score
			best = teammate
	return best


func _nearest_opponent_distance_to(point: Vector3) -> float:
	var nearest := INF
	for rival in opponents:
		if is_instance_valid(rival):
			nearest = minf(nearest, point.distance_to(rival.global_position))
	return nearest


func _nearest_opponent() -> CharacterBody3D:
	var nearest: CharacterBody3D
	var distance := INF
	for rival in opponents:
		if not is_instance_valid(rival):
			continue
		var candidate := global_position.distance_squared_to(rival.global_position)
		if candidate < distance:
			distance = candidate
			nearest = rival
	return nearest


func _pass_to_receiver(receiver: CharacterBody3D) -> void:
	var aim := receiver.global_position + receiver.velocity * 0.42 - ball.global_position
	aim.y = 0.08
	if aim.length_squared() < 0.01:
		return
	ball.set("last_touch_team", team_id)
	ball.set("last_actor", self)
	ball.call("kick", aim.normalized(), clampf(aim.length() * 0.76, 7.5, 16.5))
	_kick_cooldown = 1.0


func _shoot_at_goal(goal_direction: Vector3, goal_distance: float) -> void:
	var shot := goal_direction
	shot.x += clampf(-ball.global_position.x * 0.012, -0.18, 0.18)
	shot.y = 0.10
	ball.set("last_touch_team", team_id)
	ball.set("last_actor", self)
	ball.call("kick", shot.normalized(), clampf(11.0 + goal_distance * 0.30, 15.0, 21.0))
	_kick_cooldown = 1.2


func _update_gait(delta: float) -> void:
	if _visual == null or _left_leg == null or _right_leg == null:
		return
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	_stride += horizontal_speed * delta * 2.5
	var animation_scale := 0.0 if _animation_quality <= 0 else (0.65 if _animation_quality == 1 else 1.0)
	_visual.position.y = 1.17 + absf(sin(_stride)) * 0.035 * minf(1.0, horizontal_speed) * animation_scale
	var gait := minf(1.0, horizontal_speed / maxf(move_speed, 0.1)) * animation_scale
	_left_leg.rotation.x = sin(_stride) * 0.65 * gait
	_right_leg.rotation.x = -sin(_stride) * 0.65 * gait
