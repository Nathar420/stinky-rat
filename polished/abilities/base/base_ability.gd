class_name BaseAbility
extends Node2D

@export var ability_name: String = "Base Ability"
@export var base_cooldown: float = 1.0
@export var enabled: bool = false

var cooldown_timer: float = 0.0
var level: int = 0
var player: Player


func _ready() -> void:
	set_physics_process(false)


func initialize(player_node: Player) -> void:
	player = player_node
	_on_initialized()


func _on_initialized() -> void:
	pass


func _physics_process(delta: float) -> void:
	if not enabled or player == null or not is_instance_valid(player):
		return

	cooldown_timer -= delta
	if cooldown_timer <= 0.0:
		_execute_ability()
		cooldown_timer = _get_effective_cooldown()


func _execute_ability() -> void:
	pass


func unlock() -> void:
	enabled = true
	level = 1
	set_physics_process(true)
	_on_unlocked()


func level_up() -> void:
	level += 1
	_on_level_up()


func _on_unlocked() -> void:
	pass


func _on_level_up() -> void:
	pass


func _get_effective_cooldown() -> float:
	var cooldown := base_cooldown
	if player and player.stats:
		cooldown *= player.stats.cooldown_multiplier
		if player.stats.attack_speed_multiplier > 0.0:
			cooldown /= player.stats.attack_speed_multiplier
	return maxf(cooldown, 0.05)


func _find_nearest_enemy() -> Node2D:
	if player == null:
		return null

	var enemies := get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		return null

	var nearest: Node2D = null
	var nearest_distance: float = INF

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var distance := player.global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy

	return nearest


func _get_projectile_parent() -> Node:
	if player:
		return player.get_parent()
	return get_tree().current_scene
