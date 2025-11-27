extends Node3D
class_name DesertWorld

## Desert World - Creates the desert environment with crashed plane, props, and traps

@export_group("World Settings")
@export var world_size: float = 100.0
@export var dune_height: float = 3.0
@export var dune_frequency: float = 0.05

@export_group("Props")
@export var rock_count: int = 30
@export var cactus_count: int = 20
@export var cargo_box_count: int = 15

@export_group("Traps")
@export var mine_count: int = 8

# References to spawned objects
var traps: Array[Node3D] = []
var props: Array[Node3D] = []

# Materials
var sand_material: StandardMaterial3D
var rock_material: StandardMaterial3D
var metal_material: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_create_ground()
	_create_crashed_plane()
	_create_rocks()
	_create_cacti()
	_create_cargo_boxes()
	_create_mines()
	_setup_environment()
	_setup_navigation()

func _create_materials() -> void:
	# Sand material
	sand_material = StandardMaterial3D.new()
	sand_material.albedo_color = Color(0.85, 0.7, 0.5)
	sand_material.roughness = 0.95
	sand_material.metallic = 0.0
	
	# Rock material
	rock_material = StandardMaterial3D.new()
	rock_material.albedo_color = Color(0.5, 0.45, 0.4)
	rock_material.roughness = 0.85
	rock_material.metallic = 0.1
	
	# Metal material (for plane)
	metal_material = StandardMaterial3D.new()
	metal_material.albedo_color = Color(0.6, 0.6, 0.55)
	metal_material.roughness = 0.4
	metal_material.metallic = 0.8

func _create_ground() -> void:
	# Create ground mesh with height variation
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = Vector2(world_size, world_size)
	plane_mesh.subdivide_width = 50
	plane_mesh.subdivide_depth = 50
	
	var ground = MeshInstance3D.new()
	ground.mesh = plane_mesh
	ground.material_override = sand_material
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
	
	# Tail section - broken off
	var tail = _create_box(Vector3(2, 4, 4), metal_material)
	tail.position = Vector3(-8, 2, 30)
	tail.rotation.x = deg_to_rad(20)
	tail.rotation.z = deg_to_rad(-40)
	plane_group.add_child(tail)
	
	# Cockpit area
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
	
	# Add interaction script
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
		# Give random pickup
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

func _create_rocks() -> void:
	for i in range(rock_count):
		var rock = _create_rock()
		rock.position = _get_random_position()
		rock.rotation.y = randf() * TAU
		rock.scale = Vector3.ONE * randf_range(0.5, 2.0)
		add_child(rock)
		props.append(rock)

func _create_rock() -> MeshInstance3D:
	var rock = MeshInstance3D.new()
	
	# Use icosphere for rock shape
	var mesh = SphereMesh.new()
	mesh.radius = randf_range(0.5, 1.5)
	mesh.height = mesh.radius * randf_range(1.2, 2.0)
	rock.mesh = mesh
	rock.material_override = rock_material
	rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	
	# Add collision
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = mesh.radius
	collision.shape = shape
	static_body.add_child(collision)
	rock.add_child(static_body)
	
	return rock

func _create_cacti() -> void:
	var cactus_material = StandardMaterial3D.new()
	cactus_material.albedo_color = Color(0.2, 0.5, 0.2)
	cactus_material.roughness = 0.8
	
	for i in range(cactus_count):
		var cactus = _create_cactus(cactus_material)
		cactus.position = _get_random_position()
		add_child(cactus)
		props.append(cactus)

func _create_cactus(material: Material) -> Node3D:
	var cactus = Node3D.new()
	
	# Main trunk
	var trunk = MeshInstance3D.new()
	var trunk_mesh = CylinderMesh.new()
	trunk_mesh.top_radius = 0.3
	trunk_mesh.bottom_radius = 0.4
	trunk_mesh.height = randf_range(2, 4)
	trunk.mesh = trunk_mesh
	trunk.material_override = material
	trunk.position.y = trunk_mesh.height / 2
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	cactus.add_child(trunk)
	
	# Arms
	if randf() > 0.3:
		var arm1 = MeshInstance3D.new()
		var arm_mesh = CylinderMesh.new()
		arm_mesh.top_radius = 0.2
		arm_mesh.bottom_radius = 0.25
		arm_mesh.height = 1.5
		arm1.mesh = arm_mesh
		arm1.material_override = material
		arm1.position = Vector3(0.5, trunk_mesh.height * 0.6, 0)
		arm1.rotation.z = deg_to_rad(-60)
		arm1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		cactus.add_child(arm1)
	
	# Collision
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var shape = CylinderShape3D.new()
	shape.radius = 0.4
	shape.height = trunk_mesh.height
	collision.shape = shape
	collision.position.y = trunk_mesh.height / 2
	static_body.add_child(collision)
	cactus.add_child(static_body)
	
	return cactus

func _create_cargo_boxes() -> void:
	var box_material = StandardMaterial3D.new()
	box_material.albedo_color = Color(0.4, 0.35, 0.25)
	box_material.roughness = 0.9
	
	# Scatter around the plane
	var plane_pos = Vector3(0, 0, 20)
	
	for i in range(cargo_box_count):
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
		props.append(box)

func _create_mines() -> void:
	for i in range(mine_count):
		var mine = _create_mine()
		mine.position = _get_random_position()
		mine.position.y = 0.1
		add_child(mine)
		traps.append(mine)

func _create_mine() -> Area3D:
	var mine = Area3D.new()
	mine.name = "Landmine"
	mine.add_to_group("trap")
	
	# Visual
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
	
	# Trigger
	var collision = CollisionShape3D.new()
	var shape = CylinderShape3D.new()
	shape.radius = 1.0
	shape.height = 0.5
	collision.shape = shape
	mine.add_child(collision)
	
	# Explosion behavior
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
	
	# Damage target
	if target.has_method(\"take_damage\"):
		target.take_damage(damage, global_position)
	
	# Visual explosion (simple flash for now)
	var flash = OmniLight3D.new()
	flash.light_color = Color(1, 0.6, 0.2)
	flash.light_energy = 5.0
	flash.omni_range = 8.0
	get_parent().add_child(flash)
	flash.global_position = global_position
	
	# Fade out
	var tween = create_tween()
	tween.tween_property(flash, \"light_energy\", 0.0, 0.3)
	tween.tween_callback(flash.queue_free)
	
	# Remove mine
	queue_free()
"""
	mine.set_script(script)
	
	return mine

func _setup_environment() -> void:
	# WorldEnvironment should be set up in the scene
	# This adds runtime modifications if needed
	pass

func _setup_navigation() -> void:
	# Find NavigationRegion3D and generate nav mesh
	await get_tree().process_frame  # Wait for scene to be ready
	
	var nav_region = get_tree().get_first_node_in_group("navigation")
	if not nav_region:
		nav_region = get_parent().get_node_or_null("NavigationRegion3D")
	
	if nav_region:
		var nav_mesh = NavigationMesh.new()
		nav_mesh.agent_radius = 0.5
		nav_mesh.agent_height = 2.0
		nav_mesh.cell_size = 0.5
		nav_mesh.cell_height = 0.25
		nav_mesh.region_min_size = Vector3(-50, -5, -50)
		nav_mesh.region_max_size = Vector3(50, 10, 50)
		
		# Create NavigationMeshInstance3D if it doesn't exist
		var nav_mesh_instance = nav_region.get_node_or_null("NavigationMeshInstance3D")
		if not nav_mesh_instance:
			nav_mesh_instance = NavigationMeshInstance3D.new()
			nav_mesh_instance.name = "NavigationMeshInstance3D"
			nav_region.add_child(nav_mesh_instance)
		
		nav_mesh_instance.navigation_mesh = nav_mesh
		
		# Bake navigation mesh
		call_deferred("_bake_navigation", nav_region)

func _bake_navigation(nav_region: NavigationRegion3D) -> void:
	# Navigation mesh will be baked automatically by Godot when scene is ready
	# Force a bake by setting the navigation mesh again
	var nav_mesh_instance = nav_region.get_node_or_null("NavigationMeshInstance3D")
	if nav_mesh_instance:
		# The mesh will auto-bake, but we can trigger it manually
		nav_mesh_instance.bake_navigation_mesh()

func _create_box(size: Vector3, material: Material) -> MeshInstance3D:
	var box = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	box.mesh = mesh
	box.material_override = material
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	
	# Collision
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

# ============ TRAP MANAGEMENT ============

func get_all_traps() -> Array[Node3D]:
	return traps

func reset_traps() -> void:
	# Remove old traps
	for trap in traps:
		if is_instance_valid(trap):
			trap.queue_free()
	traps.clear()
	
	# Create new ones
	_create_mines()
