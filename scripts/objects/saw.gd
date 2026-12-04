extends Area2D

@export var patrol_distance: float = 54.0
@export var speed: float = 65.0

var _origin: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _sprite: Sprite2D


func _ready() -> void:
	add_to_group("hazard")
	z_index = 12
	collision_layer = 8
	collision_mask = 2
	_origin = position

	_sprite = Sprite2D.new()
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.CHARS_SHEET, 8, 0, 24, 24)
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 9.0
	shape.shape = circle
	add_child(shape)


func _physics_process(delta: float) -> void:
	_time += delta
	_sprite.rotation += delta * 10.0
	var offset := sin(_time * (speed / maxf(18.0, patrol_distance))) * patrol_distance * 0.5
	position.x = _origin.x + offset
