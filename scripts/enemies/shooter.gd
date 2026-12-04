extends EnemyBase

@export var fire_interval: float = 2.1
@export var bullet_speed: float = 125.0

var _timer: float = 0.8
var _bullet_script := preload("res://scripts/objects/bullet.gd")


func _ready() -> void:
	score_value = 150
	super._ready()
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 16)
	col.shape = rect
	add_child(col)


func _setup_visuals() -> void:
	sprite.position = Vector2(0, -3)
	sprite.sprite_frames = _make_frames([2, 3], 1, 2.0)
	sprite.play("move")


func _physics_process(delta: float) -> void:
	if dead:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = fire_interval
		_try_shoot()


func _try_shoot() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var p := players[0] as Node2D
	if global_position.distance_to(p.global_position) > 240.0:
		return
	var dir_x := signf(p.global_position.x - global_position.x)
	if dir_x == 0.0:
		dir_x = -1.0
	sprite.flip_h = dir_x > 0.0

	var b := Area2D.new()
	b.set_script(_bullet_script)
	b.set("velocity", Vector2(dir_x * bullet_speed, 0.0))
	b.global_position = global_position + Vector2(dir_x * 12.0, -2.0)
	get_parent().add_child(b)
	AudioManager.play_sfx("shoot", 0.08)
