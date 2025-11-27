extends Weapon
class_name Pistol

## Pistol - Starting weapon, reliable and accurate

func _ready() -> void:
	super._ready()
	
	weapon_name = "Pistol"
	damage = 25
	fire_rate = 0.3
	range = 50.0
	spread = 0.01
	automatic = false
	
	magazine_size = 12
	reserve_ammo = 60
	reload_time = 1.2
	
	recoil_amount = 0.08
	recoil_recovery = 8.0
	
	fire_sound = "pistol_fire"
