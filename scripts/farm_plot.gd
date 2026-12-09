extends StaticBody3D

var planted := false
var growth_time := 0.0
var ready_to_harvest := false
var crop_visual: MeshInstance3D

func _ready() -> void:
	add_to_group("farmable")
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 0.35, 1.8)
	collision.shape = shape
	collision.position.y = -0.15
	add_child(collision)
	var soil := MeshInstance3D.new()
	var soil_mesh := BoxMesh.new()
	soil_mesh.size = Vector3(1.8, 0.22, 1.8)
	var soil_material := StandardMaterial3D.new()
	soil_material.albedo_color = Color(0.30, 0.19, 0.11)
	soil_mesh.material = soil_material
	soil.mesh = soil_mesh
	add_child(soil)

func _process(delta: float) -> void:
	if not planted or ready_to_harvest:
		return
	growth_time += delta
	if growth_time >= 45.0:
		ready_to_harvest = true
		_update_crop_visual()

func perform_action(_player: Node) -> void:
	if not planted:
		if int(GameState.inventory.get("Seeds", 0)) <= 0:
			return
		GameState.inventory["Seeds"] = int(GameState.inventory["Seeds"]) - 1
		GameState.inventory_changed.emit()
		planted = true
		growth_time = 0.0
		_update_crop_visual()
	elif ready_to_harvest:
		GameState.add_item("Wheat", 2)
		GameState.add_item("Seeds", 1)
		planted = false
		ready_to_harvest = false
		growth_time = 0.0
		if is_instance_valid(crop_visual):
			crop_visual.queue_free()
			crop_visual = null

func _update_crop_visual() -> void:
	if is_instance_valid(crop_visual):
		crop_visual.queue_free()
	var crop := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	var height := 0.45 if not ready_to_harvest else 1.0
	mesh.size = Vector3(0.28, height, 0.28)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.28, 0.62, 0.18) if not ready_to_harvest else Color(0.92, 0.72, 0.20)
	mesh.material = material
	crop.mesh = mesh
	crop.position = Vector3(0, 0.12 + height * 0.5, 0)
	add_child(crop)
	crop_visual = crop
