class_name GoalkeeperAI
extends CharacterBody3D

var ball: RigidBody3D
var defended_goal_z := -22.0
var clear_direction := Vector3.FORWARD
var team_color := Color("#e6c46a")


func _ready() -> void:
	floor_snap_length = 0.2
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.9
	collision.shape = capsule
	collision.position.y = 0.95
	add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.48
	mesh.height = 1.9
	visual.mesh = mesh
	visual.position.y = 0.95
	var material := StandardMaterial3D.new()
	material.albedo_color = team_color
	visual.material_override = material
	add_child(visual)


func _physics_process(delta: float) -> void:
	if ball == null or not is_instance_valid(ball):
		return
	var target_x := clampf(ball.global_position.x,-2.8,2.8)
	var horizontal_distance := absf(target_x-global_position.x)
	velocity.x = move_toward(velocity.x,clampf(target_x-global_position.x,-5.5,5.5),18.0*delta)
	velocity.z = move_toward(velocity.z,0.0,20.0*delta)
	if not is_on_floor():
		velocity.y -= 24.0*delta
	else:
		velocity.y = -0.5
	move_and_slide()
	var ball_to_goalkeeper := global_position.distance_to(ball.global_position)
	var ball_is_coming := (ball.global_position.z-defended_goal_z) * clear_direction.z < 0.0
	if ball_to_goalkeeper < 2.3 and ball_is_coming:
		var clear := clear_direction
		clear.y = 0.16
		ball.call("kick",clear.normalized(),11.0)
