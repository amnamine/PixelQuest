extends Node

var _overlay_layer: CanvasLayer
var _fade_rect: ColorRect
var _transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 100
	add_child(_overlay_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.05, 0.05, 0.09, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(_fade_rect)


func change_scene(path: String, fade_time: float = 0.25) -> void:
	if _transitioning:
		return
	_transitioning = true
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	get_tree().paused = false

	var tw := create_tween()
	tw.tween_property(_fade_rect, "color:a", 1.0, fade_time)
	await tw.finished

	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneManager: failed to load scene: %s (err=%d)" % [path, err])

	await get_tree().process_frame
	var tw_out := create_tween()
	tw_out.tween_property(_fade_rect, "color:a", 0.0, fade_time)
	await tw_out.finished

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false


func load_level(world: int, level: int) -> void:
	GameState.begin_level(world, level)
	var path := "res://scenes/levels/level_%d_%d.tscn" % [world, level]
	if ResourceLoader.exists(path):
		change_scene(path)
	else:
		push_error("SceneManager: level scene not found: %s" % path)


func next_level() -> void:
	var w := GameState.current_world
	var l := GameState.current_level + 1
	if l > GameState.LEVELS_PER_WORLD:
		l = 1
		w += 1
	if w > GameState.WORLDS_COUNT:
		change_scene("res://scenes/main/win_screen.tscn")
	else:
		load_level(w, l)


func reload_level() -> void:
	load_level(GameState.current_world, GameState.current_level)


func go_to_main_menu() -> void:
	change_scene("res://scenes/main/main_menu.tscn")
