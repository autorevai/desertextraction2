extends Node
class_name ObjectPool

# ObjectPool - Reusable object pooling system
# Ported from: ShooterForceOne/src/game/ObjectPool.js
# Reference: GAME_DEV_CONTEXT.md - Object Pooling Pattern

var pool: Array = []
var active: Array = []
var create_func: Callable
var reset_func: Callable
var pool_size: int

func _init(create_callback: Callable, reset_callback: Callable, initial_size: int = 10):
	create_func = create_callback
	reset_func = reset_callback
	pool_size = initial_size
	
	# Pre-create objects
	for i in range(initial_size):
		var obj = create_func.call()
		pool.append(obj)
	
	print("ObjectPool initialized with ", pool.size(), " objects")

func acquire(args: Array = []):
	var obj
	
	if pool.size() > 0:
		# Reuse from pool
		obj = pool.pop_back()
	else:
		# Create new if pool exhausted
		obj = create_func.call()
		print("ObjectPool expanded - creating new object")
	
	# Reset object with args
	if args.size() > 0:
		reset_func.call(obj, args)
	
	active.append(obj)
	return obj

func release(obj) -> void:
	var index = active.find(obj)
	if index != -1:
		active.remove_at(index)
		pool.append(obj)

func clear() -> void:
	# Return all active objects to pool
	for obj in active:
		pool.append(obj)
	active.clear()

func get_active() -> Array:
	return active.duplicate()

func get_stats() -> Dictionary:
	return {
		"pool_size": pool.size(),
		"active_count": active.size(),
		"total": pool.size() + active.size()
	}

