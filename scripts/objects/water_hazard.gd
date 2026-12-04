extends Area2D

@export var is_acid: bool = false


func _ready() -> void:
	add_to_group("hazard")
	z_index = 9
	collision_layer = 8
	collision_mask = 2

	var sprite := Sprite2D.new()
	if is_acid:
		sprite.texture = SpriteHelper.make_atlas(SpriteHelper.INDUST_SHEET, 14, 0)
	else:
		sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 13, 1)
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 12)
	shape.shape = rect
	shape.position = Vector2(0, 3)
	add_child(shape)
