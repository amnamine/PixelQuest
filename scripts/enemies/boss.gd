extends EnemyBase

signal boss_defeated

const GRAVITY: float = 900.0
const BOSS_NAME: String = "MECHA TITAN"

var _activated: bool = false
var _dir: float = -1.0
var _attack_timer: float = 1.6
var _invuln_timer: float = 0.0
var _bullet_script := preload("res://scripts/objects/bullet.gd")


func _ready() -> void:
	max_health = 6
	score_value = 500
	stompable = true
	super._ready()

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(34, 34)
	col.shape = rect
	col.position = Vector2(0, -4)
	add_child(col)


func _setup_visuals() -> void:
	sprite.scale = Vector2(2.0, 2.0)
	sprite.position = Vector2(0, -10)
	sprite.sprite_frames = _make_frames([3, 4, 5], 2, 6.0)
	sprite.play("move")


func _physics_process(delta: float) -> void:
	if dead:
		return
	if _invuln_timer > 0.0:
		_invuln_timer -= delta

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var p := players[0] as Node2D

	if not _activated:
		if global_position.distance_to(p.global_position) < 260.0:
			_activated = true
			GameState.boss_health_changed.emit(health, max_health, BOSS_NAME)
			AudioManager.play_music("boss")
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
		if is_on_wall():
			_dir = -_dir

	var phase := 1 if health > 4 else (2 if health > 2 else 3)
	var speed := 45.0 if phase == 1 else (75.0 if phase == 2 else 105.0)
	velocity.x = _dir * speed
	sprite.flip_h = _dir > 0.0
	move_and_slide()

	_attack_timer -= delta
	if _attack_timer <= 0.0:
		_attack_timer = 1.7 if phase == 1 else (1.3 if phase == 2 else 1.0)
		_perform_attack(p, phase)


func _perform_attack(player: Node2D, phase: int) -> void:
	var dir_x := signf(player.global_position.x - global_position.x)
	if dir_x == 0.0:
		dir_x = -1.0
	_dir = dir_x

	if phase >= 2 and is_on_floor():
		velocity.y = -240.0

	var b := Area2D.new()
	b.set_script(_bullet_script)
	b.set("velocity", Vector2(dir_x * 135.0, 0.0))
	b.global_position = global_position + Vector2(dir_x * 20.0, -4.0)
	get_parent().add_child(b)

	if phase == 3:
		var b2 := Area2D.new()
		b2.set_script(_bullet_script)
		b2.set("velocity", Vector2(dir_x * 120.0, -45.0))
		b2.global_position = global_position + Vector2(dir_x * 20.0, -10.0)
		get_parent().add_child(b2)

	AudioManager.play_sfx("shoot")


func on_stomped(player: Node2D) -> void:
	if dead or _invuln_timer > 0.0:
		return
	_invuln_timer = 0.65
	if player is Player:
		(player as Player).shake_camera(5.0, 0.2)
	AudioManager.play_sfx("boss_hit")
	take_hit(1)
	if not dead:
		GameState.boss_health_changed.emit(health, max_health, BOSS_NAME)


func _die() -> void:
	AudioManager.play_sfx("boss_die")
	GameState.boss_ended.emit()
	boss_defeated.emit()
	super._die()
