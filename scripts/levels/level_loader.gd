class_name LevelLoader
extends RefCounted

const TILE_SIZE: int = 18

const WORLD_TILES: Dictionary = {
	1: {
		"single": Vector2i(0, 0),
		"top_left": Vector2i(1, 1),
		"top_mid": Vector2i(2, 1),
		"top_right": Vector2i(3, 1),
		"top_single": Vector2i(0, 1),
		"float_left": Vector2i(1, 0),
		"float_mid": Vector2i(2, 0),
		"float_right": Vector2i(3, 0),
		"fill": Vector2i(4, 0),
		"plat_left": Vector2i(8, 2),
		"plat_mid": Vector2i(9, 2),
		"plat_right": Vector2i(10, 2),
	},
	2: {
		"single": Vector2i(0, 0),
		"top_left": Vector2i(1, 1),
		"top_mid": Vector2i(2, 1),
		"top_right": Vector2i(3, 1),
		"top_single": Vector2i(0, 1),
		"float_left": Vector2i(1, 0),
		"float_mid": Vector2i(2, 0),
		"float_right": Vector2i(3, 0),
		"fill": Vector2i(1, 2),
		"plat_left": Vector2i(12, 4),
		"plat_mid": Vector2i(13, 4),
		"plat_right": Vector2i(14, 4),
	},
	3: {
		"single": Vector2i(0, 0),
		"top_left": Vector2i(1, 1),
		"top_mid": Vector2i(2, 1),
		"top_right": Vector2i(3, 1),
		"top_single": Vector2i(0, 1),
		"float_left": Vector2i(1, 0),
		"float_mid": Vector2i(2, 0),
		"float_right": Vector2i(3, 0),
		"fill": Vector2i(1, 2),
		"plat_left": Vector2i(10, 0),
		"plat_mid": Vector2i(11, 0),
		"plat_right": Vector2i(12, 0),
	},
	4: {
		"single": Vector2i(3, 0),
		"top_left": Vector2i(3, 1),
		"top_mid": Vector2i(4, 1),
		"top_right": Vector2i(5, 1),
		"top_single": Vector2i(3, 0),
		"float_left": Vector2i(3, 0),
		"float_mid": Vector2i(4, 0),
		"float_right": Vector2i(5, 0),
		"fill": Vector2i(4, 2),
		"plat_left": Vector2i(0, 0),
		"plat_mid": Vector2i(1, 0),
		"plat_right": Vector2i(2, 0),
	},
	5: {
		"single": Vector2i(0, 0),
		"top_left": Vector2i(1, 1),
		"top_mid": Vector2i(2, 1),
		"top_right": Vector2i(3, 1),
		"top_single": Vector2i(0, 1),
		"float_left": Vector2i(1, 0),
		"float_mid": Vector2i(2, 0),
		"float_right": Vector2i(3, 0),
		"fill": Vector2i(1, 2),
		"plat_left": Vector2i(4, 0),
		"plat_mid": Vector2i(5, 0),
		"plat_right": Vector2i(6, 0),
	},
}


static func parse_file(path: String) -> Dictionary:
	var result := {
		"meta": {"name": "Level", "world": 1, "music": "world1"},
		"grid": [] as Array[String],
		"width": 0,
		"height": 0,
	}
	if not FileAccess.file_exists(path):
		push_error("LevelLoader: missing file %s" % path)
		return result
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return result
	var lines: Array[String] = []
	while not f.eof_reached():
		var line := f.get_line().rstrip("\r\n")
		if line.begins_with("@"):
			var colon := line.find(":")
			if colon > 1:
				var k := line.substr(1, colon - 1).strip_edges()
				var v := line.substr(colon + 1).strip_edges()
				result["meta"][k] = v
		elif line.length() > 0:
			lines.append(line)
	f.close()

	var max_w := 0
	for l in lines:
		max_w = maxi(max_w, l.length())
	for i in lines.size():
		if lines[i].length() < max_w:
			lines[i] = lines[i] + ".".repeat(max_w - lines[i].length())

	result["grid"] = lines
	result["width"] = max_w
	result["height"] = lines.size()
	return result


static func build_level(level_root: Node2D, tilemap: TileMapLayer, objects_root: Node2D, data_path: String) -> Dictionary:
	var parsed := parse_file(data_path)
	var meta: Dictionary = parsed["meta"]
	var grid: Array[String] = parsed["grid"]
	var w: int = parsed["width"]
	var h: int = parsed["height"]
	var world_id := int(meta.get("world", 1))

	var ts_path := "res://assets/tilesets/world%d.tres" % clampi(world_id, 1, 5)
	if ResourceLoader.exists(ts_path):
		tilemap.tile_set = load(ts_path) as TileSet

	var map_cfg: Dictionary = WORLD_TILES.get(world_id, WORLD_TILES[1])
	var gem_idx := 0
	var food_idx := 0
	var player_pos := Vector2(36, 36)
	var flag_node: Area2D = null
	var boss_node: Node2D = null

	var collectible_script := preload("res://scripts/objects/collectible.gd")
	var flag_script := preload("res://scripts/objects/flag.gd")
	var checkpoint_script := preload("res://scripts/objects/checkpoint.gd")
	var spikes_script := preload("res://scripts/objects/spikes.gd")
	var spring_script := preload("res://scripts/objects/spring.gd")
	var door_script := preload("res://scripts/objects/door.gd")
	var ladder_script := preload("res://scripts/objects/ladder.gd")
	var moving_script := preload("res://scripts/objects/moving_platform.gd")
	var falling_script := preload("res://scripts/objects/falling_platform.gd")
	var breakable_script := preload("res://scripts/objects/breakable_block.gd")
	var item_script := preload("res://scripts/objects/item_block.gd")
	var saw_script := preload("res://scripts/objects/saw.gd")
	var laser_script := preload("res://scripts/objects/laser.gd")
	var conveyor_script := preload("res://scripts/objects/conveyor.gd")
	var water_script := preload("res://scripts/objects/water_hazard.gd")
	var walker_script := preload("res://scripts/enemies/walker.gd")
	var flyer_script := preload("res://scripts/enemies/flyer.gd")
	var shooter_script := preload("res://scripts/enemies/shooter.gd")
	var spiker_script := preload("res://scripts/enemies/spiker.gd")
	var boss_script := preload("res://scripts/enemies/boss.gd")

	for y in h:
		var row: String = grid[y]
		for x in w:
			var ch := row[x]
			var cell := Vector2i(x, y)
			var world_pos := Vector2(x * TILE_SIZE + 9, y * TILE_SIZE + 9)

			match ch:
				"#":
					var atlas := _pick_solid_tile(grid, x, y, w, h, map_cfg)
					tilemap.set_cell(cell, 0, atlas)
				"=":
					var has_l := x > 0 and grid[y][x - 1] == "="
					var has_r := x < w - 1 and grid[y][x + 1] == "="
					var atlas: Vector2i = map_cfg["plat_mid"]
					if not has_l and has_r:
						atlas = map_cfg["plat_left"]
					elif has_l and not has_r:
						atlas = map_cfg["plat_right"]
					tilemap.set_cell(cell, 0, atlas)
				"P":
					player_pos = world_pos
				"F":
					var fl := Area2D.new()
					fl.set_script(flag_script)
					fl.position = world_pos
					objects_root.add_child(fl)
					flag_node = fl
				"C":
					var cp := Area2D.new()
					cp.set_script(checkpoint_script)
					cp.position = world_pos
					objects_root.add_child(cp)
				"c":
					var co := Area2D.new()
					co.set_script(collectible_script)
					co.set("kind", Collectible.Kind.COIN)
					co.position = world_pos
					objects_root.add_child(co)
				"g":
					var gm := Area2D.new()
					gm.set_script(collectible_script)
					gm.set("kind", Collectible.Kind.GEM)
					gm.set("gem_index", gem_idx)
					gem_idx += 1
					gm.position = world_pos
					objects_root.add_child(gm)
				"f":
					var fd := Area2D.new()
					fd.set_script(collectible_script)
					fd.set("kind", Collectible.Kind.FOOD)
					fd.set("food_variant", food_idx)
					food_idx += 1
					fd.position = world_pos
					objects_root.add_child(fd)
				"h":
					var ht := Area2D.new()
					ht.set_script(collectible_script)
					ht.set("kind", Collectible.Kind.HEART)
					ht.position = world_pos
					objects_root.add_child(ht)
				"k":
					var ky := Area2D.new()
					ky.set_script(collectible_script)
					ky.set("kind", Collectible.Kind.KEY)
					ky.position = world_pos
					objects_root.add_child(ky)
				"D":
					var dr := StaticBody2D.new()
					dr.set_script(door_script)
					dr.position = world_pos
					objects_root.add_child(dr)
				"b":
					var br := StaticBody2D.new()
					br.set_script(breakable_script)
					br.position = world_pos
					objects_root.add_child(br)
				"?":
					var ib := StaticBody2D.new()
					ib.set_script(item_script)
					ib.position = world_pos
					objects_root.add_child(ib)
				"^":
					var sp := Area2D.new()
					sp.set_script(spikes_script)
					sp.position = world_pos
					objects_root.add_child(sp)
				"~":
					var wt := Area2D.new()
					wt.set_script(water_script)
					wt.set("is_acid", world_id == 5)
					wt.position = world_pos
					objects_root.add_child(wt)
				"H":
					var ld := Area2D.new()
					ld.set_script(ladder_script)
					ld.position = world_pos
					objects_root.add_child(ld)
				"s":
					var sr := Area2D.new()
					sr.set_script(spring_script)
					sr.position = world_pos
					objects_root.add_child(sr)
				"M":
					var mp := AnimatableBody2D.new()
					mp.set_script(moving_script)
					mp.position = world_pos
					objects_root.add_child(mp)
				"T":
					var fp := StaticBody2D.new()
					fp.set_script(falling_script)
					fp.position = world_pos
					objects_root.add_child(fp)
				">":
					var cvr := StaticBody2D.new()
					cvr.set_script(conveyor_script)
					cvr.set("direction", 1.0)
					cvr.position = world_pos
					objects_root.add_child(cvr)
				"<":
					var cvl := StaticBody2D.new()
					cvl.set_script(conveyor_script)
					cvl.set("direction", -1.0)
					cvl.position = world_pos
					objects_root.add_child(cvl)
				"S":
					var sw := Area2D.new()
					sw.set_script(saw_script)
					sw.position = world_pos
					objects_root.add_child(sw)
				"L":
					var ls := Area2D.new()
					ls.set_script(laser_script)
					ls.position = world_pos
					objects_root.add_child(ls)
				"w":
					var wk := CharacterBody2D.new()
					wk.set_script(walker_script)
					wk.position = world_pos
					objects_root.add_child(wk)
				"y":
					var fl_e := CharacterBody2D.new()
					fl_e.set_script(flyer_script)
					fl_e.position = world_pos
					objects_root.add_child(fl_e)
				"u":
					var sh := CharacterBody2D.new()
					sh.set_script(shooter_script)
					sh.position = world_pos
					objects_root.add_child(sh)
				"X":
					var xk := CharacterBody2D.new()
					xk.set_script(spiker_script)
					xk.position = world_pos
					objects_root.add_child(xk)
				"B":
					var bs := CharacterBody2D.new()
					bs.set_script(boss_script)
					bs.position = world_pos
					objects_root.add_child(bs)
					boss_node = bs

	if boss_node != null and flag_node != null:
		flag_node.set_locked(true)
		boss_node.connect("boss_defeated", func() -> void:
			if is_instance_valid(flag_node):
				flag_node.set_locked(false)
				SpriteHelper.spawn_popup(level_root, flag_node.global_position + Vector2(0, -24), "EXIT OPEN!", Color(0.4, 1.0, 0.5))
		)

	return {
		"meta": meta,
		"player_pos": player_pos,
		"flag": flag_node,
		"bounds": Rect2i(0, 0, w * TILE_SIZE, h * TILE_SIZE),
		"world_id": world_id,
	}


static func _pick_solid_tile(grid: Array[String], x: int, y: int, w: int, h: int, cfg: Dictionary) -> Vector2i:
	var up := y > 0 and grid[y - 1][x] == "#"
	var down := y < h - 1 and grid[y + 1][x] == "#"
	var left := x > 0 and grid[y][x - 1] == "#"
	var right := x < w - 1 and grid[y][x + 1] == "#"

	if up:
		return cfg["fill"]
	if not down:
		if not left and not right:
			return cfg["single"]
		if not left:
			return cfg["float_left"]
		if not right:
			return cfg["float_right"]
		return cfg["float_mid"]
	if not left and not right:
		return cfg["top_single"]
	if not left:
		return cfg["top_left"]
	if not right:
		return cfg["top_right"]
	return cfg["top_mid"]
