extends Node3D

## EnemySpawner - Spawns enemies in waves around the player

@export var spawn_radius_min: float = 15.0
@export var spawn_radius_max: float = 30.0
@export var spawn_height: float = 1.0
@export var max_enemies_at_once: int = 8
@export var wave_delay: float = 5.0

# Enemy scenes
var enemy_scene: PackedScene = preload("res://scenes/enemies/grunt.tscn")
var boss_scene: PackedScene = preload("res://scenes/enemies/boss.tscn")

# State
var active_enemies: Array[Node] = []
var current_wave: int = 0
var enemies_spawned_this_wave: int = 0
var can_spawn: bool = false
var remaining_enemies: Dictionary = {}  # Track remaining enemies to spawn

@onready var spawn_timer: Timer = $SpawnTimer
@onready var player: Node3D = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	# Connect to game manager
	GameManager.game_started.connect(_on_game_started)
	GameManager.level_changed.connect(_on_level_changed)
	
	# Connect spawn timer
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	
	print("EnemySpawner initialized")

func _on_game_started() -> void:
	print("EnemySpawner: Game started signal received!")
	can_spawn = true
	current_wave = 0
	remaining_enemies.clear()
	call_deferred("_start_new_wave")

func _on_level_changed(level: int) -> void:
	current_wave = 0
	_clear_all_enemies()
	_start_new_wave()

func _start_new_wave() -> void:
	current_wave += 1
	enemies_spawned_this_wave = 0
	
	# Get enemy config from GameManager and COPY it
	var config = GameManager.get_enemy_config()
	remaining_enemies = config.duplicate()
	
	var total_enemies = 0
	for type in remaining_enemies:
		total_enemies += remaining_enemies[type]
	
	print("Starting wave ", current_wave, " - ", total_enemies, " enemies")
	
	# Start spawning immediately
	spawn_timer.wait_time = 1.0  # Spawn every second
	spawn_timer.start()
	
	# Spawn first enemy immediately
	call_deferred("_spawn_next_enemy")

func _on_spawn_timer_timeout() -> void:
	if not can_spawn:
		return
	
	_spawn_next_enemy()

func _spawn_next_enemy() -> void:
	if not can_spawn:
		return
	
	# Clean up dead enemies from tracking
	active_enemies = active_enemies.filter(func(e): 
		if not is_instance_valid(e):
			return false
		if e.has_method("is_dead"):
			return not e.is_dead
		return true
	)
	
	# Check if we can spawn more
	if active_enemies.size() >= max_enemies_at_once:
		return
	
	# Spawn enemies based on remaining_enemies
	for enemy_type in remaining_enemies:
		var count = remaining_enemies[enemy_type]
		if count > 0:
			_spawn_enemy(enemy_type)
			remaining_enemies[enemy_type] -= 1
			enemies_spawned_this_wave += 1
			return
	
	# Check if wave is complete
	var total_remaining = 0
	for type in remaining_enemies:
		total_remaining += remaining_enemies[type]
	
	if total_remaining == 0:
		# Stop spawning timer
		spawn_timer.stop()
		# Wait for all enemies to die
		if active_enemies.size() == 0:
			_wave_complete()
		else:
			# Check periodically if all enemies are dead
			_check_wave_complete()

func _spawn_enemy(type: String) -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player")
		if not player:
			print("ERROR: No player found for enemy spawning!")
			return
	
	# Calculate spawn position (circle around player)
	var angle = randf() * TAU
	var distance = randf_range(spawn_radius_min, spawn_radius_max)
	var spawn_pos = player.global_position + Vector3(
		cos(angle) * distance,
		spawn_height,
		sin(angle) * distance
	)
	
	# Spawn enemy or boss
	var enemy: Node
	if type == "boss":
		enemy = boss_scene.instantiate()
		enemy.enemy_type = Enemy.EnemyType.BOSS
		GameManager.spawn_boss()
	else:
		enemy = enemy_scene.instantiate()
		# Set enemy type based on string
		match type:
			"grunt":
				enemy.enemy_type = Enemy.EnemyType.GRUNT
			"runner":
				enemy.enemy_type = Enemy.EnemyType.RUNNER
			"tank":
				enemy.enemy_type = Enemy.EnemyType.TANK
	
	enemy.global_position = spawn_pos
	
	# Connect death signal
	if enemy.has_signal("died"):
		enemy.died.connect(_on_enemy_died.bind(enemy))
	
	# Add to scene
	get_parent().add_child(enemy)
	active_enemies.append(enemy)
	
	# Notify game manager
	GameEvents.enemy_spawned.emit(enemy)
	
	print("Spawned ", type, " at ", spawn_pos)

func _on_enemy_died(enemy: Node) -> void:
	active_enemies.erase(enemy)
	GameEvents.enemy_killed.emit(enemy)
	
	print("Enemy died. Remaining: ", active_enemies.size())
	
	# Check if wave is complete
	_check_wave_complete()

func _check_wave_complete() -> void:
	if not can_spawn:
		return
	
	# Check if all enemies spawned and all are dead
	var total_remaining = 0
	for type in remaining_enemies:
		total_remaining += remaining_enemies[type]
	
	if total_remaining == 0 and active_enemies.size() == 0:
		_wave_complete()

func _wave_complete() -> void:
	print("Wave ", current_wave, " complete!")
	spawn_timer.stop()
	
	# Wait before next wave
	await get_tree().create_timer(wave_delay).timeout
	
	if can_spawn:
		_start_new_wave()

func _clear_all_enemies() -> void:
	for enemy in active_enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	active_enemies.clear()

func stop_spawning() -> void:
	can_spawn = false
	spawn_timer.stop()

