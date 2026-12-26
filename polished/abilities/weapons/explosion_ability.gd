class_name ExplosionAbility
extends BaseAbility

const EXPLOSION_RANGE: float = 100.0
const CLUSTER_RADIUS: float = 150.0
const NEIGHBOR_RADIUS: float = 80.0
const MIN_TARGET_SPACING: float = 100.0
const EXPLOSION_STAGGER: float = 0.2

@export var explosion_scene: PackedScene
@export var explosions_per_use: int = 1
@export var explosion_spread: float = 50.0

var _is_exploding: bool = false


func _on_initialized() -> void:
	ability_name = "Explosion Flask"
	base_cooldown = 3.5


func _execute_ability() -> void:
	if _is_exploding:
		return

	var best_target = _find_best_explosion_target()
	if best_target == null:
		return

	_create_explosions_at(best_target)


func _create_explosions_at(target_position: Vector2) -> void:
	if explosion_scene == null:
		push_error("ExplosionAbility: No explosion scene assigned!")
		return
	if player == null:
		return

	var parent := _get_projectile_parent()
	if parent == null:
		return

	_is_exploding = true
	var total_explosions := explosions_per_use + player.stats.bonus_projectile_count
	var targets := _find_spread_targets_in_cluster(total_explosions)
	var area_multiplier := player.stats.area_size_multiplier

	if targets.is_empty():
		_spawn_explosion(parent, target_position, area_multiplier)
		_is_exploding = false
		return

	for i in range(targets.size()):
		if not is_instance_valid(targets[i]):
			continue

		_spawn_explosion(parent, targets[i].global_position, area_multiplier)

		if i < targets.size() - 1:
			await get_tree().create_timer(EXPLOSION_STAGGER).timeout
			if not is_instance_valid(self) or player == null:
				_is_exploding = false
				return

	_is_exploding = false


func _spawn_explosion(parent: Node, spawn_position: Vector2, area_multiplier: float) -> void:
	var explosion := explosion_scene.instantiate()
	if "explosion_radius" in explosion:
		explosion.explosion_radius *= area_multiplier
	parent.add_child(explosion)
	explosion.global_position = spawn_position


func _find_best_explosion_target() -> Variant:
	var enemies := get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		return null

	var viewport := get_viewport()
	var camera := viewport.get_camera_2d()
	var screen_rect := Rect2()

	if camera:
		var viewport_size := viewport.get_visible_rect().size
		var camera_pos := camera.get_screen_center_position()
		screen_rect = Rect2(camera_pos - viewport_size / 2.0, viewport_size)

	var on_screen_enemies: Array[Node2D] = []
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		if camera and screen_rect.has_point(enemy.global_position):
			on_screen_enemies.append(enemy)

	if on_screen_enemies.is_empty():
		var nearest := _find_nearest_enemy()
		if nearest:
			return nearest.global_position
		return null

	var best_position := Vector2.ZERO
	var max_enemies_hit: int = 0
	var found_target := false
	var explosion_range := EXPLOSION_RANGE
	if player and player.stats:
		explosion_range *= player.stats.area_size_multiplier

	for potential_center in on_screen_enemies:
		if not is_instance_valid(potential_center):
			continue

		var enemies_in_range: int = 0
		for enemy in on_screen_enemies:
			if not is_instance_valid(enemy):
				continue
			if potential_center.global_position.distance_to(enemy.global_position) <= explosion_range:
				enemies_in_range += 1

		if enemies_in_range > max_enemies_hit:
			max_enemies_hit = enemies_in_range
			best_position = potential_center.global_position
			found_target = true

	if found_target:
		return best_position
	return null


func _find_spread_targets_in_cluster(count: int) -> Array:
	var enemies := get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		return []

	var cluster_center = _find_best_explosion_target()
	if cluster_center == null:
		return []

	var cluster_radius := CLUSTER_RADIUS
	var min_spacing := MIN_TARGET_SPACING
	if player and player.stats:
		cluster_radius *= player.stats.area_size_multiplier
		min_spacing *= player.stats.area_size_multiplier

	var enemies_in_cluster: Array = []
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		if enemy.global_position.distance_to(cluster_center) <= cluster_radius:
			enemies_in_cluster.append(enemy)

	if enemies_in_cluster.is_empty():
		return []

	var scored_enemies: Array = []
	for enemy in enemies_in_cluster:
		var neighbor_count := 0
		for other in enemies_in_cluster:
			if enemy == other:
				continue
			if enemy.global_position.distance_to(other.global_position) < NEIGHBOR_RADIUS:
				neighbor_count += 1
		scored_enemies.append({"enemy": enemy, "score": neighbor_count})

	scored_enemies.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.score > b.score)

	var selected_targets: Array = []
	for item in scored_enemies:
		if selected_targets.size() >= count:
			break

		var enemy: Node2D = item.enemy
		var too_close := false
		for selected in selected_targets:
			if enemy.global_position.distance_to(selected.global_position) < min_spacing:
				too_close = true
				break

		if not too_close:
			selected_targets.append(enemy)

	if selected_targets.size() < count:
		for item in scored_enemies:
			if selected_targets.size() >= count:
				break
			var enemy: Node2D = item.enemy
			if enemy not in selected_targets:
				selected_targets.append(enemy)

	return selected_targets


func _on_level_up() -> void:
	explosions_per_use += 1
	explosion_spread += 10.0
