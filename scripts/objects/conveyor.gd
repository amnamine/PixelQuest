extends StaticBody2D

@export var direction: float = 1.0
@export var push_speed: float = 75.0

var _sensor: Area2D
var _sprite: Sprite2D


func _ready() -> void:
	z_index = 8
	collision_layer = 1
	collision_mask = 0

	_sprite = Sprite2D.new()
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.INDUST_SHEET, 5, 5)
	_sprite.flip_h = direction < 0.0
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	shape.shape = rect
	add_child(shape)

	_sensor = Area2D.new()
	_sensor.collision_layer = 0
	_sensor.collision_mask = 2
	var s_shape := CollisionShape2D.new()
	var s_rect := RectangleShape2D.new()
	s_rect.size = Vector2(18, 6)
	s_shape.shape = s_rect
	s_shape.position = Vector2(0, -10)
	_sensor.add_child(s_shape)
	add_child(_sensor)


func _physics_process(_delta: float) -> void:
	for body in _sensor.get_overlapping_bodies():
		if body is Player:
			(body as Player).conveyor_velocity = direction * push_speed
