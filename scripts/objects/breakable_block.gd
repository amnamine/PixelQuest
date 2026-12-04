extends StaticBody2D

@export var drop_coin: bool = true

var _broken: bool = false
var _sprite: Sprite2D


func _ready() -> void:
	z_index = 8
	collision_layer = 1
	collision_mask = 0

	_sprite = Sprite2D.new()
	_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 6, 1)
	add_child(_sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	shape.shape = rect
	add_child(shape)

	var bump := Area2D.new()
	bump.collision_layer = 0
	bump.collision_mask = 2
	var b_shape := CollisionShape2D.new()
	var b_rect := RectangleShape2D.new()
	b_rect.size = Vector2(16, 22)
	b_shape.shape = b_rect
	bump.add_child(b_shape)
	add_child(bump)
	bump.body_entered.connect(_on_bump_entered)


func _on_bump_entered(body: Node2D) -> void:
	if _broken or not (body is Player):
		return
	var p := body as Player
	var hit_from_below := p.global_position.y > global_position.y + 6.0 and p.velocity.y < -20.0
	var stomp_from_above := p.global_position.y < global_position.y - 6.0 and p.velocity.y > 40.0
	if hit_from_below or stomp_from_above:
		if stomp_from_above:
			p.bounce(-250.0)
		_break_block()


func _break_block() -> void:
	_broken = true
	AudioManager.play_sfx("break")
	GameState.add_score(15)
	if drop_coin:
		var coin_script := load("res://scripts/objects/collectible.gd")
		var c: Area2D = Area2D.new()
		c.set_script(coin_script)
		c.set("kind", 0)
		c.global_position = global_position + Vector2(0, -14)
		get_parent().call_deferred("add_child", c)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_sprite, "scale", Vector2(1.4, 1.4), 0.14)
	tw.tween_property(_sprite, "modulate:a", 0.0, 0.14)
	tw.chain().tween_callback(queue_free)
