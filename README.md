# Shadow Blade

A complete 2D action combat game created for Godot 4.7.

## Features

- **Player Character**: Smooth movement, melee combat, and dodge mechanics
- **Enemy AI**: Multiple enemies with chase and attack behaviors
- **Combat System**: Health bars, damage numbers, hit effects
- **UI/UX**: Main menu, pause menu, score tracking, health displays
- **Game States**: Menu, playing, paused, game over

## Controls

| Action | Keys |
|--------|------|
| Move | WASD / Arrow Keys |
| Attack | Space / Left Mouse Button |
| Dodge | Shift |
| Pause | Escape |

## Project Structure

```
├── project.godot          # Godot project configuration
├── icon.svg               # Application icon
├── scenes/
│   ├── MainMenu.tscn      # Main menu scene
│   ├── Game.tscn          # Main gameplay scene
│   ├── Player.tscn        # Player character scene
│   └── Enemy.tscn         # Enemy character scene
└── scripts/
    ├── MainMenu.gd        # Main menu logic
    ├── Game.gd            # Game state management
    ├── Player.gd          # Player controller
    └── Enemy.gd           # Enemy AI
```

## How to Run

1. Open this project in Godot 4.7+
2. Press F5 or click "Run Project"
3. Use WASD to move, Space to attack, Shift to dodge

## Technologies

- Godot 4.7
- GDScript
- 2D rendering (GL Compatibility)
