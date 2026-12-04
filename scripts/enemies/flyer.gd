extends EnemyBase

@export var fly_speed: float = 44.0
@export var patrol_width: float = 64.0

var _origin: Vector2 = Vector2.ZERO
var _time: float = 0.0


func _ready() -> void:
	score_value = 150
	_origin = position
	super._ready()
	collision_mask = 0
	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	col.shape = circle
	add_child(col)


func _setup_visuals() -> void:
	sprite.sprite_frames = _make_frames([6, 7, 8], 2, 9.0)
	sprite.play("move")


func _physics_process(delta: float) -> void:
	if dead:
		return
	_time += delta
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0 and players[0] is Node2D:
		var p := players[0] as Node2D
		var dist := global_position.distance_to(p.global_position)
		if dist < 120.0:
			var dir := (p.global_position - global_position).normalized()
			position += dir * fly_speed * 0.85 * delta
			sprite.flip_h = dir.x > 0.0
			return

	var target_x := _origin.x + sin(_time * 1.6) * (patrol_width * 0.5)
	var target_y := _origin.y + cos(_time * 3.2) * 10.0
	sprite.flip_h = target_x > position.x
	position = Vector2(target_x, target_y)
