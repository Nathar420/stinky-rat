class_name Explosion
extends Area2D

@export var explosion_radius: float = 100.0
@export var damage: int = 30
@export var lifetime: float = 0.6


func _ready() -> void:
	add_to_group("explosions")
	_apply_radius_to_shape()
	_damage_enemies()

	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("default")
		await $AnimatedSprite2D.animation_finished
		if is_instance_valid(self):
			queue_free()
	elif has_node("AnimationPlayer"):
		$AnimationPlayer.play("explode")
		await get_tree().create_timer(lifetime).timeout
		if is_instance_valid(self):
			queue_free()
	else:
		await get_tree().create_timer(lifetime).timeout
		if is_instance_valid(self):
			queue_free()


func _apply_radius_to_shape() -> void:
	if not has_node("CollisionShape2D"):
		return

	var collision_shape: CollisionShape2D = $CollisionShape2D
	var shape := collision_shape.shape as CircleShape2D
	if shape == null:
		return

	shape = shape.duplicate()
	collision_shape.shape = shape
	shape.radius = explosion_radius


func _damage_enemies() -> void:
	await get_tree().process_frame
	if not is_instance_valid(self):
		return

	var enemies := get_tree().get_nodes_in_group("enemies")
	var hit_count := 0
	var player := get_tree().get_first_node_in_group("player")

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue

		if global_position.distance_to(enemy.global_position) <= explosion_radius:
			if enemy.has_method("take_damage"):
				if player and player.has_node("StatsManager"):
					var damage_result: Dictionary = player.stats.calculate_damage(damage)
					enemy.take_damage(damage_result.damage, damage_result.is_crit)
				else:
					enemy.take_damage(damage, false)
				hit_count += 1

	var camera := get_viewport().get_camera_2d()
	if camera and camera.has_method("add_shake"):
		camera.add_shake(2.0 + (hit_count * 0.3))
