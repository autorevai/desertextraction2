extends Control

## Level Complete Screen

@onready var stats_label: Label = $VBoxContainer/StatsLabel
@onready var next_button: Button = $VBoxContainer/NextLevelButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

func _ready() -> void:
	next_button.pressed.connect(_on_next_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func show_screen() -> void:
	visible = true
	_update_stats()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _update_stats() -> void:
	if stats_label:
		stats_label.text = "Kills: %d | Score: $%d" % [GameManager.kills, GameManager.score]

func _on_next_pressed() -> void:
	visible = false
	get_tree().paused = false
	GameManager.next_level()
	InputManager.capture_mouse()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

