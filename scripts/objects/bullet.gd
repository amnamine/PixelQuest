extends Area2D

var velocity: Vector2 = Vector2(-120, 0)
var _life: float = 4.0


func _ready() -> void:
	add_to_group("hazard")
	z_index = 15
	collision_layer = 8
	collision_mask = 3  # world + player

	var sprite := Sprite2D.new()
	sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 8, 3)
	sprite.scale = Vector2(0.55, 0.55)
	sprite.modulate = Color(1.0, 0.35, 0.2)
	add_child(sprite)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 4.0
	shape.shape = circle
	add_child(shape)

	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).take_damage(1, global_position)
	queue_free()
