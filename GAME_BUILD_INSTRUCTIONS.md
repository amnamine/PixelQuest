# PIXEL QUEST — Full 2D Platformer in Godot 4.7.2 (Build Instructions for AI Coding Agent)

> **You are an autonomous coding agent.** Build a complete, polished, ready-to-play 2D platformer in **Godot 4.7.2 (GDScript)** using **Kenney** pixel-platformer assets. Do not stop at a prototype. Deliver a finished game: main menu, level select, 5 themed worlds, enemies, collectibles, hazards, bosses/goals, HUD, pause, game over, win screen, save system, audio, and a Windows export.
>
> Work through the phases in order. After each phase, **run the project headless to check for errors**, fix everything, then continue. Never leave the project in a broken state.

---

## 0. Environment

| Item | Value |
|---|---|
| Godot folder | `D:\Apps\GODOT\GodotT\Godot_v4.7.2-stable_win64` |
| Editor exe | `D:\Apps\GODOT\GodotT\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64.exe` |
| Console exe (use for CLI/headless) | `D:\Apps\GODOT\GodotT\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe` |
| Project folder (create it) | `D:\Apps\GODOT\GodotT\Projects\PixelQuest` |
| Language | GDScript (typed: `var x: int`, `func f() -> void`) |
| Renderer | Forward+ is fine; use **Compatibility** if you want max PC compatibility |

**Validation commands (PowerShell):**

```powershell
# Import assets / check for script errors, then quit
& "D:\Apps\GODOT\GodotT\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:\Apps\GODOT\GodotT\Projects\PixelQuest" --import --quit

# Run the game
& "D:\Apps\GODOT\GodotT\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64.exe" --path "D:\Apps\GODOT\GodotT\Projects\PixelQuest"

# Run a specific scene
... --path "<project>" res://scenes/levels/level_1_1.tscn
```

> If a Godot 4.7.2 API differs from what is written here, trust the engine's error messages and the built-in docs. Use `TileMapLayer` (NOT the deprecated `TileMap`), `CharacterBody2D`, typed GDScript, and Godot 4 signal syntax.

---

## 1. Assets (all Kenney, CC0 license)

Download these packs (zip) and extract them into `res://assets/kenney/<pack_name>/`:

1. Pixel Platformer — https://kenney.nl/assets/pixel-platformer (**core pack: characters, tiles, enemies, items, backgrounds**)
2. Pixel Platformer Blocks — https://kenney.nl/assets/pixel-platformer-blocks
3. Pixel Platformer Food Expansion — https://kenney.nl/assets/pixel-platformer-food-expansion
4. Pixel Platformer Farm Expansion — https://kenney.nl/assets/pixel-platformer-farm-expansion
5. Pixel Platformer Industrial Expansion — https://kenney.nl/assets/pixel-platformer-industrial-expansion

**Audio & UI (strongly recommended, also CC0 from https://kenney.nl/assets):**
- *Digital Audio* or *Retro Sounds* / *Impact Sounds* / *Interface Sounds* (jump, coin, hit, click)
- *Music Jingles* (win/lose/level-complete)
- *Input Prompts Pixel* (optional, for control hints)
- Use any free CC0 loop for background music (Kenney Music Jingles or OpenGameArt CC0). If no music is available, generate simple procedural loops (see §12 fallback).

### 1.1 If you cannot download files automatically
1. Check whether the zips/folders already exist in `D:\Apps\GODOT\GodotT\Projects\PixelQuest\assets\` or the user's `Downloads` folder.
2. If not, **create all folders and code so the game is complete, then print a clear message to the user**: *"Please download the packs listed in §1 and drop the extracted folders into `res://assets/kenney/`."* Build the code so it loads whatever is there and falls back to colored placeholder rects if a texture is missing — **never crash on a missing asset**.

### 1.2 Inspect before coding (MANDATORY)
Kenney packs differ in layout. Before writing any asset-dependent code:
- List every extracted folder and file. Record real **tile size** (the base pack uses **18×18** tiles; characters are about **24×24**; check each pack — expansions may differ), spacing/margin of each tilemap sheet, and the filenames of character / enemy / item sprites.
- Prefer the **packed spritesheets** (e.g. `tilemap_packed.png`, no spacing) for TileSets. Use the individual sprites for characters, enemies, items and animations.
- Save your findings to `docs/ASSET_NOTES.md` (tile size, sheet names, which tile index = ground, grass top, dirt, spikes, ladder, door, etc.). Use this file as the single source of truth when authoring levels.
- Open the sheets visually (view the PNGs) to identify tiles correctly. Do not guess indices.

### 1.3 Import settings (critical for pixel art)
In `project.godot`:
```ini
[rendering]
textures/canvas_textures/default_texture_filter=0   ; Nearest
2d/snap/snap_2d_transforms_to_pixel=true
2d/snap/snap_2d_vertices_to_pixel=true

[display]
window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"
```
Alternative: render at low internal resolution (e.g. 480×270) with `viewport` stretch mode and integer scaling for a crisp pixel look. Choose one, apply it consistently, and make the UI readable at that size.

---

## 2. Game Design Summary

**Title:** Pixel Quest
**Genre:** Side-scrolling 2D platformer
**Goal:** Reach the flag/door at the end of each level, collecting coins, gems and food; avoid enemies and hazards; beat the boss in the final level of each world.
**Structure:** 5 worlds × 3 levels = **15 levels** (14 normal + final boss level; minimum acceptable: 5 worlds × 2 levels + boss). Each world uses a different asset pack/theme.

| World | Theme | Main assets | Mechanics introduced |
|---|---|---|---|
| 1 | Green Meadows | Pixel Platformer base | Run, jump, coins, basic slime/bug enemies, spikes |
| 2 | Farm Valley | Farm Expansion | Moving platforms, crates, springs, flying enemy |
| 3 | Sweet Canyon | Food Expansion | Collectible food (bonus score/health), breakable blocks, falling platforms |
| 4 | Block Caves | Blocks pack | Keys + locked doors, ladders, darker backgrounds, shooters |
| 5 | Industrial Zone | Industrial Expansion | Conveyor belts, saws, lasers/timed hazards, **final boss** |

Adapt the exact mechanics to what the sprites in each pack actually contain.

---

## 3. Project Structure (create exactly this)

```
PixelQuest/
├─ project.godot
├─ docs/ASSET_NOTES.md
├─ README.md                       # how to run, controls, credits
├─ export_presets.cfg              # Windows desktop
├─ assets/
│  ├─ kenney/<each pack>/...
│  ├─ audio/{sfx,music}/
│  ├─ fonts/                       # Kenney fonts (Kenney Pixel / Kenney Future)
│  └─ tilesets/                    # generated .tres TileSets
├─ scenes/
│  ├─ main/{boot.tscn, main_menu.tscn, level_select.tscn, settings.tscn, credits.tscn}
│  ├─ player/player.tscn
│  ├─ enemies/{walker.tscn, flyer.tscn, shooter.tscn, spiker.tscn, boss.tscn}
│  ├─ objects/{coin.tscn, gem.tscn, food.tscn, heart.tscn, key.tscn, door.tscn, flag.tscn,
│  │          checkpoint.tscn, spring.tscn, moving_platform.tscn, falling_platform.tscn,
│  │          breakable_block.tscn, spikes.tscn, saw.tscn, conveyor.tscn, ladder.tscn, bullet.tscn}
│  ├─ ui/{hud.tscn, pause_menu.tscn, game_over.tscn, level_complete.tscn, transition.tscn}
│  └─ levels/{level_base.tscn, level_1_1.tscn ... level_5_3.tscn}
├─ scripts/
│  ├─ autoload/{game_state.gd, audio_manager.gd, scene_manager.gd, save_manager.gd, settings.gd}
│  ├─ player/player.gd
│  ├─ enemies/{enemy_base.gd, walker.gd, flyer.gd, shooter.gd, boss.gd}
│  ├─ objects/*.gd
│  ├─ levels/{level_base.gd, level_loader.gd}
│  └─ ui/*.gd
├─ levels_data/                     # ASCII level definitions (see §8)
│  └─ level_1_1.txt ... level_5_3.txt
└─ tools/
   ├─ build_tilesets.gd             # @tool/EditorScript or --script runner that generates TileSets
   └─ build_levels.gd               # generates level .tscn from ASCII (optional)
```

---

## 4. Autoloads (Project Settings → Autoload)

| Name | Script | Responsibility |
|---|---|---|
| `GameState` | `game_state.gd` | lives (start 3), coins, score, health (max 3 hearts), current world/level, keys, signals (`coins_changed`, `lives_changed`, `health_changed`, `score_changed`) |
| `AudioManager` | `audio_manager.gd` | `play_sfx(name)`, `play_music(name)`, pooled AudioStreamPlayers, bus volumes (Master/Music/SFX), crossfade music |
| `SceneManager` | `scene_manager.gd` | `change_scene(path)` with fade transition, `load_level(world, level)`, `next_level()`, `reload_level()` |
| `SaveManager` | `save_manager.gd` | JSON save to `user://save.json`: unlocked levels, best score & coins per level, settings. Autosave on level complete |
| `Settings` | `settings.gd` | master/music/sfx volume, fullscreen toggle, applies on startup, persisted via SaveManager |

---

## 5. Input Map (define in `project.godot`)

| Action | Keys / Gamepad |
|---|---|
| `move_left` | A, Left, gamepad left stick / D-pad left |
| `move_right` | D, Right, gamepad left stick / D-pad right |
| `move_up` / `move_down` | W/Up, S/Down (ladders, crouch/drop-through) |
| `jump` | Space, W, Up, gamepad A |
| `run` | Shift, gamepad X (optional) |
| `attack` | J / X (optional: only if you add stomp-alternative; stomping is mandatory regardless) |
| `pause` | Escape, P, gamepad Start |
| `ui_accept` / `ui_cancel` | default |

Everything must be playable with keyboard **and** gamepad. Menus fully navigable by keyboard/gamepad (focus handling).

---

## 6. Player (`player.tscn` + `player.gd`)

**Node structure:** `CharacterBody2D` → `AnimatedSprite2D`, `CollisionShape2D` (capsule/rect), `Camera2D` (position smoothing, limits set per level), `HurtBox/Area2D`, `Timer`s (coyote, jump buffer, invincibility), `AudioStreamPlayer2D` optional, `GPUParticles2D`/`CPUParticles2D` for dust.

**Movement requirements (platformer feel is the #1 quality criterion):**
- Acceleration/deceleration (not instant velocity), separate ground/air friction
- Variable jump height (release jump early = shorter jump; apply extra gravity when rising and jump released)
- **Coyote time** ≈ 0.1 s, **jump buffering** ≈ 0.12 s
- Higher gravity when falling, **terminal velocity** cap
- Optional double jump toggled by a constant (default off, enable in later worlds or as a pickup)
- Ladder climbing (state), one-way platform drop-through (down + jump)
- Stomp enemies from above (bounce), take damage from sides, knockback + 1.2 s invincibility with blinking
- Death: play animation, lose life, respawn at last checkpoint; on 0 lives → Game Over screen
- Animations: `idle`, `walk`, `jump`, `fall`, `climb`, `hurt`, `die` (use whatever Kenney frames exist; flip with `flip_h`)
- Dust particles on land/run start, small squash & stretch on jump/land (optional but nice)

**Reference skeleton (extend it, do not just copy):**

```gdscript
class_name Player
extends CharacterBody2D

const SPEED := 150.0
const RUN_SPEED := 210.0
const ACCEL := 1100.0
const FRICTION := 1400.0
const AIR_ACCEL := 800.0
const JUMP_VELOCITY := -330.0
const GRAVITY := 900.0
const FALL_GRAVITY := 1300.0
const JUMP_CUT := 0.45
const MAX_FALL := 480.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.12

var coyote := 0.0
var jump_buffer := 0.0
var invincible := 0.0
var on_ladder := false
var dead := false

func _physics_process(delta: float) -> void:
	if dead: return
	_apply_gravity(delta)
	_handle_jump(delta)
	_handle_horizontal(delta)
	move_and_slide()
	_update_animation()
	_check_stomp_and_hazards()
```

Tune the constants to the tile size (18 px tiles → player should clear ~4–5 tiles of height at max jump and ~6–7 tiles of horizontal distance). **Design levels with these numbers in mind** (document max jump height/distance in `ASSET_NOTES.md`).

---

## 7. Objects & Enemies

### Collectibles
- **Coin** (+1 coin, +10 score, SFX, little pop animation). 100 coins = +1 life.
- **Gem** (+50 score, rarer, 3 per level hidden as "star collectibles" — track in save for 100% completion).
- **Food** (Food Expansion): +health (apple/etc.) or bonus score (cake etc.).
- **Heart** (+1 health), **Key** (opens matching door), **1-up** (optional).

### Level objects
- **Flag/Door (goal):** triggers Level Complete (tally coins, gems, time, score; save progress).
- **Checkpoint:** flag changes sprite when activated; sets respawn point.
- **Spikes / Saw / Laser:** damage on contact; saw moves along a path (Tween/PathFollow2D).
- **Spring:** big bounce. **Moving platform:** one-way, horizontal/vertical with configurable distance & speed, carries the player.
- **Falling platform:** shakes 0.4 s then falls, respawns after 3 s.
- **Breakable block:** break by head-bump or stomp, may release a coin/food.
- **Conveyor:** adds velocity to player standing on it.
- **Ladder:** Area2D that toggles climb state.
- **Locked door + key:** key shown in HUD.
- Kill zone at the bottom of the level (fall = lose life).

### Enemies (all share `enemy_base.gd`: health, stomp-to-kill, contact damage, death animation + score popup)
- **Walker:** patrols, turns at walls/ledges (RayCast2D).
- **Flyer:** sine-wave flight, optional chase when player near.
- **Shooter/Turret:** fires bullet on interval toward player, bullets despawn off-screen.
- **Spiker:** cannot be stomped (spikes on top) — teaches the player to avoid.
- **Boss (World 5, and optionally mini-boss at end of worlds 2–4):** 3 phases/hit points, telegraphed attacks, vulnerable window, health bar in HUD, defeat opens the exit and plays a victory jingle. Use the largest enemy sprite available (scale up if needed) and make it fair and beatable in 1–3 minutes.

---

## 8. Level Authoring — ASCII → TileMapLayer (robust, no manual editor work)

Because you are coding without clicking in the Godot editor, define levels as text files in `levels_data/` and build them at runtime with `level_loader.gd`.

**Legend (define in `level_loader.gd` and keep documented in `docs/ASSET_NOTES.md`):**

```
 .  empty            #  solid ground (auto-select top/edge/inner tile via neighbor check)
 =  one-way platform  b  breakable block      ?  item block
 ^  spikes            ~  water/lava (hazard)  H  ladder
 c  coin              g  gem                  f  food        h  heart     k  key
 P  player start      F  flag/goal            C  checkpoint  D  locked door
 s  spring            M  moving platform      T  falling platform
 w  walker enemy      y  flyer enemy          u  shooter     X  spiker      B  boss
 S  saw               L  laser                >  conveyor right   <  conveyor left
```

Rules:
- Each level: **width 150–300 tiles, height 18–30 tiles**, a clear start → goal path, 1–2 checkpoints, 3 hidden gems, optional secret areas, and a difficulty curve (teach → test → twist).
- Auto-tiling: for `#` choose the sprite from the tileset based on the 4/8 neighbors (top-left, top, top-right, left-fill, etc.) using the tile indices recorded in `ASSET_NOTES.md`. Implement `_autotile(cell)` yourself, or configure TileSet **terrains** via script — whichever is more reliable.
- Backgrounds: use the Kenney backgrounds with `ParallaxBackground`/`Parallax2D` (2–3 layers, tiled horizontally, different scroll scales). Set a world-specific background color as fallback.
- Level metadata (first lines of the file or a separate `.json`): `name`, `world`, `theme`, `music`, `time_limit` (optional), `background`, `tileset`.
- Generate each level's `.tscn` or load directly from ASCII at runtime — either is acceptable, but `scenes/levels/level_X_Y.tscn` must exist (as a thin scene pointing to its data) so the level select can load it.
- Write a validator script: checks that every level has exactly one `P` and at least one `F`, and that no jump gaps exceed the player's max jump distance. **Run it on all levels and fix failures.**

**TileSet generation (`tools/build_tilesets.gd`):** a script (run with `--headless --script`) that creates a `TileSet` per theme: `TileSetAtlasSource` from the packed sheet, `tile_size` matching real tile size, physics layer 0 with full-tile collision polygons (and one-way collision for platform tiles), saved to `res://assets/tilesets/<theme>.tres`. Commit the generated `.tres` files.

---

## 9. UI / Menus (make it look good)

Use Kenney's UI/fonts when available; otherwise style with `StyleBoxFlat` and the pixel font. Theme resource: `assets/ui_theme.tres` applied globally.

**Main Menu (`main_menu.tscn`):**
- Animated parallax background (scrolling clouds/hills), game logo "PIXEL QUEST" with a gentle bob tween, the player character idling/running on a ground strip.
- Buttons: **Play / Continue**, **Level Select**, **Settings**, **Credits**, **Quit**
- Hover/focus animation (scale up, color change), click SFX, menu music.
- Version label and "Made with Godot + Kenney assets" footer.

**Level Select:** grid/world map with worlds as tabs or pages, level cards showing lock state, best score, coins and 3 gem slots; unlocked sequentially.

**Settings:** master/music/SFX sliders (live preview), fullscreen toggle, key hints; saved persistently. **Credits:** Kenney (CC0), Godot Engine, you.

**In-game HUD:** hearts, coins counter with icon, score, lives, keys, gems collected, optional timer, boss health bar. Updates via signals (no polling in `_process`).

**Pause menu:** Resume / Restart level / Settings / Main menu (uses `get_tree().paused`, `process_mode = ALWAYS`).
**Level Complete:** animated tally (coins, gems, time bonus), buttons Next / Replay / Menu.
**Game Over:** Retry (restart level, reset lives to 3) / Main menu.
**Win screen** after the final boss with credits-style summary.
**Transitions:** fade/iris wipe between all scenes.

---

## 10. Audio

- SFX (named keys in `AudioManager`): `jump, land, coin, gem, hurt, die, stomp, spring, break, key, door, checkpoint, click, hover, win, lose, shoot, boss_hit, boss_die`
- Music: menu, one track per world (or 2–3 shared), boss, level-complete jingle, game-over jingle.
- Create `Master/Music/SFX` buses (`default_bus_layout.tres`), music loops seamlessly.
- **Fallback if no audio files exist:** generate short procedural beeps with `AudioStreamWAV`/`AudioStreamGenerator` so the game is never silent and never crashes on a missing file.

---

## 11. Polish Checklist (do all of these)

- Screen shake on damage/boss hits; hit-stop (very short) on stomp
- Particle effects: coin sparkle, enemy poof, dust, block-break debris
- Floating score popups; smooth coin counter animation
- Camera: smoothing, look-ahead, level limits so the camera never shows outside the map
- Squash/stretch, blinking invincibility, flashing on enemy hit
- Animated tiles/objects (water, coins, flag) where frames exist
- Consistent pixel scaling, no blurry textures, no sub-pixel jitter
- Consistent z-ordering (background < tiles < objects < enemies < player < foreground < UI)
- Collision layers defined and named: `1 world, 2 player, 3 enemy, 4 hazard, 5 collectible, 6 one_way, 7 player_hurtbox, 8 enemy_hurtbox`
- No console errors/warnings on a full playthrough

---

## 12. Build Phases (execute in order; test after each)

1. **Project setup:** create project, `project.godot` settings, folders, input map, autoloads, `ASSET_NOTES.md` after inspecting assets. ✅ Gate: project opens and runs headless with 0 errors.
2. **TileSets & level loader:** `build_tilesets.gd`, `level_loader.gd`, one test level with all basic tiles. ✅ Gate: tiles render correctly, collisions work.
3. **Player:** full controller, animations, camera. ✅ Gate: movement feels tight (coyote/buffer/variable jump verified).
4. **Collectibles, goal, checkpoints, HUD, GameState.**
5. **Enemies & hazards** (walker, flyer, spikes, kill zone, damage/death/respawn flow).
6. **Advanced objects:** moving/falling platforms, springs, breakable blocks, ladders, keys/doors, conveyors, shooters.
7. **Levels:** author World 1 (3 levels) completely, play-test, then Worlds 2–5. Run the validator.
8. **Boss fight(s).**
9. **Menus & flow:** main menu, level select, settings, pause, game over, level complete, win screen, transitions, save/load.
10. **Audio** integration and mixing.
11. **Polish** (§11) and balancing (lives, difficulty ramp, coin placement).
12. **Full QA pass** (below) and **export**.

---

## 13. QA Checklist (must pass before declaring done)

- [ ] `--headless --import --quit` finishes with no errors or warnings caused by our code
- [ ] Every level loads, is beatable start→goal, has a checkpoint and 3 gems
- [ ] Level validator passes for all levels
- [ ] Player can't get stuck in walls, ladders, or moving platforms; no soft-locks after death/respawn
- [ ] Pause works everywhere (including during transitions/boss); timers/tweens respect pause
- [ ] Save/load works: quit & relaunch keeps progress, settings and best scores; corrupted/missing save file handled gracefully
- [ ] Game Over → retry resets state correctly; Win screen reachable
- [ ] Menus fully usable with keyboard and gamepad
- [ ] Fullscreen toggle and resizing keep the pixel-perfect look
- [ ] Stable 60 FPS (no per-frame node searches, signals used, groups cached)
- [ ] All missing-asset paths are handled without crashes

---

## 14. Export & Delivery

1. Create `export_presets.cfg` for **Windows Desktop** (embed PCK optional). If export templates are missing, tell the user: *Editor → Manage Export Templates → Download and Install.*
2. Export command:
```powershell
& "D:\Apps\GODOT\GodotT\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:\Apps\GODOT\GodotT\Projects\PixelQuest" --export-release "Windows Desktop" "D:\Apps\GODOT\GodotT\Projects\PixelQuest\build\PixelQuest.exe"
```
3. Write `README.md`: how to run, controls, level list, credits (**Kenney.nl — CC0**, Godot Engine), known issues.
4. Add a custom window icon (use a Kenney character frame) and set the project name/description.

---

## 15. Code Quality Rules

- Typed GDScript everywhere; small single-purpose scripts; no giant god-scripts
- `class_name` for reusable types (`Player`, `EnemyBase`, `Collectible`)
- Communicate via **signals** and autoload state, not hard node-path lookups
- Use groups (`"player"`, `"enemy"`, `"hazard"`) for queries
- Constants/enums instead of magic numbers; exported variables (`@export`) for tunable object/enemy parameters
- Comment non-obvious logic only; keep functions short
- Handle null/missing nodes defensively (`is_instance_valid`)
- Use `Timer`/`Tween`/`await` carefully and free everything on scene exit (no leaks)
- Commit-ready structure: no stray files, no unused scenes

---

## 16. Definition of Done

A player can launch `PixelQuest.exe`, see a beautiful animated main menu, start a new game, play through **all worlds with distinct visual themes**, collect coins/gems/food, fight enemies and bosses, die and respawn, pause, change settings, save progress, finish the game, and reach a win screen — with **no crashes, no missing-asset errors, tight controls, and satisfying audio/visual feedback.**

**When finished, report:** what was built, how to run it, controls, any asset the user still needs to download, and known limitations.

> **Go. Build the whole game. Do not ask for permission between phases — only stop if blocked by something you truly cannot resolve (e.g., missing downloads), and in that case build everything else first.**
