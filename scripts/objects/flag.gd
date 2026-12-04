extends Area2D

signal goal_reached

var _triggered: bool = false
var _flag_sprite: Sprite2D
var _pole_sprite: Sprite2D
var _frames: Array[Texture2D] = []
var _anim_timer: float = 0.0
var _frame_idx: int = 0
var locked: bool = false


func _ready() -> void:
	z_index = 10
	collision_layer = 16
	collision_mask = 2

	_frames = [
		SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 11, 5),
		SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 12, 5),
	]
	_pole_sprite = Sprite2D.new()
	_pole_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 11, 6)
	_pole_sprite.position = Vector2(0, 0)
	add_child(_pole_sprite)

	_flag_sprite = Sprite2D.new()
	_flag_sprite.texture = _frames[0]
	_flag_sprite.position = Vector2(0, -18)
	add_child(_flag_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 36)
	shape.shape = rect
	shape.position = Vector2(0, -9)
	add_child(shape)

	body_entered.connect(_on_body_entered)


func set_locked(is_locked: bool) -> void:
	locked = is_locked
	if _flag_sprite:
		_flag_sprite.modulate = Color(0.4, 0.4, 0.4, 0.7) if locked else Color.WHITE


func _process(delta: float) -> void:
	_anim_timer += delta
	if _anim_timer >= 0.25:
		_anim_timer = 0.0
		_frame_idx = (_frame_idx + 1) % _frames.size()
		_flag_sprite.texture = _frames[_frame_idx]


func _on_body_entered(body: Node2D) -> void:
	if _triggered or locked or not body.is_in_group("player"):
		return
	_triggered = true
	AudioManager.play_sfx("level_complete")
	goal_reached.emit()
