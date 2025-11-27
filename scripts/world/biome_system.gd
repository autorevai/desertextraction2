extends Node
class_name BiomeSystem

## Biome System - Manages different environments for each level

enum BiomeType {
	DESERT,      # Level 1, 4 - Dead trees, rocks, minimal vegetation
	GRASSLAND,   # Level 2 - Common trees, grass, flowers
	FOREST,      # Level 3, 6 - Pine trees, ferns, mushrooms
	TWISTED,     # Level 5 - Twisted trees, unusual plants
	RUINS,       # Level 7 - Dead trees, rocks, minimal
	DENSE_FOREST, # Level 8 - Dense pine and common trees
	BOSS_ARENA   # Level 9 - Epic mix for final boss
}

# Biome configurations
var biome_configs: Dictionary = {
	BiomeType.DESERT: {
		"ground_color": Color(0.85, 0.7, 0.5),  # Sand
		"trees": ["DeadTree_1", "DeadTree_2", "DeadTree_3"],
		"tree_count": 15,
		"rocks": ["Rock_Medium_1", "Rock_Medium_2", "Rock_Medium_3"],
		"rock_count": 25,
		"plants": ["Bush_Common"],
		"plant_count": 5,
		"grass": [],
		"grass_count": 0,
		"pebbles": ["Pebble_Round_1", "Pebble_Round_2", "Pebble_Round_3"],
		"pebble_count": 30,
		"atmosphere": "dry"
	},
	BiomeType.GRASSLAND: {
		"ground_color": Color(0.4, 0.6, 0.3),  # Green
		"trees": ["CommonTree_1", "CommonTree_2", "CommonTree_3"],
		"tree_count": 20,
		"rocks": ["Rock_Medium_1", "Rock_Medium_2"],
		"rock_count": 10,
		"plants": ["Bush_Common", "Bush_Common_Flowers", "Plant_1", "Plant_1_Big"],
		"plant_count": 25,
		"grass": ["Grass_Common_Short", "Grass_Common_Tall", "Grass_Wispy_Short"],
		"grass_count": 100,
		"flowers": ["Flower_3_Group", "Flower_4_Group", "Clover_1", "Clover_2"],
		"flower_count": 40,
		"atmosphere": "lush"
	},
	BiomeType.FOREST: {
		"ground_color": Color(0.3, 0.4, 0.25),  # Dark green
		"trees": ["Pine_1", "Pine_2", "Pine_3", "CommonTree_4", "CommonTree_5"],
		"tree_count": 35,
		"rocks": ["Rock_Medium_1", "Rock_Medium_2", "Rock_Medium_3"],
		"rock_count": 15,
		"plants": ["Fern_1", "Plant_7", "Plant_7_Big", "Bush_Common"],
		"plant_count": 40,
		"grass": ["Grass_Common_Tall", "Grass_Wispy_Tall"],
		"grass_count": 80,
		"mushrooms": ["Mushroom_Common", "Mushroom_Laetiporus"],
		"mushroom_count": 20,
		"atmosphere": "dense"
	},
	BiomeType.TWISTED: {
		"ground_color": Color(0.5, 0.4, 0.5),  # Purple-ish
		"trees": ["TwistedTree_1", "TwistedTree_2", "TwistedTree_3", "TwistedTree_4", "TwistedTree_5"],
		"tree_count": 25,
		"rocks": ["Rock_Medium_1", "Rock_Medium_2", "Rock_Medium_3"],
		"rock_count": 20,
		"plants": ["Plant_7", "Plant_7_Big", "Bush_Common"],
		"plant_count": 30,
		"grass": ["Grass_Wispy_Tall", "Grass_Wispy_Short"],
		"grass_count": 60,
		"mushrooms": ["Mushroom_Common", "Mushroom_Laetiporus"],
		"mushroom_count": 30,
		"atmosphere": "eerie"
	},
	BiomeType.RUINS: {
		"ground_color": Color(0.6, 0.55, 0.5),  # Stone
		"trees": ["DeadTree_4", "DeadTree_5"],
		"tree_count": 10,
		"rocks": ["Rock_Medium_1", "Rock_Medium_2", "Rock_Medium_3"],
		"rock_count": 30,
		"plants": ["Bush_Common"],
		"plant_count": 8,
		"grass": [],
		"grass_count": 0,
		"pebbles": ["Pebble_Square_1", "Pebble_Square_2", "Pebble_Square_3"],
		"pebble_count": 40,
		"atmosphere": "desolate"
	},
	BiomeType.DENSE_FOREST: {
		"ground_color": Color(0.25, 0.35, 0.2),  # Very dark green
		"trees": ["Pine_1", "Pine_2", "Pine_3", "Pine_4", "Pine_5", "CommonTree_1", "CommonTree_2", "CommonTree_3"],
		"tree_count": 50,
		"rocks": ["Rock_Medium_1", "Rock_Medium_2", "Rock_Medium_3"],
		"rock_count": 20,
		"plants": ["Fern_1", "Plant_1", "Plant_1_Big", "Plant_7", "Plant_7_Big", "Bush_Common"],
		"plant_count": 60,
		"grass": ["Grass_Common_Tall", "Grass_Wispy_Tall", "Grass_Common_Short"],
		"grass_count": 120,
		"mushrooms": ["Mushroom_Common", "Mushroom_Laetiporus"],
		"mushroom_count": 35,
		"atmosphere": "overgrown"
	},
	BiomeType.BOSS_ARENA: {
		"ground_color": Color(0.4, 0.3, 0.4),  # Dark purple
		"trees": ["TwistedTree_1", "TwistedTree_2", "TwistedTree_3", "DeadTree_1", "DeadTree_2"],
		"tree_count": 20,
		"rocks": ["Rock_Medium_1", "Rock_Medium_2", "Rock_Medium_3"],
		"rock_count": 25,
		"plants": ["Plant_7", "Plant_7_Big", "Bush_Common"],
		"plant_count": 25,
		"grass": ["Grass_Wispy_Tall"],
		"grass_count": 50,
		"mushrooms": ["Mushroom_Common", "Mushroom_Laetiporus"],
		"mushroom_count": 20,
		"atmosphere": "epic"
	}
}

# Level to biome mapping
var level_biomes: Dictionary = {
	1: BiomeType.DESERT,
	2: BiomeType.GRASSLAND,
	3: BiomeType.FOREST,
	4: BiomeType.DESERT,
	5: BiomeType.TWISTED,
	6: BiomeType.FOREST,
	7: BiomeType.RUINS,
	8: BiomeType.DENSE_FOREST,
	9: BiomeType.BOSS_ARENA
}

func get_biome_for_level(level: int) -> BiomeType:
	return level_biomes.get(level, BiomeType.DESERT)

func get_biome_config(biome: BiomeType) -> Dictionary:
	return biome_configs.get(biome, biome_configs[BiomeType.DESERT])

func get_biome_name(biome: BiomeType) -> String:
	match biome:
		BiomeType.DESERT:
			return "Desert"
		BiomeType.GRASSLAND:
			return "Grassland"
		BiomeType.FOREST:
			return "Forest"
		BiomeType.TWISTED:
			return "Twisted Lands"
		BiomeType.RUINS:
			return "Ancient Ruins"
		BiomeType.DENSE_FOREST:
			return "Dense Forest"
		BiomeType.BOSS_ARENA:
			return "Boss Arena"
		_:
			return "Unknown"

