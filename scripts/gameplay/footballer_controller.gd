class_name FootballerController
extends CharacterBody3D

const RULES = preload("res://scripts/gameplay/match_rules.gd")

@export var move_speed := 6.2
@export var sprint_speed := 8.8
@export var acceleration := 24.0
@export var deceleration := 28.0
@export var shooting := 65.0
@export var passing := 65.0
@export var dribbling := 65.0

var ball: RigidBody3D
var team_id := "home"
var shots := 0
var passes := 0
var tackles := 0
var completed_passes := 0
var shots_on_target := 0
var interceptions := 0
var fouls := 0
var yellow_cards := 0
var red_card := false
var offsides := 0
var _action_animation := 0.0
var can_control := true
var teammates: Array[CharacterBody3D] = []
var opponents: Array[CharacterBody3D] = []
var _touch_cooldown := 0.0
var _stride := 0.0
var stamina := 100.0
var _shot_charge := 0.0
var _tackle_cooldown := 0.0
var _visual: MeshInstance3D
var _left_leg: Node3D
var _right_leg: Node3D


func _ready() -> void:
	floor_snap_length = 0.25
	floor_max_angle = deg_to_rad(50.0)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.75
	collision.shape = capsule
	collision.position.y = 0.88
	add_child(collision)

	_visual = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.31
	mesh.height = 1.15
	_visual.mesh = mesh
	_visual.position.y = 1.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#d9e8ef")
	_visual.material_override = material
	add_child(_visual)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	head.mesh = head_mesh
	head.position = Vector3(0.0,1.72,0.0)
	head.material_override = material
	add_child(head)
	_left_leg = _create_limb(Vector3(-0.17,0.52,0.0),Color("#263c4a"))
	_right_leg = _create_limb(Vector3(0.17,0.52,0.0),Color("#263c4a"))


func _physics_process(delta: float) -> void:
	if not can_control:
		velocity.x = move_toward(velocity.x,0.0,deceleration * delta)
		velocity.z = move_toward(velocity.z,0.0,deceleration * delta)
		if not is_on_floor():
			velocity.y -= 24.0 * delta
		else:
			velocity.y = -0.5
		move_and_slide()
		return
	_action_animation = maxf(0.0,_action_animation-delta)
	_touch_cooldown = maxf(0.0, _touch_cooldown - delta)
	_tackle_cooldown = maxf(0.0, _tackle_cooldown - delta)
	var sprinting := Input.is_action_pressed("sprint") and stamina > 1.0 and Input.get_vector("move_left","move_right","move_forward","move_back").length_squared() > 0.05
	if sprinting:
		stamina = maxf(0.0,stamina - 19.0*delta)
	else:
		stamina = minf(100.0,stamina + 11.0*delta)
	if not can_control:
		velocity.x = move_toward(velocity.x,0.0,deceleration * delta)
		velocity.z = move_toward(velocity.z,0.0,deceleration * delta)
		move_and_slide()
		return

	var input := Input.get_vector("move_left","move_right","move_forward","move_back")
	var direction := Vector3(input.x,0.0,input.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	var speed := sprint_speed if sprinting else move_speed
	speed *= lerpf(0.72,1.0,stamina/100.0) * lerpf(0.82,1.12,clampf(dribbling/100.0,0.0,1.0))
	var target := direction * speed
	var rate := acceleration if direction.length_squared() > 0.001 else deceleration
	velocity.x = move_toward(velocity.x,target.x,rate * delta)
	velocity.z = move_toward(velocity.z,target.z,rate * delta)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = -0.5
	if direction.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x,-direction.z), 1.0-exp(-14.0*delta))
	move_and_slide()
	_stride += Vector2(velocity.x,velocity.z).length() * delta * 2.5
	_visual.position.y = 1.0 + absf(sin(_stride)) * 0.035 * minf(1.0,Vector2(velocity.x,velocity.z).length())
	var gait := minf(1.0,Vector2(velocity.x,velocity.z).length()/move_speed)
	_left_leg.rotation.x = sin(_stride) * 0.65 * gait
	_right_leg.rotation.x = -sin(_stride) * 0.65 * gait - sin(_action_animation * PI / 0.3) * 0.8

	if ball != null and global_position.distance_to(ball.global_position) <= 2.1:
		if direction.length_squared() > 0.05 and _touch_cooldown <= 0.0 and ball.get("ball_owner") == null and global_position.distance_to(ball.global_position) < 1.15:
			ball.set("last_touch_team","home")
			ball.call("claim",self)
		if Input.is_action_just_pressed("shoot"):
			_shot_charge = 0.0
		if Input.is_action_pressed("shoot"):
			_shot_charge = minf(1.0,_shot_charge + delta * 1.4)
		if Input.is_action_just_released("shoot"):
			_kick_ball(10.0 + _shot_charge * 12.0,0.06 + _shot_charge * 0.2)
			_shot_charge = 0.0
		elif Input.is_action_just_pressed("tackle"):
			_tackle_ball()
		elif Input.is_action_just_pressed("cross_ball"):
			_pass_to_teammate(false,true)
		elif Input.is_action_just_pressed("through_pass"):
			_pass_to_teammate(true,false)
		elif Input.is_action_just_pressed("pass"):
			_pass_to_teammate()
		elif Input.is_action_just_pressed("first_touch"):
			_first_touch(direction)
		elif _touch_cooldown <= 0.0 and ball.get("ball_owner") == null and direction.length_squared() > 0.1 and global_position.distance_to(ball.global_position) < 1.35 and ball.linear_velocity.length() < 7.0:
			ball.call("receive_touch", direction)
			_touch_cooldown = 0.22


func _first_touch(movement_direction: Vector3) -> void:
	if ball == null or not is_instance_valid(ball):
		return
	if global_position.distance_to(ball.global_position) > 2.1:
		return
	var current_owner = ball.get("ball_owner")
	if current_owner != null and current_owner != self:
		return
	var touch_direction := movement_direction
	if touch_direction.length_squared() < 0.01:
		touch_direction = -global_transform.basis.z
	ball.call("receive_touch",touch_direction)


func _kick_ball(power: float, lift: float) -> void:
	if ball == null or not is_instance_valid(ball):
		return
	if global_position.distance_to(ball.global_position) > 2.1:
		return
	var current_owner = ball.get("ball_owner")
	if current_owner != null and current_owner != self:
		return
	var direction := -global_transform.basis.z
	direction.y = lift
	direction = direction.normalized()
	ball.set("last_touch_team","home")
	var projected_x := ball.global_position.x + direction.x * 8.0
	if direction.z < -0.15 and absf(projected_x) <= 3.66:
		shots_on_target += 1
	shots += 1
	power *= lerpf(0.82,1.18,clampf(shooting/100.0,0.0,1.0))
	_action_animation = 0.3
	ball.set("last_actor",self)
	ball.call("kick",direction,power)
	_touch_cooldown = 0.45


func _pass_to_teammate(through_ball: bool = false, cross_ball: bool = false) -> void:
	var current_owner = ball.get("ball_owner")
	if current_owner != null and current_owner != self:
		return
	var best: CharacterBody3D = null
	var best_score := -INF
	var facing := -global_transform.basis.z
	for teammate in teammates:
		if not is_instance_valid(teammate):
			continue
		var offset := teammate.global_position - ball.global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance < 1.0 or distance > 25.0:
			continue
		var forward_progress := -offset.z
		var score := facing.dot(offset.normalized()) * 3.0 - distance * 0.08
		if through_ball:
			score += forward_progress * 0.12
		if cross_ball:
			if teammate.global_position.z > -5.0:
				continue
			score += absf(teammate.global_position.x) * 0.08 + forward_progress * 0.1
		if score > best_score:
			best_score = score
			best = teammate
	if best == null:
		_kick_ball(8.0,0.08)
		return
	if RULES.is_offside(best.global_position,ball.global_position,opponents):
		offsides += 1
		_action_animation = 0.18
		return
	var lead_time := 0.65 if through_ball else (0.18 if cross_ball else 0.25)
	var aim := best.global_position + best.velocity * lead_time - ball.global_position
	aim.y = 0.38 if cross_ball else (0.03 if through_ball else 0.05)
	ball.set("last_touch_team","home")
	var power := clampf(aim.length()*0.8,8.0,18.0) if cross_ball else clampf(aim.length()*0.8,6.0,15.0)
	power *= lerpf(0.78,1.15,clampf(passing/100.0,0.0,1.0))
	passes += 1
	_action_animation = 0.3
	ball.set("last_actor",self)
	ball.call("kick",aim.normalized(),power)
	_touch_cooldown = 0.45



func _tackle_ball() -> void:
	if _tackle_cooldown > 0.0 or ball == null:
		return
	_tackle_cooldown = 1.1
	stamina = maxf(0.0,stamina-5.0)
	if global_position.distance_to(ball.global_position) > 2.4:
		return
	var current_owner = ball.get("ball_owner")
	if current_owner != null and current_owner != self and str(current_owner.get("team_id")) != team_id:
		if global_position.distance_to(ball.global_position) > 1.65:
			fouls += 1
			var card := int(RULES.next_card_count(fouls))
			if card == 1:
				yellow_cards += 1
			elif card == 2:
				red_card = true
				can_control = false
			return
		ball.call("release")
		var poke := -global_transform.basis.z + Vector3.UP * 0.04
		ball.set("last_touch_team","home")
		tackles += 1
		_action_animation = 0.3
		ball.set("last_actor",self)
		ball.call("kick",poke.normalized(),5.0)
	elif current_owner == null:
		ball.set("last_touch_team","home")
		ball.call("claim",self)



func _create_limb(offset: Vector3, color: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = offset
	add_child(pivot)
	var limb := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = 0.105
	shape.height = 0.62
	limb.mesh = shape
	limb.position.y = -0.22
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	limb.material_override = material
	pivot.add_child(limb)
	return pivot
