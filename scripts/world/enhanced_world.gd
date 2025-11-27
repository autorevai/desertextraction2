extends Node3D
class_name EnhancedWorld

## Enhanced World Generator - Uses real nature assets and biome system

@export_group("World Settings")
@export var world_size: float = 100.0

# Biome system
var biome_system: BiomeSystem
var current_biome: BiomeSystem.BiomeType
var biome_config: Dictionary

# References
var nature_objects: Array[Node3D] = []
var traps: Array[Node3D] = []

# Preloaded models (will be loaded dynamically)
var model_cache: Dictionary = {}

func _ready() -> void:
	# Get current level from GameManager
	var level = 1
	if GameManager:
		level = GameManager.current_level
	
	# Initialize biome system
	biome_system = BiomeSystem.new()
	add_child(biome_system)  # Add to scene tree
	current_biome = biome_system.get_biome_for_level(level)
	biome_config = biome_system.get_biome_config(current_biome)
	
	print("Generating world for Level ", level, " - Biome: ", biome_system.get_biome_name(current_biome))
	
	# Generate world
	_create_ground()
	_create_crashed_plane()
	_populate_nature()
	_create_cargo_boxes()
	_create_mines()
	_setup_environment()
	_setup_navigation()

func _create_ground() -> void:
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = Vector2(world_size, world_size)
	plane_mesh.subdivide_width = 50
	plane_mesh.subdivide_depth = 50
	
	var ground = MeshInstance3D.new()
	ground.mesh = plane_mesh
	
	# Use biome ground color
	var ground_material = StandardMaterial3D.new()
	ground_material.albedo_color = biome_config.get("ground_color", Color(0.5, 0.5, 0.5))
	ground_material.roughness = 0.95
	ground_material.metallic = 0.0
	ground.material_override = ground_material
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)
	
	# Add collision
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(world_size, 0.1, world_size)
	collision.shape = shape
	collision.position.y = -0.05
	static_body.add_child(collision)
	ground.add_child(static_body)

func _create_crashed_plane() -> void:
	var plane_group = Node3D.new()
	plane_group.name = "CrashedPlane"
	
	# Main fuselage
	var metal_material = StandardMaterial3D.new()
	metal_material.albedo_color = Color(0.6, 0.6, 0.55)
	metal_material.roughness = 0.4
	metal_material.metallic = 0.8
	
	var fuselage = _create_box(Vector3(5, 3, 15), metal_material)
	fuselage.position = Vector3(0, 1.5, 20)
	fuselage.rotation.z = deg_to_rad(-15)
	fuselage.rotation.y = deg_to_rad(25)
	plane_group.add_child(fuselage)
	
	# Broken wing (left)
	var wing_left = _create_box(Vector3(8, 0.3, 3), metal_material)
	wing_left.position = Vector3(-6, 1, 22)
	wing_left.rotation.z = deg_to_rad(-30)
	plane_group.add_child(wing_left)
	
	# Broken wing (right) - detached
	var wing_right = _create_box(Vector3(6, 0.3, 2.5), metal_material)
	wing_right.position = Vector3(10, 0.5, 15)
	wing_right.rotation.y = deg_to_rad(45)
	plane_group.add_child(wing_right)
	
	# Tail section
	var tail = _create_box(Vector3(2, 4, 4), metal_material)
	tail.position = Vector3(-8, 2, 30)
	tail.rotation.x = deg_to_rad(20)
	tail.rotation.z = deg_to_rad(-40)
	plane_group.add_child(tail)
	
	# Cockpit
	var cockpit = _create_box(Vector3(3, 2, 4), metal_material)
	cockpit.position = Vector3(1, 2, 12)
	cockpit.rotation.z = deg_to_rad(-10)
	plane_group.add_child(cockpit)
	
	# Cargo door (entrance trigger)
	var cargo_door = Area3D.new()
	cargo_door.name = "CargoDoor"
	var door_collision = CollisionShape3D.new()
	var door_shape = BoxShape3D.new()
	door_shape.size = Vector3(3, 2, 1)
	door_collision.shape = door_shape
	cargo_door.add_child(door_collision)
	cargo_door.position = Vector3(-2.5, 1, 27)
	cargo_door.add_to_group("interactable")
	
	# Interaction script
	var door_script = GDScript.new()
	door_script.source_code = """
extends Area3D

signal player_entered

var player_inside: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group(\"player\"):
		player_inside = true

func _on_body_exited(body):
	if body.is_in_group(\"player\"):
		player_inside = false

func interact(player):
	if player_inside:
		var pickup_type = randi() % 3
		match pickup_type:
			0:
				player.heal(30)
				print(\"Found health pack!\")
			1:
				if player.current_weapon:
					player.current_weapon.add_ammo(30)
				print(\"Found ammo!\")
			2:
				GameManager.collect_key_item()
				print(\"Found the key item!\")
		AudioManager.play_sound(\"pickup\")
"""
	cargo_door.set_script(door_script)
	plane_group.add_child(cargo_door)
	
	add_child(plane_group)

func _populate_nature() -> void:
	# Trees
	_spawn_models(biome_config.get("trees", []), biome_config.get("tree_count", 0), "trees")
	
	# Rocks
	_spawn_models(biome_config.get("rocks", []), biome_config.get("rock_count", 0), "rocks")
	
	# Plants
	_spawn_models(biome_config.get("plants", []), biome_config.get("plant_count", 0), "plants")
	
	# Grass
	_spawn_models(biome_config.get("grass", []), biome_config.get("grass_count", 0), "grass", 0.3)
	
	# Flowers
	_spawn_models(biome_config.get("flowers", []), biome_config.get("flower_count", 0), "flowers", 0.2)
	
	# Mushrooms
	_spawn_models(biome_config.get("mushrooms", []), biome_config.get("mushroom_count", 0), "mushrooms", 0.15)
	
	# Pebbles
	_spawn_models(biome_config.get("pebbles", []), biome_config.get("pebble_count", 0), "pebbles", 0.1)

func _spawn_models(model_names: Array, count: int, category: String, scale_range: float = 1.0) -> void:
	if model_names.is_empty() or count <= 0:
		return
	
	var container = Node3D.new()
	container.name = category.capitalize()
	add_child(container)
	
	for i in range(count):
		var model_name = model_names[randi() % model_names.size()]
		var model_path = "res://assets/models/nature/" + model_name + ".gltf"
		
		# Load model
		var model_scene = _load_model(model_path)
		if not model_scene:
			continue
		
		var instance = model_scene.instantiate()
		if not instance:
			continue
		
		# Position
		var pos = _get_random_position()
		instance.global_position = pos
		
		# Rotation
		instance.rotation.y = randf() * TAU
		
		# Scale variation
		var base_scale = randf_range(0.8, 1.2) * scale_range
		instance.scale = Vector3.ONE * base_scale
		
		# Add collision if needed (for trees and large rocks)
		if category == "trees" or (category == "rocks" and base_scale > 0.5):
			_add_collision_to_model(instance)
		
		container.add_child(instance)
		nature_objects.append(instance)

func _load_model(path: String) -> PackedScene:
	# Check cache
	if model_cache.has(path):
		return model_cache[path]
	
	# Load model
	if not ResourceLoader.exists(path):
		push_warning("Model not found: " + path)
		return null
	
	var scene = load(path) as PackedScene
	if scene:
		model_cache[path] = scene
		return scene
	
	return null

func _add_collision_to_model(instance: Node3D) -> void:
	# Find MeshInstance3D in the model
	var mesh_instance = _find_mesh_instance(instance)
	if not mesh_instance:
		return
	
	# Create collision shape
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	
	# Use bounding box for collision
	var aabb = mesh_instance.get_aabb()
	var shape = BoxShape3D.new()
	shape.size = aabb.size
	collision.shape = shape
	collision.position = aabb.get_center()
	
	static_body.add_child(collision)
	instance.add_child(static_body)

func _find_mesh_instance(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node
	
	for child in node.get_children():
		var result = _find_mesh_instance(child)
		if result:
			return result
	
	return null

func _create_cargo_boxes() -> void:
	var box_material = StandardMaterial3D.new()
	box_material.albedo_color = Color(0.4, 0.35, 0.25)
	box_material.roughness = 0.9
	
	var plane_pos = Vector3(0, 0, 20)
	
	for i in range(15):
		var box = _create_box(
			Vector3(randf_range(0.8, 1.5), randf_range(0.6, 1.2), randf_range(0.8, 1.5)),
			box_material
		)
		box.position = plane_pos + Vector3(
			randf_range(-15, 15),
			0,
			randf_range(-10, 20)
		)
		box.position.y = box.scale.y / 2
		box.rotation.y = randf() * TAU
		add_child(box)

func _create_mines() -> void:
	for i in range(8):
		var mine = _create_mine()
		mine.position = _get_random_position()
		mine.position.y = 0.1
		add_child(mine)
		traps.append(mine)

func _create_mine() -> Area3D:
	var mine = Area3D.new()
	mine.name = "Landmine"
	mine.add_to_group("trap")
	
	var mesh = MeshInstance3D.new()
	var mine_mesh = CylinderMesh.new()
	mine_mesh.top_radius = 0.3
	mine_mesh.bottom_radius = 0.35
	mine_mesh.height = 0.1
	mesh.mesh = mine_mesh
	
	var mine_mat = StandardMaterial3D.new()
	mine_mat.albedo_color = Color(0.3, 0.3, 0.25)
	mine_mat.metallic = 0.5
	mine_mat.roughness = 0.6
	mesh.material_override = mine_mat
	mine.add_child(mesh)
	
	var collision = CollisionShape3D.new()
	var shape = CylinderShape3D.new()
	shape.radius = 1.0
	shape.height = 0.5
	collision.shape = shape
	mine.add_child(collision)
	
	var script = GDScript.new()
	script.source_code = """
extends Area3D

var triggered: bool = false
var damage: int = 50

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if triggered:
		return
	if body.is_in_group(\"player\") or body.is_in_group(\"enemy\"):
		triggered = true
		explode(body)

func explode(target):
	AudioManager.play_sound_3d(\"explosion\", global_position)
	
	if target.has_method(\"take_damage\"):
		target.take_damage(damage, global_position)
	
	var flash = OmniLight3D.new()
	flash.light_color = Color(1, 0.6, 0.2)
	flash.light_energy = 5.0
	flash.omni_range = 8.0
	get_parent().add_child(flash)
	flash.global_position = global_position
	
	var tween = create_tween()
	tween.tween_property(flash, \"light_energy\", 0.0, 0.3)
	tween.tween_callback(flash.queue_free)
	
	queue_free()
"""
	mine.set_script(script)
	
	return mine

func _setup_environment() -> void:
	# Environment setup based on biome atmosphere
	var atmosphere = biome_config.get("atmosphere", "normal")
	
	# Adjust fog, lighting, etc. based on biome
	# This can be expanded with actual environment settings

func _setup_navigation() -> void:
	await get_tree().process_frame
	
	var nav_region = get_tree().get_first_node_in_group("navigation")
	if not nav_region:
		nav_region = get_parent().get_node_or_null("NavigationRegion3D")
	
	if nav_region:
		# NavigationMeshInstance3D already exists in the scene
		# Just configure the navigation mesh
		var nav_mesh_instance = nav_region.get_node_or_null("NavigationMeshInstance3D")
		
		if nav_mesh_instance:
			# Get or create navigation mesh
			var nav_mesh = nav_mesh_instance.navigation_mesh
			if not nav_mesh:
				nav_mesh = NavigationMesh.new()
				nav_mesh_instance.navigation_mesh = nav_mesh
			
			# Configure navigation mesh
			nav_mesh.agent_radius = 0.5
			nav_mesh.agent_height = 2.0
			nav_mesh.cell_size = 0.5
			nav_mesh.cell_height = 0.25
			nav_mesh.region_min_size = Vector3(-50, -5, -50)
			nav_mesh.region_max_size = Vector3(50, 10, 50)
			
			# Navigation mesh will auto-bake when set
			# Force update
			nav_mesh_instance.navigation_mesh = nav_mesh
		else:
			push_warning("NavigationMeshInstance3D not found in NavigationRegion3D")

func _create_box(size: Vector3, material: Material) -> MeshInstance3D:
	var box = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	box.mesh = mesh
	box.material_override = material
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	static_body.add_child(collision)
	box.add_child(static_body)
	
	return box

func _get_random_position() -> Vector3:
	var half_size = world_size / 2 - 5
	return Vector3(
		randf_range(-half_size, half_size),
		0,
		randf_range(-half_size, half_size)
	)

func get_all_traps() -> Array[Node3D]:
	return traps

func reset_traps() -> void:
	for trap in traps:
		if is_instance_valid(trap):
			trap.queue_free()
	traps.clear()
	_create_mines()
