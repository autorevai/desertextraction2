extends Weapon
class_name AssaultRifle

## Assault Rifle - Automatic fire, medium damage, good range

func _ready() -> void:
	super._ready()
	
	weapon_name = "Assault Rifle"
	damage = 18
	fire_rate = 0.1  # Fast fire rate
	range = 75.0
	spread = 0.02
	automatic = true  # Hold to fire
	
	magazine_size = 30
	reserve_ammo = 120
	reload_time = 2.0
	
	recoil_amount = 0.03
	recoil_recovery = 12.0
	
	fire_sound = "rifle_fire"

# Add spread that increases while firing
var sustained_fire_spread: float = 0.0
var max_sustained_spread: float = 0.08

func shoot(raycast_result: Dictionary) -> void:
	# Increase spread while firing
	sustained_fire_spread = min(sustained_fire_spread + 0.005, max_sustained_spread)
	
	# Apply extra spread to shot
	if raycast_result:
		# Modify hit based on spread
		pass
	
	super.shoot(raycast_result)

func _process(delta: float) -> void:
	super._process(delta)
	
	# Recover spread when not firing
	if time_since_shot > fire_rate * 2:
		sustained_fire_spread = lerp(sustained_fire_spread, 0.0, delta * 5.0)

func _calculate_damage(result: Dictionary) -> int:
	# Damage falloff at range
	var distance = result.position.distance_to(get_viewport().get_camera_3d().global_position)
	var falloff = 1.0 - (distance / range) * 0.3
	return int(damage * falloff)
