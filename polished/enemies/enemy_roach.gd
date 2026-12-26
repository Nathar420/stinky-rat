class_name EnemyRoach
extends CharacterBody2D

const DAMAGE_COOLDOWN: float = 0.05
const CULL_DISTANCE_SQUARED: float = 1000000.0
const KNOCKBACK_STRENGTH: float = 300.0
const KNOCKBACK_STOP_SPEED: float = 5.0
const KNOCKBACK_FRICTION: float = 0.2
const CONFUSION_SEARCH_RADIUS: float = 150.0
const CONFUSION_RETARGET_INTERVAL: float = 1.0

@export var move_speed: float = 120.0
@export var health: int = 50
@export var contact_damage: int = 15
@export var score_value: int = 20

@export var xp_drop_chance: float = 0.20
@export var health_drop_chance: float = 0.01
@export var gold_drop_chance: float = 0.10
@export var chest_drop_chance: float = 0.02

var last_damage_time: float = 0.0
var xp_drop_scene: PackedScene
var health_drop_scene: PackedScene
var gold_drop_scene: PackedScene
var loot_chest_scene: PackedScene
var floating_score_scene: PackedScene
var floating_damage_scene: PackedScene
var player: Node2D = null
var is_dying: bool = false

var is_confused: bool = false
var confusion_timer: float = 0.0
var target_enemy: Node2D = null
var retarget_timer: float = 0.0
var knockback_velocity: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("enemies")

	if has_node("roach_animation"):
		var sprite: AnimatedSprite2D = $roach_animation
		if sprite.material:
			sprite.material = sprite.material.duplicate()
		sprite.play()

	if has_node("Area2D"):
		$Area2D.body_entered.connect(_on_player_touched)
	else:
		push_error("Roach has no Area2D!")


func _on_player_touched(body: Node2D) -> void:
	if not body.is_in_group("player") or not body.has_method("take_damage"):
		return

	body.take_damage(contact_damage, global_position)
	knockback_velocity = global_position.direction_to(body.global_position) * KNOCKBACK_STRENGTH


func _physics_process(delta: float) -> void:
	if is_dying:
		return

	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
	if player == null or not is_instance_valid(player):
		return

	if global_position.distance_squared_to(player.global_position) > CULL_DISTANCE_SQUARED:
		return

	if knockback_velocity.length() > KNOCKBACK_STOP_SPEED:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, KNOCKBACK_FRICTION)
		move_and_slide()
		if has_node("roach_animation"):
			$roach_animation.flip_h = velocity.x < 0.0
		return

	if is_confused:
		confusion_timer -= delta
		retarget_timer -= delta
		if confusion_timer <= 0.0:
			is_confused = false
			target_enemy = null
			if has_node("confusion_effect"):
				$confusion_effect.visible = false

	var target_position := player.global_position
	if is_confused:
		if retarget_timer <= 0.0:
			target_enemy = _find_nearest_enemy_in_range()
			retarget_timer = CONFUSION_RETARGET_INTERVAL
		if target_enemy and is_instance_valid(target_enemy):
			target_position = target_enemy.global_position

	var direction := global_position.direction_to(target_position)
	velocity = direction * move_speed
	move_and_slide()

	if is_confused:
		_damage_colliding_enemies()

	if has_node("roach_animation"):
		$roach_animation.flip_h = direction.x < 0.0


func _damage_colliding_enemies() -> void:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider == null or not is_instance_valid(collider):
			continue
		if collider.is_in_group("enemies") and collider != self and collider.has_method("take_damage"):
			collider.take_damage(health)


func _find_nearest_enemy_in_range() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nearest_distance: float = CONFUSION_SEARCH_RADIUS

	for enemy in enemies:
		if enemy == self or not is_instance_valid(enemy):
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy

	return nearest


func take_damage(amount: int, is_crit: bool = false) -> void:
	if is_dying:
		return

	var current_time := Time.get_ticks_msec() / 1000.0
	if current_time - last_damage_time < DAMAGE_COOLDOWN:
		return
	last_damage_time = current_time

	health -= amount
	_spawn_damage_number(amount, is_crit)

	if health <= 0:
		_die()


func _spawn_damage_number(amount: int, is_crit: bool) -> void:
	if floating_damage_scene == null or get_parent() == null:
		return

	var damage_number := floating_damage_scene.instantiate()
	damage_number.global_position = global_position + Vector2(randf_range(-10, 10), -20)
	if damage_number.has_method("set_damage"):
		damage_number.set_damage(amount, is_crit)
	get_parent().add_child(damage_number)


func _die() -> void:
	is_dying = true
	velocity = Vector2.ZERO

	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)

	_award_player_rewards()
	_spawn_floating_score()
	call_deferred("_spawn_drops")

	if has_node("roach_animation") and $roach_animation.sprite_frames.has_animation("death"):
		$roach_animation.play("death")
		await $roach_animation.animation_finished
	else:
		await get_tree().create_timer(0.5).timeout

	if is_instance_valid(self):
		queue_free()


func _award_player_rewards() -> void:
	var player_ref := get_tree().get_first_node_in_group("player")
	if player_ref and player_ref.has_node("StatsManager"):
		player_ref.stats.add_score(score_value)
		player_ref.stats.increment_kills()


func _spawn_floating_score() -> void:
	if floating_score_scene == null or get_parent() == null:
		return

	var floating_score := floating_score_scene.instantiate()
	floating_score.global_position = global_position
	if floating_score.has_method("set_score"):
		floating_score.set_score(score_value)
	get_parent().add_child(floating_score)


func _spawn_drops() -> void:
	if get_parent() == null:
		return

	if loot_chest_scene and randf() < chest_drop_chance:
		var chest := loot_chest_scene.instantiate()
		chest.global_position = global_position
		get_parent().add_child(chest)
		return

	if xp_drop_scene and randf() < xp_drop_chance:
		var xp := xp_drop_scene.instantiate()
		xp.global_position = global_position
		get_parent().add_child(xp)

	if health_drop_scene and randf() < health_drop_chance:
		var health_pickup := health_drop_scene.instantiate()
		health_pickup.global_position = global_position + Vector2(randf_range(-20, 20), randf_range(-20, 20))
		get_parent().add_child(health_pickup)

	if gold_drop_scene and randf() < gold_drop_chance:
		var gold := gold_drop_scene.instantiate()
		gold.global_position = global_position + Vector2(randf_range(-20, 20), randf_range(-20, 20))
		get_parent().add_child(gold)


func confuse(duration: float) -> void:
	is_confused = true
	confusion_timer = duration
	retarget_timer = 0.0

	if has_node("confusion_effect"):
		$confusion_effect.visible = true
		if $confusion_effect.has_method("play"):
			$confusion_effect.play()
