extends Weapon
class_name Shotgun

## Shotgun - High damage, spread shot, devastating at close range

@export var pellet_count: int = 8
@export var pellet_spread: float = 0.1

func _ready() -> void:
	super._ready()
	
	weapon_name = "Shotgun"
	damage = 15  # Per pellet
	fire_rate = 0.8
	range = 25.0
	spread = 0.0  # Handled by pellets
	automatic = false
	
	magazine_size = 6
	reserve_ammo = 30
	reload_time = 2.5
	
	recoil_amount = 0.15
	recoil_recovery = 4.0
	
	fire_sound = "shotgun_fire"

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
	
	# Fire multiple pellets
	_fire_pellets()
	
	fired.emit()
	ammo_changed.emit(current_ammo, reserve_ammo)
	
	if current_ammo <= 0 and reserve_ammo > 0:
		reload()

func _fire_pellets() -> void:
	var camera = get_viewport().get_camera_3d()
	if not camera:
		return
	
	var origin = camera.global_position
	var base_direction = -camera.global_transform.basis.z
	
	var space_state = get_world_3d().direct_space_state
	var player = get_parent().get_parent().get_parent()  # WeaponHolder -> Camera -> Head -> Player
	
	for i in range(pellet_count):
		# Add spread
		var spread_dir = base_direction
		spread_dir.x += randf_range(-pellet_spread, pellet_spread)
		spread_dir.y += randf_range(-pellet_spread, pellet_spread)
		spread_dir.z += randf_range(-pellet_spread, pellet_spread)
		spread_dir = spread_dir.normalized()
		
		# Raycast
		var query = PhysicsRayQueryParameters3D.create(
			origin,
			origin + spread_dir * range,
			0xFFFFFFFF,
			[player] if player else []
		)
		
		var result = space_state.intersect_ray(query)
		if result:
			_handle_hit(result)
