extends Node

const SAVE_PATH: String = "user://save.json"

var data: Dictionary = {}


func _ready() -> void:
	load_save()


func _default_data() -> Dictionary:
	return {
		"unlocked_world": 1,
		"unlocked_level": 1,
		"levels": {},
		"settings": {
			"master_volume": 0.85,
			"music_volume": 0.70,
			"sfx_volume": 0.90,
			"fullscreen": false,
		},
	}


func load_save() -> void:
	data = _default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: corrupted save file, resetting to defaults.")
		return
	var parsed_dict: Dictionary = parsed
	for key in parsed_dict.keys():
		if key == "settings" and typeof(parsed_dict["settings"]) == TYPE_DICTIONARY:
			for sk in parsed_dict["settings"].keys():
				data["settings"][sk] = parsed_dict["settings"][sk]
		else:
			data[key] = parsed_dict[key]


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: failed to write save file.")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func level_key(world: int, level: int) -> String:
	return "%d_%d" % [world, level]


func is_level_unlocked(world: int, level: int) -> bool:
	var uw: int = int(data.get("unlocked_world", 1))
	var ul: int = int(data.get("unlocked_level", 1))
	if world < uw:
		return true
	if world == uw and level <= ul:
		return true
	return false


func record_level_complete(world: int, level: int, score_val: int, coins_val: int, gems_mask: int) -> void:
	var key := level_key(world, level)
	var levels_dict: Dictionary = data.get("levels", {})
	var prev: Dictionary = levels_dict.get(key, {})
	var prev_gems: int = int(prev.get("gems_mask", 0))
	levels_dict[key] = {
		"completed": true,
		"best_score": maxi(int(prev.get("best_score", 0)), score_val),
		"best_coins": maxi(int(prev.get("best_coins", 0)), coins_val),
		"gems_mask": prev_gems | gems_mask,
	}
	data["levels"] = levels_dict

	var next_w := world
	var next_l := level + 1
	if next_l > GameState.LEVELS_PER_WORLD:
		next_l = 1
		next_w += 1
	if next_w <= GameState.WORLDS_COUNT:
		var uw: int = int(data.get("unlocked_world", 1))
		var ul: int = int(data.get("unlocked_level", 1))
		if next_w > uw or (next_w == uw and next_l > ul):
			data["unlocked_world"] = next_w
			data["unlocked_level"] = next_l

	save_game()


func get_level_stats(world: int, level: int) -> Dictionary:
	var levels_dict: Dictionary = data.get("levels", {})
	return levels_dict.get(level_key(world, level), {})


func get_total_gems_collected() -> int:
	var total := 0
	var levels_dict: Dictionary = data.get("levels", {})
	for k in levels_dict.keys():
		var mask := int(levels_dict[k].get("gems_mask", 0))
		for i in 3:
			if (mask & (1 << i)) != 0:
				total += 1
	return total


func get_latest_unlocked() -> Vector2i:
	return Vector2i(int(data.get("unlocked_world", 1)), int(data.get("unlocked_level", 1)))


func reset_progress() -> void:
	var saved_settings: Dictionary = data.get("settings", {}).duplicate()
	data = _default_data()
	data["settings"] = saved_settings
	save_game()
