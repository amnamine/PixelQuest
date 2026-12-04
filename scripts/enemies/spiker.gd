extends EnemyBase

@export var move_speed: float = 36.0
@export var gravity: float = 900.0

var _dir: float = -1.0
var _ledge_ray: RayCast2D


func _ready() -> void:
	stompable = false
	score_value = 0
	super._ready()
	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	col.shape = circle
	add_child(col)

	_ledge_ray = RayCast2D.new()
	_ledge_ray.target_position = Vector2(0, 14)
	_ledge_ray.position = Vector2(_dir * 9.0, 4)
	_ledge_ray.collision_mask = 33
	add_child(_ledge_ray)


func _setup_visuals() -> void:
	sprite.sprite_frames = _make_frames([8], 0, 1.0)
	sprite.play("move")


func _physics_process(delta: float) -> void:
	if dead:
		return
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
		if is_on_wall() or not _ledge_ray.is_colliding():
			_dir = -_dir
			_ledge_ray.position.x = _dir * 9.0
	velocity.x = _dir * move_speed
	sprite.rotation += _dir * delta * 6.0
	move_and_slide()
