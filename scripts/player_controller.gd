extends CharacterBody3D
class_name PlayerController

@export var walk_speed := 5.0
@export var sprint_speed := 7.0
@export var jump_velocity := 4.5
@export var look_sensitivity := 0.0025

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var mobile_move := Vector2.ZERO
var pending_look := Vector2.ZERO
var camera_pivot: Node3D
var camera: Camera3D
var pitch := 0.0
var controls_enabled := true

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.58
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 78.0
	camera_pivot.add_child(camera)

func set_move_input(value: Vector2) -> void:
	mobile_move = value.limit_length(1.0)

func add_look_input(value: Vector2) -> void:
	pending_look += value

func jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if controls_enabled and Input.is_action_just_pressed("jump"):
		jump()

	var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var input_vector := mobile_move if mobile_move.length() > 0.05 else keyboard
	var direction := (global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed

	if controls_enabled and direction.length() > 0.01:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0)

	if pending_look.length() > 0.0:
		_apply_look(pending_look)
		pending_look = Vector2.ZERO
	move_and_slide()

func _apply_look(delta_pixels: Vector2) -> void:
	rotate_y(-delta_pixels.x * look_sensitivity)
	pitch = clampf(pitch - delta_pixels.y * look_sensitivity, deg_to_rad(-78.0), deg_to_rad(78.0))
	camera_pivot.rotation.x = pitch
