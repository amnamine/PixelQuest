extends StaticBody2D

var _origin: Vector2 = Vector2.ZERO
var _triggered: bool = false
var _sprite: Sprite2D
var _col: CollisionShape2D


func _ready() -> void:
	z_index = 8
	collision_layer = 32  # one_way
	collision_mask = 0
	_origin = position

	_sprite = Sprite2D.new()
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 9, 2)
	add_child(_sprite)

	_col = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 8)
	_col.shape = rect
	_col.position = Vector2(0, -5)
	_col.one_way_collision = true
	add_child(_col)

	var sensor := Area2D.new()
	sensor.collision_layer = 0
	sensor.collision_mask = 2
	var s_col := CollisionShape2D.new()
	var s_rect := RectangleShape2D.new()
	s_rect.size = Vector2(16, 6)
	s_col.shape = s_rect
	s_col.position = Vector2(0, -10)
	sensor.add_child(s_col)
	add_child(sensor)
	sensor.body_entered.connect(_on_stepped_on)


func _on_stepped_on(body: Node2D) -> void:
	if _triggered or not (body is Player):
		return
	if (body as Player).velocity.y < -10.0:
		return
	_triggered = true
	_shake_and_fall()


func _shake_and_fall() -> void:
	var tw := create_tween()
	for i in 6:
		tw.tween_property(_sprite, "position:x", 2.0 if i % 2 == 0 else -2.0, 0.06)
	tw.tween_property(_sprite, "position:x", 0.0, 0.04)
	await tw.finished
	if not is_instance_valid(self):
		return

	_col.set_deferred("disabled", true)
	var fall_tw := create_tween()
	fall_tw.set_parallel(true)
	fall_tw.tween_property(self, "position:y", _origin.y + 80.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall_tw.tween_property(_sprite, "modulate:a", 0.0, 0.45)
	await fall_tw.finished
	if not is_instance_valid(self):
		return

	await get_tree().create_timer(3.0).timeout
	if not is_instance_valid(self):
		return

	position = _origin
	_sprite.modulate.a = 1.0
	_col.set_deferred("disabled", false)
	_triggered = false
