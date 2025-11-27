extends Control

## Game Over Screen

@onready var stats_label: Label = $VBoxContainer/StatsLabel
@onready var retry_button: Button = $VBoxContainer/RetryButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

func _ready() -> void:
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	
	# Listen for game over
	GameManager.game_over.connect(_on_game_over)

func _on_game_over(victory: bool) -> void:
	if not victory:
		show_screen()

func show_screen() -> void:
	visible = true
	_update_stats()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.play_sound("defeat")

func _update_stats() -> void:
	if stats_label:
		stats_label.text = "Kills: %d | Score: $%d" % [GameManager.kills, GameManager.score]

func _on_retry_pressed() -> void:
	get_tree().paused = false
	GameManager.start_game()
	visible = false
	InputManager.capture_mouse()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

