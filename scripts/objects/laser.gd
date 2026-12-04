extends Area2D

@export var cycle_time: float = 2.0

var _timer: float = 0.0
var _active: bool = true
var _beam: ColorRect
var _col: CollisionShape2D


func _ready() -> void:
	add_to_group("hazard")
	z_index = 11
	collision_layer = 8
	collision_mask = 2

	var emitter := Sprite2D.new()
	emitter.texture = SpriteHelper.make_atlas(SpriteHelper.INDUST_SHEET, 0, 4)
	emitter.position = Vector2(0, -18)
	add_child(emitter)

	_beam = ColorRect.new()
	_beam.color = Color(1.0, 0.2, 0.25, 0.85)
	_beam.size = Vector2(6, 36)
	_beam.position = Vector2(-3, -18)
	add_child(_beam)

	_col = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(6, 34)
	_col.shape = rect
	add_child(_col)


func _physics_process(delta: float) -> void:
	_timer += delta
	if _timer >= cycle_time:
		_timer = 0.0
		_active = not _active
		_col.set_deferred("disabled", not _active)
	if _active:
		_beam.visible = true
		_beam.color = Color(1.0, 0.2, 0.25, 0.85)
	else:
		var warn := _timer > cycle_time * 0.72
		_beam.visible = warn
		if warn:
			_beam.color = Color(1.0, 0.7, 0.2, 0.45 if int(_timer * 20.0) % 2 == 0 else 0.15)
