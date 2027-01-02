class_name GoalkeeperAI
extends CharacterBody3D

const MODEL_FACTORY = preload("res://scripts/gameplay/player_model_factory.gd")

var ball: RigidBody3D
var defended_goal_z := -22.0
var clear_direction := Vector3.FORWARD
var team_id := "away"
var _cooldown := 0.0
var team_color := Color("#e6c46a")
var shirt_number := 1
var player_name := "GOALKEEPER"


func _ready() -> void:
	floor_snap_length = 0.2
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.9
	collision.shape = capsule
	collision.position.y = 0.95
	add_child(collision)
	var model: Dictionary = MODEL_FACTORY.create(team_color, true, shirt_number, player_name)
	model["root"].scale = Vector3.ONE * 1.12
	add_child(model["root"])


func _physics_process(delta: float) -> void:
	if ball == null or not is_instance_valid(ball):
		return
	_cooldown = maxf(0.0,_cooldown-delta)
	var predicted_x := ball.global_position.x
	var predicted_y := ball.global_position.y
	if absf(ball.linear_velocity.z) > 0.5:
		var arrival := (global_position.z-ball.global_position.z)/ball.linear_velocity.z
		if arrival > 0.0 and arrival < 1.35:
			predicted_x += ball.linear_velocity.x*arrival
			predicted_y += ball.linear_velocity.y*arrival
	var target_x := clampf(predicted_x,-3.35,3.35)
	var lateral_speed := 7.2 if absf(predicted_x-global_position.x) > 2.0 else 5.0
	velocity.x = move_toward(velocity.x,clampf(target_x-global_position.x,-lateral_speed,lateral_speed),22.0*delta)
	velocity.z = move_toward(velocity.z,0.0,22.0*delta)
	if not is_on_floor():
		velocity.y -= 24.0*delta
	else:
		velocity.y = -0.5
	move_and_slide()
	var ball_to_goalkeeper := global_position.distance_to(ball.global_position)
	var ball_is_coming := ball.linear_velocity.dot(clear_direction) < -0.5
	var ball_in_reach := predicted_y < 2.6 and predicted_y > 0.0
	if ball_to_goalkeeper < 2.15 and ball_is_coming and ball_in_reach and _cooldown <= 0.0:
		var clear := clear_direction
		clear.x += signf(global_position.x) * 0.08
		clear.y = 0.20
		ball.linear_velocity = Vector3.ZERO
		ball.set("last_touch_team",team_id)
		ball.call("kick",clear.normalized(),12.5)
		_cooldown = 0.75
