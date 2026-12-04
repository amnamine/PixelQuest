extends Area2D

@export var bounce_velocity: float = -510.0

var _sprite: Sprite2D
var _tex_idle: Texture2D
var _tex_up: Texture2D


func _ready() -> void:
	z_index = 11
	collision_layer = 16
	collision_mask = 2

	_tex_idle = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 7, 5)
	_tex_up = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 8, 5)

	_sprite = Sprite2D.new()
	_sprite.texture = _tex_idle
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 10)
	shape.shape = rect
	shape.position = Vector2(0, 4)
	add_child(shape)

	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).bounce(bounce_velocity)
		AudioManager.play_sfx("spring")
		_sprite.texture = _tex_up
		get_tree().create_timer(0.25).timeout.connect(func() -> void:
			if is_instance_valid(_sprite):
				_sprite.texture = _tex_idle
		)
