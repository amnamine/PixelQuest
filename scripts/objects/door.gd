extends StaticBody2D

var _opened: bool = false
var _sprite: Sprite2D
var _trigger: Area2D


func _ready() -> void:
	z_index = 9
	collision_layer = 1
	collision_mask = 0

	_sprite = Sprite2D.new()
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 8, 1)
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	shape.shape = rect
	add_child(shape)

	_trigger = Area2D.new()
	_trigger.collision_layer = 0
	_trigger.collision_mask = 2
	var t_shape := CollisionShape2D.new()
	var t_rect := RectangleShape2D.new()
	t_rect.size = Vector2(24, 22)
	t_shape.shape = t_rect
	_trigger.add_child(t_shape)
	add_child(_trigger)
	_trigger.body_entered.connect(_on_trigger_entered)


func _on_trigger_entered(body: Node2D) -> void:
	if _opened or not body.is_in_group("player"):
		return
	if GameState.use_key():
		_opened = true
		AudioManager.play_sfx("door")
		SpriteHelper.spawn_popup(get_parent(), global_position, "UNLOCKED!", Color(1.0, 0.9, 0.3))
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.25)
		tw.tween_callback(queue_free)
	else:
		SpriteHelper.spawn_popup(get_parent(), global_position, "NEED KEY", Color(1.0, 0.4, 0.4))
