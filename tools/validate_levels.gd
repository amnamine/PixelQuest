extends SceneTree

const MAX_GAP_TILES: int = 5


func _init() -> void:
	var all_ok := true
	for w in range(1, 6):
		for l in range(1, 4):
			var path := "res://levels_data/level_%d_%d.txt" % [w, l]
			var ok := _validate_one(path, w, l)
			if not ok:
				all_ok = false

	if all_ok:
		print("VALIDATOR PASSED: All 15 levels valid!")
		quit(0)
	else:
		push_error("VALIDATOR FAILED: See errors above.")
		quit(1)


func _parse_txt(path: String) -> Array[String]:
	var f := FileAccess.open(path, FileAccess.READ)
	var lines: Array[String] = []
	if f == null:
		return lines
	while not f.eof_reached():
		var line := f.get_line().rstrip("\r\n")
		if line.length() > 0 and not line.begins_with("@"):
			lines.append(line)
	f.close()
	return lines


func _validate_one(path: String, w: int, l: int) -> bool:
	if not FileAccess.file_exists(path):
		push_error("Missing level file: " + path)
		return false

	var grid := _parse_txt(path)
	var height: int = grid.size()
	var width: int = grid[0].length() if height > 0 else 0

	var p_count := 0
	var f_count := 0
	var c_count := 0
	var g_count := 0
	var b_count := 0
	var k_count := 0
	var d_count := 0

	for y in height:
		var row: String = grid[y]
		for x in row.length():
			match row[x]:
				"P": p_count += 1
				"F": f_count += 1
				"C": c_count += 1
				"g": g_count += 1
				"B": b_count += 1
				"k": k_count += 1
				"D": d_count += 1

	var ok := true
	if width < 150 or height < 18:
		push_error("%s: dimensions %dx%d below minimum 150x18" % [path, width, height])
		ok = false
	if p_count != 1:
		push_error("%s: expected 1 P, found %d" % [path, p_count])
		ok = false
	if f_count < 1:
		push_error("%s: expected >= 1 F, found %d" % [path, f_count])
		ok = false
	if c_count < 1:
		push_error("%s: expected >= 1 C checkpoint, found %d" % [path, c_count])
		ok = false
	if g_count != 3:
		push_error("%s: expected 3 gems (g), found %d" % [path, g_count])
		ok = false
	if d_count > 0 and k_count < 1:
		push_error("%s: has locked door (D) without key (k)" % path)
		ok = false
	if w == 5 and l == 3 and b_count != 1:
		push_error("%s: final boss level must have 1 B, found %d" % [path, b_count])
		ok = false

	var empty_cols := 0
	for x in width:
		var has_support := false
		for y in height:
			var ch := grid[y][x]
			if ch in ["#", "=", "M", "T", "b", "?", ">", "<"]:
				has_support = true
				break
		if not has_support:
			empty_cols += 1
			if empty_cols > MAX_GAP_TILES:
				var has_nearby_m := false
				for mx in range(maxi(0, x - 6), mini(width, x + 7)):
					for my in height:
						if grid[my][mx] == "M":
							has_nearby_m = true
							break
				if not has_nearby_m:
					push_error("%s: gap of %d empty columns at x=%d exceeds max jump" % [path, empty_cols, x])
					ok = false
		else:
			empty_cols = 0

	return ok
