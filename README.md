# Shooter Force One - Godot Edition

> **Note**: This is the Godot 4.x port of the original Three.js browser game.  
> Original Three.js version: `../ShooterForceOne/`

## Overview

Desert survival FPS built with Godot 4.x. This version features:
- Native desktop performance
- Godot's built-in 3D rendering and physics
- Enhanced graphics capabilities
- Scene-based architecture

## Project Structure

```
ShooterForceOne-Godot/
├── project.godot           # Project configuration
├── scenes/                 # Scene files (.tscn)
│   ├── main.tscn          # Main game scene
│   ├── player/            # Player scenes & scripts
│   ├── enemies/           # Enemy types
│   ├── world/             # Level geometry
│   └── ui/                # User interface
├── scripts/               # GDScript files (.gd)
│   ├── autoload/          # Singleton scripts
│   └── utils/             # Helper scripts
└── assets/                # Models, textures, audio
    ├── models/
    ├── textures/
    └── audio/
```

## Requirements

- **Godot 4.2+** - Download from https://godotengine.org/download

## Getting Started

1. Open Godot Engine
2. Click "Import"
3. Navigate to this folder and select `project.godot`
4. Click "Import & Edit"
5. Press F5 to run the game

## Game Features (Ported from Three.js)

### Core Systems
- ✅ First-person controller with mouse look
- ✅ WASD movement + sprint + jump
- ✅ Weapon system (raycast shooting)
- ✅ Enemy AI (chase, attack, patrol)
- ✅ Object pooling for performance
- ✅ Event system for game logic
- ✅ State machine for game flow
- ✅ Health system for player & enemies
- ✅ HUD with health, ammo, score
- ✅ Level progression system

### Controls
- **WASD** - Move
- **Shift** - Sprint
- **Space** - Jump
- **Mouse** - Look around
- **Left Click** - Shoot
- **R** - Reload
- **ESC** - Pause menu

## Development Notes

### Differences from Three.js Version

| Feature | Three.js | Godot |
|---------|----------|-------|
| Language | JavaScript | GDScript |
| Architecture | OOP Classes | Nodes + Scenes |
| Physics | Custom/Cannon.js | Built-in Physics Engine |
| Rendering | WebGL | Vulkan/Forward+ |
| Platform | Browser | Desktop (+ Web export) |

### Porting Strategy

1. **Phase 1**: Core gameplay (player, enemies, shooting)
2. **Phase 2**: Game systems (pooling, events, states)
3. **Phase 3**: Polish (particles, audio, UI)
4. **Phase 4**: Level design and progression

## Resources

- Original Three.js project: `../ShooterForceOne/`
- Godot docs: https://docs.godotengine.org/en/stable/
- Context document: `../ShooterForceOne/GAME_DEV_CONTEXT.md`

---

*Created: November 2025*

