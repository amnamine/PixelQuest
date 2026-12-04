class_name Collectible
extends Area2D

enum Kind { COIN, GEM, FOOD, HEART, KEY }

@export var kind: Kind = Kind.COIN
@export var gem_index: int = 0
@export var food_variant: int = 0

var _collected: bool = false
var _base_y: float = 0.0
var _time: float = 0.0
var _sprite: Sprite2D


func _ready() -> void:
	add_to_group("collectible")
	z_index = 12
	collision_layer = 16  # layer 5: collectible
	collision_mask = 2    # layer 2: player
	_base_y = position.y
	_time = randf() * TAU

	_sprite = Sprite2D.new()
	add_child(_sprite)
	_apply_visual()

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 14)
	shape.shape = rect
	add_child(shape)

	body_entered.connect(_on_body_entered)


func _apply_visual() -> void:
	match kind:
		Kind.COIN:
			_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 11, 7)
		Kind.GEM:
			_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 7, 3)
		Kind.HEART:
			_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 4, 2)
		Kind.KEY:
			_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.BASE_TILES, 7, 1)
		Kind.FOOD:
			var coords := [Vector2i(13, 0), Vector2i(14, 0), Vector2i(12, 3), Vector2i(13, 6)]
			var c: Vector2i = coords[food_variant % coords.size()]
			_sprite.texture = SpriteHelper.make_atlas(SpriteHelper.FOOD_SHEET, c.x, c.y)


func _process(delta: float) -> void:
	if _collected:
		return
	_time += delta * 4.0
	_sprite.position.y = sin(_time) * 2.5


func _on_body_entered(body: Node2D) -> void:
	if _collected or not body.is_in_group("player"):
		return
	_collected = true
	set_deferred("monitoring", false)

	var popup_text := "+10"
	var popup_color := Color(1.0, 0.92, 0.3)

	match kind:
		Kind.COIN:
			GameState.add_coin(1)
			AudioManager.play_sfx("coin")
		Kind.GEM:
			GameState.add_gem(gem_index)
			AudioManager.play_sfx("gem")
			popup_text = "GEM +50"
			popup_color = Color(0.4, 0.9, 1.0)
		Kind.FOOD:
			GameState.add_score(25)
			if GameState.health < GameState.MAX_HEALTH:
				GameState.heal(1)
				popup_text = "+1 HP"
			else:
				popup_text = "+25"
			popup_color = Color(1.0, 0.65, 0.35)
			AudioManager.play_sfx("food")
		Kind.HEART:
			GameState.heal(1)
			AudioManager.play_sfx("food")
			popup_text = "+1 HEART"
			popup_color = Color(1.0, 0.35, 0.45)
		Kind.KEY:
			GameState.add_key(1)
			AudioManager.play_sfx("key")
			popup_text = "KEY!"
			popup_color = Color(1.0, 0.85, 0.2)

	SpriteHelper.spawn_popup(get_parent(), global_position, popup_text, popup_color)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_sprite, "position:y", _sprite.position.y - 14.0, 0.22)
	tw.tween_property(_sprite, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(queue_free)
