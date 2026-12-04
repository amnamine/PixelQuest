# Pixel Quest

A complete 5-world, 15-level 2D pixel platformer built in **Godot 4.7.2 (GDScript)** using **Kenney** CC0 assets.

## How to Run

- **From Godot:** Open the project folder in Godot 4.7.2 and press **F5** (Play), or run:
  ```powershell
  & "D:\Apps\GODOT\GodotT\Godot_v4.7.2-stable_win64.exe" --path "."
  ```
- **Exported Executable (Windows):** Run `build/PixelQuest.exe` (if exported).

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Move Left / Right | `A` / `D` or `Left` / `Right` | Left Stick / D-Pad |
| Climb Ladder | `W` / `S` or `Up` / `Down` | Left Stick / D-Pad |
| Jump | `Space` / `W` / `Up` | `A` (Bottom Face Button) |
| Drop Through One-Way Platform | `S` / `Down` + `Jump` | `Down` + `A` |
| Run | `Shift` | `X` (West Face Button) |
| Pause | `Esc` / `P` | `Start` |

## Worlds & Levels (15 Levels)

1. **World 1 — Green Meadows** (`1-1` Meadow Stroll, `1-2` Breezy Bridges, `1-3` Sunlit Cliffs)
2. **World 2 — Farm Valley** (`2-1` Harvest Fields, `2-2` Spring Barn, `2-3` Windmill Ridge)
3. **World 3 — Sweet Canyon** (`3-1` Caramel Canyon, `3-2` Frosting Falls, `3-3` Sugar Rush) — *unlocks Double Jump*
4. **World 4 — Block Caves** (`4-1` Stone Depths, `4-2` Locked Vaults, `4-3` Crystal Shafts)
5. **World 5 — Industrial Zone** (`5-1` Factory Floor, `5-2` Laser Foundry, `5-3` Mecha Titan Core — **Final Boss**)

## Tools

- `tools/build_tilesets.gd`: Generates the 5 world `TileSet` resources in `assets/tilesets/`.
- `tools/generate_levels.gd`: Generates the 15 ASCII level files (`levels_data/`) and `.tscn` scenes (`scenes/levels/`).
- `tools/validate_levels.gd`: Validates all 15 levels (start, goal, checkpoint, 3 gems, keys/doors, boss, jumpable gaps).

## Credits

- **Sprites, Tiles, Audio & Fonts:** [Kenney.nl](https://kenney.nl/assets) (CC0 1.0 Universal)
  - Pixel Platformer (+ Blocks, Farm, Food, Industrial Expansions)
  - Digital Audio, Interface Sounds, Music Jingles, Kenney Fonts
- **Engine:** Godot Engine 4.7.2
