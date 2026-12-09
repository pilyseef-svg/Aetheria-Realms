extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _ready() -> void:
	_create_environment()
	_create_ground()
	_create_trees()
	_create_player()


func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.65
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)


func _create_ground() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.24, 0.48, 0.22)
	material.roughness = 1.0
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	box.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = box
	multi.instance_count = 41 * 41
	var index := 0
	for x in range(-20, 21):
		for z in range(-20, 21):
			multi.set_instance_transform(index, Transform3D(Basis.IDENTITY, Vector3(x, -0.5, z)))
			index += 1
	var ground := MultiMeshInstance3D.new()
	ground.multimesh = multi
	add_child(ground)

	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(41.0, 1.0, 41.0)
	floor_collision.shape = floor_shape
	floor_collision.position = Vector3(0.0, -0.5, 0.0)
	floor_body.add_child(floor_collision)
	add_child(floor_body)


func _create_trees() -> void:
	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.34, 0.20, 0.10)
	var leaf_material := StandardMaterial3D.new()
	leaf_material.albedo_color = Color(0.12, 0.34, 0.13)
	var trunk_mesh := BoxMesh.new()
	trunk_mesh.size = Vector3(0.45, 2.0, 0.45)
	trunk_mesh.material = trunk_material
	var leaf_mesh := BoxMesh.new()
	leaf_mesh.size = Vector3(1.8, 1.8, 1.8)
	leaf_mesh.material = leaf_material
	var trunk_multi := MultiMesh.new()
	trunk_multi.transform_format = MultiMesh.TRANSFORM_3D
	trunk_multi.mesh = trunk_mesh
	trunk_multi.instance_count = 24
	var leaf_multi := MultiMesh.new()
	leaf_multi.transform_format = MultiMesh.TRANSFORM_3D
	leaf_multi.mesh = leaf_mesh
	leaf_multi.instance_count = 24
	for i in range(24):
		var angle := float(i) * 2.399
		var radius := 7.0 + float((i * 7) % 10)
		var p := Vector2(cos(angle) * radius, sin(angle) * radius)
		var base := Vector3(p.x, 0.5, p.y)
		trunk_multi.set_instance_transform(i, Transform3D(Basis.IDENTITY, base + Vector3(0, 1.0, 0)))
		leaf_multi.set_instance_transform(i, Transform3D(Basis.IDENTITY, base + Vector3(0, 2.7, 0)))
	var trunks := MultiMeshInstance3D.new()
	trunks.multimesh = trunk_multi
	add_child(trunks)
	var leaves := MultiMeshInstance3D.new()
	leaves.multimesh = leaf_multi
	add_child(leaves)


func _create_player() -> void:
	var player := CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 2.0, 0)
	add_child(player)
