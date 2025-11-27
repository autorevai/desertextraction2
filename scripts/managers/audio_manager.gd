extends Node

## AudioManager - Handles all game audio
## Autoloaded as singleton

# Audio buses
const MASTER_BUS = "Master"
const SFX_BUS = "SFX"
const MUSIC_BUS = "Music"
const AMBIENT_BUS = "Ambient"

# Sound pools for frequently played sounds
var sfx_pools: Dictionary = {}
var pool_size: int = 5

# Music players
var music_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer

# Sound references (paths to audio files)
var sounds: Dictionary = {
	# Weapons
	"pistol_fire": "res://assets/audio/sfx/pistol_fire.ogg",
	"shotgun_fire": "res://assets/audio/sfx/shotgun_fire.ogg",
	"rifle_fire": "res://assets/audio/sfx/rifle_fire.ogg",
	"reload": "res://assets/audio/sfx/reload.ogg",
	"empty_clip": "res://assets/audio/sfx/empty_clip.ogg",
	"bullet_impact": "res://assets/audio/sfx/bullet_impact.ogg",
	
	# Player
	"player_hurt": "res://assets/audio/sfx/player_hurt.ogg",
	"player_death": "res://assets/audio/sfx/player_death.ogg",
	"footstep_sand": "res://assets/audio/sfx/footstep_sand.ogg",
	"jump": "res://assets/audio/sfx/jump.ogg",
	"land": "res://assets/audio/sfx/land.ogg",
	
	# Enemies
	"enemy_growl": "res://assets/audio/sfx/enemy_growl.ogg",
	"enemy_attack": "res://assets/audio/sfx/enemy_attack.ogg",
	"enemy_death": "res://assets/audio/sfx/enemy_death.ogg",
	"boss_roar": "res://assets/audio/sfx/boss_roar.ogg",
	
	# World
	"explosion": "res://assets/audio/sfx/explosion.ogg",
	"mine_trigger": "res://assets/audio/sfx/mine_trigger.ogg",
	"pickup": "res://assets/audio/sfx/pickup.ogg",
	"door_open": "res://assets/audio/sfx/door_open.ogg",
	
	# UI
	"ui_click": "res://assets/audio/sfx/ui_click.ogg",
	"ui_hover": "res://assets/audio/sfx/ui_hover.ogg",
	"victory": "res://assets/audio/sfx/victory.ogg",
	"defeat": "res://assets/audio/sfx/defeat.ogg",
}

var music_tracks: Dictionary = {
	"menu": "res://assets/audio/music/menu_theme.ogg",
	"combat": "res://assets/audio/music/combat_loop.ogg",
	"boss": "res://assets/audio/music/boss_theme.ogg",
	"victory": "res://assets/audio/music/victory.ogg",
}

var ambient_tracks: Dictionary = {
	"desert_wind": "res://assets/audio/ambient/desert_wind.ogg",
	"canyon_echo": "res://assets/audio/ambient/canyon_echo.ogg",
	"ruins_whisper": "res://assets/audio/ambient/ruins_whisper.ogg",
}

# Volume settings (0.0 to 1.0)
var master_volume: float = 1.0
var sfx_volume: float = 0.8
var music_volume: float = 0.6
var ambient_volume: float = 0.4

func _ready() -> void:
	_setup_audio_buses()
	_create_music_players()
	_preload_common_sounds()

func _setup_audio_buses() -> void:
	# Create audio buses if they don't exist
	# Note: In production, set these up in Project Settings > Audio
	pass

func _create_music_players() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = MUSIC_BUS
	add_child(music_player)
	
	ambient_player = AudioStreamPlayer.new()
	ambient_player.bus = AMBIENT_BUS
	add_child(ambient_player)

func _preload_common_sounds() -> void:
	# Pre-create pools for frequently used sounds
	var common_sounds = ["pistol_fire", "footstep_sand", "bullet_impact", "enemy_death"]
	for sound_name in common_sounds:
		_create_sound_pool(sound_name)

func _create_sound_pool(sound_name: String) -> void:
	if not sounds.has(sound_name):
		return
	
	var pool: Array[AudioStreamPlayer] = []
	for i in range(pool_size):
		var player = AudioStreamPlayer.new()
		player.bus = SFX_BUS
		
		# Try to load the sound
		var stream = load(sounds[sound_name])
		if stream:
			player.stream = stream
		
		add_child(player)
		pool.append(player)
	
	sfx_pools[sound_name] = pool

# ============ SOUND EFFECTS ============

func play_sound(sound_name: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	# Check if we have a pool for this sound
	if sfx_pools.has(sound_name):
		_play_from_pool(sound_name, volume_db, pitch_scale)
		return
	
	# Otherwise, create a one-shot player
	if not sounds.has(sound_name):
		push_warning("Sound not found: " + sound_name)
		return
	
	var stream = load(sounds[sound_name])
	if not stream:
		return
	
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.bus = SFX_BUS
	add_child(player)
	player.play()
	
	# Clean up when done
	player.finished.connect(player.queue_free)

func _play_from_pool(sound_name: String, volume_db: float, pitch_scale: float) -> void:
	var pool = sfx_pools[sound_name]
	for player in pool:
		if not player.playing:
			player.volume_db = volume_db
			player.pitch_scale = pitch_scale
			player.play()
			return
	
	# All players busy, use the first one (will cut off)
	pool[0].volume_db = volume_db
	pool[0].pitch_scale = pitch_scale
	pool[0].play()

func play_sound_3d(sound_name: String, position: Vector3, volume_db: float = 0.0) -> void:
	if not sounds.has(sound_name):
		push_warning("Sound not found: " + sound_name)
		return
	
	var stream = load(sounds[sound_name])
	if not stream:
		return
	
	var player = AudioStreamPlayer3D.new()
	player.stream = stream
	player.volume_db = volume_db
	player.bus = SFX_BUS
	player.max_distance = 50.0
	player.unit_size = 5.0
	add_child(player)
	player.global_position = position
	player.play()
	
	player.finished.connect(player.queue_free)

# ============ MUSIC ============

func play_music(track_name: String, fade_in: float = 1.0) -> void:
	if not music_tracks.has(track_name):
		push_warning("Music track not found: " + track_name)
		return
	
	var stream = load(music_tracks[track_name])
	if not stream:
		return
	
	# Fade out current music
	if music_player.playing:
		var tween = create_tween()
		tween.tween_property(music_player, "volume_db", -40.0, 0.5)
		await tween.finished
	
	music_player.stream = stream
	music_player.volume_db = -40.0
	music_player.play()
	
	# Fade in
	var tween = create_tween()
	tween.tween_property(music_player, "volume_db", linear_to_db(music_volume), fade_in)

func stop_music(fade_out: float = 1.0) -> void:
	if music_player.playing:
		var tween = create_tween()
		tween.tween_property(music_player, "volume_db", -40.0, fade_out)
		await tween.finished
		music_player.stop()

# ============ AMBIENT ============

func play_ambient(track_name: String) -> void:
	if not ambient_tracks.has(track_name):
		push_warning("Ambient track not found: " + track_name)
		return
	
	var stream = load(ambient_tracks[track_name])
	if not stream:
		return
	
	ambient_player.stream = stream
	ambient_player.volume_db = linear_to_db(ambient_volume)
	ambient_player.play()

func stop_ambient() -> void:
	ambient_player.stop()

# ============ VOLUME CONTROL ============

func set_master_volume(value: float) -> void:
	master_volume = clamp(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(MASTER_BUS), linear_to_db(master_volume))

func set_sfx_volume(value: float) -> void:
	sfx_volume = clamp(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(SFX_BUS), linear_to_db(sfx_volume))

func set_music_volume(value: float) -> void:
	music_volume = clamp(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(MUSIC_BUS), linear_to_db(music_volume))
	music_player.volume_db = linear_to_db(music_volume)

func set_ambient_volume(value: float) -> void:
	ambient_volume = clamp(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(AMBIENT_BUS), linear_to_db(ambient_volume))
	ambient_player.volume_db = linear_to_db(ambient_volume)

# ============ HELPERS ============

func linear_to_db(linear: float) -> float:
	if linear <= 0:
		return -80.0
	return 20.0 * log(linear) / log(10.0)
