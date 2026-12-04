extends Node

var master_volume: float = 0.85
var music_volume: float = 0.70
var sfx_volume: float = 0.90
var fullscreen: bool = false


func _ready() -> void:
	load_from_save()
	apply_all()


func load_from_save() -> void:
	var s: Dictionary = SaveManager.data.get("settings", {})
	master_volume = float(s.get("master_volume", 0.85))
	music_volume = float(s.get("music_volume", 0.70))
	sfx_volume = float(s.get("sfx_volume", 0.90))
	fullscreen = bool(s.get("fullscreen", false))


func apply_all() -> void:
	_set_bus_volume("Master", master_volume)
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)
	apply_fullscreen(fullscreen)


func set_master_volume(val: float) -> void:
	master_volume = clampf(val, 0.0, 1.0)
	_set_bus_volume("Master", master_volume)
	_persist()


func set_music_volume(val: float) -> void:
	music_volume = clampf(val, 0.0, 1.0)
	_set_bus_volume("Music", music_volume)
	_persist()


func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)
	_set_bus_volume("SFX", sfx_volume)
	_persist()


func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	apply_fullscreen(fullscreen)
	_persist()


func apply_fullscreen(enabled: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _set_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	if linear <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear))


func _persist() -> void:
	SaveManager.data["settings"] = {
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"fullscreen": fullscreen,
	}
	SaveManager.save_game()
