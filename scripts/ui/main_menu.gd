extends Control

## Main Menu - Start screen

@onready var start_button: Button = $VBoxContainer/StartButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var balance_label: Label = $VBoxContainer/BalanceLabel

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	_update_balance()

func _update_balance() -> void:
	if balance_label:
		balance_label.text = "Balance: $%d" % GameManager.player_balance

func _on_start_pressed() -> void:
	GameManager.start_game()
	# Hide menu
	visible = false
	# Load main scene
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

