class_name OpponentAI
extends CharacterBody3D

var ball: RigidBody3D
var goal_position := Vector3(0.0,0.0,22.0)
var move_speed := 4.7
var _kick_cooldown := 0.0


func _ready() -> void:
	floor_snap_length = 0.25
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.8
	visual.mesh = mesh
	visual.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#e66b62")
	visual.material_override = material
	add_child(visual)


func _physics_process(delta: float) -> void:
	_kick_cooldown = maxf(0.0,_kick_cooldown - delta)
	if ball == null or not is_instance_valid(ball):
		return
	var to_ball := ball.global_position - global_position
	to_ball.y = 0.0
	var distance := to_ball.length()
	var direction := to_ball.normalized() if distance > 0.05 else Vector3.ZERO
	var target_speed := move_speed if distance > 1.25 else 0.0
	velocity.x = move_toward(velocity.x,direction.x * target_speed,16.0 * delta)
	velocity.z = move_toward(velocity.z,direction.z * target_speed,16.0 * delta)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = -0.5
	if distance > 0.1:
		rotation.y = atan2(-direction.x,-direction.z)
	move_and_slide()
	if distance < 1.35 and _kick_cooldown <= 0.0:
		var shot_direction := goal_position - ball.global_position
		shot_direction.y = 0.12
		ball.call("kick",shot_direction.normalized(),10.0)
		_kick_cooldown = 1.4
