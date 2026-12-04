extends Area2D

var _activated: bool = false
var _sprite: Sprite2D


func _ready() -> void:
	z_index = 10
	collision_layer = 16
	collision_mask = 2

	_sprite = Sprite2D.new()
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 11, 5)
	_sprite.modulate = Color(0.65, 0.75, 0.9, 0.85)
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 22)
	shape.shape = rect
	add_child(shape)

	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _activated or not body.is_in_group("player"):
		return
	_activated = true
	_sprite.modulate = Color(0.3, 1.0, 0.45, 1.0)
	GameState.checkpoint_pos = global_position + Vector2(0, -6)
	GameState.has_checkpoint = true
	AudioManager.play_sfx("checkpoint")
	SpriteHelper.spawn_popup(get_parent(), global_position, "CHECKPOINT!", Color(0.4, 1.0, 0.5))
