class_name ConfusionSpoon
extends BaseAbility

@export var burst_scene: PackedScene
@export var burst_radius: float = 150.0
@export var confusion_duration: float = 5.0


func _on_initialized() -> void:
	ability_name = "Confusion Spoon"
	base_cooldown = 7.0


func _execute_ability() -> void:
	_fire_confusion_burst()


func _fire_confusion_burst() -> void:
	if burst_scene == null:
		push_error("ConfusionSpoon: No burst scene assigned!")
		return
	if player == null:
		return

	var parent := _get_projectile_parent()
	if parent == null:
		return

	var burst := burst_scene.instantiate()
	burst.global_position = player.global_position
	burst.burst_radius = burst_radius * player.stats.area_size_multiplier
	burst.confusion_duration = confusion_duration
	parent.add_child(burst)


func _on_level_up() -> void:
	burst_radius += 25.0
	confusion_duration += 1.0
