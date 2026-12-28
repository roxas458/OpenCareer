class_name FootballBall
extends RigidBody3D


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


func kick(direction: Vector3, power: float) -> void:
	if direction.length_squared() < 0.001:
		return
	apply_central_impulse(direction.normalized() * power * mass)


func receive_touch(direction: Vector3) -> void:
	var target := direction.normalized() * 3.4
	target.y = minf(linear_velocity.y,0.8)
	linear_velocity = linear_velocity.lerp(target,0.62)
