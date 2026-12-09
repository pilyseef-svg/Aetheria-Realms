extends CharacterBody3D

const MOVE_SPEED := 5.0
const JUMP_SPEED := 4.5
const LOOK_SENSITIVITY := 0.004
const TOUCH_MOVE_LIMIT := 78.0
const INTERACT_DISTANCE := 4.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var camera: Camera3D
var pitch := 0.0
var move_finger := -1
var look_finger := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var last_look_position := Vector2.ZERO

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 78.0
	camera_pivot.add_child(camera)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_E:
		interact()
	elif event is InputEventScreenTouch:
		_handle_screen_touch(event)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event)

func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	var screen_width := get_viewport().get_visible_rect().size.x
	if event.pressed:
		if event.position.x < screen_width * 0.48 and move_finger == -1:
			move_finger = event.index
			move_origin = event.position
			move_vector = Vector2.ZERO
		elif event.position.x >= screen_width * 0.48 and look_finger == -1:
			look_finger = event.index
			last_look_position = event.position
	else:
		if event.index == move_finger:
			move_finger = -1
			move_vector = Vector2.ZERO
		if event.index == look_finger:
			look_finger = -1

func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if event.index == move_finger:
		var delta := event.position - move_origin
		move_vector = Vector2(clamp(delta.x / TOUCH_MOVE_LIMIT, -1.0, 1.0), clamp(delta.y / TOUCH_MOVE_LIMIT, -1.0, 1.0))
	elif event.index == look_finger:
		var delta := event.position - last_look_position
		_rotate_view(delta)
		last_look_position = event.position

func _rotate_view(delta: Vector2) -> void:
	rotate_y(-delta.x * LOOK_SENSITIVITY)
	pitch = clamp(pitch - delta.y * LOOK_SENSITIVITY, deg_to_rad(-85.0), deg_to_rad(85.0))
	camera_pivot.rotation.x = pitch

func interact() -> void:
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z * INTERACT_DISTANCE)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var target: Object = hit.get("collider")
	if not target is Node:
		return
	if target.has_method("perform_action"):
		target.perform_action(self)
	elif target.is_in_group("gatherable"):
		target.gather()
	elif target.is_in_group("enemy"):
		if target.has_method("receive_hit"):
			target.receive_hit(1)
		elif target.has_method("take_damage"):
			target.take_damage(1)
	elif target.is_in_group("interactable") and target.has_method("interact"):
		target.interact()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_key_pressed(KEY_SPACE):
		velocity.y = JUMP_SPEED
	var keyboard_input := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		keyboard_input.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		keyboard_input.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		keyboard_input.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		keyboard_input.y += 1.0
	var input_vector := keyboard_input
	if move_vector.length() > 0.08:
		input_vector = move_vector
	input_vector = input_vector.limit_length(1.0)
	var direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	if direction.length() > 0.0:
		velocity.x = direction.x * MOVE_SPEED
		velocity.z = direction.z * MOVE_SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED)
	move_and_slide()
