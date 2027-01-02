class_name PlayerModelFactory
extends RefCounted


static func create(team_color: Color, keeper: bool = false, shirt_number: int = 0, player_name: String = "") -> Dictionary:
	var root := Node3D.new()
	root.name = "ProceduralFootballerModel"
	var skin_material := _material(Color("#d8ad8b"))
	var jersey_material := _material(team_color)
	var shorts_color := Color("#202b38") if not keeper else team_color.darkened(0.32)
	var shorts_material := _material(shorts_color)
	var dark_material := _material(Color("#17212a"))
	var accent_material := _material(Color("#f4f5ef"))

	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.29 if not keeper else 0.32
	torso_mesh.height = 0.92
	var torso := _mesh(root, torso_mesh, jersey_material, Vector3(0.0, 1.17, 0.0))
	torso.name = "Jersey"

	var shorts_mesh := BoxMesh.new()
	shorts_mesh.size = Vector3(0.50, 0.28, 0.34)
	_mesh(root, shorts_mesh, shorts_material, Vector3(0.0, 0.66, 0.0)).name = "Shorts"

	var neck_mesh := CylinderMesh.new()
	neck_mesh.top_radius = 0.075
	neck_mesh.bottom_radius = 0.09
	neck_mesh.height = 0.14
	_mesh(root, neck_mesh, skin_material, Vector3(0.0, 1.69, 0.0)).name = "Neck"

	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.17
	head_mesh.height = 0.34
	_mesh(root, head_mesh, skin_material, Vector3(0.0, 1.91, 0.0)).name = "Head"

	var detail_level := int(GameSettings.get_setting("model_detail", 2))
	if detail_level >= 1:
		var hair_mesh := SphereMesh.new()
		hair_mesh.radius = 0.174
		hair_mesh.height = 0.12
		_mesh(root, hair_mesh, dark_material, Vector3(0.0, 2.035, 0.0)).name = "Hair"

	var left_leg := _create_leg(root, Vector3(-0.15, 0.55, 0.0))
	var right_leg := _create_leg(root, Vector3(0.15, 0.55, 0.0))

	if detail_level >= 1:
		_create_arm(root, Vector3(-0.34, 1.39, 0.0), skin_material, jersey_material, -0.12)
		_create_arm(root, Vector3(0.34, 1.39, 0.0), skin_material, jersey_material, 0.12)

	if shirt_number > 0:
		var front_number := Label3D.new()
		front_number.name = "ShirtNumberFront"
		front_number.text = str(shirt_number)
		front_number.position = Vector3(0.0, 1.18, -0.307)
		front_number.rotation.y = PI
		front_number.font_size = 56
		front_number.pixel_size = 0.0025
		front_number.modulate = Color("#ffffff")
		front_number.outline_size = 6
		front_number.outline_modulate = Color("#101820")
		root.add_child(front_number)
	if not player_name.strip_edges().is_empty():
		var back_name := Label3D.new()
		back_name.name = "ShirtName"
		back_name.text = player_name.to_upper().substr(0, 12)
		back_name.position = Vector3(0.0, 1.40, 0.292)
		back_name.font_size = 18
		back_name.pixel_size = 0.0025
		back_name.modulate = Color("#ffffff")
		back_name.outline_size = 4
		back_name.outline_modulate = Color("#101820")
		root.add_child(back_name)

	if detail_level >= 2:
		for stripe_x in [-0.12, 0.12]:
			var stripe_mesh := BoxMesh.new()
			stripe_mesh.size = Vector3(0.055, 0.66, 0.018)
			var stripe := _mesh(root, stripe_mesh, accent_material, Vector3(stripe_x, 1.18, -0.285))
			stripe.name = "JerseyStripe"

		var collar_mesh := TorusMesh.new()
		collar_mesh.inner_radius = 0.075
		collar_mesh.outer_radius = 0.105
		_mesh(root, collar_mesh, accent_material, Vector3(0.0, 1.61, 0.0)).name = "Collar"

	return {
		"root": root,
		"torso": torso,
		"left_leg": left_leg,
		"right_leg": right_leg
	}


static func _create_leg(parent: Node3D, offset: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = offset
	parent.add_child(pivot)
	var leg_mesh := CapsuleMesh.new()
	leg_mesh.radius = 0.095
	leg_mesh.height = 0.62
	_mesh(pivot, leg_mesh, _material(Color("#d8ad8b")), Vector3(0.0, -0.22, 0.0))
	var sock_mesh := CylinderMesh.new()
	sock_mesh.top_radius = 0.085
	sock_mesh.bottom_radius = 0.095
	sock_mesh.height = 0.24
	_mesh(pivot, sock_mesh, _material(Color("#f4f5ef")), Vector3(0.0, -0.32, 0.0)).name = "Sock"
	var shoe_mesh := BoxMesh.new()
	shoe_mesh.size = Vector3(0.19, 0.10, 0.31)
	_mesh(pivot, shoe_mesh, _material(Color("#14191f")), Vector3(0.0, -0.50, -0.065)).name = "Boot"
	return pivot


static func _create_arm(parent: Node3D, offset: Vector3, skin_material: StandardMaterial3D, jersey_material: StandardMaterial3D, angle: float) -> void:
	var pivot := Node3D.new()
	pivot.position = offset
	pivot.rotation.z = angle
	parent.add_child(pivot)
	var sleeve_mesh := CapsuleMesh.new()
	sleeve_mesh.radius = 0.105
	sleeve_mesh.height = 0.37
	_mesh(pivot, sleeve_mesh, jersey_material, Vector3(0.0, -0.07, 0.0)).name = "Sleeve"
	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.075
	arm_mesh.height = 0.30
	_mesh(pivot, arm_mesh, skin_material, Vector3(0.0, -0.34, 0.0)).name = "Arm"


static func _mesh(parent: Node3D, mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


static func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material
