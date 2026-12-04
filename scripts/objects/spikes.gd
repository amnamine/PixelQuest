extends Area2D


func _ready() -> void:
	add_to_group("hazard")
	z_index = 11
	collision_layer = 8   # layer 4: hazard
	collision_mask = 2    # layer 2: player

	var sprite := Sprite2D.new()
	sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 8, 3)
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 9)
	shape.shape = rect
	shape.position = Vector2(0, 4.5)
	add_child(shape)
