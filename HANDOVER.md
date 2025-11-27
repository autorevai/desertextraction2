# DESERT EXTRACTION - Godot 4 Handover Document
## For Continuing Development in Claude

---

## 🎯 Project Overview

**Game:** Desert Extraction - First-person survival shooter
**Engine:** Godot 4.2+ (Forward+ Renderer)
**Core Loop:** Bet $1 → Survive 30 seconds → Kill enemies → Win $3
**Theme:** Desert with crashed cargo plane, enemies attack from wreckage

---

## 🛠️ Tech Stack

| Component | Technology | Notes |
|-----------|------------|-------|
| Engine | Godot 4.2+ | Forward+ renderer for best graphics |
| Language | GDScript | Python-like, native to Godot |
| Physics | Godot Physics | Built-in, no external deps |
| Rendering | Vulkan | Via Forward+ |
| Audio | Godot AudioServer | With buses for SFX/Music/Ambient |
| Navigation | NavigationServer3D | Built-in pathfinding |

---

## 📁 Project Structure

```
desert-extraction-godot4/
├── project.godot              # Project config + input mappings
├── scenes/
│   ├── main/main.tscn         # Main game scene with environment
│   ├── player/player.tscn     # FPS controller
│   ├── enemies/grunt.tscn     # Enemy scenes
│   ├── weapons/*.tscn         # Weapon scenes
│   └── ui/hud.tscn            # HUD overlay
├── scripts/
│   ├── managers/              # Autoloaded singletons
│   │   ├── game_manager.gd    # Game state, scoring, levels
│   │   ├── audio_manager.gd   # Sound playback
│   │   └── input_manager.gd   # Input + mouse capture
│   ├── player/player.gd       # FPS movement, shooting
│   ├── enemies/
│   │   ├── enemy.gd           # Base enemy with AI
│   │   └── boss_enemy.gd      # Boss with attack patterns
│   ├── weapons/
│   │   ├── weapon.gd          # Base weapon class
│   │   ├── pistol.gd
│   │   ├── shotgun.gd
│   │   └── assault_rifle.gd
│   ├── world/desert_world.gd  # Environment generation
│   └── ui/hud.gd              # HUD logic
└── assets/                    # Models, textures, audio (to be added)
```

---

## ✅ Completed Features

### Core Systems
- [x] GameManager autoload (state, scoring, levels, betting)
- [x] AudioManager autoload (SFX pools, music, ambient)
- [x] InputManager autoload (mouse capture, input queries)

### Player
- [x] First-person camera with mouse look (pitch clamped)
- [x] WASD movement with sprint (Shift) and jump (Space)
- [x] Head bobbing while walking/sprinting
- [x] Health system with damage flash
- [x] Interaction raycast (E key)

### Weapons
- [x] Base Weapon class with shoot, reload, recoil
- [x] Pistol - Semi-auto, 12 rounds, accurate
- [x] Shotgun - 8 pellet spread, 6 shells, high damage
- [x] Assault Rifle - Automatic, 30 rounds, sustained fire spread
- [x] Weapon switching (1, 2, 3 keys)
- [x] Muzzle flash particles

### Enemies
- [x] Base Enemy class with state machine (IDLE, CHASE, ATTACK, DEAD)
- [x] NavigationAgent3D pathfinding
- [x] 4 enemy types: Grunt, Runner, Tank, Boss
- [x] Hit flash, death animation, health bars
- [x] Boss with charge attack, ground slam, minion summon

### World
- [x] Procedural desert ground
- [x] Crashed cargo plane (fuselage, wings, tail)
- [x] Rocks, cacti, cargo boxes
- [x] Landmine traps with explosion
- [x] Cargo door interaction (pickup items)

### Environment
- [x] Procedural sky with desert colors
- [x] Directional sun with shadows
- [x] Fill light (sky bounce)
- [x] SSAO, SSIL enabled
- [x] Volumetric fog for haze
- [x] Glow/bloom post-processing
- [x] Desert color grading

### UI
- [x] Health bar with color states
- [x] Ammo counter
- [x] Timer countdown
- [x] Score and kills display
- [x] Bet info panel
- [x] Boss health bar
- [x] Message popups
- [x] Crosshair

---

## 🔜 TODO - Phase 2

### Audio (Priority)
- [ ] Add actual audio files to `assets/audio/`
- [ ] Gunshot sounds (pistol, shotgun, rifle)
- [ ] Reload sounds
- [ ] Enemy sounds (growl, attack, death)
- [ ] Explosion sound
- [ ] Footstep sounds
- [ ] Ambient desert wind
- [ ] Combat music loop

**Sources:**
- [Freesound.org](https://freesound.org) - Free SFX
- [Mixkit](https://mixkit.co/free-sound-effects/) - Free SFX
- [OpenGameArt](https://opengameart.org) - Free game audio

### Enemy Spawning
- [ ] Create enemy spawner node in main scene
- [ ] Spawn waves based on `GameManager.get_enemy_config()`
- [ ] Spawn positions around crashed plane
- [ ] Boss spawn at end of wave on boss levels

### Main Menu
- [ ] Create main_menu.tscn scene
- [ ] Start button → load main scene
- [ ] Settings (volume sliders, sensitivity)
- [ ] Quit button

### Pause Menu
- [ ] Create pause_menu.tscn
- [ ] Resume, Settings, Quit to Menu
- [ ] Pause game with `get_tree().paused = true`

### Level Transitions
- [ ] Victory screen after clearing level
- [ ] "Next Level" button
- [ ] Biome change visual at levels 4 and 7

### Polish
- [ ] Screen shake on explosions/big hits
- [ ] Blood splatter particles on enemy hit
- [ ] Shell casings ejecting from weapons
- [ ] Dust kick-up when player lands
- [ ] Better explosion VFX for mines

---

## 🎯 Key Code Patterns

### Adding a New Weapon

```gdscript
# 1. Create script extending Weapon
extends Weapon
class_name NewWeapon

func _ready() -> void:
    super._ready()
    weapon_name = "New Weapon"
    damage = 30
    fire_rate = 0.5
    # ... set other stats

# 2. Create scene with mesh + muzzle flash
# 3. Add to player's WeaponHolder
# 4. It auto-registers in weapons array
```

### Adding a New Enemy Type

```gdscript
# 1. In enemy.gd, add to EnemyType enum
enum EnemyType { GRUNT, RUNNER, TANK, BOSS, NEW_TYPE }

# 2. Add stats in _apply_type_stats()
EnemyType.NEW_TYPE:
    max_health = 150
    move_speed = 4.0
    attack_damage = 20

# 3. Create scene extending grunt.tscn
# 4. Set enemy_type export in scene
```

### Spawning Enemies

```gdscript
# In main scene or spawner script
var enemy_scene = preload("res://scenes/enemies/grunt.tscn")

func spawn_enemy(position: Vector3, type: Enemy.EnemyType) -> void:
    var enemy = enemy_scene.instantiate()
    enemy.enemy_type = type
    enemy.global_position = position
    add_child(enemy)
```

### Playing Sounds

```gdscript
# 2D sound (UI, player actions)
AudioManager.play_sound("pistol_fire")

# 3D positioned sound
AudioManager.play_sound_3d("explosion", global_position)

# Music
AudioManager.play_music("combat")

# Ambient
AudioManager.play_ambient("desert_wind")
```

---

## 🔧 Important Settings

### Input Actions (in project.godot)
- `move_forward` - W
- `move_backward` - S
- `move_left` - A
- `move_right` - D
- `jump` - Space
- `sprint` - Shift
- `shoot` - Left Mouse
- `reload` - R
- `interact` - E
- `weapon_1/2/3` - 1/2/3
- `pause` - Escape

### Physics Layers
- Layer 1: World (ground, props)
- Layer 2: Player
- Layer 3: Enemies
- Layer 4: Projectiles
- Layer 5: Pickups
- Layer 6: Triggers

### Autoloads
- GameManager - Game state singleton
- AudioManager - Audio singleton
- InputManager - Input singleton

---

## 🎨 Graphics Settings (project.godot)

```
renderer/rendering_method = "forward_plus"
anti_aliasing/quality/msaa_3d = 2 (4x MSAA)
lights_and_shadows/directional_shadow/size = 4096
environment/ssao/quality = 2
environment/ssil/quality = 2
environment/glow/upscale_mode = 1
environment/volumetric_fog/volume_size = 128
```

---

## 📝 Notes for Claude

1. **User Priority:** "World-class graphics" - use Godot 4's Forward+ features
2. **Workflow:** User uses Cursor + Claude - provide complete code files
3. **Target:** Browser (HTML5 export) + Desktop
4. **Betting:** Paper money only (no real payments)
5. **Boss Frequency:** Every 3 levels (3, 6, 9)
6. **Biomes:** Desert (1-3), Canyon (4-6), Ruins (7-9)

---

## 🚀 Quick Context Prompt

```
I'm building "Desert Extraction" - a first-person shooter in Godot 4.
The project structure and core scripts are complete.
GitHub repo: [PASTE URL]

I want to continue with:
- Adding audio files and hooking up AudioManager
- Creating enemy spawner with waves
- Building main menu and pause menu
- Adding screen shake and particle effects

Check HANDOVER.md for full context and code patterns.
```

---

## 📦 Free Asset Sources

### 3D Models
- **Quaternius** (quaternius.com) - Low-poly models, CC0
- **Kenney** (kenney.nl) - Game assets, CC0
- **Sketchfab** - Filter "downloadable" + CC license

### Audio
- **Freesound.org** - Sound effects, various licenses
- **Mixkit** - Free SFX and music
- **OpenGameArt** - Game audio, various licenses

### Textures
- **Poly Haven** (polyhaven.com) - PBR textures, CC0
- **AmbientCG** (ambientcg.com) - PBR materials, CC0

---

Document created: November 2024
Engine: Godot 4.2+
Language: GDScript
