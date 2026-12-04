extends CanvasLayer

@onready var root_ctrl: Control = $Root
@onready var title_label: Label = $Root/Center/Panel/VBox/TitleLabel
@onready var stats_label: Label = $Root/Center/Panel/VBox/StatsLabel
@onready var next_btn: Button = $Root/Center/Panel/VBox/NextBtn
@onready var replay_btn: Button = $Root/Center/Panel/VBox/ReplayBtn
@onready var menu_btn: Button = $Root/Center/Panel/VBox/MenuBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root_ctrl.theme = UITheme.create_theme()
	visible = false

	for b in [next_btn, replay_btn, menu_btn]:
		UITheme.wire_button_sfx(b)

	next_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.next_level()
	)
	replay_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.reload_level()
	)
	menu_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.go_to_main_menu()
	)


func show_complete() -> void:
	visible = true
	get_tree().paused = true
	var elapsed := GameState.get_elapsed_seconds()
	var time_bonus := maxi(0, int((120.0 - elapsed) * 5.0))
	GameState.add_score(time_bonus)
	SaveManager.record_level_complete(
		GameState.current_world,
		GameState.current_level,
		GameState.score,
		GameState.coins,
		GameState.level_gems_mask
	)
	title_label.text = "WORLD %d-%d COMPLETE!" % [GameState.current_world, GameState.current_level]
	stats_label.text = "COINS: %d   |   GEMS: %d / 3\nTIME: %.1fs (+%d BONUS)\nTOTAL SCORE: %d" % [
		GameState.coins,
		GameState.get_gems_count(),
		elapsed,
		time_bonus,
		GameState.score,
	]
	next_btn.grab_focus()
