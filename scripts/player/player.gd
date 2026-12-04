class_name Player
extends CharacterBody2D

signal died
signal game_over_triggered

const SPEED: float = 150.0
const RUN_SPEED: float = 205.0
const ACCEL: float = 1100.0
const FRICTION: float = 1400.0
const AIR_ACCEL: float = 850.0
const AIR_FRICTION: float = 250.0
const JUMP_VELOCITY: float = -370.0
const DOUBLE_JUMP_VELOCITY: float = -330.0
const GRAVITY: float = 900.0
const FALL_GRAVITY: float = 1250.0
const JUMP_CUT: float = 0.45
const MAX_FALL: float = 480.0
const COYOTE_TIME: float = 0.10
const JUMP_BUFFER: float = 0.12
const CLIMB_SPEED: float = 110.0
const INVINCIBLE_DURATION: float = 1.2

var coyote: float = 0.0
var jump_buffer: float = 0.0
var invincible: float = 0.0
var on_ladder: bool = false
var climbing: bool = false
var dead: bool = false
var air_jumps_left: int = 0
var conveyor_velocity: float = 0.0
var spawn_position: Vector2 = Vector2.ZERO
var _was_on_floor: bool = false
var _shake_strength: float = 0.0
var _shake_timer: float = 0.0
var _ladder_count: int = 0
var _drop_through_timer: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var hurtbox: Area2D = $HurtBox
@onready var dust_particles: CPUParticles2D = $DustParticles


func _ready() -> void:
	add_to_group("player")
	z_index = 20
	spawn_position = global_position
	_setup_sprite_frames()
	hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)


func _setup_sprite_frames() -> void:
	var sf := SpriteFrames.new()
	var tex_idle := _load_tex("res://assets/kenney/pixel-platformer/Tiles/Characters/tile_0000.png")
	var tex_walk := _load_tex("res://assets/kenney/pixel-platformer/Tiles/Characters/tile_0001.png")

	for anim_name in ["idle", "walk", "jump", "fall", "climb", "hurt", "die"]:
		if not sf.has_animation(anim_name):
			sf.add_animation(anim_name)
		sf.set_animation_loop(anim_name, anim_name in ["idle", "walk", "climb"])
		sf.set_animation_speed(anim_name, 8.0)

	sf.add_frame("idle", tex_idle)
	sf.add_frame("walk", tex_idle)
	sf.add_frame("walk", tex_walk)
	sf.add_frame("jump", tex_walk)
	sf.add_frame("fall", tex_idle)
	sf.add_frame("climb", tex_idle)
	sf.add_frame("climb", tex_walk)
	sf.add_frame("hurt", tex_walk)
	sf.add_frame("die", tex_walk)

	sprite.sprite_frames = sf
	sprite.play("idle")


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		if t != null:
			return t
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.25, 0.85, 0.4))
	return ImageTexture.create_from_image(img)


func _physics_process(delta: float) -> void:
	_update_camera_effects(delta)
	if dead:
		return

	if invincible > 0.0:
		invincible = maxf(0.0, invincible - delta)
		sprite.visible = int(invincible * 16.0) % 2 == 0
		if invincible <= 0.0:
			sprite.visible = true

	if _drop_through_timer > 0.0:
		_drop_through_timer -= delta
		if _drop_through_timer <= 0.0:
			set_collision_mask_value(6, true)

	_handle_ladder_state()
	if climbing:
		_process_climbing(delta)
	else:
		_apply_gravity(delta)
		_handle_jump(delta)
		_handle_horizontal(delta)

	if is_on_floor() and absf(conveyor_velocity) > 0.1:
		velocity.x += conveyor_velocity * delta * 8.0
	conveyor_velocity = 0.0

	var prev_floor := _was_on_floor
	move_and_slide()
	_was_on_floor = is_on_floor()

	if _was_on_floor and not prev_floor:
		_on_landed()

	_update_animation()
	_check_overlapping_hazards()


func _handle_ladder_state() -> void:
	on_ladder = _ladder_count > 0
	if not on_ladder:
		climbing = false
		return
	var v_input := Input.get_axis("move_up", "move_down")
	if absf(v_input) > 0.1:
		climbing = true
		air_jumps_left = 1 if GameState.double_jump_unlocked else 0


func _process_climbing(delta: float) -> void:
	var h_input := Input.get_axis("move_left", "move_right")
	var v_input := Input.get_axis("move_up", "move_down")
	velocity.x = move_toward(velocity.x, h_input * SPEED * 0.75, ACCEL * delta)
	velocity.y = v_input * CLIMB_SPEED
	if Input.is_action_just_pressed("jump") and not Input.is_action_pressed("move_down"):
		climbing = false
		velocity.y = JUMP_VELOCITY * 0.85
		AudioManager.play_sfx("jump")


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		coyote = COYOTE_TIME
		air_jumps_left = 1 if GameState.double_jump_unlocked else 0
	else:
		coyote = maxf(0.0, coyote - delta)
		var g := GRAVITY if velocity.y < 0.0 else FALL_GRAVITY
		velocity.y = minf(velocity.y + g * delta, MAX_FALL)


func _handle_jump(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		if Input.is_action_pressed("move_down") and is_on_floor():
			set_collision_mask_value(6, false)
			_drop_through_timer = 0.20
			position.y += 2.0
			return
		jump_buffer = JUMP_BUFFER
	else:
		jump_buffer = maxf(0.0, jump_buffer - delta)

	if jump_buffer > 0.0:
		if coyote > 0.0:
			velocity.y = JUMP_VELOCITY
			coyote = 0.0
			jump_buffer = 0.0
			_squash_stretch(Vector2(0.80, 1.22))
			_emit_dust()
			AudioManager.play_sfx("jump")
		elif air_jumps_left > 0:
			air_jumps_left -= 1
			velocity.y = DOUBLE_JUMP_VELOCITY
			jump_buffer = 0.0
			_squash_stretch(Vector2(0.82, 1.18))
			_emit_dust()
			AudioManager.play_sfx("jump", 0.12)

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT


func _handle_horizontal(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	var target_speed := RUN_SPEED if Input.is_action_pressed("run") else SPEED
	if absf(dir) > 0.05:
		var accel := ACCEL if is_on_floor() else AIR_ACCEL
		velocity.x = move_toward(velocity.x, dir * target_speed, accel * delta)
		sprite.flip_h = dir > 0.0  # Kenney alien faces left by default in tile_0000? Let's verify: yes, faces right or left; flip_h adjusts cleanly
	else:
		var fric := FRICTION if is_on_floor() else AIR_FRICTION
		velocity.x = move_toward(velocity.x, 0.0, fric * delta)


func _on_landed() -> void:
	_squash_stretch(Vector2(1.22, 0.78))
	_emit_dust()
	AudioManager.play_sfx("land", 0.08)


func _update_animation() -> void:
	if dead:
		sprite.play("die")
	elif climbing:
		if absf(velocity.y) > 5.0 or absf(velocity.x) > 5.0:
			sprite.play("climb")
		else:
			sprite.pause()
	elif not is_on_floor():
		sprite.play("jump" if velocity.y < 0.0 else "fall")
	elif absf(velocity.x) > 12.0:
		sprite.play("walk")
	else:
		sprite.play("idle")


func _squash_stretch(target_scale: Vector2) -> void:
	sprite.scale = target_scale
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _emit_dust() -> void:
	if dust_particles:
		dust_particles.restart()
		dust_particles.emitting = true


func bounce(impulse: float = -300.0) -> void:
	velocity.y = impulse
	air_jumps_left = 1 if GameState.double_jump_unlocked else 0
	_squash_stretch(Vector2(0.80, 1.22))


func set_camera_limits(rect: Rect2i) -> void:
	if camera == null:
		return
	camera.limit_left = rect.position.x
	camera.limit_top = rect.position.y
	camera.limit_right = rect.end.x
	camera.limit_bottom = rect.end.y


func shake_camera(strength: float = 4.0, duration: float = 0.2) -> void:
	_shake_strength = maxf(_shake_strength, strength)
	_shake_timer = maxf(_shake_timer, duration)


func _update_camera_effects(delta: float) -> void:
	if camera == null:
		return
	var look_dir := 1.0 if sprite.flip_h else -1.0
	var target_x := look_dir * 24.0
	camera.offset.x = lerpf(camera.offset.x, target_x, delta * 4.0)
	if _shake_timer > 0.0:
		_shake_timer -= delta
		camera.offset += Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
	else:
		_shake_strength = 0.0
		camera.offset.y = lerpf(camera.offset.y, 0.0, delta * 10.0)


func take_damage(amount: int = 1, source_pos: Vector2 = global_position) -> void:
	if dead or invincible > 0.0:
		return
	var is_dead := GameState.take_damage(amount)
	shake_camera(5.0, 0.25)
	if is_dead:
		die()
	else:
		invincible = INVINCIBLE_DURATION
		var knock_dir := signf(global_position.x - source_pos.x)
		if knock_dir == 0.0:
			knock_dir = -1.0 if sprite.flip_h else 1.0
		velocity = Vector2(knock_dir * 160.0, -210.0)
		AudioManager.play_sfx("hurt")


func die(instant_pit: bool = false) -> void:
	if dead:
		return
	dead = true
	invincible = 0.0
	sprite.visible = true
	AudioManager.play_sfx("die")
	shake_camera(6.0, 0.3)
	GameState.lives -= 1
	died.emit()

	if not instant_pit:
		velocity = Vector2(0.0, -220.0)
		var tw := create_tween()
		tw.tween_property(self, "position:y", position.y - 18.0, 0.18)
		tw.tween_property(sprite, "modulate:a", 0.0, 0.35)
		await tw.finished
	else:
		await get_tree().create_timer(0.45).timeout

	if not is_instance_valid(self):
		return

	if GameState.lives <= 0:
		game_over_triggered.emit()
	else:
		_respawn()


func _respawn() -> void:
	var target := GameState.checkpoint_pos if GameState.has_checkpoint else spawn_position
	global_position = target
	velocity = Vector2.ZERO
	GameState.health = GameState.MAX_HEALTH
	dead = false
	climbing = false
	sprite.modulate.a = 1.0
	invincible = 1.0


func enter_ladder() -> void:
	_ladder_count += 1


func exit_ladder() -> void:
	_ladder_count = maxi(0, _ladder_count - 1)


func _on_hurtbox_body_entered(body: Node2D) -> void:
	_handle_contact(body)


func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("ladder"):
		return
	var target: Node2D = area.get_parent() as Node2D
	if area.is_in_group("hazard") or area.is_in_group("enemy"):
		_handle_contact(area)
	elif target != null and (target.is_in_group("enemy") or target.is_in_group("hazard")):
		_handle_contact(target)


func _check_overlapping_hazards() -> void:
	if dead or invincible > 0.0:
		return
	for area in hurtbox.get_overlapping_areas():
		if area.is_in_group("hazard"):
			take_damage(1, area.global_position)
			return
	for body in hurtbox.get_overlapping_bodies():
		if body.is_in_group("hazard"):
			take_damage(1, body.global_position)
			return


func _handle_contact(node: Node2D) -> void:
	if dead:
		return
	if node.is_in_group("enemy"):
		var can_stomp := true
		if node.has_method("is_stompable"):
			can_stomp = node.is_stompable()
		var player_above := global_position.y < node.global_position.y - 4.0 and velocity.y >= -10.0
		if can_stomp and player_above and node.has_method("on_stomped"):
			node.on_stomped(self)
			bounce(-300.0)
			AudioManager.play_sfx("stomp")
			_hit_stop(0.04)
		else:
			take_damage(1, node.global_position)
	elif node.is_in_group("hazard"):
		take_damage(1, node.global_position)


func _hit_stop(duration: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
