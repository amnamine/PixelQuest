class_name EnemyBase
extends CharacterBody2D

@export var max_health: int = 1
@export var score_value: int = 100
@export var stompable: bool = true

var health: int = 1
var dead: bool = false
var sprite: AnimatedSprite2D


func _ready() -> void:
	add_to_group("enemy")
	z_index = 15
	collision_layer = 4  # layer 3: enemy
	collision_mask = 1   # layer 1: world
	health = max_health
	sprite = AnimatedSprite2D.new()
	add_child(sprite)
	_setup_visuals()


func _setup_visuals() -> void:
	pass


func is_stompable() -> bool:
	return stompable and not dead


func on_stomped(_player: Node2D) -> void:
	if dead or not stompable:
		return
	take_hit(1)


func take_hit(damage: int = 1) -> void:
	if dead:
		return
	health -= damage
	if health <= 0:
		_die()
	else:
		_flash_hit()


func _flash_hit() -> void:
	if sprite == null:
		return
	sprite.modulate = Color(3.0, 3.0, 3.0)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.14)


func _die() -> void:
	dead = true
	collision_layer = 0
	collision_mask = 0
	GameState.add_score(score_value)
	SpriteHelper.spawn_popup(get_parent(), global_position, "+%d" % score_value, Color(1.0, 0.85, 0.35))
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sprite, "scale", Vector2(1.3, 0.3), 0.18)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(queue_free)


func _make_frames(cols: Array[int], row: int, fps: float = 6.0) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("move")
	sf.set_animation_loop("move", true)
	sf.set_animation_speed("move", fps)
	for c in cols:
		sf.add_frame("move", SpriteHelper.make_atlas(SpriteHelper.CHARS_SHEET, c, row, 24, 24))
	return sf
