extends CanvasLayer

@onready var root_ctrl: Control = $Root
@onready var score_label: Label = $Root/Center/Panel/VBox/ScoreLabel
@onready var retry_btn: Button = $Root/Center/Panel/VBox/RetryBtn
@onready var menu_btn: Button = $Root/Center/Panel/VBox/MenuBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root_ctrl.theme = UITheme.create_theme()
	visible = false

	UITheme.wire_button_sfx(retry_btn)
	UITheme.wire_button_sfx(menu_btn)

	retry_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		GameState.lives = GameState.STARTING_LIVES
		SceneManager.reload_level()
	)
	menu_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.go_to_main_menu()
	)


func show_game_over() -> void:
	visible = true
	get_tree().paused = true
	AudioManager.play_sfx("lose")
	score_label.text = "FINAL SCORE: %d" % GameState.score
	retry_btn.grab_focus()
