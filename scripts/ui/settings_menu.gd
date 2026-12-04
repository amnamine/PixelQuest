extends Control

signal closed

@export var embedded_mode: bool = false

@onready var master_slider: HSlider = $Center/Panel/VBox/MasterRow/Slider
@onready var music_slider: HSlider = $Center/Panel/VBox/MusicRow/Slider
@onready var sfx_slider: HSlider = $Center/Panel/VBox/SfxRow/Slider
@onready var fullscreen_check: CheckButton = $Center/Panel/VBox/FullscreenCheck
@onready var back_btn: Button = $Center/Panel/VBox/BackBtn


func _ready() -> void:
	theme = UITheme.create_theme()
	master_slider.value = Settings.master_volume
	music_slider.value = Settings.music_volume
	sfx_slider.value = Settings.sfx_volume
	fullscreen_check.button_pressed = Settings.fullscreen

	master_slider.value_changed.connect(func(v: float) -> void: Settings.set_master_volume(v))
	music_slider.value_changed.connect(func(v: float) -> void: Settings.set_music_volume(v))
	sfx_slider.value_changed.connect(func(v: float) -> void:
		Settings.set_sfx_volume(v)
		AudioManager.play_sfx("click")
	)
	fullscreen_check.toggled.connect(func(on: bool) -> void:
		Settings.set_fullscreen(on)
		AudioManager.play_sfx("click")
	)

	UITheme.wire_button_sfx(back_btn)
	back_btn.pressed.connect(func() -> void:
		if embedded_mode:
			visible = false
			closed.emit()
		else:
			SceneManager.go_to_main_menu()
	)
	master_slider.grab_focus()
