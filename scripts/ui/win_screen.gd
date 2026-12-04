extends Control

@onready var summary_label: Label = $Center/Panel/VBox/SummaryLabel
@onready var menu_btn: Button = $Center/Panel/VBox/MenuBtn


func _ready() -> void:
	theme = UITheme.create_theme()
	AudioManager.play_sfx("win")
	AudioManager.play_music("menu")
	summary_label.text = "You defeated the Mecha Titan and completed Pixel Quest!\n\nFinal Score: %d\nTotal Gems Collected: %d / 15" % [
		GameState.score,
		SaveManager.get_total_gems_collected(),
	]
	UITheme.wire_button_sfx(menu_btn)
	menu_btn.pressed.connect(func() -> void: SceneManager.go_to_main_menu())
	menu_btn.grab_focus()
