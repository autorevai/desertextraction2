extends Node

## InputManager - Handles input configuration and mouse capture
## Autoloaded as singleton

signal mouse_captured
signal mouse_released

var is_mouse_captured: bool = false
var mouse_sensitivity: float = 0.002
var invert_y: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	# Release mouse on Escape
	if event.is_action_pressed("pause"):
		if is_mouse_captured:
			release_mouse()
	
	# Capture mouse on click when not captured
	if event is InputEventMouseButton and not is_mouse_captured:
		if event.pressed and GameManager.current_state == GameManager.GameState.PLAYING:
			capture_mouse()

func capture_mouse() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	is_mouse_captured = true
	mouse_captured.emit()

func release_mouse() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	is_mouse_captured = false
	mouse_released.emit()

func get_mouse_motion() -> Vector2:
	# Used by player controller
	return Vector2.ZERO  # Actual motion handled in _input

func get_movement_input() -> Vector3:
	var input_dir = Vector3.ZERO
	
	if Input.is_action_pressed("move_forward"):
		input_dir.z -= 1
	if Input.is_action_pressed("move_backward"):
		input_dir.z += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1
	
	return input_dir.normalized()

func is_sprinting() -> bool:
	return Input.is_action_pressed("sprint")

func is_jumping() -> bool:
	return Input.is_action_just_pressed("jump")

func is_shooting() -> bool:
	return Input.is_action_pressed("shoot")

func is_reloading() -> bool:
	return Input.is_action_just_pressed("reload")

func is_interacting() -> bool:
	return Input.is_action_just_pressed("interact")

func get_weapon_switch() -> int:
	if Input.is_action_just_pressed("weapon_1"):
		return 0
	if Input.is_action_just_pressed("weapon_2"):
		return 1
	if Input.is_action_just_pressed("weapon_3"):
		return 2
	return -1

func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = clamp(value, 0.0005, 0.01)

func set_invert_y(value: bool) -> void:
	invert_y = value
