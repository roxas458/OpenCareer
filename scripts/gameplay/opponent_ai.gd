class_name OpponentAI
extends CharacterBody3D

const MODEL_FACTORY = preload("res://scripts/gameplay/player_model_factory.gd")

var ball: RigidBody3D
var goal_position := Vector3(0.0,0.0,22.0)
var move_speed := 4.7
var home_position := Vector3.ZERO
var team_color := Color("#e66b62")
var shirt_number := 0
var player_name := ""
var pressing := false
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
	var model: Dictionary = MODEL_FACTORY.create(team_color, false, shirt_number, player_name)
	add_child(model["root"])
	_visual = model["torso"]
	_left_leg = model["left_leg"]
	_right_leg = model["right_leg"]


func _physics_process(delta: float) -> void:
	_kick_cooldown = maxf(0.0,_kick_cooldown - delta)
	if ball == null or not is_instance_valid(ball):
		return
	if pressing or ball.get("ball_owner") == self:
		stamina = maxf(0.0,stamina-7.0*delta)
	else:
		stamina = minf(100.0,stamina + 8.0*delta)
	var current_owner = ball.get("ball_owner")
	if current_owner == self:
		var attack := goal_position - global_position
		attack.y = 0.0
		var attack_dir := attack.normalized()
		velocity.x = move_toward(velocity.x,attack_dir.x*move_speed*0.72,12.0*delta)
		velocity.z = move_toward(velocity.z,attack_dir.z*move_speed*0.72,12.0*delta)
		var nearest_pressure := INF
		for rival in opponents:
			if is_instance_valid(rival):
				nearest_pressure = minf(nearest_pressure,global_position.distance_to(rival.global_position))
		if nearest_pressure < 3.2 and _kick_cooldown <= 0.0:
			var receiver: CharacterBody3D = null
			var best_score := -INF
			for teammate in teammates:
				if not is_instance_valid(teammate) or teammate == self:
					continue
				var lane := teammate.global_position-global_position
				lane.y = 0.0
				var progress := attack_dir.dot(lane.normalized())
				if progress < 0.15 or lane.length() > 28.0:
					continue
				var score := progress*4.0-lane.length()*0.06
				if score > best_score:
					best_score = score
					receiver = teammate
			if receiver != null:
				var pass_vector := receiver.global_position+receiver.velocity*0.3-ball.global_position
				pass_vector.y = 0.06
				ball.set("last_touch_team",team_id)
				ball.call("kick",pass_vector.normalized(),clampf(pass_vector.length()*0.75,7.0,15.0))
				_kick_cooldown = 1.5
		elif attack.length() < 13.0 and _kick_cooldown <= 0.0:
			var shot := goal_position - ball.global_position
			shot.y = 0.12
			ball.set("last_touch_team",team_id)
			ball.call("kick",shot.normalized(),13.0)
			_kick_cooldown = 1.6
		if not is_on_floor():
			velocity.y -= 24.0*delta
		else:
			velocity.y = -0.5
		move_and_slide()
		_update_gait(delta)
		return
	var to_ball := ball.global_position - global_position
	to_ball.y = 0.0
	var distance := to_ball.length()
	var target := ball.global_position if pressing else home_position + Vector3(ball.global_position.x*0.22,0.0,ball.global_position.z*0.22)
	var offset := target - global_position
	offset.y = 0.0
	var direction := offset.normalized() if offset.length() > 0.2 else Vector3.ZERO
	var target_speed := move_speed * lerpf(0.65,1.0,stamina/100.0) if offset.length() > (1.1 if pressing else 0.6) else 0.0
	velocity.x = move_toward(velocity.x,direction.x * target_speed,16.0 * delta)
	velocity.z = move_toward(velocity.z,direction.z * target_speed,16.0 * delta)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = -0.5
	if direction.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y,atan2(-direction.x,-direction.z),1.0-exp(-10.0*delta))
	move_and_slide()
	_update_gait(delta)
	if pressing and global_position.distance_to(ball.global_position) < 1.25:
		if current_owner == null:
			ball.set("last_touch_team",team_id)
			ball.call("claim",self)
		elif current_owner != self and _kick_cooldown <= 0.0:
			ball.call("release")
			ball.set("last_touch_team",team_id)
			ball.call("claim",self)
			_kick_cooldown = 0.45



func _create_limb(offset: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = offset
	add_child(pivot)
	var limb := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = 0.11
	shape.height = 0.62
	limb.mesh = shape
	limb.position.y = -0.22
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#28343d")
	limb.material_override = material
	pivot.add_child(limb)
	return pivot



func _update_gait(delta: float) -> void:
	_stride += Vector2(velocity.x,velocity.z).length()*delta*2.5
	var animation_scale := 0.0 if _animation_quality <= 0 else (0.65 if _animation_quality == 1 else 1.0)
	_visual.position.y = 1.17 + absf(sin(_stride))*0.035*minf(1.0,Vector2(velocity.x,velocity.z).length())*animation_scale
	var gait := minf(1.0,Vector2(velocity.x,velocity.z).length()/move_speed)*animation_scale
	_left_leg.rotation.x = sin(_stride)*0.65*gait
	_right_leg.rotation.x = -sin(_stride)*0.65*gait
