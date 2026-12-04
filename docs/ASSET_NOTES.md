# Pixel Quest — Asset & Physics Notes

Single source of truth for Kenney pack layouts, tile indices (`col, row`, 0-indexed), character frames, and physics metrics.

## 1. Tile & Sprite Dimensions

| Pack | Packed Sheet | Sheet Size (px) | Grid | Tile Size |
|---|---|---|---|---|
| `pixel-platformer` | `Tilemap/tilemap_packed.png` | 360 × 162 | 20 × 9 | 18 × 18 |
| `pixel-platformer` (chars) | `Tilemap/tilemap-characters_packed.png` | 216 × 72 | 9 × 3 | 24 × 24 |
| `pixel-platformer` (bg) | `Tilemap/tilemap-backgrounds_packed.png` | 192 × 72 | 8 × 3 | 24 × 24 |
| `pixel-platformer-blocks` | `Tilemap/{stone,rock,sand,marble}_packed.png` | 162 × 162 | 9 × 9 | 18 × 18 |
| `pixel-platformer-farm-expansion` | `Tilemap/tilemap_packed.png` | 288 × 126 | 16 × 7 | 18 × 18 |
| `pixel-platformer-food-expansion` | `Tilemap/tilemap_packed.png` | 288 × 126 | 16 × 7 | 18 × 18 |
| `pixel-platformer-industrial-expansion` | `Tilemap/tilemap_packed.png` | 288 × 126 | 16 × 7 | 18 × 18 |

Individual sprites also exist in `Tiles/` (18×18) and `Tiles/Characters/` (24×24).

## 2. TileSet Coordinates (`col, row` in packed sheets)

### World 1: Green Meadows (`pixel-platformer/Tilemap/tilemap_packed.png`)
- **Solid Ground (`#`)**:
  - Floating 1-tile-high grass: `(0,0)` single, `(1,0)` left, `(2,0)` mid, `(3,0)` right
  - Top grass (connects down): `(0,1)` single-col, `(1,1)` top-left, `(2,1)` top-mid, `(3,1)` top-right
  - Dirt fill: `(4,0)` / `(5,0)` / `(4,1)` / `(5,1)`
- **One-way platform (`=`)**: `(8,2)` left, `(9,2)` mid, `(10,2)` right (wooden bridge)
- **Breakable block (`b`)**: `(6,1)` crate
- **Item block (`?`)**: `(10,0)` yellow `!` block (used: `(9,0)`)
- **Spikes (`^`)**: `(8,3)`
- **Water (`~`)**: `(13,1)` surface, `(13,2)` deep
- **Ladder (`H`)**: `(11,2)` top, `(11,3)` mid
- **Coin (`c`)**: `(11,7)`, `(12,7)`
- **Gem (`g`)**: `(7,3)`
- **Heart (`h`)**: `(4,2)`
- **Key (`k`)**: `(7,1)`
- **Locked Door (`D`)**: `(8,1)` keyhole block / `(10,6)+(10,7)` door
- **Spring (`s`)**: `(7,5)` idle, `(8,5)` extended
- **Goal Flag (`F`)**: `(11,5)`, `(12,5)` waving + `(11,6)` pole

### World 2: Farm Valley (`pixel-platformer-farm-expansion/Tilemap/tilemap_packed.png`)
- **Solid Ground (`#`)**:
  - Floating 1-tile-high: `(0,0)` single, `(1,0)` left, `(2,0)` mid, `(3,0)` right
  - Top connected: `(0,1)` single-col, `(1,1)` top-left, `(2,1)` top-mid, `(3,1)` top-right
  - Dirt fill: `(1,2)` / `(2,2)`
- **One-way platform (`=`)**: `(12,4)` left, `(13,4)` mid, `(14,4)` right (birch platform)

### World 3: Sweet Canyon (`pixel-platformer-food-expansion/Tilemap/tilemap_packed.png`)
- **Solid Ground (`#`)**:
  - Chocolate/caramel cake: `(0,0)-(3,0)` floating, `(0,1)-(3,1)` top, `(1,2)` fill
  - Pink frosting cake: `(4,0)-(7,0)` floating, `(4,1)-(7,1)` top, `(5,2)` fill
- **One-way platform (`=`)**: `(10,0)` left, `(11,0)` mid, `(12,0)` right (wafer)
- **Food collectibles (`f`)**: `(13,0)` donut, `(14,0)` pink donut, `(12,3)` burger, `(13,6)` pie/pizza

### World 4: Block Caves (`pixel-platformer-blocks/Tilemap/rock_packed.png`)
- **Solid Ground (`#`)**:
  - Rock bevelled: `(3,0)` top-single, `(3,1)` top-left, `(4,1)` top-mid, `(5,1)` top-right, `(4,2)` fill, `(7,1)` brick
- **One-way platform (`=`)**: `(0,0)` / `(1,0)` / `(2,0)` stone ledge

### World 5: Industrial Zone (`pixel-platformer-industrial-expansion/Tilemap/tilemap_packed.png`)
- **Solid Ground (`#`)**:
  - Metal-plated ground: `(0,0)-(3,0)` floating, `(0,1)-(3,1)` top, `(1,2)` fill
- **One-way platform (`=`)**: `(4,0)` left, `(5,0)` mid, `(6,0)` right (orange I-beam)
- **Acid hazard (`~`)**: `(14,0)` surface, `(14,1)` deep
- **Conveyor (`>`, `<`)**: `(4,5)` left, `(5,5)` mid, `(6,5)` right

## 3. Characters & Enemies (`pixel-platformer/Tilemap/tilemap-characters_packed.png`, 24×24)
- **Player**: `(0,0)` idle, `(1,0)` walk (green alien; `Tiles/Characters/tile_0000.png` & `tile_0001.png`)
- **Walker (`w`)**: `(6,1)`, `(7,1)`, `(8,1)` red spider-bot (`tile_0015..0017`) or `(0,2)..(2,2)` blue bot (`tile_0018..0020`)
- **Flyer (`y`)**: `(6,2)`, `(7,2)`, `(8,2)` bat/bee (`tile_0024..0026`)
- **Shooter (`u`)**: `(2,1)`, `(3,1)` angry yellow block (`tile_0011..0012`)
- **Spiker (`X`)**: `(8,0)` spiky wheel (`tile_0008`)
- **Boss (`B`)**: `(3,2)`, `(4,2)`, `(5,2)` heavy tank bot (`tile_0021..0023`), scaled 2.0×

## 4. Player Physics & Level Design Metrics
- **Tile size**: 18 px
- **Gravity**: `900.0` px/s², **Fall gravity**: `1250.0` px/s², **Terminal velocity**: `480.0` px/s
- **Jump velocity**: `-370.0` px/s (variable cut `0.45`)
- **Max jump height**: ~76 px (**4.2 tiles**) → keep mandatory vertical steps ≤ 3 tiles (54 px)
- **Horizontal speed**: walk `150.0` px/s, run `205.0` px/s
- **Max horizontal jump gap**: ~6.3 tiles walking, ~8.6 tiles running → keep mandatory gaps ≤ 5 tiles (90 px)

## 5. ASCII Level Legend
```
.  empty            #  solid ground (auto-tiled)
=  one-way platform b  breakable block      ?  item block
^  spikes           ~  water/acid hazard    H  ladder
c  coin             g  gem                  f  food        h  heart     k  key
P  player start     F  flag/goal            C  checkpoint  D  locked door
s  spring           M  moving platform      T  falling platform
w  walker enemy     y  flyer enemy          u  shooter     X  spiker      B  boss
S  saw              L  laser                >  conveyor R  <  conveyor L
```
