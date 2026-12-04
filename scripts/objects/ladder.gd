extends Area2D


func _ready() -> void:
	add_to_group("ladder")
	z_index = 5
	collision_layer = 16
	collision_mask = 2

	var sprite := Sprite2D.new()
	sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 11, 3)
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 18)
	shape.shape = rect
	add_child(shape)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).enter_ladder()


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		(body as Player).exit_ladder()
