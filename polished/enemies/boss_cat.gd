class_name BossCat
extends CharacterBody2D

const DAMAGE_COOLDOWN: float = 0.05
const CONTACT_DAMAGE_COOLDOWN: float = 0.5
const FLEA_SPAWN_RADIUS: float = 50.0
const FLEA_LEAP_DISTANCE: float = 200.0
const FLEA_LEAP_DURATION: float = 0.8
const LOOT_SCATTER: float = 80.0
const HIT_FLASH_DURATION: float = 0.1

@export var max_health: int = 500
@export var contact_damage: int = 20
@export var score_reward: int = 10000

@export var chase_speed: float = 100.0
@export var keep_distance: float = 200.0
@export var lunge_speed: float = 400.0
@export var lunge_cooldown: float = 3.0
@export var lunge_duration: float = 0.8
@export var windup_time: float = 0.3

@export var fleas_per_spawn: int = 10
@export var flea_spawn_cooldown: float = 10.0
@export var xp_drops_count: int = 5
@export var gold_drops_count: int = 8
@export var health_drops_count: int = 3

@export var enemy_flea_scene: PackedScene
@export var xp_drop_scene: PackedScene
@export var gold_pickup_scene: PackedScene
@export var health_pickup_scene: PackedScene
@export var floating_score_scene: PackedScene
@export var floating_damage_scene: PackedScene

var current_health: int
var player: Node2D = null
var is_dying: bool = false
var is_lunging: bool = false
var is_winding_up: bool = false
var lunge_timer: float = 0.0
var lunge_direction: Vector2 = Vector2.ZERO
var damage_cooldown: float = 0.0
var flea_spawn_timer: float = 0.0
var last_damage_time: float = 0.0

var flea_spawn_health_75: bool = false
var flea_spawn_health_50: bool = false
var flea_spawn_health_25: bool = false


func _ready() -> void:
	add_to_group("enemies")
	current_health = max_health
	flea_spawn_timer = flea_spawn_cooldown
	lunge_timer = lunge_cooldown

	if has_node("cat_animation"):
		var sprite: AnimatedSprite2D = $cat_animation
		if sprite.material:
			sprite.material = sprite.material.duplicate()
		sprite.play("cat_walk")

	if has_node("Area2D"):
		$Area2D.body_entered.connect(_on_player_touched)


func _on_player_touched(body: Node2D) -> void:
	if not body.is_in_group("player") or damage_cooldown > 0.0:
		return
	if body.has_method("take_damage"):
		body.take_damage(contact_damage, global_position)
		damage_cooldown = CONTACT_DAMAGE_COOLDOWN


func _physics_process(delta: float) -> void:
	if is_dying:
		return

	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
	if player == null or not is_instance_valid(player):
		return

	flea_spawn_timer -= delta
	if flea_spawn_timer <= 0.0:
		_spawn_fleas()
		flea_spawn_timer = flea_spawn_cooldown

	damage_cooldown -= delta

	if not is_lunging and not is_winding_up:
		lunge_timer -= delta

	if lunge_timer <= 0.0 and not is_lunging and not is_winding_up:
		_start_lunge()

	if is_lunging:
		velocity = lunge_direction * lunge_speed
	elif is_winding_up:
		velocity = Vector2.ZERO
	else:
		_chase_movement()

	move_and_slide()

	if has_node("cat_animation"):
		if velocity.x < 0.0:
			$cat_animation.flip_h = true
		elif velocity.x > 0.0:
			$cat_animation.flip_h = false


func _chase_movement() -> void:
	var distance_to_player := global_position.distance_to(player.global_position)
	var direction := global_position.direction_to(player.global_position)

	if distance_to_player > keep_distance:
		velocity = direction * chase_speed
	else:
		var perpendicular := Vector2(-direction.y, direction.x)
		velocity = perpendicular * chase_speed * 0.5


func _start_lunge() -> void:
	is_winding_up = true
	if has_node("cat_animation"):
		$cat_animation.play("lunge")

	await get_tree().create_timer(windup_time).timeout
	if is_dying or not is_instance_valid(self):
		return
	if player == null or not is_instance_valid(player):
		is_winding_up = false
		lunge_timer = lunge_cooldown
		return

	is_winding_up = false
	is_lunging = true
	lunge_direction = global_position.direction_to(player.global_position)

	await get_tree().create_timer(maxf(lunge_duration - windup_time, 0.05)).timeout
	if not is_instance_valid(self) or is_dying:
		return

	is_lunging = false
	lunge_timer = lunge_cooldown

	if has_node("cat_animation"):
		$cat_animation.play("cat_walk")


func take_damage(amount: int, is_crit: bool = false) -> void:
	if is_dying:
		return

	var current_time := Time.get_ticks_msec() / 1000.0
	if current_time - last_damage_time < DAMAGE_COOLDOWN:
		return
	last_damage_time = current_time

	current_health -= amount
	_spawn_damage_number(amount, is_crit)
	_flash_hit()

	var health_percent := float(current_health) / float(max_health)

	if health_percent <= 0.75 and not flea_spawn_health_75:
		flea_spawn_health_75 = true
		_spawn_fleas()

	if health_percent <= 0.50 and not flea_spawn_health_50:
		flea_spawn_health_50 = true
		_spawn_fleas()

	if health_percent <= 0.25 and not flea_spawn_health_25:
		flea_spawn_health_25 = true
		_spawn_fleas()

	if current_health <= 0:
		_die()


func _spawn_damage_number(amount: int, is_crit: bool) -> void:
	if floating_damage_scene == null or get_parent() == null:
		return

	var damage_number := floating_damage_scene.instantiate()
	damage_number.global_position = global_position + Vector2(randf_range(-30, 30), -40)
	if damage_number.has_method("set_damage"):
		damage_number.set_damage(amount, is_crit)
	get_parent().add_child(damage_number)


func _flash_hit() -> void:
	if not has_node("cat_animation"):
		return

	var anim: AnimatedSprite2D = $cat_animation
	anim.modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(HIT_FLASH_DURATION).timeout
	if is_instance_valid(self) and is_instance_valid(anim):
		anim.modulate = Color.WHITE


func _spawn_fleas() -> void:
	if enemy_flea_scene == null or get_parent() == null or fleas_per_spawn <= 0:
		return

	for i in range(fleas_per_spawn):
		var flea := enemy_flea_scene.instantiate()
		flea.xp_drop_scene = xp_drop_scene
		flea.floating_score_scene = floating_score_scene
		flea.health_drop_scene = health_pickup_scene
		flea.gold_drop_scene = gold_pickup_scene
		flea.floating_damage_scene = floating_damage_scene

		var angle := (TAU / float(fleas_per_spawn)) * i
		var leap_direction := Vector2(cos(angle), sin(angle))
		get_parent().add_child(flea)
		flea.global_position = global_position + leap_direction * FLEA_SPAWN_RADIUS
		_make_flea_leap(flea, leap_direction)


func _make_flea_leap(flea: CharacterBody2D, direction: Vector2) -> void:
	if has_node("cat_animation"):
		$cat_animation.play("shake")

	if not is_instance_valid(flea):
		return

	var target_pos := flea.global_position + (direction * FLEA_LEAP_DISTANCE)
	var tween := create_tween()
	tween.tween_property(flea, "global_position", target_pos, FLEA_LEAP_DURATION)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)


func _die() -> void:
	if is_dying:
		return

	is_dying = true
	is_lunging = false
	is_winding_up = false
	velocity = Vector2.ZERO

	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)

	var player_ref := get_tree().get_first_node_in_group("player")
	if player_ref and player_ref.has_node("StatsManager"):
		player_ref.stats.add_score(score_reward)
		player_ref.stats.increment_kills()

	if floating_score_scene and get_parent():
		var floating_score := floating_score_scene.instantiate()
		floating_score.global_position = global_position
		if floating_score.has_method("set_score"):
			floating_score.set_score(score_reward)
		get_parent().add_child(floating_score)

	call_deferred("_spawn_loot")

	if has_node("cat_animation"):
		if $cat_animation.sprite_frames.has_animation("death"):
			$cat_animation.play("death")
			await $cat_animation.animation_finished
		else:
			await get_tree().create_timer(1.0).timeout
	else:
		await get_tree().create_timer(1.0).timeout

	if is_instance_valid(self):
		queue_free()


func _spawn_loot() -> void:
	if get_parent() == null:
		return

	_spawn_scattered(xp_drop_scene, xp_drops_count)
	_spawn_scattered(gold_pickup_scene, gold_drops_count)
	_spawn_scattered(health_pickup_scene, health_drops_count)


func _spawn_scattered(scene: PackedScene, count: int) -> void:
	if scene == null:
		return

	for i in range(count):
		var drop := scene.instantiate()
		var random_offset := Vector2(randf_range(-LOOT_SCATTER, LOOT_SCATTER), randf_range(-LOOT_SCATTER, LOOT_SCATTER))
		get_parent().add_child(drop)
		drop.global_position = global_position + random_offset
