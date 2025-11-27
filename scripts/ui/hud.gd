extends CanvasLayer
class_name HUD

## HUD - Displays health, ammo, timer, score, and game info

# UI References
@onready var health_bar: ProgressBar = $MarginContainer/VBoxContainer/TopBar/HealthBar
@onready var health_label: Label = $MarginContainer/VBoxContainer/TopBar/HealthBar/Label
@onready var ammo_label: Label = $MarginContainer/VBoxContainer/TopBar/AmmoLabel
@onready var timer_label: Label = $MarginContainer/VBoxContainer/TopBar/TimerLabel
@onready var score_label: Label = $MarginContainer/VBoxContainer/TopBar/ScoreLabel
@onready var kills_label: Label = $MarginContainer/VBoxContainer/TopBar/KillsLabel

@onready var bet_panel: PanelContainer = $MarginContainer/VBoxContainer/BetPanel
@onready var bet_label: Label = $MarginContainer/VBoxContainer/BetPanel/VBoxContainer/BetLabel
@onready var balance_label: Label = $MarginContainer/VBoxContainer/BetPanel/VBoxContainer/BalanceLabel
@onready var winnings_label: Label = $MarginContainer/VBoxContainer/BetPanel/VBoxContainer/WinningsLabel

@onready var crosshair: Control = $Crosshair
@onready var hit_marker: Control = $HitMarker
@onready var damage_overlay: ColorRect = $DamageOverlay

@onready var message_label: Label = $MessageLabel
@onready var boss_health_bar: ProgressBar = $BossHealthBar
@onready var controls_display: VBoxContainer = $ControlsDisplay

func _ready() -> void:
	# Connect to game manager signals
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.ammo_changed.connect(_on_ammo_changed)
	GameManager.timer_changed.connect(_on_timer_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.kills_changed.connect(_on_kills_changed)
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over.connect(_on_game_over)
	GameManager.boss_spawned.connect(_on_boss_spawned)
	GameManager.boss_defeated.connect(_on_boss_defeated)
	
	# Initial state
	_update_bet_info()
	hide_boss_health()
	
	if hit_marker:
		hit_marker.visible = false
	if damage_overlay:
		damage_overlay.modulate.a = 0

func _on_health_changed(current: int, max_val: int) -> void:
	if health_bar:
		health_bar.max_value = max_val
		health_bar.value = current
		
		# Color based on health
		var style = health_bar.get_theme_stylebox("fill")
		if style is StyleBoxFlat:
			if current < max_val * 0.25:
				style.bg_color = Color.RED
			elif current < max_val * 0.5:
				style.bg_color = Color.ORANGE
			else:
				style.bg_color = Color.GREEN
	
	if health_label:
		health_label.text = "%d / %d" % [current, max_val]

func _on_ammo_changed(current: int, reserve: int) -> void:
	if ammo_label:
		ammo_label.text = "🔫 %d / %d" % [current, reserve]
		
		# Flash red when low
		if current <= 3:
			ammo_label.add_theme_color_override("font_color", Color.RED)
		else:
			ammo_label.remove_theme_color_override("font_color")

func _on_timer_changed(time_remaining: float) -> void:
	if timer_label:
		var minutes = int(time_remaining) / 60
		var seconds = int(time_remaining) % 60
		timer_label.text = "⏱️ %d:%02d" % [minutes, seconds]
		
		# Flash when low
		if time_remaining <= 10:
			timer_label.add_theme_color_override("font_color", Color.RED)
		else:
			timer_label.remove_theme_color_override("font_color")

func _on_score_changed(score: int) -> void:
	if score_label:
		score_label.text = "💰 $%d" % score

func _on_kills_changed(kills: int) -> void:
	if kills_label:
		kills_label.text = "💀 %d" % kills

func _on_game_started() -> void:
	_update_bet_info()
	show_message("MISSION START!", 2.0)
	
	# Hide controls after 10 seconds
	if controls_display:
		await get_tree().create_timer(10.0).timeout
		var tween = create_tween()
		tween.tween_property(controls_display, "modulate:a", 0.0, 1.0)
		tween.tween_callback(func(): controls_display.visible = false)

func _on_game_over(victory: bool) -> void:
	if victory:
		show_message("MISSION COMPLETE!\n+$%d" % GameManager.potential_winnings, 5.0)
	else:
		show_message("MISSION FAILED", 5.0)
	_update_bet_info()

func _update_bet_info() -> void:
	if bet_label:
		bet_label.text = "BET: $%d" % GameManager.current_bet
	if balance_label:
		balance_label.text = "BALANCE: $%d" % GameManager.player_balance
	if winnings_label:
		winnings_label.text = "WIN: $%d" % GameManager.potential_winnings

# ============ BOSS HEALTH ============

func _on_boss_spawned() -> void:
	show_boss_health()
	show_message("⚠️ BOSS INCOMING! ⚠️", 3.0)

func _on_boss_defeated() -> void:
	hide_boss_health()
	show_message("BOSS DEFEATED!", 2.0)

func show_boss_health() -> void:
	if boss_health_bar:
		boss_health_bar.visible = true
		boss_health_bar.value = 100

func hide_boss_health() -> void:
	if boss_health_bar:
		boss_health_bar.visible = false

func update_boss_health(percent: float) -> void:
	if boss_health_bar:
		boss_health_bar.value = percent * 100

# ============ FEEDBACK ============

func show_hit_marker() -> void:
	if hit_marker:
		hit_marker.visible = true
		hit_marker.modulate.a = 1.0
		
		var tween = create_tween()
		tween.tween_property(hit_marker, "modulate:a", 0.0, 0.2)
		tween.tween_callback(func(): hit_marker.visible = false)

func flash_damage() -> void:
	if damage_overlay:
		damage_overlay.modulate.a = 0.4
		
		var tween = create_tween()
		tween.tween_property(damage_overlay, "modulate:a", 0.0, 0.3)

func show_message(text: String, duration: float = 2.0) -> void:
	if message_label:
		message_label.text = text
		message_label.visible = true
		message_label.modulate.a = 1.0
		
		await get_tree().create_timer(duration - 0.5).timeout
		
		var tween = create_tween()
		tween.tween_property(message_label, "modulate:a", 0.0, 0.5)
		tween.tween_callback(func(): message_label.visible = false)

# ============ INTERACTION PROMPTS ============

func show_interact_prompt(text: String = "Press E to interact") -> void:
	show_message(text, 0.1)  # Continuously called while in range

func hide_interact_prompt() -> void:
	if message_label:
		message_label.visible = false
