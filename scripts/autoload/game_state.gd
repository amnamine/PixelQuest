extends Node

signal coins_changed(new_coins: int)
signal lives_changed(new_lives: int)
signal health_changed(new_health: int, max_health: int)
signal score_changed(new_score: int)
signal keys_changed(new_keys: int)
signal gems_changed(collected_mask: int)
signal boss_health_changed(current: int, maximum: int, boss_name: String)
signal boss_ended()

const MAX_HEALTH: int = 3
const STARTING_LIVES: int = 3
const COINS_PER_EXTRA_LIFE: int = 100
const WORLDS_COUNT: int = 5
const LEVELS_PER_WORLD: int = 3

var lives: int = STARTING_LIVES:
	set(value):
		lives = maxi(0, value)
		lives_changed.emit(lives)

var coins: int = 0:
	set(value):
		coins = maxi(0, value)
		coins_changed.emit(coins)

var score: int = 0:
	set(value):
		score = maxi(0, value)
		score_changed.emit(score)

var health: int = MAX_HEALTH:
	set(value):
		health = clampi(value, 0, MAX_HEALTH)
		health_changed.emit(health, MAX_HEALTH)

var keys: int = 0:
	set(value):
		keys = maxi(0, value)
		keys_changed.emit(keys)

var current_world: int = 1
var current_level: int = 1
var level_gems_mask: int = 0
var level_start_time_msec: int = 0
var checkpoint_pos: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false
var double_jump_unlocked: bool = false


func start_new_game() -> void:
	lives = STARTING_LIVES
	coins = 0
	score = 0
	health = MAX_HEALTH
	keys = 0
	current_world = 1
	current_level = 1
	level_gems_mask = 0
	has_checkpoint = false
	checkpoint_pos = Vector2.ZERO


func begin_level(world: int, level: int) -> void:
	current_world = world
	current_level = level
	health = MAX_HEALTH
	keys = 0
	level_gems_mask = 0
	has_checkpoint = false
	checkpoint_pos = Vector2.ZERO
	level_start_time_msec = Time.get_ticks_msec()
	double_jump_unlocked = world >= 3


func add_coin(amount: int = 1) -> void:
	var prev_hundreds := coins / COINS_PER_EXTRA_LIFE
	coins += amount
	score += 10 * amount
	if coins / COINS_PER_EXTRA_LIFE > prev_hundreds:
		lives += 1
		AudioManager.play_sfx("win")


func add_gem(gem_index: int) -> void:
	var bit := 1 << clampi(gem_index, 0, 2)
	if (level_gems_mask & bit) == 0:
		level_gems_mask |= bit
		gems_changed.emit(level_gems_mask)
	score += 50


func add_score(points: int) -> void:
	score += points


func heal(amount: int = 1) -> void:
	health += amount


func take_damage(amount: int = 1) -> bool:
	health -= amount
	return health <= 0


func add_key(amount: int = 1) -> void:
	keys += amount


func use_key() -> bool:
	if keys > 0:
		keys -= 1
		return true
	return false


func get_elapsed_seconds() -> float:
	return maxf(0.0, float(Time.get_ticks_msec() - level_start_time_msec) / 1000.0)


func get_gems_count() -> int:
	var count := 0
	for i in 3:
		if (level_gems_mask & (1 << i)) != 0:
			count += 1
	return count
