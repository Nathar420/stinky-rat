class_name RicochetGun
extends BaseAbility

const MAX_BOUNCES: int = 7

@export var projectile_scene: PackedScene
@export var projectiles_per_shot: int = 1
@export var bounces_per_projectile: int = 3
@export var spread_angle: float = 0.3


func _on_initialized() -> void:
	ability_name = "Ricochet Gun"
	base_cooldown = 2.0


func _execute_ability() -> void:
	var nearest_enemy := _find_nearest_enemy()
	if nearest_enemy == null:
		return

	_shoot_ricochet(nearest_enemy)


func _shoot_ricochet(target: Node2D) -> void:
	if projectile_scene == null:
		push_error("RicochetGun: No projectile scene assigned!")
		return
	if player == null or not is_instance_valid(target):
		return

	var parent := _get_projectile_parent()
	if parent == null:
		return

	var base_direction := player.global_position.direction_to(target.global_position)
	var total_projectiles := projectiles_per_shot + player.stats.bonus_projectile_count
	var speed_multiplier := player.stats.projectile_speed_multiplier

	for i in range(total_projectiles):
		var projectile := projectile_scene.instantiate()
		projectile.global_position = player.global_position

		var shot_spread := 0.0
		if total_projectiles > 1:
			shot_spread = -spread_angle / 2.0 + (spread_angle / float(total_projectiles - 1)) * i

		projectile.direction = base_direction.rotated(shot_spread)
		projectile.max_bounces = bounces_per_projectile
		projectile.bounces_remaining = bounces_per_projectile
		if "speed" in projectile:
			projectile.speed *= speed_multiplier
		parent.add_child(projectile)


func _on_level_up() -> void:
	projectiles_per_shot += 1
	if bounces_per_projectile < MAX_BOUNCES:
		bounces_per_projectile += 1
