extends CanvasLayer

@onready var root_ctrl: Control = $Root
@onready var hearts_box: HBoxContainer = $Root/TopBar/LeftBox/HeartsBox
@onready var lives_label: Label = $Root/TopBar/LeftBox/LivesLabel
@onready var coins_label: Label = $Root/TopBar/CenterBox/CoinsLabel
@onready var gems_box: HBoxContainer = $Root/TopBar/CenterBox/GemsBox
@onready var keys_label: Label = $Root/TopBar/CenterBox/KeysLabel
@onready var score_label: Label = $Root/TopBar/RightBox/ScoreLabel
@onready var level_label: Label = $Root/TopBar/RightBox/LevelLabel
@onready var boss_panel: PanelContainer = $Root/BossBarPanel
@onready var boss_name_label: Label = $Root/BossBarPanel/VBox/BossName
@onready var boss_bar: ProgressBar = $Root/BossBarPanel/VBox/BossProgress

var _tex_heart_full: Texture2D
var _tex_heart_empty: Texture2D
var _tex_gem: Texture2D


func _ready() -> void:
	root_ctrl.theme = UITheme.create_theme()
	_tex_heart_full = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 4, 2)
	_tex_heart_empty = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 6, 2)
	_tex_gem = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 7, 3)

	GameState.health_changed.connect(_on_health_changed)
	GameState.lives_changed.connect(_on_lives_changed)
	GameState.coins_changed.connect(_on_coins_changed)
	GameState.score_changed.connect(_on_score_changed)
	GameState.keys_changed.connect(_on_keys_changed)
	GameState.gems_changed.connect(_on_gems_changed)
	GameState.boss_health_changed.connect(_on_boss_health)
	GameState.boss_ended.connect(_on_boss_ended)

	boss_panel.visible = false
	refresh_all()


func refresh_all() -> void:
	_on_health_changed(GameState.health, GameState.MAX_HEALTH)
	_on_lives_changed(GameState.lives)
	_on_coins_changed(GameState.coins)
	_on_score_changed(GameState.score)
	_on_keys_changed(GameState.keys)
	_on_gems_changed(GameState.level_gems_mask)
	level_label.text = "W%d-%d" % [GameState.current_world, GameState.current_level]


func _on_health_changed(current: int, maximum: int) -> void:
	for c in hearts_box.get_children():
		c.queue_free()
	for i in maximum:
		var tr := TextureRect.new()
		tr.texture = _tex_heart_full if i < current else _tex_heart_empty
		tr.custom_minimum_size = Vector2(26, 26)
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hearts_box.add_child(tr)


func _on_lives_changed(val: int) -> void:
	lives_label.text = "x%d" % val


func _on_coins_changed(val: int) -> void:
	coins_label.text = "COINS: %d" % val


func _on_score_changed(val: int) -> void:
	score_label.text = "SCORE: %06d" % val


func _on_keys_changed(val: int) -> void:
	keys_label.text = "KEYS: %d" % val
	keys_label.visible = val > 0


func _on_gems_changed(mask: int) -> void:
	for c in gems_box.get_children():
		c.queue_free()
	for i in 3:
		var tr := TextureRect.new()
		tr.texture = _tex_gem
		tr.custom_minimum_size = Vector2(22, 22)
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.modulate = Color.WHITE if (mask & (1 << i)) != 0 else Color(0.25, 0.25, 0.3, 0.45)
		gems_box.add_child(tr)


func _on_boss_health(current: int, maximum: int, b_name: String) -> void:
	boss_panel.visible = true
	boss_name_label.text = b_name
	boss_bar.max_value = maximum
	boss_bar.value = current


func _on_boss_ended() -> void:
	boss_panel.visible = false
