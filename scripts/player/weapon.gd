extends Node3D
class_name Weapon

# Weapon - Raycast weapon system with ammo management
# Ported from: ShooterForceOne/src/game/Weapon.js

# Weapon stats
var damage: float = 25.0
var fire_rate: float = 0.15  # seconds between shots
var max_ammo: int = 30
var current_ammo: int = 30
var reload_time: float = 1.5
var range: float = 100.0

# State
var can_shoot: bool = true
var is_reloading: bool = false
var last_shot_time: float = 0.0

# Nodes
var camera: Camera3D
var muzzle_flash: Node3D
var raycast: RayCast3D

func _ready():
	# Get camera reference (parent should be Camera3D/WeaponMount)
	camera = get_parent().get_parent() as Camera3D
	
	# Setup raycast
	raycast = RayCast3D.new()
	raycast.enabled = false
	raycast.collision_mask = 0b00000101  # Hit world (layer 1) and enemies (layer 3)
	add_child(raycast)
	
	print("Weapon initialized - Ammo: ", current_ammo, "/", max_ammo)

func shoot() -> Dictionary:
	if not can_shoot or is_reloading or current_ammo <= 0:
		if current_ammo <= 0 and not is_reloading:
			reload()
		return {}
	
	var now = Time.get_ticks_msec() / 1000.0
	if now - last_shot_time < fire_rate:
		return {}
	
	last_shot_time = now
	current_ammo -= 1
	
	# Emit event
	GameEvents.weapon_fired.emit()
	
	# Perform raycast
	var space_state = get_world_3d().direct_space_state
	var from = camera.global_position
	var to = from + (-camera.global_transform.basis.z * range)
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 0b00000101
	var result = space_state.intersect_ray(query)
	
	# Muzzle flash effect
	show_muzzle_flash()
	
	return result

func reload():
	if is_reloading or current_ammo == max_ammo:
		return
	
	is_reloading = true
	GameEvents.weapon_reloaded.emit()
	
	print("Reloading...")
	
	# Wait for reload time
	await get_tree().create_timer(reload_time).timeout
	
	current_ammo = max_ammo
	is_reloading = false
	
	print("Reload complete! Ammo: ", current_ammo, "/", max_ammo)

func show_muzzle_flash():
	# Spawn muzzle flash effect
	var muzzle_flash_scene = load("res://scenes/effects/muzzle_flash.tscn")
	if muzzle_flash_scene:
		var flash = muzzle_flash_scene.instantiate()
		add_child(flash)
		flash.global_position = global_position
		flash.global_rotation = global_rotation
		
		# Auto-cleanup after timer
		if flash.has_node("Timer"):
			flash.get_node("Timer").timeout.connect(func(): flash.queue_free())
		
		# Start particles
		if flash.has_node("Particles"):
			flash.get_node("Particles").emitting = true

func reset():
	current_ammo = max_ammo
	is_reloading = false
	can_shoot = true
	last_shot_time = 0.0

