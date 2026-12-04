extends Control

@onready var back_btn: Button = $Center/Panel/VBox/BackBtn


func _ready() -> void:
	theme = UITheme.create_theme()
	UITheme.wire_button_sfx(back_btn)
	back_btn.pressed.connect(func() -> void: SceneManager.go_to_main_menu())
	back_btn.grab_focus()
