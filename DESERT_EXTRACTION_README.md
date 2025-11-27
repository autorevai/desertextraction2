# 🏜️ DESERT EXTRACTION - Godot 4 Edition

A first-person survival shooter with **world-class graphics** built in Godot 4.x.

Survive 30 seconds in the desert, kill enemies emerging from a crashed cargo plane, avoid traps, and win money!

## 🎮 Game Features

### Core Gameplay
- **Objective:** Survive, kill enemies, enter the crashed plane, collect the key item
- **Betting System:** Bet $1, survive = win $3
- **Boss Battles:** Every 3 levels features a boss enemy
- **Level Progression:** 9 levels across 3 biomes (Desert → Canyon → Ruins)

### Controls
| Key | Action |
|-----|--------|
| WASD | Move |
| Mouse | Look/Aim |
| Left Click | Shoot |
| R | Reload |
| Shift | Sprint |
| Space | Jump |
| E | Interact |
| 1, 2, 3 | Switch weapons |
| Escape | Pause / Release mouse |

### Weapons
1. **Pistol** - Reliable, accurate, 12 rounds
2. **Shotgun** - Devastating close range, 8 pellets, 6 shells
3. **Assault Rifle** - Automatic fire, 30 rounds

### Enemies
- **Grunt** - Standard enemy, 80 HP
- **Runner** - Fast but weak, 50 HP
- **Tank** - Slow but tough, 200 HP
- **Boss** - 500 HP, special attack patterns (charge, ground slam, summon minions)

## 🚀 Quick Start

### Requirements
- [Godot 4.2+](https://godotengine.org/download) (Standard or .NET version)
- No external dependencies!

### Setup
1. Clone or download this project
2. Open Godot 4
3. Click "Import" → Navigate to this folder → Select `project.godot`
4. Click "Import & Edit"
5. Press F5 to run the game

### Building for Web (HTML5)
1. In Godot, go to `Project` → `Export`
2. Add `Web` preset
3. Download export templates if prompted
4. Click `Export Project`
5. Host the exported files on any web server

## 📁 Project Structure

```
desert-extraction-godot4/
├── project.godot              # Main project file
├── scenes/
│   ├── main/
│   │   └── main.tscn          # Main game scene
│   ├── player/
│   │   └── player.tscn        # Player character
│   ├── enemies/
│   │   ├── grunt.tscn
│   │   ├── runner.tscn
│   │   ├── tank.tscn
│   │   └── boss.tscn
│   ├── weapons/
│   │   ├── pistol.tscn
│   │   ├── shotgun.tscn
│   │   └── assault_rifle.tscn
│   ├── world/
│   │   └── desert.tscn
│   └── ui/
│       ├── hud.tscn
│       ├── main_menu.tscn
│       └── pause_menu.tscn
├── scripts/
│   ├── managers/
│   │   ├── game_manager.gd    # Game state, scoring, levels
│   │   ├── audio_manager.gd   # Sound effects and music
│   │   └── input_manager.gd   # Input handling
│   ├── player/
│   │   └── player.gd          # FPS controller
│   ├── enemies/
│   │   ├── enemy.gd           # Base enemy AI
│   │   └── boss_enemy.gd      # Boss with attack patterns
│   ├── weapons/
│   │   ├── weapon.gd          # Base weapon class
│   │   ├── pistol.gd
│   │   ├── shotgun.gd
│   │   └── assault_rifle.gd
│   ├── world/
│   │   └── desert_world.gd    # Environment generation
│   └── ui/
│       └── hud.gd             # HUD display
├── assets/
│   ├── models/                # 3D models (glTF/GLB)
│   ├── textures/              # PBR textures
│   ├── audio/
│   │   ├── sfx/               # Sound effects
│   │   ├── music/             # Background music
│   │   └── ambient/           # Ambient sounds
│   ├── shaders/               # Custom shaders
│   └── particles/             # Particle effects
└── addons/                    # Optional Godot plugins
```

## 🎨 Graphics Features (Godot 4 Forward+)

### Rendering
- ✅ Forward+ renderer (Vulkan backend)
- ✅ PBR materials with metallic/roughness workflow
- ✅ Real-time shadows (PCF soft shadows)
- ✅ MSAA + FXAA anti-aliasing
- ✅ ACES tonemapping

### Post-Processing
- ✅ SSAO (Screen Space Ambient Occlusion)
- ✅ SSIL (Screen Space Indirect Lighting)
- ✅ Glow/Bloom effects
- ✅ Volumetric fog
- ✅ Color adjustment (brightness, contrast, saturation)

### Atmosphere
- ✅ Procedural sky with sun
- ✅ Distance fog
- ✅ Volumetric fog for desert haze
- ✅ Warm desert color grading

## 🔜 Roadmap

### Phase 1 ✅ Complete
- [x] First-person controller
- [x] Weapon system (pistol, shotgun, rifle)
- [x] Enemy AI with pathfinding
- [x] Desert environment
- [x] Traps (landmines)
- [x] HUD and scoring
- [x] Betting system

### Phase 2 🚧 In Progress
- [ ] Boss enemy with attack patterns
- [ ] Enter crashed plane interaction
- [ ] Sound effects (Howler.js equivalent)
- [ ] Background music
- [ ] More enemy types (runner, tank)
- [ ] Level progression

### Phase 3 📋 Planned
- [ ] Additional biomes (Canyon, Ruins)
- [ ] More traps (tripwires, falling debris)
- [ ] Weapon pickups in world
- [ ] Save/load progress
- [ ] Leaderboards
- [ ] Mobile controls

## 🛠️ Development Notes

### Adding New Weapons
1. Create new script extending `Weapon` class
2. Create new scene with mesh and muzzle flash
3. Add to player's WeaponHolder
4. Register in player's weapon array

### Adding New Enemies
1. Create new script (extend `Enemy` or `BossEnemy`)
2. Create scene with mesh, collision, and NavigationAgent3D
3. Add spawn logic to enemy spawner

### Adding New Biomes
1. Create new world script extending base pattern
2. Modify GameManager to load appropriate biome
3. Update environment settings (sky, fog, lighting)

## 📚 Resources

### Free Assets
- [Quaternius](https://quaternius.com) - Free low-poly 3D models (CC0)
- [Kenney](https://kenney.nl) - Free game assets (CC0)
- [Sketchfab](https://sketchfab.com) - Filter by "downloadable" + CC license
- [Mixamo](https://mixamo.com) - Free character animations
- [Freesound](https://freesound.org) - Sound effects

### Documentation
- [Godot 4 Docs](https://docs.godotengine.org/en/stable/)
- [GDScript Reference](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html)

## 📝 License

MIT - Do whatever you want with it!

---

Built with Godot 4 + Claude AI 🤖
