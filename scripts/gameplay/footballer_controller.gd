class_name FootballerController
extends CharacterBody3D

@export var move_speed := 6.2
@export var sprint_speed := 8.8
@export var acceleration := 24.0
@export var deceleration := 28.0

var ball: RigidBody3D
var can_control := true
var _visual: MeshInstance3D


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
	mesh.radius = 0.38
	mesh.height = 1.75
	_visual.mesh = mesh
	_visual.position.y = 0.88
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#d9e8ef")
	_visual.material_override = material
	add_child(_visual)


func _physics_process(delta: float) -> void:
	if not can_control:
		velocity.x = move_toward(velocity.x,0.0,deceleration * delta)
		velocity.z = move_toward(velocity.z,0.0,deceleration * delta)
		move_and_slide()
		return

	var input := Input.get_vector("move_left","move_right","move_forward","move_back")
	var direction := Vector3(input.x,0.0,input.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else move_speed
	var target := direction * speed
	var rate := acceleration if direction.length_squared() > 0.001 else deceleration
	velocity.x = move_toward(velocity.x,target.x,rate * delta)
	velocity.z = move_toward(velocity.z,target.z,rate * delta)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = -0.5
	if direction.length_squared() > 0.01:
		rotation.y = atan2(-direction.x,-direction.z)
	move_and_slide()

	if ball != null and global_position.distance_to(ball.global_position) <= 2.1:
		if Input.is_action_just_pressed("shoot"):
			_kick_ball(15.0,0.08)
		elif Input.is_action_just_pressed("pass"):
			_kick_ball(8.0,0.18)
		elif Input.is_action_just_pressed("first_touch"):
			_first_touch(direction)


func _first_touch(movement_direction: Vector3) -> void:
	if ball == null or not is_instance_valid(ball):
		return
	if global_position.distance_to(ball.global_position) > 2.1:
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
	var direction := -global_transform.basis.z
	direction.y = lift
	direction = direction.normalized()
	ball.call("kick",direction,power)
