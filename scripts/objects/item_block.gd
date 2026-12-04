extends StaticBody2D

var _used: bool = false
var _sprite: Sprite2D


func _ready() -> void:
	z_index = 8
	collision_layer = 1
	collision_mask = 0

	_sprite = Sprite2D.new()
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 10, 0)
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	shape.shape = rect
	add_child(shape)

	var bottom_sensor := Area2D.new()
	bottom_sensor.collision_layer = 0
	bottom_sensor.collision_mask = 2
	var b_shape := CollisionShape2D.new()
	var b_rect := RectangleShape2D.new()
	b_rect.size = Vector2(14, 6)
	b_shape.shape = b_rect
	b_shape.position = Vector2(0, 10)
	bottom_sensor.add_child(b_shape)
	add_child(bottom_sensor)
	bottom_sensor.body_entered.connect(_on_hit_from_below)


func _on_hit_from_below(body: Node2D) -> void:
	if _used or not (body is Player):
		return
	var p := body as Player
	if p.velocity.y > 0.0:
		return
	_used = true
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 9, 1)
	AudioManager.play_sfx("coin")
	GameState.add_coin(1)
	SpriteHelper.spawn_popup(get_parent(), global_position + Vector2(0, -12), "+1 COIN", Color(1.0, 0.92, 0.3))
	var tw := create_tween()
	tw.tween_property(_sprite, "position:y", -5.0, 0.08)
	tw.tween_property(_sprite, "position:y", 0.0, 0.08)
