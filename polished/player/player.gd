class_name Player
extends CharacterBody2D

const KNOCKBACK_STRENGTH: float = 400.0
const KNOCKBACK_STOP_SPEED: float = 5.0
const KNOCKBACK_FRICTION: float = 0.15
const INVULNERABILITY_DURATION: float = 1.0
const DAMAGE_FLASH_DURATION: float = 0.2
const DAMAGE_SHAKE_AMOUNT: float = 3.0

@export var base_speed: float = 250.0

@onready var stats: StatsManager = $StatsManager
@onready var ability_manager: AbilityManager = $AbilityManager
@onready var animation: AnimatedSprite2D = $rat_animation

var is_invulnerable: bool = false
var knockback_velocity: Vector2 = Vector2.ZERO
var _upgrade_signal_connected: bool = false


func _ready() -> void:
	add_to_group("player")
	LootChest.chests_opened = 0

	if animation.material:
		animation.material = animation.material.duplicate()

	ability_manager.initialize(self)
	stats.stat_changed.connect(_on_stat_changed)
	stats.level_up.connect(_on_level_up)

	_register_starting_abilities()
	_connect_upgrade_ui()


func _register_starting_abilities() -> void:
	ability_manager.register_ability("basic_gun", $AbilityManager/BasicGun)
	ability_manager.unlock_ability("basic_gun")
	ability_manager.register_ability("ricochet", $AbilityManager/RicochetGun)
	ability_manager.register_ability("explosion", $AbilityManager/ExplosionAbility)
	ability_manager.register_ability("spoon", $AbilityManager/ConfusionSpoon)
	ability_manager.register_ability("sword", $AbilityManager/SwordAbility)


func _connect_upgrade_ui() -> void:
	if _upgrade_signal_connected:
		return

	var level_up_ui := get_tree().get_first_node_in_group("level_up_ui")
	if level_up_ui and level_up_ui.has_signal("upgrade_chosen"):
		level_up_ui.upgrade_chosen.connect(_on_upgrade_chosen)
		_upgrade_signal_connected = true


func _physics_process(_delta: float) -> void:
	_handle_movement()


func _handle_movement() -> void:
	if knockback_velocity.length() > KNOCKBACK_STOP_SPEED:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, KNOCKBACK_FRICTION)
		_play_move_animation(knockback_velocity)
		move_and_slide()
		return

	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * base_speed * stats.movement_speed_multiplier
	_play_move_animation(direction)
	move_and_slide()


func _play_move_animation(direction: Vector2) -> void:
	if direction.length() <= 0.0:
		_play_idle_animation()
		return

	if absf(direction.x) > absf(direction.y):
		if direction.x > 0.0:
			animation.flip_h = false
			animation.play("walk_right")
		else:
			animation.flip_h = true
			animation.play("walk_left")
	elif direction.y > 0.0:
		animation.play("walk_down")
	else:
		animation.play("walk_up")


func _play_idle_animation() -> void:
	if animation.sprite_frames and animation.sprite_frames.has_animation("idle"):
		animation.play("idle")
	else:
		animation.stop()


func take_damage(amount: int, from_position: Vector2 = Vector2.ZERO) -> void:
	if is_invulnerable:
		return

	stats.take_damage(amount)

	if stats.current_health <= 0:
		_die()
		return

	if from_position != Vector2.ZERO:
		var knockback_direction := (global_position - from_position).normalized()
		knockback_velocity = knockback_direction * KNOCKBACK_STRENGTH

	_start_invulnerability()
	_flash_damage()

	var camera := get_viewport().get_camera_2d()
	if camera and camera.has_method("add_shake"):
		camera.add_shake(DAMAGE_SHAKE_AMOUNT)


func _flash_damage() -> void:
	var sprite_material := animation.material as ShaderMaterial
	if sprite_material == null:
		return

	sprite_material.set_shader_parameter("flash_amount", 1.0)
	var tween := create_tween()
	tween.tween_method(
		func(value: float) -> void: sprite_material.set_shader_parameter("flash_amount", value),
		1.0,
		0.0,
		DAMAGE_FLASH_DURATION
	)


func _start_invulnerability() -> void:
	is_invulnerable = true
	await get_tree().create_timer(INVULNERABILITY_DURATION).timeout
	if is_instance_valid(self):
		is_invulnerable = false


func _die() -> void:
	var game_over_ui := get_tree().get_first_node_in_group("game_over_ui")
	if game_over_ui == null:
		push_error("Game Over UI not found!")
		return

	var survival_time := 0.0
	var world := get_tree().current_scene
	if world and world.has_node("GameUI"):
		var game_ui := world.get_node("GameUI")
		survival_time = game_ui.game_time

	game_over_ui.show_game_over(stats, survival_time)


func _on_stat_changed(_stat_name: String, _old_value: Variant, _new_value: Variant) -> void:
	pass


func _on_level_up(_new_level: int) -> void:
	var level_up_ui := get_tree().get_first_node_in_group("level_up_ui")
	if level_up_ui == null:
		push_error("level_up_ui not found in group!")
		return

	_connect_upgrade_ui()
	level_up_ui.show_upgrades(stats)


func _on_upgrade_chosen(item: ItemData) -> void:
	if item == null:
		return

	stats.weapon_levels[item.id] = stats.weapon_levels.get(item.id, 0) + 1

	match item.id:
		"basic_gun":
			ability_manager.level_up_ability("basic_gun")
		"projectile_count":
			stats.increase_projectile_count(1)
		"speed_boost":
			stats.increase_movement_speed(0.25)
		"max_health":
			stats.increase_max_health(20)
		"damage_boost":
			stats.increase_damage(0.2)
		"cooldown_reduction":
			stats.reduce_cooldown(0.1)
		"pickup_range":
			stats.increase_pickup_range(0.3)
		"projectile_speed":
			stats.increase_projectile_speed(0.15)
		"area_size":
			stats.increase_area_size(0.15)
		"armor":
			stats.add_armor(0.1)
		"ricochet", "explosion", "spoon", "sword":
			if ability_manager.has_ability(item.id):
				ability_manager.level_up_ability(item.id)
			else:
				ability_manager.unlock_ability(item.id)
		"crit_chance":
			stats.increase_crit_chance(0.10)
		"crit_damage":
			stats.increase_crit_multiplier(0.25)
