extends Control

## Victory Screen

@onready var stats_label: Label = $VBoxContainer/StatsLabel
@onready var menu_button: Button = $VBoxContainer/MenuButton
@onready var quit_button: Button = $VBoxContainer/QuitButton

func _ready() -> void:
	menu_button.pressed.connect(_on_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# Listen for victory
	GameManager.game_over.connect(_on_game_over)

func _on_game_over(victory: bool) -> void:
	if victory:
		show_screen()

func show_screen() -> void:
	visible = true
	_update_stats()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.play_sound("victory")

func _update_stats() -> void:
	if stats_label:
		stats_label.text = "Final Score: $%d\nTotal Kills: %d\nBalance: $%d" % [
			GameManager.score,
			GameManager.total_kills,
			GameManager.player_balance
		]

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

