extends SceneTree

const WIDTH: int = 160
const HEIGHT: int = 20

const LEVEL_NAMES: Dictionary = {
	"1_1": "Meadow Stroll",
	"1_2": "Breezy Bridges",
	"1_3": "Sunlit Cliffs",
	"2_1": "Harvest Fields",
	"2_2": "Spring Barn",
	"2_3": "Windmill Ridge",
	"3_1": "Caramel Canyon",
	"3_2": "Frosting Falls",
	"3_3": "Sugar Rush",
	"4_1": "Stone Depths",
	"4_2": "Locked Vaults",
	"4_3": "Crystal Shafts",
	"5_1": "Factory Floor",
	"5_2": "Laser Foundry",
	"5_3": "Mecha Titan Core",
}


func _init() -> void:
	for w in range(1, 6):
		for l in range(1, 4):
			_build_level(w, l)
			_write_tscn(w, l)
	print("Generated 15 levels and 15 .tscn scenes.")
	quit(0)


func _make_grid() -> Array:
	var g: Array = []
	for y in HEIGHT:
		var row: Array = []
		for x in WIDTH:
			row.append(".")
		g.append(row)
	return g


func _fill_ground(g: Array, x0: int, x1: int, top_y: int) -> void:
	for x in range(maxi(0, x0), mini(WIDTH, x1 + 1)):
		for y in range(top_y, HEIGHT):
			g[y][x] = "#"


func _fill_plat(g: Array, x0: int, x1: int, y: int) -> void:
	for x in range(maxi(0, x0), mini(WIDTH, x1 + 1)):
		g[y][x] = "="


func _place_coins(g: Array, x0: int, x1: int, y: int, step: int = 2) -> void:
	var x := x0
	while x <= x1:
		if x >= 0 and x < WIDTH and y >= 0 and y < HEIGHT and g[y][x] == ".":
			g[y][x] = "c"
		x += step


func _place_ladder(g: Array, x: int, y_top: int, y_bot: int) -> void:
	for y in range(y_top, y_bot + 1):
		if g[y][x] == ".":
			g[y][x] = "H"


func _build_level(w: int, l: int) -> void:
	var g := _make_grid()
	var key := "%d_%d" % [w, l]
	var ground_y := 16

	# Safe starting platform
	_fill_ground(g, 0, 14, ground_y)
	g[ground_y - 1][3] = "P"
	_place_coins(g, 6, 12, ground_y - 2, 2)

	if w == 5 and l == 3:
		_populate_boss_level(g, ground_y)
	else:
		_populate_standard_level(g, w, l, ground_y)

	# Safe ending platform & Flag
	_fill_ground(g, WIDTH - 14, WIDTH - 1, ground_y)
	if w != 5 or l != 3:
		g[ground_y - 1][WIDTH - 6] = "F"
		_place_coins(g, WIDTH - 12, WIDTH - 8, ground_y - 2, 2)

	var path := "res://levels_data/level_%s.txt" % key
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_line("@name: %s" % LEVEL_NAMES.get(key, "Level " + key))
	f.store_line("@world: %d" % w)
	f.store_line("@music: world%d" % w)
	for y in HEIGHT:
		var line := ""
		for x in WIDTH:
			line += g[y][x]
		f.store_line(line)
	f.close()


func _populate_standard_level(g: Array, w: int, l: int, gy: int) -> void:
	var seed_offset := w * 7 + l * 3

	# Section 1: Teach (x = 15..55)
	_fill_ground(g, 15, 30, gy)
	g[gy - 4][20] = "?"
	g[gy - 4][22] = "b"
	g[gy - 4][23] = "?"
	_place_coins(g, 20, 24, gy - 5, 1)
	if w == 1:
		g[gy - 1][26] = "w"
	elif w == 2:
		g[gy - 1][25] = "s"
		_fill_plat(g, 26, 30, gy - 5)
		_place_coins(g, 26, 30, gy - 6, 1)
	elif w == 3:
		g[gy - 2][22] = "f"
		g[gy - 4][26] = "T"
		g[gy - 4][28] = "T"
	elif w == 4:
		_fill_ground(g, 26, 30, gy - 4)
		_place_ladder(g, 25, gy - 4, gy - 1)
		g[gy - 5][28] = "k"
	elif w == 5:
		g[gy][20] = ">"
		g[gy][21] = ">"
		g[gy][22] = ">"
		g[gy - 1][26] = "w"

	# Small gap (3 tiles) + pit
	_fill_ground(g, 34, 54, gy - (1 if l >= 2 else 0))
	var s1y := gy - (1 if l >= 2 else 0)
	_place_coins(g, 36, 42, s1y - 2, 2)
	g[s1y - 1][44] = "^"
	g[s1y - 1][45] = "^"
	_fill_plat(g, 42, 47, s1y - 4)
	g[s1y - 5][44] = "g"  # Gem 1!
	if w >= 2:
		g[s1y - 3][50] = "y"
	else:
		g[s1y - 1][50] = "w"

	# Section 2: Mid + Checkpoint (x = 58..105)
	_fill_ground(g, 58, 76, gy)
	g[gy - 1][60] = "C"  # Checkpoint 1
	if l >= 2:
		g[gy - 1][63] = "h"  # Helpful heart

	# Water/Acid hazard pit with platforms (x = 77..92)
	_fill_ground(g, 77, 92, gy + 2)
	for wx in range(77, 93):
		g[gy + 1][wx] = "~"
	if w == 2 or w == 5:
		g[gy - 1][79] = "M"
		g[gy - 1][86] = "M"
		_place_coins(g, 80, 88, gy - 3, 2)
	elif w == 3:
		_fill_plat(g, 78, 80, gy - 1)
		g[gy - 2][82] = "T"
		g[gy - 2][84] = "T"
		_fill_plat(g, 86, 89, gy - 1)
		g[gy - 3][87] = "f"
	else:
		_fill_plat(g, 78, 81, gy - 1)
		_fill_plat(g, 84, 87, gy - 2)
		_fill_plat(g, 89, 91, gy - 1)
		_place_coins(g, 84, 87, gy - 3, 1)

	# Upper secret path for Gem 2
	_fill_plat(g, 66, 72, gy - 5)
	_fill_plat(g, 76, 82, gy - 6)
	g[gy - 7][79] = "g"  # Gem 2!
	if w >= 3:
		g[gy - 7][81] = "f"

	_fill_ground(g, 93, 108, gy)
	if w == 4:
		_fill_ground(g, 102, 104, gy - 5)
		g[gy - 1][102] = "D"
		g[gy - 2][102] = "D"
		g[gy - 3][102] = "D"
		g[gy - 4][102] = "D"
	elif w == 5:
		g[gy - 1][97] = "S"
		g[gy - 2][103] = "L"
	else:
		g[gy - 1][98] = "w"
		if w >= 2:
			g[gy - 1][104] = "w"

	# Section 3: Twist / Climax (x = 112..145)
	_fill_ground(g, 112, 128, gy - 2)
	g[gy - 3][114] = "C"  # Checkpoint 2
	if w >= 4:
		g[gy - 3][120] = "u"
		g[gy - 3][125] = "X"
	elif w >= 2:
		g[gy - 5][121] = "y"
		g[gy - 3][124] = "w"
	else:
		g[gy - 3][119] = "w"
		g[gy - 3][124] = "^"

	# Final jump challenge + Gem 3
	_fill_plat(g, 131, 134, gy - 3)
	_fill_plat(g, 137, 141, gy - 5)
	g[gy - 6][139] = "g"  # Gem 3!
	_fill_ground(g, 132, 143, gy)
	if seed_offset % 2 == 0:
		g[gy - 1][136] = "b"
		g[gy - 1][137] = "b"
	else:
		g[gy - 1][136] = "s"
	_place_coins(g, 134, 141, gy - 1, 2)


func _populate_boss_level(g: Array, gy: int) -> void:
	# Gauntlet leading to Boss Arena
	_fill_ground(g, 15, 42, gy)
	g[gy][20] = ">"
	g[gy][21] = ">"
	g[gy][22] = ">"
	g[gy - 1][26] = "S"
	_fill_plat(g, 24, 30, gy - 4)
	g[gy - 5][27] = "g"  # Gem 1
	g[gy - 1][36] = "u"

	_fill_ground(g, 46, 72, gy)
	g[gy - 1][48] = "C"
	g[gy - 1][52] = "h"
	g[gy - 3][58] = "L"
	_fill_plat(g, 56, 63, gy - 5)
	g[gy - 6][60] = "g"  # Gem 2
	g[gy - 1][68] = "w"

	# Bridge to Arena
	_fill_plat(g, 75, 79, gy - 1)
	g[gy - 1][82] = "M"
	_fill_ground(g, 88, 105, gy)
	g[gy - 1][90] = "C"  # Pre-boss checkpoint
	g[gy - 1][93] = "h"
	g[gy - 1][95] = "h"
	_fill_plat(g, 96, 100, gy - 4)
	g[gy - 5][98] = "g"  # Gem 3

	# Boss Arena (x = 106..145) with walls/platforms for dodging
	_fill_ground(g, 106, 145, gy)
	_fill_plat(g, 112, 118, gy - 4)
	_fill_plat(g, 130, 136, gy - 4)
	g[gy - 2][132] = "B"  # Mecha Titan Boss!
	g[gy - 1][WIDTH - 6] = "F"  # Flag (unlocks when boss dies)


func _write_tscn(w: int, l: int) -> void:
	var tscn := """[gd_scene load_steps=2 format=3]

[ext_resource type="PackedScene" path="res://scenes/levels/level_base.tscn" id="1"]

[node name="Level_%d_%d" instance=ExtResource("1")]
level_data_path = "res://levels_data/level_%d_%d.txt"
world_number = %d
level_number = %d
""" % [w, l, w, l, w, l]
	var f := FileAccess.open("res://scenes/levels/level_%d_%d.tscn" % [w, l], FileAccess.WRITE)
	f.store_string(tscn)
	f.close()
