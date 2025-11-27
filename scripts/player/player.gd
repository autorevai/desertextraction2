extends CharacterBody3D
class_name Player

## Player - First-person controller with shooting and interaction

signal health_changed(current: int, max_val: int)
signal weapon_changed(weapon_index: int)
signal died

# Movement settings
@export_group("Movement")
@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 5.0
@export var gravity_multiplier: float = 2.0

# Camera settings
@export_group("Camera")
@export var mouse_sensitivity: float = 0.002
@export var min_pitch: float = -89.0
@export var max_pitch: float = 89.0
@export var head_bob_frequency: float = 2.0
@export var head_bob_amplitude: float = 0.05
@export var sprint_bob_multiplier: float = 1.5

# Combat
@export_group("Combat")
@export var max_health: int = 100

# Node references
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var weapon_holder: Node3D = $Head/Camera3D/WeaponHolder
@onready var raycast: RayCast3D = $Head/Camera3D/RayCast3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay
@onready var damage_overlay: ColorRect = $UI/DamageOverlay
@onready var crosshair: Control = $UI/Crosshair

# State
var current_health: int
var is_dead: bool = false
var head_bob_timer: float = 0.0
var original_camera_y: float

# Weapons
var weapons: Array[Weapon] = []
var current_weapon_index: int = 0
var current_weapon: Weapon

# Gravity
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	current_health = max_health
	original_camera_y = camera.position.y
	
	# Setup weapons
	_setup_weapons()
	
	# Connect to game manager
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over.connect(_on_game_over)

func _setup_weapons() -> void:
	# Find all weapons in weapon holder
	for child in weapon_holder.get_children():
		if child is Weapon:
			weapons.append(child)
			child.visible = false
			# Connect weapon signals
			if child.has_signal("ammo_changed"):
				child.ammo_changed.connect(_on_weapon_ammo_changed)
	
	# Equip first weapon
	if weapons.size() > 0:
		_equip_weapon(0)

func _on_weapon_ammo_changed(current: int, reserve: int) -> void:
	GameManager.ammo_changed.emit(current, reserve)

func _input(event: InputEvent) -> void:
	if is_dead or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	# Mouse look - use direct Input check as fallback
	var mouse_captured = InputManager.is_mouse_captured if InputManager else (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	
	if event is InputEventMouseMotion and mouse_captured:
		var motion = event.relative * mouse_sensitivity
		
		# Rotate body (yaw)
		rotate_y(-motion.x)
		
		# Rotate head (pitch)
		var pitch = head.rotation.x - motion.y
		var invert = InputManager.invert_y if InputManager else false
		if invert:
			pitch = head.rotation.x + motion.y
		head.rotation.x = clamp(pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))
	
	# Capture mouse on click if not captured
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not mouse_captured:
			if InputManager:
				InputManager.capture_mouse()
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if is_dead or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	_handle_movement(delta)
	_handle_head_bob(delta)
	_handle_weapons()
	_handle_interaction()

func _handle_movement(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * gravity_multiplier * delta
	
	# Jump
	if (InputManager.is_jumping() or Input.is_action_just_pressed("jump")) and is_on_floor():
		velocity.y = jump_velocity
		AudioManager.play_sound("jump")
	
	# Get input direction - use direct Input as fallback
	var input_dir = InputManager.get_movement_input()
	if input_dir.length() < 0.1:
		# Fallback to direct input
		input_dir = Vector3.ZERO
		if Input.is_action_pressed("move_forward"):
			input_dir.z -= 1
		if Input.is_action_pressed("move_backward"):
			input_dir.z += 1
		if Input.is_action_pressed("move_left"):
			input_dir.x -= 1
		if Input.is_action_pressed("move_right"):
			input_dir.x += 1
	
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.z)).normalized()
	
	# Speed
	var speed = sprint_speed if (InputManager.is_sprinting() or Input.is_action_pressed("sprint")) else walk_speed
	
	# Apply movement
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	move_and_slide()
	
	# Footstep sounds
	if is_on_floor() and velocity.length() > 0.5:
		_play_footstep()

var footstep_timer: float = 0.0
func _play_footstep() -> void:
	var interval = 0.5 if not InputManager.is_sprinting() else 0.35
	footstep_timer += get_physics_process_delta_time()
	if footstep_timer >= interval:
		footstep_timer = 0.0
		AudioManager.play_sound("footstep_sand", randf_range(-5, 0), randf_range(0.9, 1.1))

func _handle_head_bob(delta: float) -> void:
	if not is_on_floor():
		return
	
	var speed = velocity.length()
	if speed > 0.5:
		var bob_mult = sprint_bob_multiplier if InputManager.is_sprinting() else 1.0
		head_bob_timer += delta * head_bob_frequency * speed * bob_mult
		
		var bob_offset = sin(head_bob_timer) * head_bob_amplitude
		camera.position.y = original_camera_y + bob_offset
	else:
		head_bob_timer = 0.0
		camera.position.y = lerp(camera.position.y, original_camera_y, delta * 10.0)

func _handle_weapons() -> void:
	if not current_weapon:
		return
	
	# Weapon switching - Arrow key cycling (Left Arrow cycles through weapons)
	if Input.is_action_just_pressed("weapon_cycle"):
		_cycle_weapon()
	
	# Weapon switching - Number keys or direct input
	var switch_to = InputManager.get_weapon_switch()
	if switch_to < 0:
		# Direct input fallback
		if Input.is_action_just_pressed("weapon_1"):
			switch_to = 0
		elif Input.is_action_just_pressed("weapon_2"):
			switch_to = 1
		elif Input.is_action_just_pressed("weapon_3"):
			switch_to = 2
	
	if switch_to >= 0 and switch_to < weapons.size():
		_equip_weapon(switch_to)
	
	# Shooting - Up Arrow or Left Click
	if InputManager.is_shooting() or Input.is_action_pressed("shoot"):
		_try_shoot()
	
	# Reloading - Down Arrow or R key
	if InputManager.is_reloading() or Input.is_action_just_pressed("reload"):
		current_weapon.reload()

func _cycle_weapon() -> void:
	# Cycle to next weapon
	if weapons.size() == 0:
		return
	
	current_weapon_index = (current_weapon_index + 1) % weapons.size()
	_equip_weapon(current_weapon_index)

func _try_shoot() -> void:
	if not current_weapon or not current_weapon.can_shoot():
		return
	
	# Get shoot direction from center of screen
	var shoot_origin = camera.global_position
	var shoot_direction = -camera.global_transform.basis.z
	
	# Perform raycast
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(
		shoot_origin,
		shoot_origin + shoot_direction * current_weapon.range,
		0xFFFFFFFF,
		[self]
	)
	
	var result = space_state.intersect_ray(query)
	
	current_weapon.shoot(result)

func _equip_weapon(index: int) -> void:
	if index < 0 or index >= weapons.size():
		return
	
	# Hide current weapon
	if current_weapon:
		current_weapon.visible = false
		current_weapon.unequip()
	
	# Show new weapon
	current_weapon_index = index
	current_weapon = weapons[index]
	current_weapon.visible = true
	current_weapon.equip()
	
	# Update HUD with new weapon ammo
	if current_weapon.has_signal("ammo_changed"):
		GameManager.ammo_changed.emit(current_weapon.current_ammo, current_weapon.reserve_ammo)
	
	weapon_changed.emit(index)

func _handle_interaction() -> void:
	# Right Arrow or E key for interact
	if not (InputManager.is_interacting() or Input.is_action_just_pressed("interact")):
		return
	
	if interaction_ray.is_colliding():
		var collider = interaction_ray.get_collider()
		if collider.has_method("interact"):
			collider.interact(self)

# ============ COMBAT ============

func take_damage(amount: int, from_direction: Vector3 = Vector3.ZERO) -> void:
	if is_dead:
		return
	
	current_health -= amount
	current_health = max(0, current_health)
	
	health_changed.emit(current_health, max_health)
	GameManager.damage_player(amount)
	
	# Visual feedback
	_flash_damage()
	AudioManager.play_sound("player_hurt")
	
	# Camera shake would go here
	
	if current_health <= 0:
		die()

func heal(amount: int) -> void:
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)
	GameManager.heal_player(amount)

func _flash_damage() -> void:
	if damage_overlay:
		var tween = create_tween()
		damage_overlay.modulate.a = 0.5
		tween.tween_property(damage_overlay, "modulate:a", 0.0, 0.3)

func die() -> void:
	is_dead = true
	AudioManager.play_sound("player_death")
	died.emit()
	GameManager.end_game(false)

# ============ GAME EVENTS ============

func _on_game_started() -> void:
	is_dead = false
	current_health = max_health
	health_changed.emit(current_health, max_health)

func _on_game_over(_victory: bool) -> void:
	InputManager.release_mouse()
