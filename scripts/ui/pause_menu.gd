extends CanvasLayer

signal settings_requested

@onready var root_ctrl: Control = $Root
@onready var resume_btn: Button = $Root/Center/Panel/VBox/ResumeBtn
@onready var restart_btn: Button = $Root/Center/Panel/VBox/RestartBtn
@onready var settings_btn: Button = $Root/Center/Panel/VBox/SettingsBtn
@onready var menu_btn: Button = $Root/Center/Panel/VBox/MenuBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root_ctrl.theme = UITheme.create_theme()
	visible = false

	for b in [resume_btn, restart_btn, settings_btn, menu_btn]:
		UITheme.wire_button_sfx(b)

	resume_btn.pressed.connect(close_pause)
	restart_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.reload_level()
	)
	settings_btn.pressed.connect(func() -> void: settings_requested.emit())
	menu_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.go_to_main_menu()
	)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if visible:
			close_pause()
		else:
			open_pause()


func open_pause() -> void:
	visible = true
	get_tree().paused = true
	resume_btn.grab_focus()


func close_pause() -> void:
	visible = false
	get_tree().paused = false
