class_name FloatingScore
extends Node2D

@export var float_speed: float = 50.0
@export var lifetime: float = 1.0

@onready var label: Label = $Label

var _pending_score: int = 0
var _has_pending_score: bool = false


func _ready() -> void:
	if _has_pending_score and label:
		label.text = "+" + str(_pending_score)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 50, lifetime)
	if label:
		tween.tween_property(label, "modulate:a", 0.0, lifetime)

	await get_tree().create_timer(lifetime).timeout
	if is_instance_valid(self):
		queue_free()


func set_score(value: int) -> void:
	_pending_score = value
	_has_pending_score = true
	if label:
		label.text = "+" + str(value)
