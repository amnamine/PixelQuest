extends Control

@onready var title_label: Label = $Center/VBox/TitleLabel
@onready var play_btn: Button = $Center/VBox/Buttons/PlayBtn
@onready var select_btn: Button = $Center/VBox/Buttons/SelectBtn
@onready var settings_btn: Button = $Center/VBox/Buttons/SettingsBtn
@onready var credits_btn: Button = $Center/VBox/Buttons/CreditsBtn
@onready var quit_btn: Button = $Center/VBox/Buttons/QuitBtn
@onready var hero_sprite: TextureRect = $HeroSprite
@onready var bg_scroll: TextureRect = $BgScroll

var _time: float = 0.0
var _tex_a: Texture2D
var _tex_b: Texture2D


func _ready() -> void:
	theme = UITheme.create_theme()
	AudioManager.play_music("menu")

	if ResourceLoader.exists(UITheme.FONT_TITLE):
		var tf := load(UITheme.FONT_TITLE) as Font
		if tf:
			title_label.add_theme_font_override("font", tf)

	_tex_a = SpriteHelper.make_atlas(SpriteHelper.CHARS_SHEET, 0, 0, 24, 24)
	_tex_b = SpriteHelper.make_atlas(SpriteHelper.CHARS_SHEET, 1, 0, 24, 24)
	hero_sprite.texture = _tex_a

	var latest := SaveManager.get_latest_unlocked()
	if latest.x == 1 and latest.y == 1 and SaveManager.get_level_stats(1, 1).is_empty():
		play_btn.text = "Play"
	else:
		play_btn.text = "Continue (W%d-%d)" % [latest.x, latest.y]

	for b in [play_btn, select_btn, settings_btn, credits_btn, quit_btn]:
		UITheme.wire_button_sfx(b)

	play_btn.pressed.connect(func() -> void:
		GameState.start_new_game()
		var target := SaveManager.get_latest_unlocked()
		SceneManager.load_level(target.x, target.y)
	)
	select_btn.pressed.connect(func() -> void: SceneManager.change_scene("res://scenes/main/level_select.tscn"))
	settings_btn.pressed.connect(func() -> void: SceneManager.change_scene("res://scenes/main/settings.tscn"))
	credits_btn.pressed.connect(func() -> void: SceneManager.change_scene("res://scenes/main/credits.tscn"))
	quit_btn.pressed.connect(func() -> void: get_tree().quit())

	play_btn.grab_focus()


func _process(delta: float) -> void:
	_time += delta
	title_label.position.y = sin(_time * 2.2) * 5.0
	hero_sprite.texture = _tex_a if int(_time * 4.0) % 2 == 0 else _tex_b
	if bg_scroll:
		bg_scroll.position.x = -fmod(_time * 24.0, 256.0)
