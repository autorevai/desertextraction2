extends Node

## GameEvents - Global event system (Autoload singleton)

# Player events
signal player_hit(damage: float)
signal player_died

# Weapon events
signal weapon_fired
signal weapon_reloaded

# Enemy events
signal enemy_spawned(enemy: Node)
signal enemy_hit(enemy: Node, damage: float)
signal enemy_killed(enemy: Node)

# Game state events
signal objective_complete
signal ship_door_opened
signal item_collected
signal level_complete

# Score events
signal score_updated(score: int)
signal kills_updated(kills: int)

func _ready():
	print("GameEvents autoload initialized")

