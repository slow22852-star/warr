extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")

var player: PlayerController
var hud: MobileHUD
var menu_layer: CanvasLayer
var menu_panel: PanelContainer
var menu_open := true
var objective_text: Label
var marker_visible := true

func _ready() -> void:
	_build_world()
	_build_training_area()
	_build_player()
	_build_hud()
	_build_menu()
	_show_menu(true)

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.19, 0.25)
	sky_mat.sky_horizon_color = Color(0.57, 0.61, 0.58)
	sky_mat.ground_bottom_color = Color(0.12, 0.14, 0.12)
	sky_mat.ground_horizon_color = Color(0.37, 0.39, 0.34)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.62)
	env.ambient_light_energy = 0.75
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	add_child(sun)

func _build_training_area() -> void:
	_add_box("Ground", Vector3(0, -0.5, 0), Vector3(100, 1, 100), Color(0.25, 0.29, 0.23))
	_add_box("Training shelter", Vector3(0, 1.4, -18), Vector3(12, 2.8, 5), Color(0.34, 0.36, 0.32))
	_add_box("West structure", Vector3(-19, 2, 0), Vector3(8, 4, 12), Color(0.40, 0.40, 0.35))
	_add_box("East structure", Vector3(19, 1.8, 3), Vector3(10, 3.6, 9), Color(0.35, 0.38, 0.34))
	_add_box("Central obstacle", Vector3(0, 0.65, 4), Vector3(13, 1.3, 1.1), Color(0.43, 0.43, 0.38))
	_add_box("Trench west edge", Vector3(-7, 0.65, 13), Vector3(1, 1.3, 18), Color(0.31, 0.28, 0.23))
	_add_box("Trench east edge", Vector3(7, 0.65, 13), Vector3(1, 1.3, 18), Color(0.31, 0.28, 0.23))
	_add_box("Trench end", Vector3(0, 0.65, 22), Vector3(14, 1.3, 1), Color(0.31, 0.28, 0.23))

	for i in range(12):
		var x := float((i % 4) * 13 - 20)
		var z := float(int(i / 4) * 16 - 24)
		_add_tree(Vector3(x, 0, z))

	_add_control_point(Vector3(-12, 0, -8), "A")
	_add_control_point(Vector3(12, 0, -8), "B")
	_add_control_point(Vector3(0, 0, 28), "C")

func _add_box(label: String, position: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.95
	mesh_node.material_override = material
	body.add_child(mesh_node)
	add_child(body)

func _add_tree(position: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.13
	trunk_mesh.bottom_radius = 0.2
	trunk_mesh.height = 2.0
	trunk.mesh = trunk_mesh
	trunk.position = position + Vector3(0, 1.0, 0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.25, 0.19, 0.14)
	trunk.material_override = bark
	add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.2
	crown_mesh.height = 2.2
	crown.mesh = crown_mesh
	crown.position = position + Vector3(0, 2.4, 0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.16, 0.25, 0.17)
	leaves.roughness = 1.0
	crown.material_override = leaves
	add_child(crown)

func _add_control_point(position: Vector3, letter: String) -> void:
	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.62
	mesh.bottom_radius = 0.62
	mesh.height = 0.12
	marker.mesh = mesh
	marker.position = position + Vector3(0, 0.08, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.75, 0.64, 0.29)
	material.emission_enabled = true
	material.emission = Color(0.18, 0.12, 0.03)
	marker.material_override = material
	add_child(marker)
	var label := Label3D.new()
	label.text = "ТОЧКА " + letter
	label.position = position + Vector3(0, 1.25, 0)
	label.font_size = 48
	label.modulate = Color(1.0, 0.91, 0.62)
	add_child(label)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0, 0.2, 8)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	hud.set_script(HUD_SCRIPT)
	layer.add_child(hud)
	hud.move_changed.connect(player.set_move_input)
	hud.look_changed.connect(player.add_look_input)
	hud.jump_pressed.connect(player.jump)
	hud.menu_pressed.connect(_toggle_menu)

	objective_text = Label.new()
	objective_text.text = "REAL WAR  /  ПОЛИГОН     КОНТРОЛЬНЫЕ ТОЧКИ: A · B · C"
	objective_text.position = Vector2(22, 18)
	objective_text.add_theme_font_size_override("font_size", 18)
	objective_text.add_theme_color_override("font_color", Color(0.92, 0.94, 0.9))
	layer.add_child(objective_text)

func _build_menu() -> void:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0.025, 0.04, 0.05, 0.84)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(shade)

	menu_panel = PanelContainer.new()
	menu_panel.anchor_left = 0.5
	menu_panel.anchor_top = 0.5
	menu_panel.anchor_right = 0.5
	menu_panel.anchor_bottom = 0.5
	menu_panel.offset_left = -230
	menu_panel.offset_top = -220
	menu_panel.offset_right = 230
	menu_panel.offset_bottom = 220
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.075, 0.095, 0.105, 0.98)
	panel_style.border_color = Color(0.36, 0.42, 0.39, 0.8)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22
	menu_panel.add_theme_stylebox_override("panel", panel_style)
	menu_layer.add_child(menu_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	menu_panel.add_child(column)

	var title := Label.new()
	title.text = "REAL WAR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.88, 0.91, 0.86))
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "3D TEAM TRAINING PROTOTYPE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color(0.59, 0.67, 0.62))
	column.add_child(subtitle)

	_add_menu_button(column, "НАЧАТЬ ПОЛИГОН", _start_training)
	_add_menu_button(column, "УПРАВЛЕНИЕ", _show_controls)
	_add_menu_button(column, "МАРКЕРЫ: ВКЛ", _toggle_markers)
	_add_menu_button(column, "ВЕРНУТЬСЯ В МЕНЮ", _show_main_menu)

func _add_menu_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(360, 48)
	button.pressed.connect(action)
	parent.add_child(button)

func _start_training() -> void:
	_show_menu(false)
	player.global_position = Vector3(0, 0.2, 8)
	player.controls_enabled = true

func _show_controls() -> void:
	objective_text.text = "УПРАВЛЕНИЕ: левый джойстик — движение, правая часть экрана — обзор, кнопка — прыжок."
	_show_menu(false)

func _toggle_markers() -> void:
	marker_visible = not marker_visible
	for node in get_children():
		if node is Label3D and node.text.begins_with("ТОЧКА"):
			node.visible = marker_visible

func _show_main_menu() -> void:
	_show_menu(true)

func _toggle_menu() -> void:
	_show_menu(not menu_open)

func _show_menu(value: bool) -> void:
	menu_open = value
	menu_layer.visible = value
	player.controls_enabled = not value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
