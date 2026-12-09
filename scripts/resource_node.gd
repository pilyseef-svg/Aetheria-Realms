extends StaticBody3D

@export var item_name := "Stone"
@export var item_amount := 1
@export var hit_points := 3
@export var display_name := "Resource"

func _ready() -> void:
	add_to_group("gatherable")
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3.ONE
	collision.shape = shape
	add_child(collision)

func gather() -> bool:
	hit_points -= 1
	if hit_points > 0:
		return false
	GameState.add_item(item_name, item_amount)
	queue_free()
	return true
