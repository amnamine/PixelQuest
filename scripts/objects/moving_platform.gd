extends AnimatableBody2D

@export var move_offset: Vector2 = Vector2(54, 0)
@export var speed: float = 48.0

var _origin: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _duration: float = 1.5


func _ready() -> void:
	z_index = 8
	collision_layer = 32  # layer 6: one_way
	collision_mask = 0
	sync_to_physics = true
	_origin = position
	var dist := move_offset.length()
	_duration = maxf(0.5, dist / maxf(10.0, speed))

	for i in range(-1, 2):
		var sp := Sprite2D.new()
		var col := 9
		if i == -1:
			col = 8
		elif i == 1:
			col = 10
		sp.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, col, 2)
		sp.position = Vector2(i * 18, 0)
		add_child(sp)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(54, 8)
	shape.shape = rect
	shape.position = Vector2(0, -5)
	shape.one_way_collision = true
	add_child(shape)


func _physics_process(delta: float) -> void:
	_time += delta
	var t := 0.5 - 0.5 * cos(_time * PI / _duration)
	position = _origin.lerp(_origin + move_offset, t)
