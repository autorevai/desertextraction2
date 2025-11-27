extends Enemy
class_name BossEnemy

## Boss Enemy - Large enemy with special attack patterns

signal phase_changed(phase: int)

enum BossPhase { PHASE_1, PHASE_2, PHASE_3 }

@export_group("Boss Settings")
@export var charge_speed: float = 12.0
@export var charge_damage: int = 50
@export var ground_slam_radius: float = 5.0
@export var ground_slam_damage: int = 30
@export var summon_count: int = 2

var current_phase: BossPhase = BossPhase.PHASE_1
var is_charging: bool = false
var charge_target: Vector3
var special_attack_cooldown: float = 5.0
var can_special_attack: bool = true

func _ready() -> void:
	enemy_type = EnemyType.BOSS
	super._ready()
	
	# Boss specific stats
	max_health = 500
	current_health = max_health
	move_speed = 4.0
	attack_damage = 40
	attack_range = 6.0  # Increased for 3x size
	detection_range = 50.0
	
	# Boss is already 3x scaled in scene, but ensure it's visible
	# Add visual effects to make boss stand out
	_add_boss_effects()
	
	# Announce boss
	GameManager.spawn_boss()
	AudioManager.play_sound("boss_roar")
	
	# Add pulsing glow effect
	_add_boss_glow()

func _add_boss_effects() -> void:
	# Add a pulsing light to make boss stand out
	var glow_light = OmniLight3D.new()
	glow_light.name = "BossGlow"
	glow_light.light_color = Color(1, 0.3, 0.3, 1)
	glow_light.light_energy = 2.0
	glow_light.omni_range = 10.0
	glow_light.position = Vector3(0, 2, 0)
	add_child(glow_light)
	
	# Pulse animation
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(glow_light, "light_energy", 3.0, 1.0)
	tween.tween_property(glow_light, "light_energy", 1.5, 1.0)

func _add_boss_glow() -> void:
	# Additional visual effect
	if has_node("Model"):
		var model = get_node("Model")
		# Add emission to make boss glow
		# This will be handled by material if available

func _physics_process(delta: float) -> void:
	if current_state == EnemyState.DEAD:
		return
	
	# Check phase transitions
	_check_phase_transition()
	
	# Handle charging
	if is_charging:
		_handle_charge(delta)
		move_and_slide()
		return
	
	# Normal AI
	super._physics_process(delta)
	
	# Special attacks
	if can_special_attack and target and current_state == EnemyState.ATTACK:
		_try_special_attack()

func _check_phase_transition() -> void:
	var health_percent = float(current_health) / float(max_health)
	
	var new_phase = current_phase
	if health_percent <= 0.3:
		new_phase = BossPhase.PHASE_3
	elif health_percent <= 0.6:
		new_phase = BossPhase.PHASE_2
	
	if new_phase != current_phase:
		current_phase = new_phase
		_on_phase_change()
		phase_changed.emit(current_phase)

func _on_phase_change() -> void:
	match current_phase:
		BossPhase.PHASE_2:
			# Enrage - faster attacks
			attack_cooldown *= 0.7
			move_speed *= 1.2
			AudioManager.play_sound("boss_roar")
		BossPhase.PHASE_3:
			# Desperate - very aggressive
			attack_cooldown *= 0.5
			move_speed *= 1.3
			attack_damage = int(attack_damage * 1.5)
			AudioManager.play_sound("boss_roar")

func _try_special_attack() -> void:
	if not can_special_attack:
		return
	
	var attack_choice = randi() % 3
	
	match attack_choice:
		0:
			_start_charge_attack()
		1:
			_ground_slam()
		2:
			if current_phase >= BossPhase.PHASE_2:
				_summon_minions()
			else:
				_start_charge_attack()
	
	can_special_attack = false
	_reset_special_cooldown()

func _reset_special_cooldown() -> void:
	var cooldown = special_attack_cooldown
	if current_phase == BossPhase.PHASE_2:
		cooldown *= 0.8
	elif current_phase == BossPhase.PHASE_3:
		cooldown *= 0.6
	
	await get_tree().create_timer(cooldown).timeout
	can_special_attack = true

# ============ CHARGE ATTACK ============

func _start_charge_attack() -> void:
	if not target:
		return
	
	is_charging = true
	charge_target = target.global_position
	
	# Wind up
	AudioManager.play_sound_3d("boss_roar", global_position)
	
	# Brief pause before charge
	velocity = Vector3.ZERO
	await get_tree().create_timer(0.5).timeout
	
	if current_state == EnemyState.DEAD:
		is_charging = false
		return

func _handle_charge(delta: float) -> void:
	var direction = (charge_target - global_position).normalized()
	direction.y = 0
	
	velocity.x = direction.x * charge_speed
	velocity.z = direction.z * charge_speed
	
	# Face charge direction
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	
	# Check if reached target or hit something
	var distance = global_position.distance_to(charge_target)
	if distance < 1.0 or _hit_wall():
		_end_charge()

func _hit_wall() -> bool:
	# Check if we hit a wall during charge
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and not collider.is_in_group("player"):
			return true
	return false

func _end_charge() -> void:
	is_charging = false
	velocity = Vector3.ZERO
	
	# Damage player if close
	if target:
		var distance = global_position.distance_to(target.global_position)
		if distance < attack_range and target.has_method("take_damage"):
			target.take_damage(charge_damage, global_position)
	
	# Recovery time
	current_state = EnemyState.STAGGER
	await get_tree().create_timer(1.0).timeout
	current_state = EnemyState.CHASE

# ============ GROUND SLAM ============

func _ground_slam() -> void:
	# Jump up
	velocity.y = 8.0
	
	await get_tree().create_timer(0.5).timeout
	
	# Slam down
	velocity.y = -20.0
	
	# Wait until on floor
	while not is_on_floor():
		await get_tree().process_frame
	
	# Impact!
	_create_slam_effect()
	AudioManager.play_sound_3d("explosion", global_position)
	
	# Damage nearby player
	if target:
		var distance = global_position.distance_to(target.global_position)
		if distance < ground_slam_radius and target.has_method("take_damage"):
			var damage_falloff = 1.0 - (distance / ground_slam_radius)
			target.take_damage(int(ground_slam_damage * damage_falloff), global_position)

func _create_slam_effect() -> void:
	# Spawn shockwave particles
	# TODO: Add particle system
	pass

# ============ SUMMON MINIONS ============

func _summon_minions() -> void:
	AudioManager.play_sound("boss_roar")
	
	# Spawn grunt enemies nearby
	var enemy_scene = load("res://scenes/enemies/grunt.tscn")
	if not enemy_scene:
		return
	
	for i in range(summon_count):
		var spawn_offset = Vector3(
			randf_range(-5, 5),
			0,
			randf_range(-5, 5)
		)
		
		var enemy = enemy_scene.instantiate()
		enemy.global_position = global_position + spawn_offset
		get_parent().add_child(enemy)

# ============ DEATH ============

func die() -> void:
	GameManager.defeat_boss()
	GameManager.register_kill("BOSS")
	
	# Epic death sequence
	AudioManager.play_sound("boss_roar")
	
	# Slow motion effect
	Engine.time_scale = 0.3
	await get_tree().create_timer(0.5).timeout
	Engine.time_scale = 1.0
	
	super.die()
