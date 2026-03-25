# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Godot 4.4+ 2D grid-based puzzle game. Players drag command blocks (N/E/S/W) onto slots, then press Play to execute them sequentially, moving a robot to collect items on a maze map. Levels are procedurally generated.

## Running and Testing

```bash
# Set Godot binary path (adjust as needed)
GODOT=/path/to/Godot_v4.6.1-stable_linux.x86_64

# Import resources (first time)
$GODOT --path . --headless --import

# Run headless tests (level generator, tileset, scene validation)
$GODOT --path . --headless --script scripts/test_runner.gd

# Run the game (headless, quit after N frames)
$GODOT --path . --headless --quit-after 10 --verbose

# Run with GUI
$GODOT --path .
```

The `GameManager` autoload singleton is only available during normal game execution, not in `--script` mode. Test runner scripts must extend `SceneTree`, not `Node`.

## Architecture

### Execution Flow

```
MainMenu (main_menu.gd)
  → SpinBox selects level 1 or 2
  → change_scene_to_file("res://scenes/level_N.tscn")

Level (level_base.gd)
  → _auto_generate_level() creates maze via LevelGenerator
  → Player drags CommandBlocks from palette onto CommandSlots
  → Play button → ExecutionEngine.start_execution()

ExecutionEngine (execution_engine.gd)
  → Iterates commands left-to-right, loops with % modulo
  → Each step: check bounds → check wall → move player → check collectible
  → 0.5s delay between steps
  → Out-of-bounds → terminate_and_reset()
  → Wall → skip command (no movement)
  → All collected → show_congratulations() → return to menu
```

### Key Relationships

- **level_base.gd** is the central orchestrator — owns player, tilemap, collectibles, UI, and execution engine references. All level scenes use this script directly.
- **execution_engine.gd** calls back into level_base for collision queries (`is_wall()`, `is_out_of_bounds()`, `check_collectible()`, `all_collected()`).
- **level_generator.gd** is stateless — instantiated in `_auto_generate_level()`, returns a dict, then `apply_to_level()` static method configures the scene. It also programmatically creates the TileSet (no manual Godot editor setup needed).
- **command_block.gd** handles its own drag input and traverses the node tree upward to find `_on_block_released()` on the level root.
- **GameManager** (autoload) gates UI interactions via `is_running` and `is_transitioning` flags.

### Level Generator Algorithm

1. Randomized DFS maze generation on odd-indexed cells
2. ~20% of eligible internal walls removed for alternative paths
3. Collectibles placed preferring positions far from player (BFS distance sorted)
4. **Validation**: precomputes all-pairs BFS distances, then brute-force TSP to ensure minimum collection path ≥ 10 steps
5. Retries up to 100 times; hardcoded fallback layout if all fail

### Conventions

- Grid cells are 64×64 px (32px tiles scaled 2×)
- Sprite assets are 32×32 px; `Command_Block.png` is a 128×32 spritesheet (4 frames for N/E/S/W, selected via `region_rect`)
- Collectible state tracked via `set_meta("collected", true/false)` rather than a dedicated script
- `class_name` used on: `CommandBlock`, `CommandSlot`, `LevelGenerator`
- `@export` vars on level_base: `auto_generate`, `gen_width`, `gen_height`, `gen_collectibles`
- Design spec is in Chinese: `docs/zh/design/bots_and_commands_spec.md`
