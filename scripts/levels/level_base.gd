extends Node2D

@export_file("*.txt") var level_data_path: String = "res://levels_data/level_1_1.txt"
@export var world_number: int = 1
@export var level_number: int = 1

const WORLD_SKY_COLORS: Dictionary = {
	1: Color(0.55, 0.82, 0.94),
	2: Color(0.95, 0.78, 0.48),
	3: Color(0.98, 0.74, 0.82),
	4: Color(0.16, 0.18, 0.25),
	5: Color(0.19, 0.22, 0.24),
}

@onready var tilemap: TileMapLayer = $TileMapLayer
@onready var objects_root: Node2D = $Objects
@onready var bg_color: ColorRect = $BgLayer/SkyColor

var _player: Player
var _hud: CanvasLayer
var _pause_menu: CanvasLayer
var _game_over: CanvasLayer
var _level_complete: CanvasLayer
var _settings_overlay: Control


func _ready() -> void:
	var info := LevelLoader.build_level(self, tilemap, objects_root, level_data_path)
	var bounds: Rect2i = info["bounds"]
	var world_id: int = info["world_id"]
	var meta: Dictionary = info["meta"]

	bg_color.color = WORLD_SKY_COLORS.get(world_id, WORLD_SKY_COLORS[1])
	_setup_parallax(world_id)
	AudioManager.play_music(str(meta.get("music", "world%d" % world_id)))

	var player_scene := preload("res://scenes/player/player.tscn")
	_player = player_scene.instantiate() as Player
	_player.position = info["player_pos"]
	add_child(_player)
	_player.set_camera_limits(bounds)
	_player.game_over_triggered.connect(_on_game_over)

	_setup_kill_zone(bounds)
	_setup_ui()

	var flag_node: Area2D = info["flag"]
	if flag_node != null:
		flag_node.connect("goal_reached", _on_goal_reached)


func _setup_parallax(world_id: int) -> void:
	var bg_path := "res://assets/kenney/pixel-platformer/Tilemap/tilemap-backgrounds_packed.png"
	if not ResourceLoader.exists(bg_path):
		return
	var tex := load(bg_path) as Texture2D
	if tex == null:
		return

	var pb := ParallaxBackground.new()
	pb.layer = -5
	add_child(pb)

	var layer := ParallaxLayer.new()
	layer.motion_scale = Vector2(0.25, 0.05)
	var region_w := 96 if world_id in [1, 3] else 48
	var region_x := 0 if world_id in [1, 3] else (96 if world_id == 2 else 144)
	var scale_f := 4.0
	layer.motion_mirroring = Vector2(region_w * scale_f, 0.0)
	pb.add_child(layer)

	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(region_x, 0, region_w, 72)

	for i in 6:
		var sp := Sprite2D.new()
		sp.texture = atlas
		sp.centered = false
		sp.scale = Vector2(scale_f, scale_f)
		sp.position = Vector2(i * region_w * scale_f, 432.0)
		if world_id == 3:
			sp.modulate = Color(1.0, 0.78, 0.88, 0.7)
		elif world_id == 4:
			sp.modulate = Color(0.35, 0.38, 0.52, 0.65)
		elif world_id == 5:
			sp.modulate = Color(0.42, 0.46, 0.45, 0.65)
		else:
			sp.modulate = Color(1, 1, 1, 0.75)
		layer.add_child(sp)


func _setup_kill_zone(bounds: Rect2i) -> void:
	var kz := Area2D.new()
	kz.collision_layer = 0
	kz.collision_mask = 2
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(bounds.size.x + 400, 120)
	col.shape = rect
	col.position = Vector2(bounds.size.x * 0.5, bounds.end.y + 90)
	kz.add_child(col)
	add_child(kz)
	kz.body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			(body as Player).die(true)
	)


func _setup_ui() -> void:
	_hud = preload("res://scenes/ui/hud.tscn").instantiate()
	add_child(_hud)

	_pause_menu = preload("res://scenes/ui/pause_menu.tscn").instantiate()
	add_child(_pause_menu)

	_game_over = preload("res://scenes/ui/game_over.tscn").instantiate()
	add_child(_game_over)

	_level_complete = preload("res://scenes/ui/level_complete.tscn").instantiate()
	add_child(_level_complete)

	var settings_layer := CanvasLayer.new()
	settings_layer.layer = 30
	settings_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_settings_overlay = preload("res://scenes/main/settings.tscn").instantiate()
	_settings_overlay.set("embedded_mode", true)
	_settings_overlay.visible = false
	settings_layer.add_child(_settings_overlay)
	add_child(settings_layer)

	_pause_menu.connect("settings_requested", func() -> void:
		_settings_overlay.visible = true
	)
	_settings_overlay.connect("closed", func() -> void:
		_pause_menu.call("open_pause")
	)


func _on_goal_reached() -> void:
	if _level_complete:
		_level_complete.call("show_complete")


func _on_game_over() -> void:
	if _game_over:
		_game_over.call("show_game_over")
