class_name FootballBall
extends RigidBody3D

var ball_owner: CharacterBody3D
var last_actor: CharacterBody3D
var last_touch_team := "neutral"


func _ready() -> void:
	mass = 0.43
	linear_damp = 0.55
	angular_damp = 0.8
	continuous_cd = true
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.22
	collision.shape = sphere
	add_child(collision)

	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.44
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#f4f4ed")
	visual.material_override = material
	add_child(visual)


func _physics_process(_delta: float) -> void:
	if ball_owner != null:
		if not is_instance_valid(ball_owner):
			release()
			return
		var forward := -ball_owner.global_transform.basis.z
		global_position = ball_owner.global_position + forward * 0.78 + Vector3.UP * 0.22
		linear_velocity = ball_owner.velocity


func claim(player: CharacterBody3D) -> bool:
	if player == null or (ball_owner != null and is_instance_valid(ball_owner) and ball_owner != player):
		return false
	if last_actor != null and is_instance_valid(last_actor) and last_actor != player and last_touch_team == str(player.get("team_id")):
		if last_actor.get("completed_passes") != null:
			last_actor.set("completed_passes",int(last_actor.get("completed_passes")) + 1)
	ball_owner = player
	last_actor = player
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	return true


func release() -> void:
	ball_owner = null
	freeze = false
	sleeping = false


func kick(direction: Vector3, power: float) -> void:
	if direction.length_squared() < 0.001:
		return
	release()
	apply_central_impulse(direction.normalized() * power * mass)


func receive_touch(direction: Vector3) -> void:
	if direction.length_squared() < 0.001:
		return
	var target := direction.normalized() * 3.4
	target.y = minf(linear_velocity.y,0.8)
	if ball_owner != null:
		release()
	linear_velocity = linear_velocity.lerp(target,0.62)
