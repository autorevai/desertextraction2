extends Node3D
class_name Weapon

## Base Weapon class - extend for specific weapons

signal ammo_changed(current: int, reserve: int)
signal fired
signal reloaded
signal empty

@export_group("Weapon Stats")
@export var weapon_name: String = "Weapon"
@export var damage: int = 25
@export var fire_rate: float = 0.2  # Seconds between shots
@export var range: float = 100.0
@export var spread: float = 0.0  # Accuracy (0 = perfect)
@export var automatic: bool = false

@export_group("Ammo")
@export var magazine_size: int = 12
@export var reserve_ammo: int = 60
@export var reload_time: float = 1.5

@export_group("Recoil")
@export var recoil_amount: float = 0.05
@export var recoil_recovery: float = 5.0

@export_group("Audio")
@export var fire_sound: String = "pistol_fire"
@export var reload_sound: String = "reload"
@export var empty_sound: String = "empty_clip"

# Node references (set these in extending classes)
@onready var muzzle_flash: GPUParticles3D = $MuzzleFlash if has_node("MuzzleFlash") else null
@onready var animation_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null

# State
var current_ammo: int
var can_fire: bool = true
var is_reloading: bool = false
var time_since_shot: float = 0.0
var current_recoil: float = 0.0

func _ready() -> void:
	current_ammo = magazine_size
	# Emit initial ammo state
	call_deferred("ammo_changed.emit", current_ammo, reserve_ammo)

func _process(delta: float) -> void:
	# Fire rate timer
	time_since_shot += delta
	
	# Recoil recovery
	if current_recoil > 0:
		current_recoil = lerp(current_recoil, 0.0, recoil_recovery * delta)

func can_shoot() -> bool:
	if is_reloading:
		return false
	if current_ammo <= 0:
		if time_since_shot >= fire_rate:
			AudioManager.play_sound(empty_sound)
			time_since_shot = 0.0
		return false
	if time_since_shot < fire_rate:
		return false
	# For automatic weapons, check if action is pressed
	# For semi-auto, check if just pressed
	if automatic:
		if not Input.is_action_pressed("shoot"):
			return false
	else:
		if not Input.is_action_just_pressed("shoot"):
			return false
	return true

func shoot(raycast_result: Dictionary) -> void:
	if not can_shoot():
		return
	
	current_ammo -= 1
	time_since_shot = 0.0
	
	# Visual effects
	_play_muzzle_flash()
	_play_fire_animation()
	
	# Sound
	AudioManager.play_sound(fire_sound, 0.0, randf_range(0.95, 1.05))
	
	# Recoil
	current_recoil += recoil_amount
	_apply_recoil()
	
	# Handle hit
	if raycast_result:
		_handle_hit(raycast_result)
	
	fired.emit()
	ammo_changed.emit(current_ammo, reserve_ammo)
	
	# Auto reload when empty
	if current_ammo <= 0 and reserve_ammo > 0:
		reload()

func _handle_hit(result: Dictionary) -> void:
	var hit_point = result.position
	var hit_normal = result.normal
	var collider = result.collider
	
	# Spawn impact effect
	_spawn_impact(hit_point, hit_normal)
	
	# Damage enemy
	if collider.has_method("take_damage"):
		var actual_damage = _calculate_damage(result)
		collider.take_damage(actual_damage, hit_point)

func _calculate_damage(result: Dictionary) -> int:
	# Override in subclass for headshots, falloff, etc.
	return damage

func _spawn_impact(position: Vector3, normal: Vector3) -> void:
	# Create impact effect
	AudioManager.play_sound_3d("bullet_impact", position)
	
	# Spawn decal/particles here
	# For now, just a debug indicator
	pass

func _play_muzzle_flash() -> void:
	if muzzle_flash:
		muzzle_flash.restart()
		muzzle_flash.emitting = true

func _play_fire_animation() -> void:
	if animation_player and animation_player.has_animation("fire"):
		animation_player.stop()
		animation_player.play("fire")

func _apply_recoil() -> void:
	# Visual recoil on weapon model
	var tween = create_tween()
	tween.tween_property(self, "rotation:x", rotation.x - recoil_amount, 0.05)
	tween.tween_property(self, "rotation:x", rotation.x, 0.1)

func reload() -> void:
	if is_reloading or current_ammo >= magazine_size or reserve_ammo <= 0:
		return
	
	is_reloading = true
	AudioManager.play_sound(reload_sound)
	
	if animation_player and animation_player.has_animation("reload"):
		animation_player.play("reload")
	
	# Wait for reload
	await get_tree().create_timer(reload_time).timeout
	
	# Calculate ammo to add
	var ammo_needed = magazine_size - current_ammo
	var ammo_to_add = min(ammo_needed, reserve_ammo)
	
	current_ammo += ammo_to_add
	reserve_ammo -= ammo_to_add
	
	is_reloading = false
	reloaded.emit()
	ammo_changed.emit(current_ammo, reserve_ammo)

func equip() -> void:
	if animation_player and animation_player.has_animation("equip"):
		animation_player.play("equip")
	ammo_changed.emit(current_ammo, reserve_ammo)

func unequip() -> void:
	if animation_player and animation_player.has_animation("unequip"):
		animation_player.play("unequip")

func add_ammo(amount: int) -> void:
	reserve_ammo += amount
	ammo_changed.emit(current_ammo, reserve_ammo)
