extends Control
class_name MobileHUD

signal move_changed(value: Vector2)
signal look_changed(value: Vector2)
signal jump_pressed
signal menu_pressed

var move_finger := -1
var look_finger := -1
var joystick_center := Vector2.ZERO
var joystick_position := Vector2.ZERO
var joystick_radius := 76.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_add_button("ПРЫЖОК", Vector2(1, 1), Vector2(-150, -92), Vector2(-20, -25), func(): jump_pressed.emit())
	_add_button("МЕНЮ", Vector2(1, 0), Vector2(-116, 20), Vector2(-20, 66), func(): menu_pressed.emit())

func _add_button(caption: String, anchor: Vector2, top_left: Vector2, bottom_right: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.anchor_left = anchor.x
	button.anchor_right = anchor.x
	button.anchor_top = anchor.y
	button.anchor_bottom = anchor.y
	button.offset_left = top_left.x
	button.offset_top = top_left.y
	button.offset_right = bottom_right.x
	button.offset_bottom = bottom_right.y
	button.pressed.connect(callback)
	add_child(button)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.46 and move_finger == -1:
				move_finger = event.index
				joystick_center = event.position
				joystick_position = event.position
				move_changed.emit(Vector2.ZERO)
				queue_redraw()
			elif event.position.x >= size.x * 0.46 and look_finger == -1:
				look_finger = event.index
		else:
			if event.index == move_finger:
				move_finger = -1
				move_changed.emit(Vector2.ZERO)
				queue_redraw()
			if event.index == look_finger:
				look_finger = -1
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			joystick_position = event.position
			var offset := (joystick_position - joystick_center).limit_length(joystick_radius)
			move_changed.emit(Vector2(offset.x, offset.y) / joystick_radius)
			queue_redraw()
		elif event.index == look_finger:
			look_changed.emit(event.relative)

func _draw() -> void:
	if move_finger != -1:
		var offset := (joystick_position - joystick_center).limit_length(joystick_radius)
		draw_circle(joystick_center, joystick_radius, Color(0.08, 0.11, 0.12, 0.34))
		draw_arc(joystick_center, joystick_radius, 0.0, TAU, 48, Color(0.8, 0.85, 0.82, 0.6), 2.0)
		draw_circle(joystick_center + offset, 25.0, Color(0.82, 0.86, 0.82, 0.68))
