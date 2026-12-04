extends Control

const WORLD_NAMES: Array[String] = [
	"World 1: Green Meadows",
	"World 2: Farm Valley",
	"World 3: Sweet Canyon",
	"World 4: Block Caves",
	"World 5: Industrial Zone",
]

@onready var world_tabs: HBoxContainer = $Margin/VBox/WorldTabs
@onready var world_title: Label = $Margin/VBox/WorldTitle
@onready var levels_grid: HBoxContainer = $Margin/VBox/LevelsRow
@onready var back_btn: Button = $Margin/VBox/BottomBar/BackBtn
@onready var gems_total_label: Label = $Margin/VBox/BottomBar/GemsTotalLabel

var _selected_world: int = 1


func _ready() -> void:
	theme = UITheme.create_theme()
	AudioManager.play_music("menu")
	UITheme.wire_button_sfx(back_btn)
	back_btn.pressed.connect(func() -> void: SceneManager.go_to_main_menu())

	gems_total_label.text = "TOTAL GEMS: %d / 15" % SaveManager.get_total_gems_collected()

	for w in range(1, GameState.WORLDS_COUNT + 1):
		var tab := Button.new()
		tab.text = "World %d" % w
		UITheme.wire_button_sfx(tab)
		var world_idx := w
		tab.pressed.connect(func() -> void: _select_world(world_idx))
		world_tabs.add_child(tab)

	_select_world(SaveManager.get_latest_unlocked().x)


func _select_world(w: int) -> void:
	_selected_world = w
	world_title.text = WORLD_NAMES[w - 1]
	for c in levels_grid.get_children():
		c.queue_free()

	var first_btn: Button = null
	for l in range(1, GameState.LEVELS_PER_WORLD + 1):
		var unlocked := SaveManager.is_level_unlocked(w, l)
		var stats := SaveManager.get_level_stats(w, l)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(280, 220)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 10)
		card.add_child(vb)

		var lbl := Label.new()
		lbl.text = "Level %d-%d" % [w, l]
		if w == 5 and l == 3:
			lbl.text += " (BOSS)"
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(lbl)

		var info := Label.new()
		if unlocked:
			var best_s := int(stats.get("best_score", 0))
			var best_c := int(stats.get("best_coins", 0))
			var mask := int(stats.get("gems_mask", 0))
			var g_count := 0
			for i in 3:
				if (mask & (1 << i)) != 0:
					g_count += 1
			info.text = "Best Score: %d\nCoins: %d\nGems: %d / 3" % [best_s, best_c, g_count]
		else:
			info.text = "LOCKED\nComplete previous\nlevel to unlock"
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(info)

		var play_b := Button.new()
		play_b.text = "Play" if unlocked else "Locked"
		play_b.disabled = not unlocked
		UITheme.wire_button_sfx(play_b)
		var lvl_idx := l
		play_b.pressed.connect(func() -> void:
			GameState.start_new_game()
			SceneManager.load_level(_selected_world, lvl_idx)
		)
		vb.add_child(play_b)
		levels_grid.add_child(card)
		if first_btn == null and unlocked:
			first_btn = play_b

	if first_btn:
		first_btn.grab_focus()
	else:
		back_btn.grab_focus()
