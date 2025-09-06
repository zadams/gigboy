# Gigboy v0 - Isometric Delivery Game

An 80s-style isometric delivery game inspired by Paperboy, built in Godot 4.3. Play as a gig economy courier delivering food, groceries, and pharmacy orders while navigating urban hazards and taking delivery photos.

![Gigboy Logo](icon.svg)

## 🎮 Game Features

### Core Gameplay
- **Isometric Lane-Based Movement**: Navigate 5-lane streets with smooth lane switching
- **Three Gig Types**: Food delivery, grocery runs, and pharmacy orders (with photo requirements)
- **Photo Delivery System**: Capture delivery photos with quality scoring
- **Dynamic Hazards**: Cars, pedestrians, skateboarders, and the infamous Westie dog
- **Week Progression**: Monday through Sunday with increasing difficulty

### Game Modes
- **Family-Friendly Mode**: Clean language and wholesome interactions
- **Edgier Mode**: More attitude and street-smart dialogue
- **Three Difficulty Levels**:
  - Easy Street (1.0x payout, 0.7x hazards)
  - Middle Road (1.25x payout, 1.0x hazards) 
  - Hard Way (1.6x payout, 1.3x hazards)

### Content
- **2 Neighborhoods**: Suburban and Downtown routes
- **Bonus Skills Course**: Training mode with photo targets and obstacles
- **Economic System**: Base pay + tips + bonuses - penalties
- **80s Audio**: Chiptune music and retro voice barks

## 🎯 Controls

- **Arrow Keys / WASD**: Lane switching and acceleration/braking
- **Spacebar**: Throw order (quick delivery)
- **P**: Take photo (when near delivery address)
- **ESC**: Settings menu

## 🚀 Quick Start

### Prerequisites
- Godot 4.3 or later
- Mac, Windows, or Linux

### Running the Game
1. Clone or download the project
2. Open `project.godot` in Godot
3. Press F5 or click "Play Project"
4. Game starts on Suburb Day 1

### Building Exports
1. In Godot, go to Project → Export
2. Mac export preset is pre-configured
3. For Windows: Add new preset, select Windows Desktop
4. Click "Export Project" to build

## 🏗️ Project Structure

```
gigboy/
├── project.godot           # Godot project file
├── scenes/                 # Game scenes (.tscn)
│   ├── Main.tscn          # Root scene
│   ├── Street.tscn        # Gameplay street
│   ├── Player.tscn        # Player character
│   └── UI/                # User interface
├── scripts/               # GDScript code (.gd)
│   ├── GameState.gd       # Core game management
│   ├── OrderSystem.gd     # Delivery mechanics
│   ├── PhotoSystem.gd     # Photo capture system
│   └── ui/                # UI controllers
├── data/                  # Game data (JSON)
│   ├── levels/            # Level definitions
│   └── economy.json       # Economic balance
├── assets/                # Art and audio
│   ├── sprites/           # Placeholder pixel art
│   ├── tiles/             # Street tiles
│   ├── sfx/               # Sound effects
│   └── music/             # Background music
├── tests/                 # Unit tests and QA
│   ├── unit/              # Unit test scripts
│   ├── SmokeTest.gd       # Basic functionality check
│   └── PerformanceBenchmark.gd  # Performance testing
└── builds/                # Export outputs
    ├── mac/
    ├── windows/
    └── linux/
```

## 🧪 Testing

The project includes comprehensive testing tools:

### Unit Tests
Located in `tests/unit/`, covering:
- Order system mechanics
- Player movement and collision
- Photo capture and scoring
- Game state management

### Smoke Tests  
Run `SmokeTest.gd` to verify core functionality:
- Game startup
- Basic systems
- UI loading
- Performance check

### Performance Benchmarks
Run `PerformanceBenchmark.gd` to test:
- 60 FPS target on mid-range hardware
- Memory usage under load
- Audio system impact
- UI rendering performance

## 🎨 Art Pipeline

### Placeholder Art System
- `PlaceholderArt.gd`: Generates pixel art sprites programmatically
- `AssetManager.gd`: Handles asset loading with fallbacks
- All sprites use 80s-inspired pixel art aesthetic
- Placeholder assets are automatically replaced when real art is added

### Asset Naming Conventions
- Player sprites: `player_bike.png`, `player_scooter.png`
- Vehicle sprites: `car_sedan.png`, `car_truck.png`  
- NPC sprites: `npc_pedestrian.png`, `npc_westie.png`
- Tiles: `road.png`, `sidewalk.png`, `building.png`

## 🎵 Audio System

### Music Tracks
- Main Theme: 80s synth courier theme
- Suburb/Downtown: Location-specific ambient tracks
- Bonus Course: Training montage style
- Results: End-of-day summary music

### Voice Barks
Dynamic 1-2 word callouts that change based on:
- Family-friendly vs Edgier mode
- Situation (delivery success, collision, chase, etc.)
- Examples: "Nice!" vs "Nailed it!", "Watch out!" vs "Come on!"

### Sound Effects
- Car honks and engine sounds
- Dog barks and chase audio
- Photo capture clicks
- Pickup and delivery confirmations

## 🏆 Scoring System

### Base Pay
- Food delivery: $6
- Groceries: $8  
- Pharmacy: $9

### Bonuses
- On-time delivery: +$1-3 (based on remaining time)
- Good photo (pharmacy orders): +$2
- Difficulty multipliers: 1.0x - 1.6x

### Penalties  
- Late delivery: -$4
- Wrong address: -$6
- Bad photo: -$2

## 📈 Development Roadmap

### v0.1 - Current MVP
- ✅ Core delivery gameplay
- ✅ Photo capture system  
- ✅ Basic hazards and NPCs
- ✅ Two neighborhoods + bonus course
- ✅ Audio and placeholder art

### v0.2 - Future Enhancements
- Real pixel art assets
- Weather system
- More neighborhood variety
- Multiplayer co-op mode
- Mobile/touch controls
- Steam integration

## 🐛 Known Issues

- Photo quality algorithm is placeholder (random-based)
- Some UI elements need visual polish
- Audio uses generated placeholders
- Performance optimization needed for 120+ simultaneous objects

## 📜 Credits

### Development
- **Game Design**: Inspired by Paperboy arcade classic
- **Engine**: Godot 4.3
- **Programming**: GDScript

### Art & Audio
- **Placeholder Art**: Procedurally generated pixel art
- **Audio**: Chiptune-style generated audio
- **Icon**: Custom SVG design

### Special Thanks
- Papers, Please for delivery game inspiration
- 80s arcade games for aesthetic reference
- Godot community for engine development

## 📄 License

This project is intended as a development example and learning resource. 

### Asset Usage
- Code: MIT License (see LICENSE.md)
- Art: Placeholder art may be replaced with properly licensed assets
- Audio: Generated audio for placeholder use only

### Third-Party Assets
All third-party assets are properly credited in `CREDITS.md`.

---

**Built with ❤️ and nostalgia for the 80s arcade era**

For support, feedback, or contributions, please see the project repository.