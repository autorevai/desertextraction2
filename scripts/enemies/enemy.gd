extends CharacterBody3D
class_name Enemy

## Base Enemy class with AI behavior

signal died(enemy: Enemy)
signal attacked

enum EnemyState { IDLE, PATROL, CHASE, ATTACK, STAGGER, DEAD }
enum EnemyType { GRUNT, RUNNER, TANK, BOSS }

@export_group("Stats")
@export var enemy_type: EnemyType = EnemyType.GRUNT
@export var max_health: int = 100
@export var move_speed: float = 3.0
@export var attack_damage: int = 10
@export var attack_range: float = 2.0
@export var attack_cooldown: float = 1.0
@export var detection_range: float = 20.0

@export_group("Visual")
@export var hit_flash_color: Color = Color(1, 0.3, 0.3)
@export var hit_flash_duration: float = 0.1

# Node references
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var health_bar: ProgressBar = $HealthBar3D/SubViewport/ProgressBar if has_node("HealthBar3D") else null
@onready var mesh: MeshInstance3D = $MeshInstance3D if has_node("MeshInstance3D") else null
@onready var animation_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null
@onready var attack_area: Area3D = $AttackArea if has_node("AttackArea") else null

# State
var current_state: EnemyState = EnemyState.IDLE
var current_health: int
var target: Node3D = null
var can_attack: bool = true
var original_material: Material
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	current_health = max_health
	_apply_type_stats()
	_setup_navigation()
	
	# Store original material for hit flash
	if mesh and mesh.get_surface_override_material(0):
		original_material = mesh.get_surface_override_material(0).duplicate()
	
	# Register with game manager
	GameManager.register_enemy()
	
	# Find player
	await get_tree().process_frame
	_find_player()

func _apply_type_stats() -> void:
	match enemy_type:
		EnemyType.GRUNT:
			max_health = 80
			move_speed = 3.0
			attack_damage = 10
			attack_range = 2.0
		EnemyType.RUNNER:
			max_health = 50
			move_speed = 6.0
			attack_damage = 8
			attack_range = 1.5
		EnemyType.TANK:
			max_health = 200
			move_speed = 2.0
			attack_damage = 25
			attack_range = 2.5
		EnemyType.BOSS:
			max_health = 500
			move_speed = 4.0
			attack_damage = 40
			attack_range = 3.0
	
	current_health = max_health

func _setup_navigation() -> void:
	if not nav_agent:
		print("WARNING: Enemy has no NavigationAgent3D!")
		return
	nav_agent.path_desired_distance = 0.5
	nav_agent.target_desired_distance = attack_range * 0.8
	nav_agent.avoidance_enabled = true
	nav_agent.avoidance_radius = 0.5
	nav_agent.max_speed = move_speed
	nav_agent.max_neighbors = 10
	
	# Set navigation map - wait for scene to be ready
	call_deferred("_setup_nav_map")

func _setup_nav_map() -> void:
	if not nav_agent:
		return
	var nav_region = get_tree().get_first_node_in_group("navigation")
	if nav_region:
		nav_agent.navigation_map = nav_region.get_navigation_map()
	else:
		# Use default navigation map
		nav_agent.navigation_map = NavigationServer3D.get_maps()[0] if NavigationServer3D.get_maps().size() > 0 else RID()

func _find_player() -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		target = players[0]

func _physics_process(delta: float) -> void:
	if current_state == EnemyState.DEAD:
		return
	
	# Apply gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	# State machine
	match current_state:
		EnemyState.IDLE:
			_state_idle(delta)
		EnemyState.PATROL:
			_state_patrol(delta)
		EnemyState.CHASE:
			_state_chase(delta)
		EnemyState.ATTACK:
			_state_attack(delta)
		EnemyState.STAGGER:
			_state_stagger(delta)
	
	move_and_slide()
	_update_health_bar()

func _state_idle(delta: float) -> void:
	if target and _can_see_target():
		current_state = EnemyState.CHASE
		AudioManager.play_sound_3d("enemy_growl", global_position)

func _state_patrol(delta: float) -> void:
	# For now, just check for player
	if target and _can_see_target():
		current_state = EnemyState.CHASE

func _state_chase(delta: float) -> void:
	if not target:
		current_state = EnemyState.IDLE
		return
	
	var distance = global_position.distance_to(target.global_position)
	
	# Attack if in range
	if distance <= attack_range:
		current_state = EnemyState.ATTACK
		return
	
	# Lost target
	if distance > detection_range * 1.5:
		current_state = EnemyState.IDLE
		return
	
	# Navigate to target
	if nav_agent and nav_agent.is_navigation_finished():
		# Update target position
		nav_agent.target_position = target.global_position
	
	# Use navigation if available, otherwise direct movement
	var direction: Vector3
	if nav_agent and not nav_agent.is_navigation_finished():
		var next_pos = nav_agent.get_next_path_position()
		direction = (next_pos - global_position).normalized()
	else:
		# Direct movement to target
		direction = (target.global_position - global_position).normalized()
	
	direction.y = 0
	
	if direction.length() > 0.1:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		
		# Face movement direction
		look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = 0
		velocity.z = 0

func _state_attack(delta: float) -> void:
	if not target:
		current_state = EnemyState.IDLE
		return
	
	var distance = global_position.distance_to(target.global_position)
	
	# Out of range, chase again
	if distance > attack_range * 1.2:
		current_state = EnemyState.CHASE
		return
	
	# Face target
	var dir = (target.global_position - global_position).normalized()
	dir.y = 0
	if dir.length() > 0.1:
		look_at(global_position + dir, Vector3.UP)
	
	# Stop moving
	velocity.x = 0
	velocity.z = 0
	
	# Attack
	if can_attack:
		_perform_attack()

func _state_stagger(delta: float) -> void:
	# Brief stagger after being hit
	velocity.x = move_toward(velocity.x, 0, move_speed * 2 * delta)
	velocity.z = move_toward(velocity.z, 0, move_speed * 2 * delta)

func _can_see_target() -> bool:
	if not target:
		return false
	
	var distance = global_position.distance_to(target.global_position)
	if distance > detection_range:
		return false
	
	# Raycast to check line of sight
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP,
		target.global_position + Vector3.UP,
		1,  # World layer only
		[self]
	)
	
	var result = space_state.intersect_ray(query)
	return result.is_empty()  # No obstacles = can see

func _perform_attack() -> void:
	can_attack = false
	
	# Play attack animation
	if animation_player and animation_player.has_animation("attack"):
		animation_player.play("attack")
	
	AudioManager.play_sound_3d("enemy_attack", global_position)
	
	# Deal damage to player
	if target and target.has_method("take_damage"):
		var distance = global_position.distance_to(target.global_position)
		if distance <= attack_range:
			target.take_damage(attack_damage, global_position)
	
	attacked.emit()
	
	# Attack cooldown
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

# ============ DAMAGE ============

func take_damage(amount: int, hit_position: Vector3 = Vector3.ZERO) -> void:
	if current_state == EnemyState.DEAD:
		return
	
	current_health -= amount
	
	# Visual feedback
	_flash_hit()
	_spawn_blood(hit_position)
	
	# Stagger
	if current_state != EnemyState.ATTACK:
		current_state = EnemyState.STAGGER
		_recover_from_stagger()
	
	if current_health <= 0:
		die()

func _flash_hit() -> void:
	if not mesh:
		return
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = hit_flash_color
	mat.emission_enabled = true
	mat.emission = hit_flash_color
	mat.emission_energy_multiplier = 2.0
	
	mesh.set_surface_override_material(0, mat)
	
	await get_tree().create_timer(hit_flash_duration).timeout
	
	if original_material and is_instance_valid(mesh):
		mesh.set_surface_override_material(0, original_material)

func _spawn_blood(position: Vector3) -> void:
	# Spawn blood particles at hit position
	var blood_scene = load("res://scenes/effects/blood_splatter.tscn")
	if blood_scene:
		var blood = blood_scene.instantiate()
		get_parent().add_child(blood)
		blood.global_position = position if position != Vector3.ZERO else global_position
		blood.emitting = true
		
		# Auto-cleanup
		if blood.has_node("Timer"):
			blood.get_node("Timer").timeout.connect(func(): blood.queue_free())

func _recover_from_stagger() -> void:
	await get_tree().create_timer(0.2).timeout
	if current_state == EnemyState.STAGGER:
		current_state = EnemyState.CHASE

func die() -> void:
	if current_state == EnemyState.DEAD:
		return
		
	current_state = EnemyState.DEAD
	
	# Play death animation
	if animation_player and animation_player.has_animation("death"):
		animation_player.play("death")
	
	AudioManager.play_sound_3d("enemy_death", global_position)
	
	# Notify game manager
	var type_string = EnemyType.keys()[enemy_type].to_lower()
	GameManager.register_kill(type_string)
	GameManager.unregister_enemy()
	
	# Disable collision
	set_collision_layer_value(3, false)  # Enemy layer
	
	# Emit death signal
	died.emit(self)
	
	# Cleanup after delay
	await get_tree().create_timer(3.0).timeout
	queue_free()

func _update_health_bar() -> void:
	if health_bar:
		health_bar.value = (float(current_health) / float(max_health)) * 100.0
		health_bar.visible = current_health < max_health
