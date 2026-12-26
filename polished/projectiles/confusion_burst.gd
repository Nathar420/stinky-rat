class_name ConfusionBurst
extends Area2D

@export var burst_radius: float = 150.0
@export var confusion_duration: float = 5.0


func _ready() -> void:
	add_to_group("confusion_bursts")
	_apply_radius_to_shape()
	_confuse_enemies()
	_play_visual_effect()


func _apply_radius_to_shape() -> void:
	if not has_node("CollisionShape2D"):
		return

	var collision_shape: CollisionShape2D = $CollisionShape2D
	var shape := collision_shape.shape as CircleShape2D
	if shape == null:
		return

	shape = shape.duplicate()
	collision_shape.shape = shape
	shape.radius = burst_radius


func _confuse_enemies() -> void:
	await get_tree().process_frame
	if not is_instance_valid(self):
		return

	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		if global_position.distance_to(enemy.global_position) <= burst_radius:
			if enemy.has_method("confuse"):
				enemy.confuse(confusion_duration)


func _play_visual_effect() -> void:
	var sprite: Node2D = null

	if has_node("Sprite2D"):
		sprite = $Sprite2D
	elif has_node("AnimatedSprite2D"):
		sprite = $AnimatedSprite2D

	if sprite:
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(sprite, "scale", Vector2(4, 4), 0.5).from(Vector2(0.5, 0.5))
		tween.tween_property(sprite, "modulate:a", 0.0, 0.5).from(1.0)
		await tween.finished
	else:
		await get_tree().create_timer(0.5).timeout

	if is_instance_valid(self):
		queue_free()
