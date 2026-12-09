extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var rng := RandomNumberGenerator.new()
var inventory_panel: PanelContainer
var inventory_grid: GridContainer
var hotbar_counts: Array[Label] = []

func _ready() -> void:
	rng.seed = 481516
	_create_environment()
	_create_ground()
	_create_paths()
	_create_trees()
	_create_rocks()
	_create_village()
	_create_mine()
	var player := _create_player()
	_create_resources()
	_create_farm_plots()
	_create_hud(player)

func _mat(color: Color, roughness: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _block(parent: Node3D, size: Vector3, pos: Vector3, material: Material, collision: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	parent.add_child(node)
	if collision:
		var body := StaticBody3D.new()
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.position = pos
		body.add_child(shape_node)
		parent.add_child(body)
	return node

func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.34, 0.62)
	sky_material.sky_horizon_color = Color(0.62, 0.79, 0.88)
	sky_material.ground_bottom_color = Color(0.12, 0.18, 0.12)
	sky_material.ground_horizon_color = Color(0.48, 0.57, 0.42)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _create_ground() -> void:
	var grass := _mat(Color(0.25, 0.48, 0.20))
	var dark_grass := _mat(Color(0.20, 0.39, 0.17))
	var dirt := _mat(Color(0.43, 0.31, 0.19))
	_block(self, Vector3(64, 1, 64), Vector3(0, -0.5, 0), grass, true)
	for i in range(95):
		var x := rng.randf_range(-29, 29)
		var z := rng.randf_range(-29, 29)
		if abs(x) < 7 and abs(z) < 7:
			continue
		_block(self, Vector3(rng.randf_range(1.0, 3.5), 0.04, rng.randf_range(1.0, 3.5)), Vector3(x, 0.025, z), dark_grass)
	for i in range(10):
		var x := -2.0 + float(i) * 0.45
		_block(self, Vector3(0.42, 0.06, 2.0), Vector3(x, 0.04, 1.8), dirt)

func _create_paths() -> void:
	var path_mat := _mat(Color(0.48, 0.37, 0.25))
	for i in range(13):
		_block(self, Vector3(1.1, 0.08, 1.0), Vector3(0, 0.06, -float(i) * 1.1), path_mat)
	for i in range(8):
		_block(self, Vector3(1.0, 0.08, 1.0), Vector3(float(i), 0.06, -13.0), path_mat)

func _create_trees() -> void:
	var trunks := [_mat(Color(0.34, 0.20, 0.10)), _mat(Color(0.42, 0.25, 0.12))]
	var leaves := [_mat(Color(0.10, 0.30, 0.12)), _mat(Color(0.15, 0.39, 0.16)), _mat(Color(0.22, 0.43, 0.17))]
	for i in range(42):
		var angle := float(i) * 2.399
		var radius := rng.randf_range(13.0, 29.0)
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		if abs(x) < 8 and z < 5 and z > -17:
			continue
		var h := rng.randf_range(2.0, 3.1)
		_block(self, Vector3(0.48, h, 0.48), Vector3(x, h * 0.5, z), trunks[i % 2])
		var crown := rng.randf_range(1.7, 2.5)
		_block(self, Vector3(crown, crown, crown), Vector3(x, h + crown * 0.35, z), leaves[i % 3])
		_block(self, Vector3(crown * 0.68, crown * 0.62, crown * 0.68), Vector3(x + 0.18, h + crown * 0.95, z - 0.08), leaves[(i + 1) % 3])

func _create_rocks() -> void:
	var stone := _mat(Color(0.39, 0.42, 0.43))
	var light_stone := _mat(Color(0.53, 0.55, 0.53))
	for i in range(34):
		var x := rng.randf_range(-29, 29)
		var z := rng.randf_range(-29, 29)
		if abs(x) < 8 and z < 5 and z > -18:
			continue
		var s := rng.randf_range(0.45, 1.15)
		_block(self, Vector3(s * 1.4, s, s), Vector3(x, s * 0.5, z), stone if i % 3 else light_stone)

func _create_village() -> void:
	var wall := _mat(Color(0.72, 0.61, 0.43))
	var dark_wall := _mat(Color(0.52, 0.43, 0.32))
	var roof := _mat(Color(0.36, 0.17, 0.12))
	var wood := _mat(Color(0.29, 0.16, 0.08))
	var glass := _mat(Color(0.16, 0.34, 0.42), 0.25)
	_build_house(Vector3(-7, 0, -9), wall, roof, wood, glass, 0.0)
	_build_house(Vector3(7, 0, -11), dark_wall, roof, wood, glass, 90.0)
	_build_house(Vector3(0, 0, -17), wall, _mat(Color(0.27, 0.23, 0.19)), wood, glass, 0.0)
	_block(self, Vector3(2.2, 0.12, 1.4), Vector3(0, 0.12, -7.0), wood)
	_block(self, Vector3(0.18, 1.1, 0.18), Vector3(-0.9, 0.65, -7.0), wood)
	_block(self, Vector3(0.18, 1.1, 0.18), Vector3(0.9, 0.65, -7.0), wood)

func _build_house(origin: Vector3, wall: Material, roof: Material, wood: Material, glass: Material, rotation_y: float) -> void:
	var house := Node3D.new()
	house.position = origin
	house.rotation_degrees.y = rotation_y
	add_child(house)
	_block(house, Vector3(5.0, 3.0, 4.2), Vector3(0, 1.5, 0), wall, true)
	_block(house, Vector3(5.6, 0.55, 4.8), Vector3(0, 3.25, 0), roof)
	_block(house, Vector3(0.18, 1.65, 0.18), Vector3(-1.5, 2.0, -2.12), wood)
	_block(house, Vector3(0.18, 1.65, 0.18), Vector3(1.5, 2.0, -2.12), wood)
	_block(house, Vector3(1.0, 1.9, 0.12), Vector3(0, 0.95, -2.16), wood)
	_block(house, Vector3(0.8, 0.9, 0.08), Vector3(-1.55, 1.8, -2.17), glass)
	_block(house, Vector3(0.8, 0.9, 0.08), Vector3(1.55, 1.8, -2.17), glass)

func _create_mine() -> void:
	var rock := _mat(Color(0.25, 0.27, 0.29))
	var dark := _mat(Color(0.035, 0.045, 0.055))
	var timber := _mat(Color(0.28, 0.16, 0.08))
	var ore := _mat(Color(0.12, 0.72, 0.82), 0.35)
	_block(self, Vector3(8, 3, 2), Vector3(-15, 1.5, -2), rock)
	_block(self, Vector3(2, 3, 7), Vector3(-18, 1.5, -5), rock)
	_block(self, Vector3(2, 3, 7), Vector3(-12, 1.5, -5), rock)
	_block(self, Vector3(4, 0.7, 1), Vector3(-15, 2.65, -5), timber)
	_block(self, Vector3(3.6, 2.1, 0.12), Vector3(-15, 1.2, -5.9), dark)
	_block(self, Vector3(0.25, 2.7, 0.25), Vector3(-16.7, 1.35, -5.4), timber)
	_block(self, Vector3(0.25, 2.7, 0.25), Vector3(-13.3, 1.35, -5.4), timber)
	_block(self, Vector3(0.55, 0.55, 0.55), Vector3(-18.8, 0.28, -3.5), ore)

func _create_player() -> CharacterBody3D:
	var player := CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 2.0, 4.0)
	add_child(player)
	return player

func _create_resources() -> void:
	var resource_script = preload("res://scripts/resource_node.gd")
	var wood_mat := _mat(Color(0.40, 0.23, 0.11))
	var stone_mat := _mat(Color(0.48, 0.51, 0.53))
	var copper_mat := _mat(Color(0.72, 0.35, 0.16), 0.45)
	var iron_mat := _mat(Color(0.54, 0.60, 0.66), 0.4)
	var celesta_mat := _mat(Color(0.18, 0.82, 0.95), 0.25)
	_add_resource(resource_script, "Wood", "Fallen Timber", Vector3(0.9, 0.7, 0.7), Vector3(4, 0.35, -2), wood_mat, 1)
	_add_resource(resource_script, "Stone", "Stone Deposit", Vector3(0.9, 0.8, 0.9), Vector3(5, 0.4, -5), stone_mat, 2)
	_add_resource(resource_script, "Copper", "Copper Ore", Vector3(0.8, 0.8, 0.8), Vector3(-18.8, 0.55, -3.5), copper_mat, 3)
	_add_resource(resource_script, "Iron", "Iron Ore", Vector3(0.8, 0.8, 0.8), Vector3(-20.5, 0.55, -4.5), iron_mat, 4)
	_add_resource(resource_script, "Celesta", "Celesta Crystal", Vector3(0.7, 1.1, 0.7), Vector3(-23, 0.55, -7), celesta_mat, 5)

func _add_resource(resource_script: Script, item: String, title: String, size: Vector3, pos: Vector3, material: Material, hits: int) -> void:
	var node := StaticBody3D.new()
	node.set_script(resource_script)
	node.item_name = item
	node.display_name = title
	node.hit_points = hits
	node.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	mesh.mesh = box
	node.add_child(mesh)
	add_child(node)

func _create_farm_plots() -> void:
	var farm_script = preload("res://scripts/farm_plot.gd")
	for i in range(3):
		var plot := StaticBody3D.new()
		plot.set_script(farm_script)
		plot.position = Vector3(3.0 + float(i) * 2.0, 0.12, -12.0)
		add_child(plot)

func _create_hud(player: CharacterBody3D) -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var status_panel := PanelContainer.new()
	status_panel.position = Vector2(18, 18)
	status_panel.custom_minimum_size = Vector2(210, 0)
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(status_panel)

	var status_stack := VBoxContainer.new()
	status_stack.add_theme_constant_override("separation", 7)
	status_panel.add_child(status_stack)

	_add_status_bar(status_stack, "♥", Color(0.88, 0.20, 0.25), 100.0)
	_add_status_bar(status_stack, "⚡", Color(0.95, 0.78, 0.20), 100.0)
	_add_status_bar(status_stack, "●", Color(0.78, 0.58, 0.30), 100.0)
	_add_status_bar(status_stack, "◆", Color(0.20, 0.68, 0.95), 100.0)

	var gather_button := Button.new()
	gather_button.text = "✋"
	gather_button.tooltip_text = ""
	gather_button.focus_mode = Control.FOCUS_NONE
	gather_button.add_theme_font_size_override("font_size", 34)
	gather_button.custom_minimum_size = Vector2(82, 82)
	gather_button.anchor_left = 1.0
	gather_button.anchor_right = 1.0
	gather_button.anchor_top = 1.0
	gather_button.anchor_bottom = 1.0
	gather_button.offset_left = -112
	gather_button.offset_right = -24
	gather_button.offset_top = -112
	gather_button.offset_bottom = -24
	gather_button.pressed.connect(player.interact)
	layer.add_child(gather_button)

	var move_ring := Panel.new()
	move_ring.custom_minimum_size = Vector2(116, 116)
	move_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	move_ring.position = Vector2(28, -144)
	move_ring.anchor_top = 1.0
	move_ring.anchor_bottom = 1.0
	var ring_style := StyleBoxFlat.new()
	ring_style.bg_color = Color(0.12, 0.18, 0.23, 0.28)
	ring_style.border_color = Color(0.75, 0.86, 0.94, 0.65)
	ring_style.set_border_width_all(3)
	ring_style.set_corner_radius_all(58)
	move_ring.add_theme_stylebox_override("panel", ring_style)
	layer.add_child(move_ring)

	var hotbar := HBoxContainer.new()
	hotbar.anchor_left = 0.5
	hotbar.anchor_right = 0.5
	hotbar.anchor_top = 1.0
	hotbar.anchor_bottom = 1.0
	hotbar.offset_left = -180
	hotbar.offset_right = 180
	hotbar.offset_top = -76
	hotbar.offset_bottom = -16
	hotbar.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar.add_theme_constant_override("separation", 5)
	hotbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hotbar)
	var items := ["Wood", "Stone", "Copper", "Iron", "Seeds"]
	var symbols := ["▥", "◆", "⬟", "⬢", "✿"]
	for i in range(items.size()):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(62, 58)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.055, 0.075, 0.095, 0.88)
		style.border_color = Color(0.65, 0.78, 0.86, 0.8)
		style.set_border_width_all(2)
		style.set_corner_radius_all(7)
		slot.add_theme_stylebox_override("panel", style)
		hotbar.add_child(slot)
		var stack := VBoxContainer.new()
		stack.alignment = BoxContainer.ALIGNMENT_CENTER
		slot.add_child(stack)
		var icon_label := Label.new()
		icon_label.text = symbols[i]
		icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_label.add_theme_font_size_override("font_size", 22)
		stack.add_child(icon_label)
		var count := Label.new()
		count.text = str(int(GameState.inventory.get(items[i], 0)))
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(count)
		hotbar_counts.append(count)

	var bag_button := Button.new()
	bag_button.text = "▣"
	bag_button.add_theme_font_size_override("font_size", 28)
	bag_button.custom_minimum_size = Vector2(64, 64)
	bag_button.anchor_left = 1.0
	bag_button.anchor_right = 1.0
	bag_button.anchor_top = 1.0
	bag_button.anchor_bottom = 1.0
	bag_button.offset_left = -88
	bag_button.offset_right = -18
	bag_button.offset_top = -198
	bag_button.offset_bottom = -128
	bag_button.focus_mode = Control.FOCUS_NONE
	layer.add_child(bag_button)

	inventory_panel = PanelContainer.new()
	inventory_panel.visible = false
	inventory_panel.anchor_left = 0.5
	inventory_panel.anchor_right = 0.5
	inventory_panel.anchor_top = 0.5
	inventory_panel.anchor_bottom = 0.5
	inventory_panel.offset_left = -165
	inventory_panel.offset_right = 165
	inventory_panel.offset_top = -145
	inventory_panel.offset_bottom = 145
	layer.add_child(inventory_panel)
	var inventory_stack := VBoxContainer.new()
	inventory_panel.add_child(inventory_stack)
	var inventory_title := Label.new()
	inventory_title.text = "▣"
	inventory_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inventory_title.add_theme_font_size_override("font_size", 28)
	inventory_stack.add_child(inventory_title)
	inventory_grid = GridContainer.new()
	inventory_grid.columns = 4
	inventory_grid.add_theme_constant_override("h_separation", 8)
	inventory_grid.add_theme_constant_override("v_separation", 8)
	inventory_stack.add_child(inventory_grid)
	bag_button.pressed.connect(_toggle_inventory)
	GameState.inventory_changed.connect(_refresh_inventory)
	_refresh_inventory()

	var center_dot := Panel.new()
	center_dot.custom_minimum_size = Vector2(28, 28)
	center_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_dot.position = Vector2(44, 44)
	var dot_style := StyleBoxFlat.new()
	dot_style.bg_color = Color(0.78, 0.88, 0.96, 0.8)
	dot_style.set_corner_radius_all(14)
	center_dot.add_theme_stylebox_override("panel", dot_style)
	move_ring.add_child(center_dot)


func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible
	_refresh_inventory()

func _refresh_inventory() -> void:
	if not is_instance_valid(inventory_grid):
		return
	for child in inventory_grid.get_children():
		child.queue_free()
	var symbols := {"Wood": "▥", "Stone": "◆", "Copper": "⬟", "Iron": "⬢", "Celesta": "✧", "Void": "◈", "Seeds": "✿", "Wheat": "♧"}
	for item in ["Wood", "Stone", "Copper", "Iron", "Celesta", "Void", "Seeds", "Wheat"]:
		var tile := PanelContainer.new()
		tile.custom_minimum_size = Vector2(68, 62)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.10, 0.14, 0.17, 0.95)
		style.border_color = Color(0.48, 0.62, 0.70, 0.75)
		style.set_border_width_all(1)
		tile.add_theme_stylebox_override("panel", style)
		inventory_grid.add_child(tile)
		var stack := VBoxContainer.new()
		stack.alignment = BoxContainer.ALIGNMENT_CENTER
		tile.add_child(stack)
		var icon_label := Label.new()
		icon_label.text = symbols[item]
		icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_label.add_theme_font_size_override("font_size", 23)
		stack.add_child(icon_label)
		var count := Label.new()
		count.text = str(int(GameState.inventory.get(item, 0)))
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(count)
	for i in range(hotbar_counts.size()):
		var item_name: String = ["Wood", "Stone", "Copper", "Iron", "Seeds"][i]
		hotbar_counts[i].text = str(int(GameState.inventory.get(item_name, 0)))

func _add_status_bar(parent: VBoxContainer, symbol: String, tint: Color, amount: float) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)

	var icon := Label.new()
	icon.text = symbol
	icon.add_theme_font_size_override("font_size", 20)
	icon.add_theme_color_override("font_color", tint)
	icon.custom_minimum_size.x = 26
	row.add_child(icon)

	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = amount
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(150, 14)
	row.add_child(bar)
