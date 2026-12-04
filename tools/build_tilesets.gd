extends SceneTree

const TILE_SIZE := Vector2i(18, 18)


func _init() -> void:
	var configs := [
		{
			"out": "res://assets/tilesets/world1.tres",
			"tex": "res://assets/kenney/pixel-platformer/Tilemap/tilemap_packed.png",
			"cols": 20,
			"rows": 9,
			"solid": [
				Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
				Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
				Vector2i(4, 0), Vector2i(5, 0), Vector2i(4, 1), Vector2i(5, 1),
				Vector2i(6, 0), Vector2i(6, 1), Vector2i(9, 0), Vector2i(9, 1),
			],
			"one_way": [Vector2i(8, 2), Vector2i(9, 2), Vector2i(10, 2)],
		},
		{
			"out": "res://assets/tilesets/world2.tres",
			"tex": "res://assets/kenney/pixel-platformer-farm-expansion/Tilemap/tilemap_packed.png",
			"cols": 16,
			"rows": 7,
			"solid": [
				Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
				Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
				Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
				Vector2i(12, 0), Vector2i(13, 0), Vector2i(14, 0), Vector2i(15, 0),
			],
			"one_way": [Vector2i(12, 4), Vector2i(13, 4), Vector2i(14, 4)],
		},
		{
			"out": "res://assets/tilesets/world3.tres",
			"tex": "res://assets/kenney/pixel-platformer-food-expansion/Tilemap/tilemap_packed.png",
			"cols": 16,
			"rows": 7,
			"solid": [
				Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
				Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
				Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
				Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0), Vector2i(7, 0),
				Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1), Vector2i(7, 1),
				Vector2i(5, 2),
			],
			"one_way": [Vector2i(10, 0), Vector2i(11, 0), Vector2i(12, 0)],
		},
		{
			"out": "res://assets/tilesets/world4.tres",
			"tex": "res://assets/kenney/pixel-platformer-blocks/Tilemap/rock_packed.png",
			"cols": 9,
			"rows": 9,
			"solid": [
				Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
				Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 1),
				Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2),
				Vector2i(7, 1), Vector2i(8, 1),
			],
			"one_way": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
		},
		{
			"out": "res://assets/tilesets/world5.tres",
			"tex": "res://assets/kenney/pixel-platformer-industrial-expansion/Tilemap/tilemap_packed.png",
			"cols": 16,
			"rows": 7,
			"solid": [
				Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
				Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
				Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
				Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 5), Vector2i(10, 5),
			],
			"one_way": [Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0)],
		},
	]

	for cfg in configs:
		var ok := _build_one(cfg)
		if not ok:
			quit(1)
			return

	print("All 5 TileSets generated successfully.")
	quit(0)


func _build_one(cfg: Dictionary) -> bool:
	var tex_path: String = cfg["tex"]
	var tex := load(tex_path) as Texture2D
	if tex == null:
		push_error("Failed to load texture: " + tex_path)
		return false

	var ts := TileSet.new()
	ts.tile_size = TILE_SIZE

	# Physics layer 0: solid world (layer 1)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	# Physics layer 1: one-way platforms (layer 6 = bit 5 = 32)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(1, 32)
	ts.set_physics_layer_collision_mask(1, 0)

	var source := TileSetAtlasSource.new()
	source.texture = tex
	source.texture_region_size = TILE_SIZE
	ts.add_source(source, 0)

	var full_poly := PackedVector2Array([
		Vector2(-9, -9), Vector2(9, -9), Vector2(9, 9), Vector2(-9, 9)
	])
	var one_way_poly := PackedVector2Array([
		Vector2(-9, -9), Vector2(9, -9), Vector2(9, -3), Vector2(-9, -3)
	])

	var solid_list: Array = cfg["solid"]
	for coords: Vector2i in solid_list:
		if not source.has_tile(coords):
			source.create_tile(coords)
		var td := source.get_tile_data(coords, 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, full_poly)

	var one_way_list: Array = cfg["one_way"]
	for coords: Vector2i in one_way_list:
		if not source.has_tile(coords):
			source.create_tile(coords)
		var td := source.get_tile_data(coords, 0)
		td.add_collision_polygon(1)
		td.set_collision_polygon_points(1, 0, one_way_poly)
		td.set_collision_polygon_one_way(1, 0, true)

	var out_path: String = cfg["out"]
	var err := ResourceSaver.save(ts, out_path)
	if err != OK:
		push_error("Failed to save TileSet: %s (err=%d)" % [out_path, err])
		return false
	print("Saved TileSet: ", out_path)
	return true
