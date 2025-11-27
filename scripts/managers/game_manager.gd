extends Node

## GameManager - Handles game state, scoring, levels, and betting
## Autoloaded as singleton

signal game_started
signal game_over(victory: bool)
signal level_changed(level: int)
signal score_changed(score: int)
signal kills_changed(kills: int)
signal health_changed(health: int, max_health: int)
signal ammo_changed(current: int, reserve: int)
signal timer_changed(time_remaining: float)
signal enemy_killed(enemy_type: String)
signal boss_spawned
signal boss_defeated

# Game States
enum GameState { MENU, PLAYING, PAUSED, GAME_OVER, VICTORY, BOSS_BATTLE }

# Current state
var current_state: GameState = GameState.MENU
var current_level: int = 1
var max_level: int = 9  # 3 biomes x 3 levels each

# Player stats
var player_health: int = 100
var player_max_health: int = 100

# Scoring
var score: int = 0
var kills: int = 0
var total_kills: int = 0

# Betting system
var current_bet: int = 1
var player_balance: int = 10  # Starting money
var potential_winnings: int = 3

# Timer
var survival_time: float = 30.0
var time_remaining: float = 30.0
var timer_active: bool = false

# Level configuration - BOSS AT EVERY LEVEL!
var enemies_per_level: Dictionary = {
	1: {"grunt": 3, "runner": 0, "tank": 0, "boss": 1},
	2: {"grunt": 4, "runner": 2, "tank": 0, "boss": 1},
	3: {"grunt": 3, "runner": 2, "tank": 1, "boss": 1},
	4: {"grunt": 5, "runner": 3, "tank": 1, "boss": 1},
	5: {"grunt": 4, "runner": 4, "tank": 2, "boss": 1},
	6: {"grunt": 4, "runner": 4, "tank": 2, "boss": 1},
	7: {"grunt": 6, "runner": 5, "tank": 2, "boss": 1},
	8: {"grunt": 5, "runner": 6, "tank": 3, "boss": 1},
	9: {"grunt": 4, "runner": 5, "tank": 3, "boss": 1},  # Final boss
}

# Biomes based on level
var biomes: Dictionary = {
	1: "desert", 2: "desert", 3: "desert",
	4: "canyon", 5: "canyon", 6: "canyon",
	7: "ruins", 8: "ruins", 9: "ruins"
}

var enemies_alive: int = 0
var boss_active: bool = false
var has_key_item: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Don't auto-start - let main menu handle it
	# call_deferred("start_game")  # Commented out for menu system

func _process(delta: float) -> void:
	if timer_active and current_state == GameState.PLAYING:
		time_remaining -= delta
		timer_changed.emit(time_remaining)
		
		if time_remaining <= 0:
			_on_timer_complete()

# ============ GAME FLOW ============

func start_game() -> void:
	if player_balance < current_bet:
		push_warning("Not enough balance to bet!")
		return
	
	# Deduct bet
	player_balance -= current_bet
	
	# Reset stats
	player_health = player_max_health
	score = 0
	kills = 0
	time_remaining = survival_time
	timer_active = true
	has_key_item = false
	boss_active = false
	
	current_state = GameState.PLAYING
	game_started.emit()
	
	# Capture mouse immediately
	InputManager.capture_mouse()
	
	# Emit initial values
	health_changed.emit(player_health, player_max_health)
	score_changed.emit(score)
	kills_changed.emit(kills)
	timer_changed.emit(time_remaining)

func pause_game() -> void:
	if current_state == GameState.PLAYING:
		current_state = GameState.PAUSED
		get_tree().paused = true

func resume_game() -> void:
	if current_state == GameState.PAUSED:
		current_state = GameState.PLAYING
		get_tree().paused = false

func end_game(victory: bool) -> void:
	timer_active = false
	
	if victory:
		current_state = GameState.VICTORY
		player_balance += potential_winnings
		score += int(time_remaining * 10)  # Bonus for time left
	else:
		current_state = GameState.GAME_OVER
	
	game_over.emit(victory)

func next_level() -> void:
	if current_level < max_level:
		current_level += 1
		time_remaining = survival_time
		timer_active = true
		kills = 0
		has_key_item = false
		boss_active = false
		
		level_changed.emit(current_level)
	else:
		# Game complete!
		end_game(true)

func is_boss_level() -> bool:
	return current_level % 3 == 0

func get_current_biome() -> String:
	return biomes.get(current_level, "desert")

func get_enemy_config() -> Dictionary:
	var config = enemies_per_level.get(current_level, {"grunt": 5, "runner": 0, "tank": 0, "boss": 0})
	# Ensure all keys exist
	if not config.has("boss"):
		config["boss"] = 0
	return config

# ============ PLAYER STATS ============

func damage_player(amount: int) -> void:
	player_health = max(0, player_health - amount)
	health_changed.emit(player_health, player_max_health)
	
	if player_health <= 0:
		end_game(false)

func heal_player(amount: int) -> void:
	player_health = min(player_max_health, player_health + amount)
	health_changed.emit(player_health, player_max_health)

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)

func register_kill(enemy_type: String) -> void:
	kills += 1
	total_kills += 1
	kills_changed.emit(kills)
	enemy_killed.emit(enemy_type)
	
	# Score based on enemy type
	var points = {
		"grunt": 100,
		"runner": 150,
		"tank": 300,
		"boss": 1000
	}
	add_score(points.get(enemy_type, 100))

func collect_key_item() -> void:
	has_key_item = true
	add_score(500)

# ============ ENEMY TRACKING ============

func register_enemy() -> void:
	enemies_alive += 1

func unregister_enemy() -> void:
	enemies_alive -= 1
	if enemies_alive <= 0 and not boss_active:
		if is_boss_level():
			spawn_boss()
		else:
			_check_level_complete()

func spawn_boss() -> void:
	boss_active = true
	boss_spawned.emit()

func defeat_boss() -> void:
	boss_active = false
	boss_defeated.emit()
	_check_level_complete()

func _check_level_complete() -> void:
	if enemies_alive <= 0 and not boss_active:
		# Level complete!
		_show_level_complete()

func _show_level_complete() -> void:
	# Show level complete screen
	var level_complete = get_tree().get_first_node_in_group("level_complete")
	if level_complete and level_complete.has_method("show_screen"):
		level_complete.show_screen()
	else:
		# Fallback: auto-advance after delay
		await get_tree().create_timer(2.0).timeout
		next_level()

func _on_timer_complete() -> void:
	timer_active = false
	if enemies_alive <= 0:
		end_game(true)
	else:
		# Survived but didn't kill all enemies - partial win
		end_game(true)

# ============ BETTING ============

func set_bet(amount: int) -> void:
	current_bet = clamp(amount, 1, player_balance)
	potential_winnings = current_bet * 3

func get_balance() -> int:
	return player_balance

# ============ SAVE/LOAD ============

func save_progress() -> void:
	var save_data = {
		"balance": player_balance,
		"total_kills": total_kills,
		"highest_level": current_level
	}
	var file = FileAccess.open("user://save.dat", FileAccess.WRITE)
	if file:
		file.store_var(save_data)

func load_progress() -> void:
	if FileAccess.file_exists("user://save.dat"):
		var file = FileAccess.open("user://save.dat", FileAccess.READ)
		if file:
			var save_data = file.get_var()
			player_balance = save_data.get("balance", 10)
			total_kills = save_data.get("total_kills", 0)
